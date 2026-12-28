import Foundation

struct HotWaterError: LocalizedError, Equatable {
    let code: String
    let message: String
    let status: Int

    init(_ code: String, _ message: String, status: Int = 0) {
        self.code = code
        self.message = message
        self.status = status
    }

    var errorDescription: String? { message }
    var isAuthExpired: Bool { code == "QZXY_AUTH_EXPIRED" }
}

enum HotWaterLoginMode: String, CaseIterable, Identifiable, Hashable {
    case password
    case sms

    var id: String { rawValue }

    var title: String {
        switch self {
        case .password: return "密码登录"
        case .sms: return "短信验证码"
        }
    }
}

enum HotWaterAction: Equatable {
    case sms
    case login
    case refresh
    case open
    case close
    case bind
    case pair
    case settle
    case scan
    case select
}

struct HotWaterSession: Codable, Equatable {
    var projectId: Int
    var userId: Int
    var accountId: Int
    var loginCode: String
    var v3LoginCode: String?
    var telephone: String
    var snCode: String
    var phoneSystem: String?
    var version: String?

    var authCode: String {
        let v3 = (v3LoginCode ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        return v3.isEmpty ? loginCode : v3
    }

    var isValid: Bool {
        projectId > 0 && userId > 0 && accountId > 0
            && !loginCode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !telephone.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

struct HotWaterBleDevice: Equatable {
    var devId: Int
    var macAddress: String
    var smallTypeId: Int
    var bigTypeId: Int
    var deviceName: String
    var locationLabel: String
    var balanceYuan: Double?
}

struct HotWaterCandidate: Identifiable, Hashable {
    let id: UUID
    let name: String
    let rssi: Int

    var shortId: String {
        let clean = id.uuidString.filter { $0.isHexDigit }.uppercased()
        return String(clean.suffix(4))
    }

    /// 广播名去掉 KLCXKJ / KLCXKJ-Water 前缀后的可读部分（例如宿舍编号 328）。
    var shortName: String {
        let raw = name.trimmingCharacters(in: .whitespacesAndNewlines)
        var value = raw
        if let range = value.range(of: "KLCXKJ", options: .caseInsensitive) {
            value.removeSubrange(range)
        }
        let separators = CharacterSet(charactersIn: " -_·:：/")
        value = value.trimmingCharacters(in: separators)
        if value.lowercased().hasPrefix("water") {
            value = String(value.dropFirst(5)).trimmingCharacters(in: separators)
        }
        return value.isEmpty ? raw : value
    }

    /// 列表标题：直接展示蓝牙广播名称，方便按宿舍编号认出自己的水表。
    var displayTitle: String {
        let raw = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return raw.isEmpty ? "KLCXKJ 蓝牙水表" : raw
    }

    var signalLabel: String {
        Self.signalLabel(rssi)
    }

    static func signalLabel(_ rssi: Int) -> String {
        if rssi >= 127 { return "信号未知" }
        if rssi >= -58 { return "信号很强" }
        if rssi >= -70 { return "信号较强" }
        if rssi >= -82 { return "信号一般" }
        return "信号较弱"
    }
}

struct HotWaterMeterState: Equatable {
    var protocolType: String
    var randomNumber: String
    var state: Int
    var deviceType: Int
    var a1: Int
    var accountId: Int
    var deviceSn: String

    func with(state newState: Int, accountId newAccountId: Int? = nil) -> HotWaterMeterState {
        HotWaterMeterState(
            protocolType: protocolType,
            randomNumber: randomNumber,
            state: newState,
            deviceType: deviceType,
            a1: a1,
            accountId: newAccountId ?? accountId,
            deviceSn: deviceSn
        )
    }
}

struct HotWaterCollectedUsage: Equatable {
    let accountId: Int
    let amount: Int
    let xfData: String
}

struct HotWaterPendingStart: Codable, Equatable {
    let snCode: String
    let consumeDate: String
    let orderNo: String
    let savedAt: Double
}

struct HotWaterPendingSettlement: Codable, Equatable {
    let snCode: String
    let protocolType: String
    let randomNumber: String
    let xfData: String
    let savedAt: Double
}

struct HotWaterRateOrder {
    let downData: String
    let consumeDate: String
    let orderNo: String
    let perMoney: String
}

struct HotWaterUploadAccepted {
    let clData: String
    let upMoney: Int
    let upLeadMoney: Int
    let perMoney: Int
}

enum HotWaterCode {
    static func normalizeSN(_ raw: String) -> String? {
        let normalized = raw
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: ":", with: "")
            .components(separatedBy: .whitespacesAndNewlines)
            .joined()
            .uppercased()
        guard normalized.range(of: "^[0-9A-F]{12}$", options: .regularExpression) != nil else {
            return nil
        }
        return normalized
    }

    /// 支持直接输入 12 位设备码，或粘贴 `KLCXKJ-Water,<字段>,<设备码>` 二维码内容。
    static func parseDeviceCode(_ raw: String) -> String? {
        let trimmed = raw.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines.union(CharacterSet(charactersIn: "\u{FEFF}")))
        guard !trimmed.isEmpty else { return nil }
        if let direct = normalizeSN(trimmed) { return direct }
        let fields = trimmed.split(separator: ",", omittingEmptySubsequences: false)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        guard fields.count >= 3, fields[0].lowercased() == "klcxkj-water" else { return nil }
        return normalizeSN(fields[fields.count - 1])
    }

    static func maskPhone(_ raw: String) -> String {
        let value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard value.count >= 7 else { return value.isEmpty ? "" : "****" }
        return "\(value.prefix(3))****\(value.suffix(4))"
    }

    static func maskSN(_ raw: String) -> String {
        let value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { return "" }
        guard value.count > 4 else { return String(repeating: "*", count: value.count) }
        return String(repeating: "*", count: value.count - 4) + String(value.suffix(4))
    }

    static func maskedMAC(_ raw: String) -> String {
        let hex = raw.filter { $0.isHexDigit }.uppercased()
        guard hex.count == 12 else { return "" }
        let chars = Array(hex)
        func pair(_ offset: Int) -> String { String(chars[offset..<(offset + 2)]) }
        return "\(pair(0)):\(pair(2)):\(pair(4)):••:••:\(pair(10))"
    }
}

enum HotWaterStore {
    private static let sessionKey = "native.hotWater.session.v1"
    private static let pendingStartKey = "native.hotWater.pendingStart.v1"
    private static let pendingSettlementKey = "native.hotWater.pendingSettlement.v1"

    static func loadSession() -> HotWaterSession? {
        guard let data = UserDefaults.standard.data(forKey: sessionKey),
              let session = try? JSONDecoder().decode(HotWaterSession.self, from: data),
              session.isValid else { return nil }
        return session
    }

    static func saveSession(_ session: HotWaterSession) {
        guard let data = try? JSONEncoder().encode(session) else { return }
        UserDefaults.standard.set(data, forKey: sessionKey)
    }

    static func clearSession() {
        UserDefaults.standard.removeObject(forKey: sessionKey)
    }

    static func loadPendingStart() -> HotWaterPendingStart? {
        guard let data = UserDefaults.standard.data(forKey: pendingStartKey) else { return nil }
        return try? JSONDecoder().decode(HotWaterPendingStart.self, from: data)
    }

    static func savePendingStart(_ value: HotWaterPendingStart) {
        guard let data = try? JSONEncoder().encode(value) else { return }
        UserDefaults.standard.set(data, forKey: pendingStartKey)
    }

    static func clearPendingStart() {
        UserDefaults.standard.removeObject(forKey: pendingStartKey)
    }

    static func loadPendingSettlement() -> HotWaterPendingSettlement? {
        guard let data = UserDefaults.standard.data(forKey: pendingSettlementKey) else { return nil }
        return try? JSONDecoder().decode(HotWaterPendingSettlement.self, from: data)
    }

    static func savePendingSettlement(_ value: HotWaterPendingSettlement) {
        guard let data = try? JSONEncoder().encode(value) else { return }
        UserDefaults.standard.set(data, forKey: pendingSettlementKey)
    }

    static func clearPendingSettlement() {
        UserDefaults.standard.removeObject(forKey: pendingSettlementKey)
    }
}
