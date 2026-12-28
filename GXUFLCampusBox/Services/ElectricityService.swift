import Foundation

/// 宿舍电费查询：广西外国语学院统一缴费中心（https://ipay.gxufl.com）后端接口。
/// 与旧版 H5 / dianfei_query.py 一致：学号 + 密码换 JWT → 拉电表树 → 按房间号搜索 → 查实时余额。
/// 只读查询，不调用任何充值 / 下单接口；密码与令牌只保留在内存中，不落盘。
enum ElectricityError: LocalizedError {
    case needLogin(String)
    case invalidInput(String)
    case server(String)
    case badResponse(String)
    case network(String)

    var errorDescription: String? {
        switch self {
        case .needLogin(let message),
             .invalidInput(let message),
             .server(let message),
             .badResponse(let message),
             .network(let message):
            return message
        }
    }

    var needsLogin: Bool {
        if case .needLogin = self { return true }
        return false
    }
}

struct ElectricityMeter: Identifiable, Hashable {
    /// 电表 ID（缴费中心返回的 value）。
    let id: String
    let system: String
    let name: String
    /// 形如「空港校区1 / 慧秀园1号楼 / 101 / 1号宿舍楼101」。
    let path: String
}

struct ElectricityBalance: Hashable {
    let balance: Double
    let time: String
    let meter: ElectricityMeter
}

enum ElectricityService {
    private static let apiBase = "https://ipayapi.gxufl.com/api"
    private static let origin = "https://ipay.gxufl.com"
    private static let userAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1"
    private static let formAllowed = CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~")

    // MARK: - 登录与查询

    /// 用学校统一认证的学号与密码向缴费中心换取查询凭据（原样返回 JWT，不加 Bearer 前缀）。
    static func login(username: String, password: String) async throws -> String {
        let result = try await post(
            path: "/user/ssoUsernameAndPasswordLogin",
            form: ["username": username, "password": password],
            token: nil
        )
        guard let token = string(result["token"]), !token.isEmpty else {
            throw ElectricityError.badResponse("电费系统没有返回登录凭据")
        }
        return token
    }

    /// 拉取电表树并摊平成叶子电表列表（约 7400 个房间）。
    static func fetchMeters(token: String) async throws -> [ElectricityMeter] {
        let result = try await post(path: "/user/ele/tree", form: [:], token: token)
        var meters: [ElectricityMeter] = []
        if let tree = result["tree"] as? [Any] {
            flatten(tree, parents: [], into: &meters)
        }
        guard !meters.isEmpty else {
            throw ElectricityError.badResponse("电费系统没有返回电表数据")
        }
        return meters
    }

    /// 查询某个电表的实时余额。
    static func fetchBalance(token: String, meter: ElectricityMeter) async throws -> ElectricityBalance {
        let result = try await post(
            path: "/user/ele/balanceV2",
            form: ["system": meter.system, "id": meter.id],
            token: token
        )
        guard let value = number(result["balance"]) else {
            throw ElectricityError.badResponse("电费系统返回的余额格式异常")
        }
        return ElectricityBalance(balance: value, time: string(result["time"]) ?? "", meter: meter)
    }

    /// 按房间号关键词搜索电表：名称完全匹配 → 名称包含 → 其他，再按路径层级与字典序。
    static func search(_ meters: [ElectricityMeter], query: String) -> [ElectricityMeter] {
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !term.isEmpty else { return [] }
        let tokens = term
            .components(separatedBy: CharacterSet(charactersIn: " /|,，"))
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        guard !tokens.isEmpty else { return [] }

        func rank(_ name: String) -> Int {
            if name == term { return 0 }
            if name.contains(term) { return 1 }
            return 2
        }

        let matches = meters.filter { meter in
            let haystack = "\(meter.name) \(meter.path)".lowercased()
            return tokens.allSatisfy { haystack.contains($0) }
        }
        return matches.sorted { lhs, rhs in
            let lName = lhs.name.lowercased()
            let rName = rhs.name.lowercased()
            if rank(lName) != rank(rName) { return rank(lName) < rank(rName) }
            if lhs.path.count != rhs.path.count { return lhs.path.count < rhs.path.count }
            return lhs.path < rhs.path
        }
    }

    // MARK: - 内部

    private static func post(path: String, form: [String: String], token: String?) async throws -> [String: Any] {
        guard let url = URL(string: apiBase + path) else {
            throw ElectricityError.badResponse("电费系统地址无效")
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 25
        request.setValue("application/json, text/plain, */*", forHTTPHeaderField: "Accept")
        request.setValue("application/x-www-form-urlencoded;charset=UTF-8", forHTTPHeaderField: "Content-Type")
        request.setValue("1", forHTTPHeaderField: "Tenant-Id")
        request.setValue(origin, forHTTPHeaderField: "Origin")
        request.setValue(origin + "/", forHTTPHeaderField: "Referer")
        request.setValue(userAgent, forHTTPHeaderField: "User-Agent")
        if let token, !token.isEmpty {
            request.setValue(token, forHTTPHeaderField: "Authorization")
        }
        let body = form.keys.sorted().map { key in
            "\(formEncode(key))=\(formEncode(form[key] ?? ""))"
        }.joined(separator: "&")
        request.httpBody = body.data(using: .utf8)

        let result: (Data, URLResponse)
        do {
            result = try await URLSession.shared.data(for: request)
        } catch is CancellationError {
            throw CancellationError()
        } catch let error as URLError where error.code == .cancelled {
            throw CancellationError()
        } catch {
            throw ElectricityError.network("无法连接缴费中心，请检查网络后重试")
        }
        let data = result.0
        guard let http = result.1 as? HTTPURLResponse else {
            throw ElectricityError.badResponse("电费系统返回异常，请稍后重试")
        }
        if http.statusCode == 401 || http.statusCode == 403 {
            throw ElectricityError.needLogin("电费系统登录已失效，请重新登录")
        }
        if http.statusCode >= 500 {
            throw ElectricityError.server("电费系统暂时不可用，请稍后重试")
        }
        guard let payload = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw ElectricityError.badResponse("电费系统返回异常，请稍后重试")
        }
        let code = Int(number(payload["code"]) ?? -1)
        guard code == 0 else {
            let message = string(payload["message"]) ?? "电费系统暂时不可用，请稍后重试"
            let lower = message.lowercased()
            if lower.contains("token") || message.contains("登录") || message.contains("授权")
                || message.contains("认证") || lower.contains("401") {
                throw ElectricityError.needLogin("电费系统登录已失效，请重新登录")
            }
            if message.contains("密码") || message.contains("账号") || message.contains("用户") {
                throw ElectricityError.server(message)
            }
            throw ElectricityError.server(message.isEmpty ? "电费系统暂时不可用，请稍后重试" : message)
        }
        return payload["result"] as? [String: Any] ?? [:]
    }

    private static func flatten(_ nodes: [Any], parents: [String], into out: inout [ElectricityMeter]) {
        for case let node as [String: Any] in nodes {
            let name = string(node["name"]) ?? ""
            var path = parents
            if !name.isEmpty { path.append(name) }
            if let children = node["children"] as? [Any], !children.isEmpty {
                flatten(children, parents: path, into: &out)
                continue
            }
            let value = string(node["value"]) ?? ""
            let system = string(node["system"]) ?? ""
            guard !value.isEmpty, !system.isEmpty else { continue }
            out.append(ElectricityMeter(
                id: value,
                system: system,
                name: name.isEmpty ? value : name,
                path: path.joined(separator: " / ")
            ))
        }
    }

    private static func formEncode(_ value: String) -> String {
        value.addingPercentEncoding(withAllowedCharacters: formAllowed) ?? value
    }

    private static func string(_ value: Any?) -> String? {
        if let text = value as? String { return text.trimmingCharacters(in: .whitespacesAndNewlines) }
        if let number = value as? NSNumber { return number.stringValue }
        return nil
    }

    private static func number(_ value: Any?) -> Double? {
        if let number = value as? NSNumber { return number.doubleValue }
        if let text = value as? String { return Double(text.trimmingCharacters(in: .whitespacesAndNewlines)) }
        return nil
    }
}
