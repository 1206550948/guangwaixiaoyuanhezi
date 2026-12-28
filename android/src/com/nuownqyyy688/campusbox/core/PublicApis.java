package com.nuownqyyy688.campusbox.core;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

/** 公开接口：Open-Meteo 天气（南宁五合校区坐标）与「一言」鼓励语。 */
public final class PublicApis {
    private PublicApis() {}

    private static final String WEATHER_ENDPOINT =
            "https://api.open-meteo.com/v1/forecast?latitude=22.817&longitude=108.366"
                    + "&current=temperature_2m,apparent_temperature,weather_code,relative_humidity_2m,pressure_msl,cloud_cover"
                    + "&daily=weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset,uv_index_max,"
                    + "precipitation_sum,precipitation_probability_max,wind_speed_10m_max,wind_gusts_10m_max,"
                    + "wind_direction_10m_dominant&timezone=Asia%2FShanghai&forecast_days=2";

    private static final String FORECAST_ENDPOINT =
            "https://api.open-meteo.com/v1/forecast?latitude=22.817&longitude=108.366"
                    + "&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max"
                    + "&timezone=Asia%2FShanghai&forecast_days=7";

    private static final String QUOTE_ENDPOINT =
            "https://v1.hitokoto.cn/?c=d&c=i&c=k&c=e&max_length=48&charset=utf-8&encode=json";

    // MARK: - 天气

    public static Models.WeatherSnapshot fetchWeather(WebClient web) throws ApiException {
        Map<String, String> headers = new LinkedHashMap<String, String>();
        headers.put("User-Agent", WebClient.UA_APP);
        headers.put("Accept", "application/json");
        WebClient.Response response = web.get(WEATHER_ENDPOINT, headers);
        if (response.code != 200) {
            throw new ApiException(ApiException.SERVER, "天气服务暂时不可用");
        }
        Map<String, Object> root;
        try {
            root = Json.parseObject(response.text());
        } catch (RuntimeException ex) {
            throw new ApiException(ApiException.BAD_RESPONSE, "天气返回格式异常");
        }
        Map<String, Object> current = Json.asMap(root.get("current"));
        Map<String, Object> daily = Json.asMap(root.get("daily"));
        if (!current.containsKey("temperature_2m")) {
            throw new ApiException(ApiException.BAD_RESPONSE, "天气返回格式异常");
        }
        double tempDouble = Json.num(current, "temperature_2m", Double.NaN);
        if (Double.isNaN(tempDouble)) {
            throw new ApiException(ApiException.BAD_RESPONSE, "天气返回格式异常");
        }
        int code = (int) Math.rint(Json.num(current, "weather_code", 0));
        Models.WeatherSnapshot snapshot = new Models.WeatherSnapshot();
        snapshot.temperature = (int) Math.rint(tempDouble);
        snapshot.apparent = (int) Math.rint(Json.num(current, "apparent_temperature", tempDouble));
        snapshot.label = label(code);
        List<Object> highs = Json.asList(daily.get("temperature_2m_max"));
        List<Object> lows = Json.asList(daily.get("temperature_2m_min"));
        double high = firstNumber(highs, tempDouble);
        double low = firstNumber(lows, tempDouble);
        snapshot.high = (int) Math.rint(high);
        snapshot.low = (int) Math.rint(low);
        snapshot.humidity = (int) Math.rint(Json.num(current, "relative_humidity_2m", 0));
        snapshot.windSpeed = firstNumber(Json.asList(daily.get("wind_speed_10m_max")), 0);
        snapshot.windGust = firstNumber(Json.asList(daily.get("wind_gusts_10m_max")), 0);
        snapshot.windDirection = firstNumber(Json.asList(daily.get("wind_direction_10m_dominant")), 0);
        snapshot.uvIndex = firstNumber(Json.asList(daily.get("uv_index_max")), 0);
        snapshot.sunrise = shortClock(firstString(Json.asList(daily.get("sunrise"))));
        snapshot.sunset = shortClock(firstString(Json.asList(daily.get("sunset"))));
        snapshot.pressure = Json.num(current, "pressure_msl", 0);
        snapshot.cloudCover = (int) Math.rint(Json.num(current, "cloud_cover", 0));
        snapshot.precipitation = firstNumber(Json.asList(daily.get("precipitation_sum")), 0);
        snapshot.precipitationProbability = (int) Math.rint(firstNumber(Json.asList(daily.get("precipitation_probability_max")), 0));
        snapshot.updatedAt = System.currentTimeMillis();
        return snapshot;
    }

    public static List<Models.DailyForecast> fetchForecast(WebClient web) throws ApiException {
        Map<String, String> headers = new LinkedHashMap<String, String>();
        headers.put("User-Agent", WebClient.UA_APP);
        headers.put("Accept", "application/json");
        WebClient.Response response = web.get(FORECAST_ENDPOINT, headers);
        if (response.code != 200) {
            throw new ApiException(ApiException.SERVER, "天气服务暂时不可用");
        }
        Map<String, Object> root;
        try {
            root = Json.parseObject(response.text());
        } catch (RuntimeException ex) {
            throw new ApiException(ApiException.BAD_RESPONSE, "天气返回格式异常");
        }
        Map<String, Object> daily = Json.asMap(root.get("daily"));
        List<Object> times = Json.asList(daily.get("time"));
        List<Object> codes = Json.asList(daily.get("weather_code"));
        List<Object> highs = Json.asList(daily.get("temperature_2m_max"));
        List<Object> lows = Json.asList(daily.get("temperature_2m_min"));
        List<Object> rains = Json.asList(daily.get("precipitation_probability_max"));
        List<Models.DailyForecast> result = new ArrayList<Models.DailyForecast>();
        for (int index = 0; index < times.size(); index++) {
            Object rawDay = times.get(index);
            if (!(rawDay instanceof String) || ((String) rawDay).isEmpty()) continue;
            int code = (int) Math.rint(numberAt(codes, index));
            Models.DailyForecast item = new Models.DailyForecast();
            item.dayKey = (String) rawDay;
            item.label = label(code);
            item.high = (int) Math.rint(numberAt(highs, index));
            item.low = (int) Math.rint(numberAt(lows, index));
            item.precipitationProbability = (int) Math.rint(numberAt(rains, index));
            result.add(item);
        }
        if (result.isEmpty()) {
            throw new ApiException(ApiException.BAD_RESPONSE, "天气返回格式异常");
        }
        return result;
    }

    private static double numberAt(List<Object> list, int index) {
        if (index < 0 || index >= list.size()) return 0;
        Object value = list.get(index);
        if (value instanceof Number) return ((Number) value).doubleValue();
        if (value instanceof String) {
            try {
                return Double.parseDouble((String) value);
            } catch (NumberFormatException ignored) {
            }
        }
        return 0;
    }

    private static double firstNumber(List<Object> list, double fallback) {
        if (list == null || list.isEmpty()) return fallback;
        return numberAt(list, 0);
    }

    private static String firstString(List<Object> list) {
        if (list == null || list.isEmpty() || list.get(0) == null) return "";
        return String.valueOf(list.get(0));
    }

    private static String shortClock(String iso) {
        int index = iso.lastIndexOf('T');
        if (index < 0) return "—";
        String time = iso.substring(index + 1);
        return time.length() >= 5 ? time.substring(0, 5) : time;
    }

    public static String label(int code) {
        switch (code) {
            case 0: return "晴";
            case 1: return "晴间多云";
            case 2: return "多云";
            case 3: return "阴";
            case 45: case 48: return "雾";
            case 51: case 53: case 55: case 56: case 57: return "毛毛雨";
            case 61: case 66: case 80: return "小雨";
            case 63: case 81: return "中雨";
            case 65: case 67: case 82: return "大雨";
            case 71: case 73: case 75: case 77: case 85: case 86: return "雪";
            case 95: case 96: case 99: return "雷阵雨";
            default: return "多云";
        }
    }

    // MARK: - 一言

    public static Models.DailyQuote fetchQuote(WebClient web) {
        try {
            Map<String, String> headers = new LinkedHashMap<String, String>();
            headers.put("User-Agent", WebClient.UA_APP);
            headers.put("Accept", "application/json");
            WebClient.Response response = web.get(QUOTE_ENDPOINT, headers);
            if (response.code < 200 || response.code >= 300) return null;
            Map<String, Object> payload = Json.parseObject(response.text());
            String text = Json.str(payload, "hitokoto")
                    .replace('\n', ' ').replace('\r', ' ').replace('\t', ' ').trim();
            if (text.isEmpty() || text.length() > 60) return null;
            String who = Json.str(payload, "from_who");
            String from = Json.str(payload, "from");
            String author = !who.isEmpty() ? who : (!from.isEmpty() ? from : "一言");
            return new Models.DailyQuote(text, author);
        } catch (Exception ex) {
            return null;
        }
    }

    /** 抓 count 条互不重复且不在 excluding 里的鼓励语；连续失败两次提前结束。 */
    public static List<Models.DailyQuote> fetchQuoteBatch(WebClient web, int count, Set<String> excluding) {
        List<Models.DailyQuote> results = new ArrayList<Models.DailyQuote>();
        if (count <= 0) return results;
        Set<String> seen = new LinkedHashSet<String>();
        if (excluding != null) seen.addAll(excluding);
        int failures = 0;
        int attempts = 0;
        int maxAttempts = count * 3 + 2;
        while (results.size() < count && attempts < maxAttempts) {
            attempts++;
            Models.DailyQuote quote = fetchQuote(web);
            if (quote != null) {
                failures = 0;
                if (seen.add(quote.text)) results.add(quote);
            } else {
                failures++;
                if (failures >= 2) break;
            }
            if (results.size() < count) {
                try {
                    Thread.sleep(160);
                } catch (InterruptedException ex) {
                    Thread.currentThread().interrupt();
                    break;
                }
            }
        }
        return results;
    }
}
