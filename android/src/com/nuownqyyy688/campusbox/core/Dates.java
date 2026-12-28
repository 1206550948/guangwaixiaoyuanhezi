package com.nuownqyyy688.campusbox.core;

import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.Date;
import java.util.Locale;
import java.util.TimeZone;

/** 日期时间工具：全部按 Asia/Shanghai 计算，兼容 Android API 21（不使用 java.time）。 */
public final class Dates {
    private Dates() {}

    public static final TimeZone ZONE = TimeZone.getTimeZone("Asia/Shanghai");
    private static final String[] WEEKDAY_FULL = {"星期一", "星期二", "星期三", "星期四", "星期五", "星期六", "星期日"};
    private static final String[] WEEKDAY_SHORT = {"周一", "周二", "周三", "周四", "周五", "周六", "周日"};

    public static Calendar calendar() {
        Calendar calendar = Calendar.getInstance(ZONE, Locale.CHINA);
        calendar.setFirstDayOfWeek(Calendar.MONDAY);
        return calendar;
    }

    public static long now() {
        return System.currentTimeMillis();
    }

    public static long startOfDay(long millis) {
        Calendar c = calendar();
        c.setTimeInMillis(millis);
        c.set(Calendar.HOUR_OF_DAY, 0);
        c.set(Calendar.MINUTE, 0);
        c.set(Calendar.SECOND, 0);
        c.set(Calendar.MILLISECOND, 0);
        return c.getTimeInMillis();
    }

    public static long addDays(long millis, int days) {
        Calendar c = calendar();
        c.setTimeInMillis(millis);
        c.add(Calendar.DAY_OF_MONTH, days);
        return c.getTimeInMillis();
    }

    /** ISO 星期：周一 = 1 … 周日 = 7。 */
    public static int isoWeekday(long millis) {
        Calendar c = calendar();
        c.setTimeInMillis(millis);
        int day = c.get(Calendar.DAY_OF_WEEK); // 周日 = 1
        return ((day + 5) % 7) + 1;
    }

    /** 该日期所在教学周的周一 00:00。 */
    public static long weekStart(long millis) {
        long day = startOfDay(millis);
        int weekday = isoWeekday(day);
        return weekday > 1 ? addDays(day, -(weekday - 1)) : day;
    }

    public static long combine(long dayMillis, String time) {
        String normalized = normalizeTime(time);
        if (normalized.isEmpty()) return -1;
        int[] hm = parseClock(normalized);
        if (hm == null) return -1;
        Calendar c = calendar();
        c.setTimeInMillis(dayMillis);
        c.set(Calendar.HOUR_OF_DAY, hm[0]);
        c.set(Calendar.MINUTE, hm[1]);
        c.set(Calendar.SECOND, 0);
        c.set(Calendar.MILLISECOND, 0);
        return c.getTimeInMillis();
    }

    public static int[] parseClock(String time) {
        if (time == null) return null;
        String[] parts = time.trim().split(":");
        if (parts.length != 2) return null;
        try {
            int hour = Integer.parseInt(parts[0].trim());
            int minute = Integer.parseInt(parts[1].trim());
            if (hour < 0 || hour >= 24 || minute < 0 || minute >= 60) return null;
            return new int[]{hour, minute};
        } catch (NumberFormatException ex) {
            return null;
        }
    }

    /** 把 "8:5"、"08：05" 之类归一成 "08:05"；无效返回空串。 */
    public static String normalizeTime(String raw) {
        if (raw == null) return "";
        String value = raw.trim();
        if (value.isEmpty()) return "";
        String[] parts = value.split("[:：]");
        if (parts.length < 2) return "";
        StringBuilder digits0 = new StringBuilder();
        for (int i = 0; i < parts[0].length(); i++) {
            char c = parts[0].charAt(i);
            if (c >= '0' && c <= '9') digits0.append(c);
        }
        StringBuilder digits1 = new StringBuilder();
        for (int i = 0; i < parts[1].length(); i++) {
            char c = parts[1].charAt(i);
            if (c >= '0' && c <= '9') digits1.append(c);
        }
        if (digits0.length() == 0) return "";
        int hour;
        int minute = 0;
        try {
            hour = Integer.parseInt(digits0.toString());
            if (digits1.length() > 0) minute = Integer.parseInt(digits1.toString());
        } catch (NumberFormatException ex) {
            return "";
        }
        if (hour < 0 || hour >= 24 || minute < 0 || minute >= 60) return "";
        return pad2(hour) + ":" + pad2(minute);
    }

    public static String pad2(int value) {
        return value < 10 ? "0" + value : String.valueOf(value);
    }

    private static String format(long millis, String pattern) {
        SimpleDateFormat formatter = new SimpleDateFormat(pattern, Locale.CHINA);
        formatter.setTimeZone(ZONE);
        return formatter.format(new Date(millis));
    }

    public static String dayKey(long millis) { return format(millis, "yyyy-MM-dd"); }

    public static String monthDay(long millis) { return format(millis, "M月d日"); }

    public static String month(long millis) { return format(millis, "M月"); }

    public static String day(long millis) { return format(millis, "d"); }

    public static String time(long millis) { return format(millis, "HH:mm"); }

    public static String dateTime(long millis) { return format(millis, "M月d日 HH:mm"); }

    /** 例：12月28日 周一 07:00 */
    public static String shortDateTime(long millis) { return monthDay(millis) + " " + weekdayShort(millis) + " " + time(millis); }

    public static String weekday(long millis) { return WEEKDAY_FULL[isoWeekday(millis) - 1]; }

    public static String weekdayShort(long millis) { return WEEKDAY_SHORT[isoWeekday(millis) - 1]; }

    public static String weekdayShort(int isoWeekday) { return WEEKDAY_SHORT[((isoWeekday - 1) % 7 + 7) % 7]; }

    /** 解析 "yyyy-MM-dd"（也接受 "yyyy-M-d"）为当天 00:00；失败返回 -1。 */
    public static long parseDayKey(String raw) {
        if (raw == null) return -1;
        String value = raw.trim();
        if (value.isEmpty()) return -1;
        String[] parts = value.split("[-/.]");
        if (parts.length < 3) return -1;
        try {
            int year = Integer.parseInt(parts[0].trim());
            int month = Integer.parseInt(parts[1].trim());
            int day = Integer.parseInt(parts[2].trim());
            return dayMillis(year, month, day);
        } catch (NumberFormatException ex) {
            return -1;
        }
    }

    public static long dayMillis(int year, int month, int day) {
        Calendar c = calendar();
        c.clear();
        c.set(year, month - 1, day, 0, 0, 0);
        return c.getTimeInMillis();
    }

    public static long examDay(String date) {
        if (date == null || date.trim().isEmpty()) return -1;
        String value = date.trim();
        long day = parseDayKey(value);
        if (day >= 0) return day;
        // "2026-12-28 09:00" 之类
        String[] parts = value.split(" ");
        if (parts.length > 0) {
            long fromPrefix = parseDayKey(parts[0]);
            if (fromPrefix >= 0) return fromPrefix;
        }
        return -1;
    }

    public static int daysBetween(long fromDay, long toDay) {
        long a = startOfDay(fromDay);
        long b = startOfDay(toDay);
        return (int) Math.round((b - a) / 86400000.0);
    }

    public static String dayLabel(long millis, long now) {
        if (startOfDay(millis) == startOfDay(now)) return "今天";
        if (startOfDay(millis) == startOfDay(addDays(now, 1))) return "明天";
        return monthDay(millis) + " " + weekdayShort(millis);
    }

    public static String countdown(long target, long now) {
        long seconds = (target - now) / 1000;
        if (seconds <= 0) return "就是现在";
        long days = seconds / 86400;
        long hours = (seconds % 86400) / 3600;
        long minutes = (seconds % 3600) / 60;
        if (days > 0) return days + " 天 " + hours + " 小时";
        if (hours > 0) return hours + " 小时 " + minutes + " 分";
        if (minutes > 0) return minutes + " 分钟";
        return seconds + " 秒";
    }

    public static String examCountdown(long examMillis, long now) {
        int days = daysBetween(now, examMillis);
        if (days < 0) return "已结束";
        if (days == 0) return "今天";
        if (days == 1) return "明天";
        return days + " 天后";
    }

    public static String durationText(long seconds) {
        long totalMinutes = Math.max(0, seconds / 60);
        long hours = totalMinutes / 60;
        long minutes = totalMinutes % 60;
        if (hours > 0 && minutes > 0) return hours + " 小时 " + minutes + " 分";
        if (hours > 0) return hours + " 小时";
        return minutes + " 分钟";
    }
}
