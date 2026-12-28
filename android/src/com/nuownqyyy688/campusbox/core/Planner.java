package com.nuownqyyy688.campusbox.core;

import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.List;
import java.util.Map;

/** 课表、考试、空档与晨间简报的纯计算逻辑（不碰网络与存储，方便单元测试）。 */
public final class Planner {
    private Planner() {}

    public interface QuoteFallback {
        Models.DailyQuote quoteFor(long dayMillis);
    }

    // MARK: - 周次与课程

    public static int weekNumber(long date, long selectedStartDate) {
        long start = Dates.weekStart(selectedStartDate);
        long target = Dates.startOfDay(date);
        int days = (int) Math.round((target - start) / 86400000.0);
        if (days < 0) return 1;
        return days / 7 + 1;
    }

    public static List<Models.Course> coursesOn(List<Models.Course> courses, int weekday, int week) {
        List<Models.Course> result = new ArrayList<Models.Course>();
        if (courses == null) return result;
        for (Models.Course course : courses) {
            if (course.weekday != weekday) continue;
            if (!course.weeks.isEmpty() && !course.weeks.contains(week)) continue;
            result.add(course);
        }
        Collections.sort(result, new Comparator<Models.Course>() {
            @Override
            public int compare(Models.Course a, Models.Course b) {
                if (a.startSection != b.startSection) return a.startSection < b.startSection ? -1 : 1;
                return a.name.compareTo(b.name);
            }
        });
        return result;
    }

    public static final class Occurrence {
        public final Models.Course course;
        public final long start;
        public final long end;
        public final boolean isNow;

        Occurrence(Models.Course course, long start, long end, boolean isNow) {
            this.course = course;
            this.start = start;
            this.end = end;
            this.isNow = isNow;
        }
    }

    public static List<Occurrence> upcomingOccurrences(List<Models.Course> courses, List<Models.TimeSlot> slots,
                                                       long startDate, long now, int limit) {
        List<Occurrence> results = new ArrayList<Occurrence>();
        if (limit <= 0) return results;
        long today = Dates.startOfDay(now);
        for (int offset = 0; offset < 8 && results.size() < limit; offset++) {
            long day = Dates.addDays(today, offset);
            int week = weekNumber(day, startDate);
            int weekday = Dates.isoWeekday(day);
            for (Models.Course course : coursesOn(courses, weekday, week)) {
                Models.TimeSlot startSlot = Models.TimeSlot.find(slots, course.startSection);
                Models.TimeSlot endSlot = Models.TimeSlot.find(slots, course.endSection);
                long start = Dates.combine(day, startSlot.start);
                long end = Dates.combine(day, endSlot.end);
                if (start < 0 || end < 0 || end <= now) continue;
                results.add(new Occurrence(course, start, end, now >= start && now < end));
                if (results.size() >= limit) break;
            }
        }
        return results;
    }

    public static final class FreeGap {
        public final long start;
        public final long end;

        FreeGap(long start, long end) {
            this.start = start;
            this.end = end;
        }
    }

    /** 按课表估算今天从 now 起至少 45 分钟的空档（到 22:00 为止）。 */
    public static FreeGap nextFreeGap(List<Models.Course> courses, List<Models.TimeSlot> slots,
                                      long startDate, long now) {
        long dayStart = Dates.startOfDay(now);
        long dayEnd = Dates.combine(dayStart, "22:00");
        if (dayEnd <= now) return null;
        List<long[]> intervals = new ArrayList<long[]>();
        for (Models.Course course : coursesOn(courses, Dates.isoWeekday(now), weekNumber(now, startDate))) {
            long start = Dates.combine(dayStart, Models.TimeSlot.find(slots, course.startSection).start);
            long end = Dates.combine(dayStart, Models.TimeSlot.find(slots, course.endSection).end);
            if (start < 0 || end < 0 || end <= now) continue;
            intervals.add(new long[]{start, end});
        }
        Collections.sort(intervals, new Comparator<long[]>() {
            @Override
            public int compare(long[] a, long[] b) {
                return a[0] < b[0] ? -1 : (a[0] > b[0] ? 1 : 0);
            }
        });
        long cursor = now;
        long fortyFive = 45 * 60 * 1000L;
        for (long[] pair : intervals) {
            if (pair[0] > dayEnd) break;
            if (pair[0] - cursor >= fortyFive) return new FreeGap(cursor, pair[0]);
            cursor = Math.max(cursor, pair[1]);
            if (cursor >= dayEnd) return null;
        }
        if (dayEnd - cursor >= fortyFive) return new FreeGap(cursor, dayEnd);
        return null;
    }

    // MARK: - 考试

    public static long examDateTime(Models.Exam exam) {
        long day = Dates.examDay(exam.date);
        if (day < 0) return -1;
        String time = exam.startTime == null || exam.startTime.isEmpty() ? "00:00" : Dates.normalizeTime(exam.startTime);
        if (time.isEmpty()) time = "00:00";
        return Dates.combine(day, time);
    }

    private static int clockMinutes(String text) {
        String normalized = Dates.normalizeTime(text);
        int[] hm = Dates.parseClock(normalized);
        return hm == null ? -1 : hm[0] * 60 + hm[1];
    }

    /** 把考试时间落到节次上：与考试时段有交集的节次都算，找不到就放到 10–11 节。 */
    public static int[] examSectionRange(Models.Exam exam, List<Models.TimeSlot> slots) {
        int start = clockMinutes(exam.startTime);
        if (start < 0) return new int[]{10, 11};
        int end = clockMinutes(exam.endTime);
        if (end < start + 40) end = start + 90;
        List<Models.TimeSlot> list = slots == null || slots.isEmpty() ? Models.TimeSlot.standard() : slots;
        int min = Integer.MAX_VALUE;
        int max = Integer.MIN_VALUE;
        for (Models.TimeSlot slot : list) {
            int slotStart = clockMinutes(slot.start);
            int slotEnd = clockMinutes(slot.end);
            if (slotStart < 0 || slotEnd < 0) continue;
            if (slotStart < end && slotEnd > start) {
                min = Math.min(min, slot.section);
                max = Math.max(max, slot.section);
            }
        }
        if (min == Integer.MAX_VALUE) {
            int nearest = -1;
            int best = Integer.MAX_VALUE;
            for (Models.TimeSlot slot : list) {
                int slotStart = clockMinutes(slot.start);
                if (slotStart < 0) continue;
                int diff = Math.abs(slotStart - start);
                if (diff < best) {
                    best = diff;
                    nearest = slot.section;
                }
            }
            if (nearest > 0) return new int[]{nearest, nearest};
            return new int[]{10, 11};
        }
        return new int[]{min, max};
    }

    public static final class ExamPlacement {
        public final Models.Exam exam;
        public final int weekday;
        public final int startSection;
        public final int endSection;

        ExamPlacement(Models.Exam exam, int weekday, int startSection, int endSection) {
            this.exam = exam;
            this.weekday = weekday;
            this.startSection = startSection;
            this.endSection = endSection;
        }
    }

    /** 某一教学周里落在课表网格上的考试（按考试日期映射到星期与节次）。 */
    public static List<ExamPlacement> examPlacementsForWeek(List<Models.Exam> exams, List<Models.TimeSlot> slots,
                                                            long startDate, int week) {
        List<ExamPlacement> result = new ArrayList<ExamPlacement>();
        if (exams == null || exams.isEmpty()) return result;
        long weekStart = Dates.addDays(Dates.weekStart(startDate), (week - 1) * 7);
        long weekEnd = Dates.addDays(weekStart, 7);
        for (Models.Exam exam : exams) {
            long day = Dates.examDay(exam.date);
            if (day < 0 || day < weekStart || day >= weekEnd) continue;
            int[] range = examSectionRange(exam, slots);
            result.add(new ExamPlacement(exam, Dates.isoWeekday(day), range[0], range[1]));
        }
        Collections.sort(result, new Comparator<ExamPlacement>() {
            @Override
            public int compare(ExamPlacement a, ExamPlacement b) {
                if (a.startSection != b.startSection) return a.startSection < b.startSection ? -1 : 1;
                return a.exam.name.compareTo(b.exam.name);
            }
        });
        return result;
    }

    public static final class ExamPair {
        public final Models.Exam exam;
        public final long start;

        ExamPair(Models.Exam exam, long start) {
            this.exam = exam;
            this.start = start;
        }
    }

    public static List<ExamPair> upcomingExams(List<Models.Exam> exams, long now, int limit) {
        List<ExamPair> pairs = new ArrayList<ExamPair>();
        if (exams == null) return pairs;
        for (Models.Exam exam : exams) {
            long start = examDateTime(exam);
            if (start > now) pairs.add(new ExamPair(exam, start));
        }
        Collections.sort(pairs, new Comparator<ExamPair>() {
            @Override
            public int compare(ExamPair a, ExamPair b) {
                return a.start < b.start ? -1 : (a.start > b.start ? 1 : 0);
            }
        });
        if (pairs.size() > limit) return new ArrayList<ExamPair>(pairs.subList(0, limit));
        return pairs;
    }

    // MARK: - 调课摘抄与晨间简报

    /** 某一天需要出现在晨报里的调课摘抄（最多 2 条，来自不同通知）。 */
    public static List<String> adjustmentLines(List<Models.SchoolNotice> notices, String dayKey) {
        List<String> lines = new ArrayList<String>();
        if (notices == null) return lines;
        for (Models.SchoolNotice notice : notices) {
            List<String> texts = new ArrayList<String>();
            for (Models.NoticeAdjustment adjustment : notice.adjustments) {
                if (adjustment.dayKey.equals(dayKey) && !adjustment.text.isEmpty()) {
                    texts.add(adjustment.text);
                }
            }
            if (texts.isEmpty()) continue;
            StringBuilder merged = new StringBuilder();
            for (int i = 0; i < texts.size() && i < 2; i++) {
                if (i > 0) merged.append("；");
                merged.append(texts.get(i));
            }
            String value = merged.toString();
            if (!lines.contains(value)) lines.add(value);
            if (lines.size() >= 2) break;
        }
        return lines;
    }

    /** 按当前课表、周次和 7 天预报，生成未来 count 天每天晨间通知所需的数据。 */
    public static List<Models.MorningBriefDay> notificationDays(
            List<Models.Course> courses,
            List<Models.TimeSlot> slots,
            long startDate,
            List<Models.DailyForecast> forecast,
            Map<String, Models.DailyQuote> quoteCache,
            List<Models.SchoolNotice> notices,
            QuoteFallback fallback,
            long now,
            int count) {
        List<Models.MorningBriefDay> days = new ArrayList<Models.MorningBriefDay>();
        long today = Dates.startOfDay(now);
        for (int offset = 0; offset < count; offset++) {
            long day = Dates.addDays(today, offset);
            String key = Dates.dayKey(day);
            Models.MorningBriefDay item = new Models.MorningBriefDay();
            item.dayKey = key;
            item.date = day;
            item.courses = coursesOn(courses, Dates.isoWeekday(day), weekNumber(day, startDate));
            item.slots = slots == null || slots.isEmpty() ? Models.TimeSlot.standard() : slots;
            if (forecast != null) {
                for (Models.DailyForecast f : forecast) {
                    if (f.dayKey.equals(key)) {
                        item.weather = f;
                        break;
                    }
                }
            }
            Models.DailyQuote cached = quoteCache == null ? null : quoteCache.get(key);
            item.quote = cached != null ? cached : fallback.quoteFor(day);
            item.notices = adjustmentLines(notices, key);
            days.add(item);
        }
        return days;
    }

    private static String courseLine(Models.Course course, Models.MorningBriefDay day) {
        String start = Models.TimeSlot.find(day.slots, course.startSection).start;
        String end = Models.TimeSlot.find(day.slots, course.endSection).end;
        String room = course.room == null || course.room.isEmpty() ? "地点待定" : course.room;
        return start + "–" + end + " " + course.name + " · " + room;
    }

    /** 返回 {标题, 正文}；晨间简报无论有没有课都会附一句鼓励语，调课当天追加调课提醒。 */
    public static String[] morningBriefMessage(Models.MorningBriefDay day) {
        String weatherLine = day.weather != null ? day.weather.brief() : "天气暂未获取";
        boolean hasClass = !day.courses.isEmpty();
        List<String> lines = new ArrayList<String>();
        lines.add(weatherLine);
        for (String notice : day.notices) lines.add("调课提醒：" + notice);
        String quoteLine = day.quote.text + " —— " + day.quote.author;
        String title;
        if (hasClass) {
            title = day.notices.isEmpty()
                    ? "早安 · 今天有 " + day.courses.size() + " 节课"
                    : "早安 · 今天有 " + day.courses.size() + " 节课 · 有调课";
            for (int i = 0; i < day.courses.size() && i < 3; i++) {
                lines.add(courseLine(day.courses.get(i), day));
            }
            if (day.courses.size() > 3) lines.add("…等 " + day.courses.size() + " 节课");
        } else {
            title = day.notices.isEmpty() ? "早安 · 今天没有课" : "早安 · 今天没有课 · 有调课";
        }
        lines.add(quoteLine);
        StringBuilder body = new StringBuilder();
        for (int i = 0; i < lines.size(); i++) {
            if (i > 0) body.append('\n');
            body.append(lines.get(i));
        }
        return new String[]{title, body.toString()};
    }

    /** 第一节课前 30 分钟提醒的 {标题, 正文}；当天没有课时返回 null。 */
    public static String[] firstClassMessage(Models.MorningBriefDay day) {
        if (day.courses.isEmpty()) return null;
        Models.Course first = day.courses.get(0);
        String startText = Models.TimeSlot.find(day.slots, first.startSection).start;
        String endText = Models.TimeSlot.find(day.slots, first.endSection).end;
        String room = first.room == null || first.room.isEmpty() ? "地点待定" : first.room;
        StringBuilder body = new StringBuilder();
        body.append(startText).append("–").append(endText).append(" · ").append(room);
        if (first.teacher != null && !first.teacher.isEmpty()) body.append('\n').append(first.teacher);
        if (day.courses.size() > 1) body.append('\n').append("今天共 ").append(day.courses.size()).append(" 节课");
        return new String[]{"30 分钟后上课 · " + first.name, body.toString()};
    }

    public static String greeting(int hour) {
        if (hour >= 5 && hour < 11) return "早上好";
        if (hour >= 11 && hour < 13) return "中午好";
        if (hour >= 13 && hour < 18) return "下午好";
        return "晚上好";
    }
}
