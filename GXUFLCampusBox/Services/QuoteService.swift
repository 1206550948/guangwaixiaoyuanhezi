import Foundation

/// 在线鼓励语：从「一言」Hitokoto 公开 API 抓取，每天一条，按日期缓存。
/// 晨间通知是提前排好的本机通知，所以这里在排通知前先在线取好未来几天要用的句子；
/// 抓取失败或离线时，调用方回退到内置文案（DailyQuotes），通知仍可按时弹出。
enum QuoteService {
    private static let endpoint = "https://v1.hitokoto.cn/"

    private struct Response: Decodable {
        let hitokoto: String
        let from: String?
        let fromWho: String?

        enum CodingKeys: String, CodingKey {
            case hitokoto
            case from
            case fromWho = "from_who"
        }
    }

    /// 抓一条鼓励向句子。分类选 文学(d) / 诗词(i) / 哲学(k) / 原创(e)。
    static func fetchOne() async throws -> DailyQuote? {
        var components = URLComponents(string: endpoint)
        components?.queryItems = [
            URLQueryItem(name: "c", value: "d"),
            URLQueryItem(name: "c", value: "i"),
            URLQueryItem(name: "c", value: "k"),
            URLQueryItem(name: "c", value: "e"),
            URLQueryItem(name: "max_length", value: "48"),
            URLQueryItem(name: "charset", value: "utf-8"),
            URLQueryItem(name: "encode", value: "json")
        ]
        guard let url = components?.url else { return nil }

        var request = URLRequest(url: url)
        request.timeoutInterval = 8
        request.cachePolicy = .reloadIgnoringLocalCacheData
        request.setValue("GuangwaiCampusBox/1.2 (iOS)", forHTTPHeaderField: "User-Agent")

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            return nil
        }
        guard let payload = try? JSONDecoder().decode(Response.self, from: data) else {
            return nil
        }
        return normalize(payload)
    }

    /// 抓 count 条互不重复、且不在 excluding 里的鼓励语。
    /// 网络不可用时连续失败两次就提前结束，返回已抓到的部分。
    static func fetchBatch(count: Int, excluding: Set<String>) async -> [DailyQuote] {
        guard count > 0 else { return [] }
        var results: [DailyQuote] = []
        var seen = excluding
        var failures = 0
        var attempts = 0
        let maxAttempts = count * 3 + 2

        while results.count < count && attempts < maxAttempts {
            if Task.isCancelled { break }
            attempts += 1
            do {
                if let quote = try await fetchOne() {
                    failures = 0
                    if seen.insert(quote.text).inserted {
                        results.append(quote)
                    }
                }
            } catch is CancellationError {
                break
            } catch {
                failures += 1
                if failures >= 2 { break }
            }
            if results.count < count {
                try? await Task.sleep(nanoseconds: 160_000_000)
            }
        }
        return results
    }

    private static func normalize(_ payload: Response) -> DailyQuote? {
        let text = payload.hitokoto
            .replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: "\r", with: " ")
            .replacingOccurrences(of: "\t", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, text.count <= 60 else { return nil }

        let who = (payload.fromWho ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let from = (payload.from ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let author: String
        if !who.isEmpty {
            author = who
        } else if !from.isEmpty {
            author = from
        } else {
            author = "一言"
        }
        return DailyQuote(text: text, author: author)
    }
}
