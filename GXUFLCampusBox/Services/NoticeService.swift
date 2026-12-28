import Foundation
import PDFKit

/// 广西外国语学院教育教学事务部「通知公告」抓取与调课信息摘抄。
/// 列表与详情均为公开页面；详情正文若为 PDF 附件，用 PDFKit 提取文字后再摘抄。
enum NoticeService {
    static let listURL = URL(string: "https://jwc.gxufl.edu.cn/node/tzgg")!
    private static let baseURL = "https://jwc.gxufl.edu.cn"

    private static let adjustmentKeywords = [
        "调课", "停课", "补课", "课程调整", "调停课", "教学调整", "课程暂停", "暂停", "调休", "放假"
    ]

    // MARK: - 抓取

    static func fetchNotices(limit: Int = 12) async throws -> [SchoolNotice] {
        let html = try await fetchText(listURL)
        let items = parseList(html, limit: limit)
        guard !items.isEmpty else { return [] }

        return await withTaskGroup(of: SchoolNotice.self) { group in
            for item in items {
                group.addTask {
                    await enrich(item)
                }
            }
            var results: [SchoolNotice] = []
            for await notice in group {
                results.append(notice)
            }
            return results.sorted { lhs, rhs in
                if lhs.date != rhs.date { return lhs.date > rhs.date }
                return lhs.id > rhs.id
            }
        }
    }

    private static func enrich(_ item: SchoolNotice) async -> SchoolNotice {
        var notice = item
        guard let detailURL = URL(string: item.url) else { return notice }
        guard let html = try? await fetchText(detailURL) else {
            notice.isAdjustment = isAdjustmentNotice(title: notice.title, text: "")
            return notice
        }

        let content = firstGroup(in: html, pattern: #"<div[^>]*id="docContent"[^>]*>(.*?)</div>"#, options: [.dotMatchesLineSeparators]) ?? html
        let htmlText = plainText(from: content)
        var body = htmlText

        // 正文若主要是 PDF 附件，下载后用 PDFKit 提取文字。
        if let pdfHref = firstGroup(in: content, pattern: #"href="([^"]+\.pdf)"#, options: [.caseInsensitive]) {
            let normalized = normalizeURL(pdfHref)
            if let url = URL(string: normalized), let data = try? await fetchData(url),
               let document = PDFDocument(data: data), let text = document.string, !text.isEmpty {
                body += "\n" + text
            }
        }

        let trimmed = body.trimmingCharacters(in: .whitespacesAndNewlines)
        notice.summary = String(trimmed.replacingOccurrences(of: "\n", with: " ").prefix(120))
        notice.isAdjustment = isAdjustmentNotice(title: notice.title, text: trimmed)
        notice.adjustments = extractAdjustments(from: trimmed, publishDate: notice.date)
        return notice
    }

    private static func normalizeURL(_ raw: String) -> String {
        let value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.hasPrefix("//") { return "https:" + value }
        if value.hasPrefix("/") { return baseURL + value }
        return value
    }

    // MARK: - 列表解析

    private static func parseList(_ html: String, limit: Int) -> [SchoolNotice] {
        let pattern = #"<div class="time hidden-xs">\s*<span>(\d{4}-\d{1,2})</span>\s*<span class="day">(\d{1,2})</span>.*?<h4>\s*<a href="([^"]+)">\s*(.*?)\s*</a>"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.dotMatchesLineSeparators]) else {
            return []
        }
        let ns = html as NSString
        let matches = regex.matches(in: html, options: [], range: NSRange(location: 0, length: ns.length))
        var seen = Set<String>()
        var items: [SchoolNotice] = []

        for match in matches {
            guard match.numberOfRanges >= 5 else { continue }
            let monthText = ns.substring(with: match.range(at: 1))
            let dayText = ns.substring(with: match.range(at: 2))
            let href = ns.substring(with: match.range(at: 3))
            let rawTitle = ns.substring(with: match.range(at: 4))
            let title = decodeEntities(rawTitle)
                .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            guard !title.isEmpty else { continue }

            let parts = monthText.split(separator: "-")
            guard parts.count == 2 else { continue }
            let date = String(format: "%@-%02d-%02d", String(parts[0]), Int(parts[1]) ?? 1, Int(dayText) ?? 1)
            let url = href.hasPrefix("http") ? href : baseURL + href
            let id = href.components(separatedBy: "/").last ?? url
            guard !seen.contains(id) else { continue }
            seen.insert(id)

            items.append(SchoolNotice(
                id: id,
                title: title,
                date: date,
                url: url,
                summary: "",
                isAdjustment: isAdjustmentNotice(title: title, text: ""),
                adjustments: []
            ))
            if items.count >= limit { break }
        }
        return items
    }

    // MARK: - 调课识别与摘抄

    static func isAdjustmentNotice(title: String, text: String) -> Bool {
        let combined = title + "\n" + text
        if adjustmentKeywords.contains(where: { title.contains($0) }) { return true }
        // 正文里出现停课/调课等，且带日期，才算调课类通知。
        let hasKeyword = ["停课", "调课", "补课", "课程暂停", "课程调整", "暂停", "调休"].contains { combined.contains($0) }
        return hasKeyword && !extractDateTokens(from: text).isEmpty
    }

    struct DateToken {
        let month: Int
        let day: Int
        let sentence: String
    }

    static func extractDateTokens(from text: String) -> [DateToken] {
        let normalized = normalizeText(text)
        let clauses = splitClauses(normalized)
        let dateRegex = try? NSRegularExpression(pattern: #"(\d{1,2})\s*月\s*(\d{1,2})\s*日"#)
        let extraDayRegex = try? NSRegularExpression(pattern: #"^[、，,]\s*(\d{1,2})\s*日"#)

        var tokens: [DateToken] = []
        for clause in clauses {
            guard !clause.isEmpty else { continue }
            let ns = clause as NSString
            let matches = dateRegex?.matches(in: clause, options: [], range: NSRange(location: 0, length: ns.length)) ?? []
            guard !matches.isEmpty else { continue }
            let sentence = clause.trimmingCharacters(in: .whitespacesAndNewlines)
            for match in matches {
                guard match.numberOfRanges >= 3,
                      let month = Int(ns.substring(with: match.range(at: 1))),
                      let day = Int(ns.substring(with: match.range(at: 2))),
                      (1...12).contains(month), (1...31).contains(day) else { continue }
                tokens.append(DateToken(month: month, day: day, sentence: sentence))

                // 处理「11 月 13 日、14 日」这种省略月份的写法。
                let after = ns.substring(from: match.range.location + match.range.length)
                if let extra = extraDayRegex?.firstMatch(in: after, options: [], range: NSRange(location: 0, length: (after as NSString).length)),
                   let extraDay = Int((after as NSString).substring(with: extra.range(at: 1))),
                   (1...31).contains(extraDay) {
                    tokens.append(DateToken(month: month, day: extraDay, sentence: sentence))
                }
            }
        }
        return tokens
    }

    static func extractAdjustments(from text: String, publishDate: String) -> [NoticeAdjustment] {
        let normalized = normalizeText(text)
        let clauses = splitClauses(normalized)
        let keywords = ["停课", "调课", "补课", "课程暂停", "课程调整", "暂停", "调停课", "放假", "调休"]
        let dateRegex = try? NSRegularExpression(pattern: #"(\d{1,2})\s*月\s*(\d{1,2})\s*日"#)
        let extraDayRegex = try? NSRegularExpression(pattern: #"^[、，,]\s*(\d{1,2})\s*日"#)
        let publishYear = Int(publishDate.prefix(4)) ?? 2026
        let publishMonth = Int(publishDate.dropFirst(5).prefix(2)) ?? 1

        var results: [NoticeAdjustment] = []
        var seen = Set<String>()

        for clause in clauses {
            let sentence = clause.trimmingCharacters(in: .whitespacesAndNewlines)
            guard keywords.contains(where: { sentence.contains($0) }) else { continue }
            let ns = sentence as NSString
            let matches = dateRegex?.matches(in: sentence, options: [], range: NSRange(location: 0, length: ns.length)) ?? []
            guard !matches.isEmpty else { continue }

            var pairs: [(Int, Int)] = []
            for match in matches {
                guard match.numberOfRanges >= 3,
                      let month = Int(ns.substring(with: match.range(at: 1))),
                      let day = Int(ns.substring(with: match.range(at: 2))),
                      (1...12).contains(month), (1...31).contains(day) else { continue }
                pairs.append((month, day))

                let after = ns.substring(from: match.range.location + match.range.length)
                if let extra = extraDayRegex?.firstMatch(in: after, options: [], range: NSRange(location: 0, length: (after as NSString).length)),
                   let extraDay = Int((after as NSString).substring(with: extra.range(at: 1))),
                   (1...31).contains(extraDay) {
                    pairs.append((month, extraDay))
                }
            }

            let note = cleanSentence(sentence)
            for (month, day) in pairs {
                var year = publishYear
                if month + 6 < publishMonth { year += 1 }
                let dayKey = String(format: "%04d-%02d-%02d", year, month, day)
                let key = "\(dayKey)|\(note.prefix(24))"
                guard !seen.contains(key) else { continue }
                seen.insert(key)
                results.append(NoticeAdjustment(dayKey: dayKey, month: month, day: day, text: note))
            }
        }
        return results
    }

    private static func cleanSentence(_ sentence: String) -> String {
        var value = sentence
        value = value.replacingOccurrences(of: #"^\s*[（(]?[一二三四五六七八九十\d]+[）)、.．]\s*"#, with: "", options: .regularExpression)
        value = value.replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
        value = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.count > 78 {
            value = String(value.prefix(76)) + "…"
        }
        return value
    }

    private static func normalizeText(_ text: String) -> String {
        var value = text
            .replacingOccurrences(of: "\u{00a0}", with: " ")
            .replacingOccurrences(of: "\u{3000}", with: " ")
            .replacingOccurrences(of: "\r\n", with: " ")
            .replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: "\r", with: " ")
        // PDF 抽取常在数字与「月 / 日」之间插入空格，这里压掉。
        value = value.replacingOccurrences(of: #"(?<=\d)\s+(?=[年月日])"#, with: "", options: .regularExpression)
        value = value.replacingOccurrences(of: #"(?<=[年月日])\s+(?=\d)"#, with: "", options: .regularExpression)
        return value
    }

    private static func splitClauses(_ text: String) -> [String] {
        var clauses: [String] = []
        var current = ""
        let stops: Set<Character> = ["。", "；", ";", "！", "!", "？", "?"]
        for ch in text {
            if stops.contains(ch) {
                if !current.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    clauses.append(current)
                }
                current = ""
            } else {
                current.append(ch)
            }
        }
        if !current.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            clauses.append(current)
        }
        return clauses
    }

    // MARK: - HTML / 网络工具

    private static func fetchText(_ url: URL) async throws -> String {
        let data = try await fetchData(url)
        if let text = String(data: data, encoding: .utf8) {
            return text
        }
        if let text = String(data: data, encoding: .unicode) {
            return text
        }
        return String(decoding: data, as: UTF8.self)
    }

    private static func fetchData(_ url: URL) async throws -> Data {
        var request = URLRequest(url: url)
        request.timeoutInterval = 20
        request.setValue(
            "Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1",
            forHTTPHeaderField: "User-Agent"
        )
        request.setValue("text/html,application/xhtml+xml,application/pdf,*/*;q=0.8", forHTTPHeaderField: "Accept")
        let (data, response) = try await URLSession.shared.data(for: request)
        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            throw URLError(.badServerResponse)
        }
        return data
    }

    private static func firstGroup(in text: String, pattern: String, options: NSRegularExpression.Options = []) -> String? {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: options) else { return nil }
        let ns = text as NSString
        guard let match = regex.firstMatch(in: text, options: [], range: NSRange(location: 0, length: ns.length)),
              match.numberOfRanges >= 2 else { return nil }
        return ns.substring(with: match.range(at: 1))
    }

    static func plainText(from html: String) -> String {
        var value = html
        value = value.replacingOccurrences(of: #"(?i)<(script|style)[^>]*>.*?</\1>"#, with: "", options: .regularExpression)
        value = value.replacingOccurrences(of: #"(?i)<br\s*/?>"#, with: "\n", options: .regularExpression)
        value = value.replacingOccurrences(of: #"(?i)</(p|div|li|tr|h[1-6])>"#, with: "\n", options: .regularExpression)
        value = value.replacingOccurrences(of: #"<[^>]+>"#, with: "", options: .regularExpression)
        value = decodeEntities(value)
        value = value.replacingOccurrences(of: #"[ \t]+"#, with: " ", options: .regularExpression)
        value = value.replacingOccurrences(of: #"\n\s*\n+"#, with: "\n", options: .regularExpression)
        return value.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func decodeEntities(_ raw: String) -> String {
        var value = raw
        let map = [
            "&nbsp;": " ", "&amp;": "&", "&lt;": "<", "&gt;": ">", "&quot;": "\"",
            "&#39;": "'", "&apos;": "'", "&ldquo;": "“", "&rdquo;": "”",
            "&mdash;": "—", "&hellip;": "…"
        ]
        for (key, replacement) in map {
            value = value.replacingOccurrences(of: key, with: replacement)
        }
        return value
    }
}
