import Foundation
import CryptoKit
import CommonCrypto

/// 趣智校园旧版蓝牙水表云端接口。开阀必须有云端预扣单和 downData；关阀 0x22 直接走 BLE，
/// 随后用 0x85 采集并通过本服务上传、解密 clData，最后 0x86 写回设备。
final class HotWaterCloudService {
    private static let baseURL = "https://v3-api.china-qzxy.cn"
    private static let bleAPIVersion = "6.5.31"
    private static let bleUserAgent = "okhttp/4.12.0"
    private static let genericUserAgent = "Mozilla/5.0 (Linux; Android 14; AppleWebKit/537.36 Mobile Safari/537.36"
    private static let bleConfigKeys = "module_list,advertise_type,question_list,service_phone_list,banner_list_app,activity_list_app,aliCard_popup_config"
    private static let bleSignSalt = "&key=sign-kailu-855c74a88b8b494187c99b08b8c9a744"
    private static let formAllowed = CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~")

    private let urlSession: URLSession

    init() {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData
        configuration.urlCache = nil
        configuration.timeoutIntervalForRequest = 20
        configuration.timeoutIntervalForResource = 30
        configuration.waitsForConnectivity = false
        urlSession = URLSession(configuration: configuration)
    }

    // MARK: - 登录与会话

    func loginByPassword(telephone: String, password: String, previous: HotWaterSession?) async throws -> HotWaterSession {
        let phone = telephone.trimmingCharacters(in: .whitespacesAndNewlines)
        try Self.validatePhone(phone)
        guard !password.isEmpty else {
            throw HotWaterError("QZXY_INPUT", "请输入趣智校园密码")
        }
        let digest = Self.md5(password).uppercased()
        let payload = try await request(
            method: "POST",
            path: "/user/login",
            form: [
                "version": "6.5.31",
                "phoneSystem": "android",
                "telephone": phone,
                "password": String(digest.suffix(10)),
                "type": "0"
            ]
        )
        return try Self.normalizeLogin(
            payload: payload,
            telephone: phone,
            defaultVersion: "6.5.31",
            previous: previous
        )
    }

    func sendSMSCode(telephone: String) async throws {
        let phone = telephone.trimmingCharacters(in: .whitespacesAndNewlines)
        try Self.validatePhone(phone)
        let secret = Self.md5(
            String(phone.prefix(3)) + String(phone.suffix(4)) + "klcx"
        ).lowercased()
        let payload = try await request(
            method: "GET",
            path: "/user/verification/code/get",
            query: [
                "telephone": phone,
                "secret": secret,
                "typeId": "3",
                "platform": "1"
            ]
        )
        _ = try Self.requireSuccess(payload)
    }

    func loginBySMS(telephone: String, code: String, previous: HotWaterSession?) async throws -> HotWaterSession {
        let phone = telephone.trimmingCharacters(in: .whitespacesAndNewlines)
        try Self.validatePhone(phone)
        let sms = code.trimmingCharacters(in: .whitespacesAndNewlines)
        guard sms.range(of: "^[0-9]{6}$", options: .regularExpression) != nil else {
            throw HotWaterError("QZXY_INPUT", "请输入 6 位短信验证码")
        }
        let payload = try await request(
            method: "POST",
            path: "/user/registerAndLogin",
            form: [
                "telephone": phone,
                "smsCode": sms,
                "type": "5",
                "phoneSystem": "android",
                "version": "6.5.31"
            ]
        )
        return try Self.normalizeLogin(
            payload: payload,
            telephone: phone,
            defaultVersion: "6.5.31",
            previous: previous
        )
    }

    private static func validatePhone(_ phone: String) throws {
        guard phone.range(of: "^1[3-9][0-9]{9}$", options: .regularExpression) != nil else {
            throw HotWaterError("QZXY_INPUT", "请输入有效的 11 位手机号")
        }
    }

    private static func normalizeLogin(
        payload: Any,
        telephone: String,
        defaultVersion: String,
        previous: HotWaterSession?
    ) throws -> HotWaterSession {
        let raw = try requireSuccess(payload)
        let data = raw["data"] as? [String: Any] ?? [:]
        let account = data["userAccount"] as? [String: Any] ?? [:]
        let projectId = positiveInt(account["projectId"]) ?? positiveInt(data["projectId"])
        let userId = positiveInt(data["userId"])
        let accountId = positiveInt(account["accountId"]) ?? positiveInt(data["accountId"])
        let loginCode = text(data["loginCode"])
        guard let projectId, let userId, let accountId, !loginCode.isEmpty else {
            throw HotWaterError("QZXY_LOGIN_SHAPE", "趣智校园登录响应缺少项目或账户编号")
        }
        let v3LoginCode = text(data["v3LoginCode"])
        let responsePhone = text(data["telephone"]).isEmpty ? telephone : text(data["telephone"])
        let sameAccount = previous?.telephone == responsePhone && previous?.userId == userId
        let phoneSystem = text(data["phoneSystem"]).isEmpty ? "android" : text(data["phoneSystem"])
        let version = text(data["version"]).isEmpty ? defaultVersion : text(data["version"])
        return HotWaterSession(
            projectId: projectId,
            userId: userId,
            accountId: accountId,
            loginCode: loginCode,
            v3LoginCode: v3LoginCode.isEmpty ? nil : v3LoginCode,
            telephone: responsePhone,
            snCode: sameAccount ? (previous?.snCode ?? "") : "",
            phoneSystem: phoneSystem,
            version: version
        )
    }

    // MARK: - 设备资料、预扣、上传、回滚

    func fetchAccount(session: HotWaterSession, snCode: String? = nil) async throws -> HotWaterBleDevice {
        guard let mac = HotWaterCode.normalizeSN(snCode ?? session.snCode) else {
            throw HotWaterError("QZXY_INPUT", "设备码应为 12 位十六进制字符")
        }
        let deviceRaw = try await bleRequest(
            method: "GET",
            path: "/device/info/mac",
            session: session,
            params: ["macAddress": mac, "isHaier": "0", "isNew": "1"]
        )
        var device = try Self.parseBleDevice(deviceRaw)
        if let walletRaw = try? await bleRequest(
            method: "GET",
            path: "/account/wallet",
            session: session
        ) {
            do {
                device.balanceYuan = try Self.parseBalance(walletRaw)
            } catch {
                device.balanceYuan = nil
            }
        }
        return device
    }

    private static func parseBleDevice(_ payload: Any) throws -> HotWaterBleDevice {
        let raw = try requireSuccess(payload)
        let data = raw["data"] as? [String: Any] ?? [:]
        let devId = firstInt(data, ["DevID", "deviceId"])
        let smallTypeId = firstInt(data, ["DevTypeID", "smallTypeId"])
        let bigTypeId = firstInt(data, ["Dsbtypeid", "bigTypeId"])
        let rawMac = firstText(data, ["realMac", "devMac", "macAddress", "bindDeviceSnCode", "snCode"])
        let mac = HotWaterCode.normalizeSN(rawMac) ?? ""
        guard let devId, let smallTypeId, let bigTypeId, !mac.isEmpty else {
            throw HotWaterError("QZXY_BLE_DEVICE_SHAPE", "趣智设备信息缺少 DevID、类型或设备码")
        }
        var parts: [String] = []
        for value in [
            text(data["areaName"]),
            text(data["buildingName"]),
            text(data["floorName"]),
            text(data["roomName"])
        ] where !value.isEmpty && !parts.contains(value) {
            parts.append(value)
        }
        let name = firstText(data, ["DevName", "deviceName"])
        return HotWaterBleDevice(
            devId: devId,
            macAddress: mac,
            smallTypeId: smallTypeId,
            bigTypeId: bigTypeId,
            deviceName: name.isEmpty ? "校园热水器" : name,
            locationLabel: parts.isEmpty ? "位置待刷新" : parts.joined(separator: " "),
            balanceYuan: nil
        )
    }

    /// 生成预扣订单并取得 0x21 所需的 downData。只在用户确认开阀后调用。
    func requestRateOrder(
        session: HotWaterSession,
        device: HotWaterBleDevice,
        meter: HotWaterMeterState,
        xfModel: String = "0"
    ) async throws -> HotWaterRateOrder {
        let auth = session.authCode
        let rn = meter.randomNumber.lowercased()
        guard rn.range(of: "^[0-9a-f]{8}$", options: .regularExpression) != nil else {
            throw HotWaterError("QZXY_BLE_NONCE", "水表状态里的随机数无效，请重新查询后再试")
        }
        let macType = Self.hexByte(meter.deviceType) + Self.hexByte(meter.a1)
        let signature = try Self.bleSignature(
            auth: auth,
            raw: Self.sortedParams([
                "telephone": session.telephone,
                "deviceId": String(device.devId),
                "xfModel": xfModel,
                "randomNumber": rn
            ])
        )
        let payload = try await bleRequest(
            method: "POST",
            path: "/order/downRate/bluetooth/rateOrder",
            session: session,
            params: [
                "phoneSystem": "ios",
                "version": "6.5.34",
                "deviceId": String(device.devId),
                "macAddress": device.macAddress,
                "macType": macType,
                "bigTypeId": String(device.bigTypeId),
                "smallTypeId": String(device.smallTypeId),
                "protocolType": meter.protocolType,
                "randomNumber": rn,
                "xfModel": xfModel,
                "signature": signature
            ]
        )
        let raw = try Self.requireSuccess(payload)
        let data = raw["data"] as? [String: Any] ?? [:]
        let downData = Self.text(data["downData"]).lowercased()
        let consumeDate = Self.text(data["consumeDate"])
        guard !downData.isEmpty,
              downData.count % 2 == 0,
              downData.range(of: "^[0-9a-f]+$", options: .regularExpression) != nil else {
            throw HotWaterError("QZXY_BLE_DOWN_DATA", "云端没有返回有效的 downData，未下发开阀命令")
        }
        guard !consumeDate.isEmpty else {
            throw HotWaterError("QZXY_BLE_CONSUME_DATE", "云端没有返回预扣单号，已停止开阀")
        }
        return HotWaterRateOrder(
            downData: downData,
            consumeDate: consumeDate,
            orderNo: Self.text(data["orderNo"]),
            perMoney: Self.text(data["perMoney"])
        )
    }

    /// 上传 0x85 采集到的 xfData，换取 0x86 结算写回所需的 clData。
    func uploadUsage(
        session: HotWaterSession,
        protocolType: String,
        randomNumber: String,
        xfDataHex: String
    ) async throws -> HotWaterUploadAccepted {
        let auth = session.authCode
        let data = xfDataHex.lowercased()
        guard !data.isEmpty,
              data.count % 2 == 0,
              data.range(of: "^[0-9a-f]+$", options: .regularExpression) != nil else {
            throw HotWaterError("QZXY_BLE_XFDATA", "采集到的用水记录格式无效")
        }
        let signature = try Self.bleSignature(
            auth: auth,
            raw: Self.sortedParams([
                "loginCode": auth,
                "telephone": session.telephone,
                "xfData": data
            ])
        )
        let payload = try await bleRequest(
            method: "POST",
            path: "/order/upload/bluetooth/data",
            session: session,
            params: [
                "phoneSystem": "ios",
                "version": "6.5.34",
                "protocolType": protocolType,
                "randomNumber": randomNumber.lowercased(),
                "xfData": data,
                "signature": signature
            ]
        )
        guard let raw = payload as? [String: Any] else {
            throw HotWaterError("QZXY_BAD_RESPONSE", "趣智校园返回了无效数据")
        }
        let code = Self.intValue(raw["errorCode"]) ?? 0
        let accepted = [0, 206, 209]
        guard accepted.contains(code), let body = raw["data"] as? [String: Any] else {
            let message = Self.errorMessage(raw)
            throw HotWaterError(
                "QZXY_BLE_UPLOAD",
                "\(message.isEmpty ? "用水记录上传失败" : message)（错误码 \(code)）",
                status: code
            )
        }
        let clData = Self.text(body["clData"])
        guard !clData.isEmpty else {
            throw HotWaterError("QZXY_BLE_CLDATA", "云端没有返回结算写回密文 clData")
        }
        let upMoney = Self.intValue(body["upMoney"] ?? body["consumeMoney"]) ?? 0
        let upLeadMoney = Self.intValue(body["upLeadMoney"] ?? body["preDeductMoneyAfter"]) ?? 0
        let perMoney = Self.intValue(body["perMoney"] ?? body["preDeductMoney"]) ?? 0
        return HotWaterUploadAccepted(
            clData: clData,
            upMoney: upMoney,
            upLeadMoney: upLeadMoney,
            perMoney: perMoney
        )
    }

    /// 解密云端 clData，取第一个 '-' 后的十六进制数据作为 0x86 写回 payload。
    func decryptWriteback(_ clData: String) throws -> String {
        guard let plain = Self.aes128ECBDecrypt(clData) else {
            throw HotWaterError("QZXY_BLE_DECRYPT", "结算写回数据解密失败")
        }
        guard let separator = plain.firstIndex(of: "-") else {
            throw HotWaterError("QZXY_BLE_WRITEBACK_DATA", "解密后的结算写回数据格式无效")
        }
        let dataHex = plain[plain.index(after: separator)...]
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !dataHex.isEmpty,
              dataHex.count % 2 == 0,
              dataHex.range(of: "^[0-9a-fA-F]+$", options: .regularExpression) != nil else {
            throw HotWaterError("QZXY_BLE_WRITEBACK_DATA", "解密后的结算写回数据格式无效")
        }
        return dataHex
    }

    /// 开阀未生效时回滚预扣，需要原 rateOrder 返回的 consumeDate。
    func failOrder(session: HotWaterSession, consumeDate: String) async throws {
        let auth = session.authCode
        let signature = try Self.bleSignature(
            auth: auth,
            raw: Self.sortedParams([
                "consumeDate": consumeDate,
                "loginCode": auth,
                "telephone": session.telephone
            ])
        )
        let payload = try await bleRequest(
            method: "POST",
            path: "/order/upload/bluetooth/fail",
            session: session,
            params: [
                "phoneSystem": "ios",
                "version": "6.5.34",
                "consumeDate": consumeDate,
                "signature": signature
            ]
        )
        _ = try Self.requireSuccess(payload)
    }

    // MARK: - 网络

    private func bleRequest(
        method: String,
        path: String,
        session: HotWaterSession,
        params: [String: String] = [:]
    ) async throws -> Any {
        let auth = session.authCode
        guard !auth.isEmpty else {
            throw HotWaterError("QZXY_AUTH_EXPIRED", "趣智校园登录已过期，请重新登录", status: 401)
        }
        var all: [String: String] = [
            "projectId": String(session.projectId),
            "accountId": String(session.accountId),
            "userId": String(session.userId),
            "telephone": session.telephone,
            "telPhone": session.telephone,
            "loginCode": auth,
            "phoneSystem": "android",
            "version": Self.bleAPIVersion
        ]
        for (key, value) in params { all[key] = value }
        let headers = [
            "User-Agent": Self.bleUserAgent,
            "Config-Project": String(session.projectId),
            "Config-Keys": Self.bleConfigKeys
        ]
        if method == "GET" {
            return try await request(method: method, path: path, query: all, headers: headers)
        }
        return try await request(method: method, path: path, form: all, headers: headers)
    }

    private func request(
        method: String,
        path: String,
        query: [String: String] = [:],
        form: [String: String] = [:],
        headers: [String: String] = [:]
    ) async throws -> Any {
        guard let base = URL(string: Self.baseURL + path),
              var components = URLComponents(url: base, resolvingAgainstBaseURL: false) else {
            throw HotWaterError("QZXY_BAD_URL", "趣智校园接口地址无效")
        }
        if method == "GET", !query.isEmpty {
            components.queryItems = query.keys.sorted().map {
                URLQueryItem(name: $0, value: query[$0])
            }
        }
        guard let url = components.url else {
            throw HotWaterError("QZXY_BAD_URL", "趣智校园接口地址无效")
        }
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.timeoutInterval = 20
        request.setValue("application/json, text/plain, */*", forHTTPHeaderField: "Accept")
        request.setValue(Self.genericUserAgent, forHTTPHeaderField: "User-Agent")
        for (name, value) in headers {
            request.setValue(value, forHTTPHeaderField: name)
        }
        if method == "POST" {
            request.setValue("application/x-www-form-urlencoded;charset=UTF-8", forHTTPHeaderField: "Content-Type")
            request.httpBody = Self.encodeForm(form).data(using: .utf8)
        }
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await urlSession.data(for: request)
        } catch is CancellationError {
            throw CancellationError()
        } catch let error as URLError where error.code == .cancelled {
            throw CancellationError()
        } catch {
            throw HotWaterError("QZXY_NETWORK", "无法连接趣智校园服务：\(error.localizedDescription)")
        }
        guard let http = response as? HTTPURLResponse else {
            throw HotWaterError("QZXY_BAD_RESPONSE", "趣智校园没有返回有效的 HTTP 响应")
        }
        let bodyText = String(data: data, encoding: .utf8) ?? ""
        if http.statusCode == 401 || (http.statusCode == 403 && Self.isExpiredMessage(bodyText)) {
            throw HotWaterError("QZXY_AUTH_EXPIRED", "趣智校园登录已过期，请重新登录", status: 401)
        }
        guard (200..<300).contains(http.statusCode) else {
            throw HotWaterError("QZXY_HTTP", "趣智校园服务返回 HTTP \(http.statusCode)", status: http.statusCode)
        }
        let trimmed = bodyText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [String: Any]() }
        guard let payload = try? JSONSerialization.jsonObject(
            with: data,
            options: [.fragmentsAllowed]
        ) else {
            throw HotWaterError("QZXY_BAD_RESPONSE", "趣智校园返回了非 JSON 数据", status: http.statusCode)
        }
        if Self.isAuthExpired(payload) {
            throw HotWaterError("QZXY_AUTH_EXPIRED", "趣智校园登录已过期，请重新登录", status: 401)
        }
        return payload
    }

    // MARK: - 钱包与响应辅助

    private static func parseBalance(_ payload: Any) throws -> Double? {
        _ = try requireSuccess(payload)
        let stringKeys = ["accountRealMoneyStr", "accountMoneyStr", "balanceMoneyStr", "realMoneyStr"]
        for key in stringKeys {
            if let value = finiteNumber(findValue(key, in: payload)) {
                return normalizeYuan(value)
            }
        }
        let milliKeys = ["accountRealMoney", "accountMoney"]
        for key in milliKeys {
            if let value = finiteNumber(findValue(key, in: payload)) {
                return normalizeYuan(value / 1000.0)
            }
        }
        for key in ["money", "balance"] {
            if let value = finiteNumber(findValue(key, in: payload)) {
                return normalizeYuan(value)
            }
        }
        return nil
    }

    private static func normalizeYuan(_ value: Double) -> Double {
        (value * 1000).rounded() / 1000
    }

    private static func finiteNumber(_ value: Any?) -> Double? {
        guard let value, !(value is NSNull) else { return nil }
        if let number = value as? NSNumber { return number.doubleValue }
        let raw = text(value)
            .replacingOccurrences(of: "¥", with: "")
            .replacingOccurrences(of: ",", with: "")
        return Double(raw)
    }

    @discardableResult
    private static func requireSuccess(_ payload: Any) throws -> [String: Any] {
        guard let raw = payload as? [String: Any] else {
            throw HotWaterError("QZXY_BAD_RESPONSE", "趣智校园返回了无效数据")
        }
        if isAuthExpired(raw) {
            throw HotWaterError("QZXY_AUTH_EXPIRED", "趣智校园登录已过期，请重新登录", status: 401)
        }
        let code = errorCode(raw)
        if boolValue(raw["success"]), code == nil || code == 0 {
            return raw
        }
        if code == 8 || code == 401 {
            throw HotWaterError("QZXY_AUTH_EXPIRED", "趣智校园登录已过期，请重新登录", status: 401)
        }
        let message = errorMessage(raw)
        let suffix = code != nil && code != 0 ? "（错误码 \(code!)）" : ""
        throw HotWaterError(
            "QZXY_API",
            "\(message.isEmpty ? "趣智校园请求失败" : message)\(suffix)",
            status: code ?? 0
        )
    }

    private static func errorCode(_ payload: Any) -> Int? {
        guard let raw = payload as? [String: Any] else { return nil }
        if let value = raw["errorCode"], !(value is NSNull), let code = intValue(value) {
            return code
        }
        if let value = raw["code"], !(value is NSNull) {
            return intValue(value)
        }
        return nil
    }

    private static func errorMessage(_ payload: Any) -> String {
        guard let raw = payload as? [String: Any] else { return "" }
        for key in ["errorMessage", "message", "msg"] {
            let value = text(raw[key])
            if !value.isEmpty { return value }
        }
        return ""
    }

    private static func isAuthExpired(_ payload: Any) -> Bool {
        let code = errorCode(payload)
        if code == 401 { return true }
        let message = errorMessage(payload)
        if code == 8 && isExpiredMessage(message) { return true }
        return isExpiredMessage(message)
    }

    private static func isExpiredMessage(_ message: String) -> Bool {
        let lower = message.lowercased()
        let authTerms = ["登录", "登入", "凭证", "logincode", "token", "session", "auth", "credential"]
        let invalidTerms = [
            "失效", "过期", "无效", "未登录", "未登入", "请登录", "请登入", "请先登录", "请先登入",
            "重新登录", "重新登入", "invalid", "expired", "unauthorized", "login required",
            "please login", "authentication required"
        ]
        return authTerms.contains(where: { lower.contains($0) })
            && invalidTerms.contains(where: { lower.contains($0) })
    }

    // MARK: - 签名与解码

    private static func bleSignature(auth: String, raw: String) throws -> String {
        guard !auth.isEmpty else {
            throw HotWaterError("QZXY_AUTH_EXPIRED", "趣智校园登录已过期，请重新登录", status: 401)
        }
        let first = md5("\(raw)&key=\(auth)")
        return md5(first + bleSignSalt)
    }

    private static func sortedParams(_ params: [String: String]) -> String {
        params.keys.sorted().map { key in
            key + (params[key] ?? "")
        }.joined()
    }

    private static func md5(_ text: String) -> String {
        Insecure.MD5.hash(data: Data(text.utf8))
            .map { String(format: "%02x", $0) }
            .joined()
    }

    private static func hexByte(_ value: Int) -> String {
        let digits = Array("0123456789abcdef")
        let byte = value & 0xFF
        return "\(digits[byte / 16])\(digits[byte % 16])"
    }

    private static func encodeForm(_ values: [String: String]) -> String {
        values.keys.sorted().map { key in
            "\(formEncode(key))=\(formEncode(values[key] ?? ""))"
        }.joined(separator: "&")
    }

    private static func formEncode(_ value: String) -> String {
        value.addingPercentEncoding(withAllowedCharacters: formAllowed) ?? value
    }

    private static func aes128ECBDecrypt(_ base64Text: String) -> String? {
        let trimmed = base64Text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let cipher = Data(base64Encoded: trimmed), !cipher.isEmpty else { return nil }
        let key = Data("20210118klcx@002".utf8)
        var output = Data(count: cipher.count + kCCBlockSizeAES128)
        let outputCapacity = output.count
        let inputLength = cipher.count
        let keyLength = key.count
        var moved = 0
        let status: CCCryptorStatus = cipher.withUnsafeBytes { inputRaw in
            key.withUnsafeBytes { keyRaw in
                output.withUnsafeMutableBytes { outputRaw in
                    CCCrypt(
                        CCOperation(kCCDecrypt),
                        CCAlgorithm(kCCAlgorithmAES),
                        CCOptions(kCCOptionECBMode | kCCOptionPKCS7Padding),
                        keyRaw.baseAddress,
                        keyLength,
                        nil,
                        inputRaw.baseAddress,
                        inputLength,
                        outputRaw.baseAddress,
                        outputCapacity,
                        &moved
                    )
                }
            }
        }
        guard status == kCCSuccess else { return nil }
        return String(data: Data(output.prefix(moved)), encoding: .utf8)
    }

    // MARK: - JSON 值读取

    private static func text(_ value: Any?) -> String {
        guard let value, !(value is NSNull) else { return "" }
        if let string = value as? String {
            return string.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        if let number = value as? NSNumber { return number.stringValue }
        return ""
    }

    private static func boolValue(_ value: Any?) -> Bool {
        guard let value, !(value is NSNull) else { return false }
        if let number = value as? NSNumber { return number.boolValue }
        let raw = text(value).lowercased()
        return raw == "true" || raw == "1"
    }

    private static func intValue(_ value: Any?) -> Int? {
        guard let value, !(value is NSNull) else { return nil }
        if let number = value as? NSNumber { return number.intValue }
        let raw = text(value)
        if let integer = Int(raw) { return integer }
        if let decimal = Double(raw), decimal.isFinite { return Int(decimal) }
        return nil
    }

    private static func positiveInt(_ value: Any?) -> Int? {
        guard let parsed = intValue(value), parsed > 0 else { return nil }
        return parsed
    }

    private static func firstInt(_ data: [String: Any], _ keys: [String]) -> Int? {
        for key in keys {
            if let parsed = intValue(data[key]), parsed != 0 { return parsed }
        }
        return nil
    }

    private static func firstText(_ data: [String: Any], _ keys: [String]) -> String {
        for key in keys {
            let value = text(data[key])
            if !value.isEmpty { return value }
        }
        return ""
    }

    private static func findValue(_ key: String, in value: Any?) -> Any? {
        guard let value, !(value is NSNull) else { return nil }
        if let dictionary = value as? [String: Any] {
            if let found = dictionary[key], !(found is NSNull) { return found }
            for (_, child) in dictionary {
                if let found = findValue(key, in: child) { return found }
            }
        } else if let array = value as? [Any] {
            for child in array {
                if let found = findValue(key, in: child) { return found }
            }
        }
        return nil
    }
}
