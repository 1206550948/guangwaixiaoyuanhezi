import Foundation

enum WeatherService {
    private static let endpoint = "https://api.open-meteo.com/v1/forecast?latitude=22.817&longitude=108.366&current=temperature_2m,apparent_temperature,weather_code,relative_humidity_2m,pressure_msl,cloud_cover&daily=weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset,uv_index_max,precipitation_sum,precipitation_probability_max,wind_speed_10m_max,wind_gusts_10m_max,wind_direction_10m_dominant&timezone=Asia%2FShanghai&forecast_days=2"

    static func fetch() async throws -> WeatherSnapshot {
        guard let url = URL(string: endpoint) else {
            throw CampusError.badResponse("天气地址无效")
        }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 12
        request.setValue("广外校园盒子 iOS/1.0", forHTTPHeaderField: "User-Agent")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let result: (Data, URLResponse)
        do {
            result = try await URLSession.shared.data(for: request)
        } catch is CancellationError {
            throw CancellationError()
        } catch let error as URLError where error.code == .cancelled {
            throw CancellationError()
        } catch {
            throw CampusError.network(error.localizedDescription)
        }

        let data = result.0
        let response = result.1
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw CampusError.server("天气服务暂时不可用")
        }
        guard
            let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let current = root["current"] as? [String: Any],
            let daily = root["daily"] as? [String: Any]
        else {
            throw CampusError.badResponse("天气返回格式异常")
        }

        let tempDouble = number(current["temperature_2m"])
        let code = Int(number(current["weather_code"]).rounded())
        guard tempDouble.isFinite else {
            throw CampusError.badResponse("天气返回格式异常")
        }
        let temperature = Int(tempDouble.rounded())
        let high = Int((firstValue(daily["temperature_2m_max"]) ?? tempDouble).rounded())
        let low = Int((firstValue(daily["temperature_2m_min"]) ?? tempDouble).rounded())
        let sunrise = string(firstRawValue(daily["sunrise"]))
        let sunset = string(firstRawValue(daily["sunset"]))
        let symbol = symbol(for: code)

        return WeatherSnapshot(
            temperature: temperature,
            apparent: Int(number(current["apparent_temperature"]).rounded()),
            label: label(for: code),
            symbol: symbol,
            high: high,
            low: low,
            humidity: Int(number(current["relative_humidity_2m"]).rounded()),
            windSpeed: firstValue(daily["wind_speed_10m_max"]) ?? 0,
            windGust: firstValue(daily["wind_gusts_10m_max"]) ?? 0,
            windDirection: firstValue(daily["wind_direction_10m_dominant"]) ?? 0,
            uvIndex: firstValue(daily["uv_index_max"]) ?? 0,
            sunrise: shortClock(sunrise),
            sunset: shortClock(sunset),
            pressure: number(current["pressure_msl"]),
            cloudCover: Int(number(current["cloud_cover"]).rounded()),
            precipitation: firstValue(daily["precipitation_sum"]) ?? 0,
            precipitationProbability: Int((firstValue(daily["precipitation_probability_max"]) ?? 0).rounded()),
            updatedAt: Date()
        )
    }

    private static func number(_ value: Any?) -> Double {
        if let value = value as? NSNumber { return value.doubleValue }
        if let value = value as? String { return Double(value) ?? 0 }
        return 0
    }

    private static func string(_ value: Any?) -> String {
        if let value = value as? String { return value }
        if let value = value as? NSNumber { return value.stringValue }
        return ""
    }

    private static func firstRawValue(_ value: Any?) -> Any? {
        guard let array = value as? [Any], let first = array.first else { return nil }
        return first
    }

    private static func firstValue(_ value: Any?) -> Double? {
        guard let first = firstRawValue(value) else { return nil }
        if let number = first as? NSNumber { return number.doubleValue }
        if let text = first as? String { return Double(text) }
        return nil
    }

    private static func shortClock(_ iso: String) -> String {
        guard let timePart = iso.split(separator: "T").last else { return "—" }
        return String(timePart.prefix(5))
    }

    private static func label(for code: Int) -> String {
        switch code {
        case 0: return "晴"
        case 1: return "晴间多云"
        case 2: return "多云"
        case 3: return "阴"
        case 45, 48: return "雾"
        case 51, 53, 55, 56, 57: return "毛毛雨"
        case 61, 66, 80: return "小雨"
        case 63, 81: return "中雨"
        case 65, 67, 82: return "大雨"
        case 71, 73, 75, 77, 85, 86: return "雪"
        case 95, 96, 99: return "雷阵雨"
        default: return "多云"
        }
    }

    private static func symbol(for code: Int) -> String {
        switch code {
        case 0, 1: return "sun.max.fill"
        case 2: return "cloud.sun.fill"
        case 3: return "cloud.fill"
        case 45, 48: return "cloud.fog.fill"
        case 51, 53, 55, 56, 57, 61, 66, 80: return "cloud.drizzle.fill"
        case 63, 65, 67, 81, 82: return "cloud.rain.fill"
        case 71, 73, 75, 77, 85, 86: return "cloud.snow.fill"
        case 95, 96, 99: return "cloud.bolt.rain.fill"
        default: return "cloud.sun.fill"
        }
    }
}
