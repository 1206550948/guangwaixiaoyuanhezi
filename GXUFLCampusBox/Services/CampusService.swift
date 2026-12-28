import Foundation
import CryptoKit

enum CampusError: LocalizedError {
    case invalidInput(String)
    case captcha(String)
    case credentials(String)
    case sessionExpired
    case badResponse(String)
    case server(String)
    case network(String)

    var errorDescription: String? {
        switch self {
        case .invalidInput(let message),
             .captcha(let message),
             .credentials(let message),
             .badResponse(let message),
             .server(let message),
             .network(let message):
            return message
        case .sessionExpired:
            return "登录状态已过期，请重新登录"
        }
    }

    var isCaptcha: Bool {
        if case .captcha = self { return true }
        return false
    }
}

enum CampusEndpoints {
    static let sso = "https://sso.gxufl.edu.cn"
    static let jwxt = "https://jwxt.gxufl.com"

    static var authorizeURL: URL {
        var components = URLComponents(string: "\(sso)/oauth2/authorize")!
        components.queryItems = [
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "client_id", value: "1000"),
            URLQueryItem(name: "scope", value: "userinfo"),
            URLQueryItem(name: "redirect_uri", value: "\(jwxt)/sso/gxwgylogin")
        ]
        return components.url!
    }

    static let loginURL = URL(string: "\(sso)/oauth2/doLogin")!
    static let confirmURL = URL(string: "\(sso)/oauth2/doConfirm?client_id=1000&scope=userinfo")!
    static let gradeURL = URL(string: "\(jwxt)/cjcx/cjcx_cxXsgrcj.html?doType=query&gnmkdm=N305005")!
    static let timetableURL = URL(string: "\(jwxt)/kbcx/xskbcx_cxXsgrkb.html?gnmkdm=N2151")!
    static let slotURL = URL(string: "\(jwxt)/kbcx/xskbcx_cxRjc.html")!
    static let examURL = URL(string: "\(jwxt)/kwgl/kscx_cxXsksxxIndex.html?doType=query")!
}

final class CampusService {
    private let session: URLSession

    private static let mobileUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1"
    private static let formAllowed = CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~")

    init() {
        let configuration = URLSessionConfiguration.default
        configuration.httpCookieStorage = HTTPCookieStorage.shared
        configuration.httpShouldSetCookies = true
        configuration.httpCookieAcceptPolicy = .always
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData
        configuration.urlCache = nil
        configuration.timeoutIntervalForRequest = 30
        configuration.timeoutIntervalForResource = 45
        configuration.waitsForConnectivity = false
        session = URLSession(configuration: configuration)
    }

    // MARK: - SSO

    func loadCaptcha() async throws -> Data {
        let page = try await perform(makeRequest(
            url: CampusEndpoints.authorizeURL,
            headers: ["Accept": "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8"]
        ))
        if page.response.statusCode >= 500 || page.response.statusCode == 429 {
            throw CampusError.server("统一认证暂时不可用，请稍后重试")
        }
        guard let url = URL(string: "\(CampusEndpoints.sso)/captcha?_t=\(Int(Date().timeIntervalSince1970 * 1000))") else {
            throw CampusError.badResponse("验证码地址无效")
        }
        let captcha = try await perform(makeRequest(
            url: url,
            headers: [
                "Accept": "image/avif,image/webp,image/apng,image/svg+xml,image/*,*/*;q=0.8",
                "Referer": CampusEndpoints.authorizeURL.absoluteString
            ]
        ))
        guard captcha.response.statusCode == 200, captcha.data.count > 80 else {
            throw CampusError.server("验证码加载失败，请重试")
        }
        return captcha.data
    }

    func login(username: String, password: String, captcha: String) async throws {
        let account = username.trimmingCharacters(in: .whitespacesAndNewlines)
        let code = captcha.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard !account.isEmpty, !password.isEmpty, !code.isEmpty else {
            throw CampusError.invalidInput("请填写学号、密码和验证码")
        }

        let digest = Insecure.MD5.hash(data: Data(password.utf8))
            .map { String(format: "%02x", $0) }
            .joined()
        let loginRequest = makeRequest(
            url: CampusEndpoints.loginURL,
            method: "POST",
            form: [
                "name": account,
                "pwd": digest,
                "captcha": code,
                "agree": "on"
            ],
            headers: [
                "Origin": CampusEndpoints.sso,
                "Referer": CampusEndpoints.authorizeURL.absoluteString,
                "X-Requested-With": "XMLHttpRequest",
                "Accept": "application/json, text/javascript, */*; q=0.01"
            ]
        )
        let loginResult = try await perform(loginRequest)
        if loginResult.response.statusCode == 429 || loginResult.response.statusCode >= 500 {
            throw CampusError.server("统一认证暂时不可用，请稍后重试")
        }
        guard let json = try? JSONSerialization.jsonObject(with: loginResult.data) as? [String: Any] else {
            throw CampusError.badResponse("统一认证返回异常，请稍后重试")
        }
        guard Self.string(json["code"]) == "200" else {
            let message = Self.string(json["msg"])
            if message.contains("验证码") {
                throw CampusError.captcha("验证码错误，请重新输入")
            }
            if message.contains("账号") || message.contains("密码") {
                throw CampusError.credentials("账号或密码错误，请核对后重试")
            }
            throw CampusError.server(message.isEmpty ? "登录失败，请稍后重试" : message)
        }

        var callback = try await perform(makeRequest(
            url: CampusEndpoints.authorizeURL,
            headers: ["Accept": "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8"]
        ))
        let firstBody = String(data: callback.data, encoding: .utf8) ?? ""
        if firstBody.contains("确认授权") {
            let confirm = try await perform(makeRequest(
                url: CampusEndpoints.confirmURL,
                headers: [
                    "Accept": "application/json, text/javascript, */*; q=0.01",
                    "X-Requested-With": "XMLHttpRequest",
                    "Referer": CampusEndpoints.authorizeURL.absoluteString,
                    "Origin": CampusEndpoints.sso
                ]
            ))
            guard
                let confirmJSON = try? JSONSerialization.jsonObject(with: confirm.data) as? [String: Any],
                Self.string(confirmJSON["code"]) == "200"
            else {
                throw CampusError.badResponse("统一认证授权确认失败，请稍后重试")
            }
            callback = try await perform(makeRequest(
                url: CampusEndpoints.authorizeURL,
                headers: ["Accept": "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8"]
            ))
        }

        let callbackBody = String(data: callback.data, encoding: .utf8) ?? ""
        let host = callback.response.url?.host ?? ""
        let path = callback.response.url?.path ?? ""
        guard
            callback.response.statusCode == 200,
            host == "jwxt.gxufl.com",
            !path.contains("login_slogin"),
            !callbackBody.contains("统一身份认证")
        else {
            throw CampusError.badResponse("教务系统单点登录失败，请稍后重试")
        }
    }

    func logout() {
        let storage = HTTPCookieStorage.shared
        for cookie in storage.cookies ?? [] where cookie.domain.lowercased().contains("gxufl") {
            storage.deleteCookie(cookie)
        }
        URLCache.shared.removeAllCachedResponses()
    }

    // MARK: - 课表与考试

    func fetchTimetable(term: TermKey) async throws -> TimetableFetchResult {
        let form = ["xnm": String(term.year), "xqm": term.xqm]
        let request = makeRequest(
            url: CampusEndpoints.timetableURL,
            method: "POST",
            form: form,
            headers: jwxtHeaders(referer: "\(CampusEndpoints.jwxt)/kbcx/xskbcx_cxXskbcxIndex.html?gnmkdm=N2151")
        )
        let result = try await perform(request)
        try validateJwxt(result.data, result.response)
        guard let root = try? JSONSerialization.jsonObject(with: result.data) as? [String: Any] else {
            throw CampusError.badResponse("课表返回格式异常")
        }
        guard root["kbList"] != nil else {
            throw CampusError.badResponse("课表返回格式异常")
        }
        let list = Self.dictionaryArray(root["kbList"])
        let xsxx = root["xsxx"] as? [String: Any] ?? [:]

        var courses: [Course] = []
        for (index, raw) in list.enumerated() {
            let name = Self.string(raw["kcmc"])
            guard !name.isEmpty else { continue }
            let sectionText = Self.firstNonEmpty([
                Self.string(raw["jcs"]),
                Self.string(raw["jc"]),
                Self.string(raw["jcor"])
            ])
            let sections = Self.parseSections(sectionText)
            let start = sections.first ?? 0
            let end = sections.last ?? start
            let day = Self.int(raw["xqj"]) ?? 0
            let teacher = Self.firstNonEmpty([Self.string(raw["xm"]), Self.string(raw["jsxm"])])
            let campus = Self.firstNonEmpty([Self.string(raw["xqmc"]), Self.string(raw["lh"])])
            let type = Self.firstNonEmpty([Self.string(raw["kcxz"]), Self.string(raw["kclbmc"])])
            let code = Self.string(raw["kch"])
            let weekText = Self.string(raw["zcd"])
            let credit = Self.double(raw["xf"]) ?? 0
            courses.append(Course(
                id: "\(term.id)-\(index)-\(code)-\(day)-\(start)",
                name: name,
                teacher: teacher,
                room: Self.string(raw["cdmc"]),
                campus: campus,
                weekday: day,
                startSection: start,
                endSection: end,
                weeks: Self.parseWeeks(weekText),
                rawWeeks: weekText,
                credit: credit,
                code: code,
                type: type,
                teachingClass: Self.string(raw["jxbmc"])
            ))
        }

        let profileValue = StudentProfile(
            name: Self.string(xsxx["XM"]),
            id: Self.firstNonEmpty([Self.string(xsxx["XH"]), Self.string(xsxx["XH_ID"])]),
            className: Self.string(xsxx["BJMC"]),
            major: Self.string(xsxx["ZYMC"])
        )
        let profileIsEmpty = [profileValue.name, profileValue.id, profileValue.className, profileValue.major]
            .allSatisfy { $0.isEmpty }
        let slots = await fetchSlots(term: term, courses: courses)
        return TimetableFetchResult(
            courses: courses,
            slots: slots,
            profile: profileIsEmpty ? nil : profileValue
        )
    }

    func fetchExams(term: TermKey) async throws -> [Exam] {
        let form = [
            "xnm": String(term.year),
            "xqm": term.xqm,
            "ksmcdmb_id": "",
            "kch": "",
            "kc": "",
            "ksrq": "",
            "kkbm_id": "",
            "zd_fzdm": "N358105-xs",
            "_search": "false",
            "nd": String(Int(Date().timeIntervalSince1970 * 1000)),
            "rows": "200",
            "page": "1",
            "sidx": "",
            "sord": "asc"
        ]
        let request = makeRequest(
            url: CampusEndpoints.examURL,
            method: "POST",
            form: form,
            headers: jwxtHeaders(referer: "\(CampusEndpoints.jwxt)/kwgl/kscx_cxXsksxxIndex.html?gnmkdm=N358105&layout=default")
        )
        let result = try await perform(request)
        try validateJwxt(result.data, result.response)
        guard let root = try? JSONSerialization.jsonObject(with: result.data) as? [String: Any] else {
            throw CampusError.badResponse("考试信息返回格式异常")
        }
        let items = Self.dictionaryArray(root["items"])
        var exams: [Exam] = []
        for (index, raw) in items.enumerated() {
            let name = Self.string(raw["kcmc"])
            guard !name.isEmpty else { continue }
            let whenText = Self.string(raw["kssj"])
            let dateText = Self.string(raw["ksrq"])
            let date = Self.firstDate(in: whenText) ?? Self.firstDate(in: dateText) ?? ""
            let allTimes = Self.times(in: [whenText, dateText].filter { !$0.isEmpty }.joined(separator: " "))
            let startTime = allTimes.first ?? ""
            let endTime = allTimes.count > 1 ? allTimes[1] : ""
            let code = Self.string(raw["kch"])
            exams.append(Exam(
                id: "exam-\(term.xqm)-\(index)-\(code)-\(date)",
                name: name,
                examName: Self.string(raw["ksmc"]),
                code: code,
                date: date,
                startTime: startTime,
                endTime: endTime,
                room: Self.string(raw["cdmc"]),
                campus: Self.firstNonEmpty([Self.string(raw["cdxqmc"]), Self.string(raw["xqmc"])]),
                seat: Self.firstNonEmpty([
                    Self.string(raw["zwh"]),
                    Self.string(raw["kszw"]),
                    Self.string(raw["zwhmc"])
                ]),
                format: Self.string(raw["ksfs"]),
                note: Self.firstNonEmpty([Self.string(raw["bzxx"]), Self.string(raw["bz1"])]),
                teacher: Self.firstNonEmpty([Self.string(raw["jsxx"]), Self.string(raw["zjkjs"])])
            ))
        }
        return exams.sorted { lhs, rhs in
            if lhs.date != rhs.date { return lhs.date < rhs.date }
            if lhs.startTime != rhs.startTime { return lhs.startTime < rhs.startTime }
            return lhs.name.localizedCompare(rhs.name) == .orderedAscending
        }
    }

    // MARK: - 成绩

    func fetchGrades() async throws -> [GradeRecord] {
        let form = [
            "xnm": "",
            "xqm": "",
            "sfzgcj": "",
            "cxbkjgcj": "",
            "kcbj": "",
            "pkey": "",
            "_search": "false",
            "nd": String(Int(Date().timeIntervalSince1970 * 1000)),
            "queryModel.showCount": "200",
            "queryModel.currentPage": "1",
            // 旧版已验证的请求用的是单个空格。新版这里误写成 "+" 时，
            // 服务端会返回 HTTP 200 的非对象 JSON，随后被误报成“格式异常”。
            "queryModel.sortName": " ",
            "queryModel.sortOrder": "asc",
            "time": "0"
        ]
        let request = makeRequest(
            url: CampusEndpoints.gradeURL,
            method: "POST",
            form: form,
            headers: jwxtHeaders(referer: "\(CampusEndpoints.jwxt)/cjcx/cjcx_cxDgXscj.html?gnmkdm=N305005&layout=default")
        )
        let result = try await perform(request)
        try validateJwxt(result.data, result.response)
        guard let payload = try? JSONSerialization.jsonObject(
            with: result.data,
            options: [.fragmentsAllowed]
        ) else {
            throw CampusError.badResponse("成绩返回格式异常")
        }
        let items = Self.gradeItems(from: payload)
        if let root = payload as? [String: Any],
           root["items"] == nil,
           items.isEmpty,
           let message = Self.firstNonEmpty([
               Self.string(root["errorMessage"]),
               Self.string(root["message"]),
               Self.string(root["msg"])
           ]).nonEmpty {
            throw CampusError.server("成绩查询失败：\(message)")
        }
        var records: [GradeRecord] = []
        for (index, raw) in items.enumerated() {
            if Self.string(raw["sfcjzf"]) == "1" { continue }
            let course = Self.string(raw["kcmc"])
            var score = Self.string(raw["cj"])
            if score.isEmpty { score = Self.string(raw["bfzcj"]) }
            guard !course.isEmpty, !score.isEmpty else { continue }
            let year = Self.firstNonEmpty([Self.string(raw["xnmmc"]), Self.string(raw["xnm"])])
            let termName = Self.firstNonEmpty([Self.string(raw["xqmmc"]), Self.string(raw["xqm"])])
            let code = Self.string(raw["kch"])
            let teachingClass = Self.string(raw["jxbmc"])
            records.append(GradeRecord(
                id: "\(year)|\(termName)|\(code)|\(teachingClass)|\(index)",
                course: course,
                code: code,
                score: score,
                gpa: Self.string(raw["jd"]),
                credit: Self.double(raw["xf"]) ?? 0,
                category: Self.string(raw["kcxzmc"]),
                year: year,
                termName: termName,
                nature: Self.string(raw["ksxz"]),
                teacher: Self.string(raw["jsxm"]),
                examType: Self.string(raw["khfsmc"]),
                teachingClass: teachingClass
            ))
        }
        return records.sorted { lhs, rhs in
            if lhs.termID != rhs.termID { return lhs.termID > rhs.termID }
            return lhs.course.localizedCompare(rhs.course) == .orderedAscending
        }
    }

    // MARK: - 解析辅助

    /// 正方不同部署/不同排序参数下的成绩 JSON 形状并不完全一致：
    /// 常见的是 `{ "items": [...] }`，也有部署直接返回数组，或把列表放在 `data` 中。
    /// 旧版 H5 在同样的接口上已验证可解析 `items`；这里兼容这几种外层形状。
    static func gradeItems(from payload: Any) -> [[String: Any]] {
        if let array = payload as? [Any] {
            return array.compactMap { $0 as? [String: Any] }
        }
        guard let root = payload as? [String: Any] else { return [] }
        if let array = root["items"] as? [Any] {
            return array.compactMap { $0 as? [String: Any] }
        }
        if let data = root["data"] as? [Any] {
            return data.compactMap { $0 as? [String: Any] }
        }
        if let data = root["data"] as? [String: Any],
           let array = data["items"] as? [Any] {
            return array.compactMap { $0 as? [String: Any] }
        }
        return []
    }

    static func parseSections(_ text: String) -> [Int] {
        let numbers = ints(in: text)
        guard let first = numbers.first else { return [] }
        let last = numbers.count > 1 ? numbers[1] : first
        let low = min(first, last)
        let high = max(first, last)
        guard low > 0, high > 0 else { return [] }
        if high - low > 30 { return [first] }
        return Array(low...high)
    }

    static func parseWeeks(_ raw: String) -> [Int] {
        guard !raw.isEmpty else { return [] }
        let normalized = raw
            .replacingOccurrences(of: "{", with: ",")
            .replacingOccurrences(of: "｛", with: ",")
            .replacingOccurrences(of: "}", with: ",")
            .replacingOccurrences(of: "｝", with: ",")
        var weeks = Set<Int>()
        for part in normalized.split(whereSeparator: { ",，;；、".contains($0) }) {
            let token = String(part).trimmingCharacters(in: .whitespacesAndNewlines)
            guard !token.isEmpty else { continue }
            let isOdd = token.contains("单")
            let isEven = token.contains("双")
            var cleaned = token
            cleaned = cleaned.replacingOccurrences(of: #"[（(][^）)]*[）)]"#, with: "", options: .regularExpression)
            cleaned = cleaned.replacingOccurrences(of: #"[第周单双\s]"#, with: "", options: .regularExpression)
            let numbers = ints(in: cleaned)
            guard let first = numbers.first else { continue }
            let last = numbers.count > 1 ? numbers[1] : first
            let low = min(first, last)
            let high = max(first, last)
            guard high - low <= 60 else { continue }
            for week in low...high where week > 0 {
                if isOdd && week % 2 == 0 { continue }
                if isEven && week % 2 != 0 { continue }
                weeks.insert(week)
            }
        }
        return weeks.sorted()
    }

    static func ints(in text: String) -> [Int] {
        text.split(whereSeparator: { !$0.isNumber }).compactMap { Int($0) }
    }

    private static func firstDate(in text: String) -> String? {
        guard let regex = try? NSRegularExpression(pattern: #"(\d{4})\D+(\d{1,2})\D+(\d{1,2})"#) else {
            return nil
        }
        let ns = text as NSString
        let range = NSRange(location: 0, length: ns.length)
        guard let match = regex.firstMatch(in: text, range: range), match.numberOfRanges >= 4 else {
            return nil
        }
        guard
            let year = Int(ns.substring(with: match.range(at: 1))),
            let month = Int(ns.substring(with: match.range(at: 2))),
            let day = Int(ns.substring(with: match.range(at: 3))),
            (1...12).contains(month),
            (1...31).contains(day)
        else {
            return nil
        }
        return String(format: "%04d-%02d-%02d", year, month, day)
    }

    private static func times(in text: String) -> [String] {
        guard let regex = try? NSRegularExpression(pattern: #"(\d{1,2})\s*[:：]\s*(\d{2})"#) else {
            return []
        }
        let ns = text as NSString
        let range = NSRange(location: 0, length: ns.length)
        var result: [String] = []
        for match in regex.matches(in: text, range: range) where match.numberOfRanges >= 3 {
            guard
                let hour = Int(ns.substring(with: match.range(at: 1))),
                let minute = Int(ns.substring(with: match.range(at: 2))),
                (0..<24).contains(hour),
                (0..<60).contains(minute)
            else {
                continue
            }
            let value = String(format: "%02d:%02d", hour, minute)
            if result.count < 4 && result.last != value {
                result.append(value)
            }
        }
        return result
    }

    private func fetchSlots(term: TermKey, courses: [Course]) async -> [TimeSlot] {
        var slotMap = Dictionary(uniqueKeysWithValues: TimeSlot.standard.map { ($0.section, $0) })
        let form = ["xnm": String(term.year), "xqm": term.xqm]
        let request = makeRequest(
            url: CampusEndpoints.slotURL,
            method: "POST",
            form: form,
            headers: jwxtHeaders(referer: "\(CampusEndpoints.jwxt)/kbcx/xskbcx_cxXskbcxIndex.html?gnmkdm=N2151")
        )
        do {
            let result = try await perform(request)
            if let array = try? JSONSerialization.jsonObject(with: result.data) as? [Any] {
                for case let raw as [String: Any] in array {
                    let section = Self.ints(in: Self.string(raw["jcmc"])).first ?? 0
                    let start = DateSupport.normalizeTime(Self.string(raw["qssj"]))
                    let end = DateSupport.normalizeTime(Self.string(raw["jssj"]))
                    guard section > 0, !start.isEmpty, !end.isEmpty else { continue }
                    slotMap[section] = TimeSlot(
                        section: section,
                        start: start,
                        end: end,
                        label: Self.firstNonEmpty([Self.string(raw["rsdmc"]), "第 \(section) 节"])
                    )
                }
            }
        } catch is CancellationError {
            // 节次时间只是增强信息，取消或失败时回退到标准作息。
        } catch {
            // 回退到内置标准作息。
        }
        let highest = max(courses.map { $0.endSection }.max() ?? 12, 12)
        for section in 1...highest where slotMap[section] == nil {
            slotMap[section] = TimeSlot.fallback(section: section)
        }
        return slotMap.values.sorted { $0.section < $1.section }
    }

    private func validateJwxt(_ data: Data, _ response: HTTPURLResponse) throws {
        let status = response.statusCode
        let text = String(data: data, encoding: .utf8) ?? ""
        let path = response.url?.path ?? ""
        let host = response.url?.host ?? ""
        if [401, 403, 901].contains(status)
            || (300..<400).contains(status)
            || path.contains("login_slogin")
            || host != "jwxt.gxufl.com"
            || text.contains("请重新登录")
            || text.contains("登录状态已失效")
            || (text.contains("统一身份认证") && text.contains("密码")) {
            throw CampusError.sessionExpired
        }
        if status == 429 || status >= 500 {
            throw CampusError.server("教务系统暂时不可用，请稍后重试")
        }
        if text.contains("系统正在维护")
            || text.contains("系统维护中")
            || text.contains("正在升级维护")
            || text.contains("暂停服务") {
            throw CampusError.server("教务系统维护中，请稍后再试")
        }
        if status != 200 {
            throw CampusError.badResponse("教务系统返回异常（\(status)）")
        }
    }

    private func jwxtHeaders(referer: String) -> [String: String] {
        [
            "Origin": CampusEndpoints.jwxt,
            "Referer": referer,
            "X-Requested-With": "XMLHttpRequest",
            "Accept": "application/json, text/javascript, */*; q=0.01"
        ]
    }

    private func makeRequest(
        url: URL,
        method: String = "GET",
        form: [String: String]? = nil,
        headers: [String: String] = [:]
    ) -> URLRequest {
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.timeoutInterval = 30
        request.setValue(Self.mobileUserAgent, forHTTPHeaderField: "User-Agent")
        request.setValue("zh-CN,zh;q=0.9,en;q=0.8", forHTTPHeaderField: "Accept-Language")
        for (name, value) in headers {
            request.setValue(value, forHTTPHeaderField: name)
        }
        if let form {
            request.setValue("application/x-www-form-urlencoded; charset=UTF-8", forHTTPHeaderField: "Content-Type")
            request.httpBody = Self.formBody(form).data(using: .utf8)
        }
        return request
    }

    private func perform(_ request: URLRequest) async throws -> (data: Data, response: HTTPURLResponse) {
        do {
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse else {
                throw CampusError.badResponse("服务器没有返回有效的 HTTP 响应")
            }
            return (data, http)
        } catch is CancellationError {
            throw CancellationError()
        } catch let error as CampusError {
            throw error
        } catch let error as URLError where error.code == .cancelled {
            throw CancellationError()
        } catch {
            throw CampusError.network(error.localizedDescription)
        }
    }

    private static func formBody(_ fields: [String: String]) -> String {
        fields.map { pair in
            "\(formEncode(pair.key))=\(formEncode(pair.value))"
        }
        .joined(separator: "&")
    }

    private static func formEncode(_ value: String) -> String {
        value.addingPercentEncoding(withAllowedCharacters: formAllowed) ?? value
    }

    private static func dictionaryArray(_ value: Any?) -> [[String: Any]] {
        guard let array = value as? [Any] else { return [] }
        return array.compactMap { $0 as? [String: Any] }
    }

    private static func firstNonEmpty(_ values: [String]) -> String {
        values.first(where: { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }) ?? ""
    }

    private static func string(_ value: Any?) -> String {
        if let text = value as? String { return text.trimmingCharacters(in: .whitespacesAndNewlines) }
        if let number = value as? NSNumber { return number.stringValue }
        return ""
    }

    private static func int(_ value: Any?) -> Int? {
        if let number = value as? NSNumber { return number.intValue }
        if let text = value as? String { return Int(text.trimmingCharacters(in: .whitespacesAndNewlines)) }
        return nil
    }

    private static func double(_ value: Any?) -> Double? {
        if let number = value as? NSNumber { return number.doubleValue }
        if let text = value as? String { return Double(text.trimmingCharacters(in: .whitespacesAndNewlines)) }
        return nil
    }
}

private extension String {
    var nonEmpty: String? {
        isEmpty ? nil : self
    }
}
