package com.nuownqyyy688.campusbox.core;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

/**
 * 内置鼓励语（120 条，来自 iOS 版同源文案），按日期轮换，作为离线 / 一句话抓取失败时的兜底。
 * 在线优先：AppState 会先用「一言」API 抓好的文案（quoteCache），这里只负责兜底。
 */
public final class DailyQuotes {
    private static List<Models.DailyQuote> all = new ArrayList<Models.DailyQuote>();

    public static void load(String json) {
        List<Models.DailyQuote> list = new ArrayList<Models.DailyQuote>();
        for (Map<String, Object> item : Json.mapList(Json.parse(json))) {
            String text = Json.str(item, "text");
            if (!text.isEmpty()) list.add(new Models.DailyQuote(text, Json.str(item, "author")));
        }
        if (!list.isEmpty()) all = list;
    }

    public static int size() {
        return all.size();
    }

    /** 以 2026-01-01 为起点按天轮换；周期等于文案总数。 */
    public static Models.DailyQuote quoteFor(long dayMillis) {
        if (all.isEmpty()) return new Models.DailyQuote("今天也要加油。", "广外校园盒子");
        long day = Dates.startOfDay(dayMillis);
        long epoch = Dates.dayMillis(2026, 1, 1);
        long days = Math.round((day - epoch) / 86400000.0);
        int index = (int) (((days % all.size()) + all.size()) % all.size());
        return all.get(index);
    }
}
