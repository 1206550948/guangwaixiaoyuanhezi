package com.nuownqyyy688.campusbox.core;

import java.util.ArrayList;
import java.util.Calendar;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** 全部业务数据模型。每个模型都带 toMap / fromMap，用来在 SharedPreferences 里以 JSON 持久化。 */
public final class Models {
    private Models() {}

    private static Map<String, Object> m() {
        return new LinkedHashMap<String, Object>();
    }

    private static List<Integer> intList(Object value) {
        List<Integer> out = new ArrayList<Integer>();
        for (Object item : Json.asList(value)) {
            if (item instanceof Number) out.add(((Number) item).intValue());
        }
        return out;
    }

    private static List<String> strList(Object value) {
        List<String> out = new ArrayList<String>();
        for (Object item : Json.asList(value)) {
            if (item != null) out.add(String.valueOf(item));
        }
        return out;
    }

    // MARK: - 学期

    public static final class TermKey {
        public final int year;
        public final String xqm;

        public TermKey(int year, String xqm) {
            this.year = year;
            this.xqm = xqm;
        }

        public String id() { return year + "-" + xqm; }

        public String shortName() {
            if ("3".equals(xqm)) return "秋季";
            if ("12".equals(xqm)) return "春季";
            if ("16".equals(xqm)) return "夏季";
            return "学期";
        }

        public String label() { return year + "–" + (year + 1) + " 学年 · " + shortName(); }

        public static TermKey current(long now) {
            Calendar c = Dates.calendar();
            c.setTimeInMillis(now);
            int year = c.get(Calendar.YEAR);
            int month = c.get(Calendar.MONTH) + 1;
            if (month >= 8) return new TermKey(year, "3");
            if (month >= 2) return new TermKey(year - 1, "12");
            return new TermKey(year - 1, "3");
        }

        public static List<TermKey> options(TermKey term) {
            List<TermKey> list = new ArrayList<TermKey>();
            list.add(new TermKey(term.year, "3"));
            list.add(new TermKey(term.year, "12"));
            return list;
        }

        public static long defaultStart(TermKey term) {
            if ("3".equals(term.xqm)) {
                long date = Dates.dayMillis(term.year, 9, 1);
                while (Dates.isoWeekday(date) != 1) date = Dates.addDays(date, -1);
                return Dates.startOfDay(date);
            }
            long date = "12".equals(term.xqm)
                    ? Dates.dayMillis(term.year + 1, 2, 20)
                    : Dates.dayMillis(term.year + 1, 7, 1);
            long start = Dates.weekStart(date);
            if (Dates.isoWeekday(date) != 1) start = Dates.addDays(start, 7);
            return Dates.startOfDay(start);
        }

        public Map<String, Object> toMap() {
            Map<String, Object> map = m();
            map.put("year", year);
            map.put("xqm", xqm);
            return map;
        }

        public static TermKey fromMap(Map<String, Object> map) {
            if (map == null || map.isEmpty()) return null;
            int year = Json.integer(map, "year", 2026);
            String xqm = Json.str(map, "xqm");
            if (xqm.isEmpty()) return null;
            return new TermKey(year, xqm);
        }
    }

    // MARK: - 课程与节次

    public static final class Course {
        public String id = "";
        public String name = "";
        public String teacher = "";
        public String room = "";
        public String campus = "";
        public int weekday;
        public int startSection;
        public int endSection;
        public List<Integer> weeks = new ArrayList<Integer>();
        public String rawWeeks = "";
        public double credit;
        public String code = "";
        public String type = "";
        public String teachingClass = "";

        public Map<String, Object> toMap() {
            Map<String, Object> map = m();
            map.put("id", id);
            map.put("name", name);
            map.put("teacher", teacher);
            map.put("room", room);
            map.put("campus", campus);
            map.put("weekday", weekday);
            map.put("startSection", startSection);
            map.put("endSection", endSection);
            map.put("weeks", weeks);
            map.put("rawWeeks", rawWeeks);
            map.put("credit", credit);
            map.put("code", code);
            map.put("type", type);
            map.put("teachingClass", teachingClass);
            return map;
        }

        public static Course fromMap(Map<String, Object> map) {
            Course c = new Course();
            c.id = Json.str(map, "id");
            c.name = Json.str(map, "name");
            c.teacher = Json.str(map, "teacher");
            c.room = Json.str(map, "room");
            c.campus = Json.str(map, "campus");
            c.weekday = Json.integer(map, "weekday", 0);
            c.startSection = Json.integer(map, "startSection", 0);
            c.endSection = Json.integer(map, "endSection", 0);
            c.weeks = intList(map.get("weeks"));
            c.rawWeeks = Json.str(map, "rawWeeks");
            c.credit = Json.num(map, "credit", 0);
            c.code = Json.str(map, "code");
            c.type = Json.str(map, "type");
            c.teachingClass = Json.str(map, "teachingClass");
            return c;
        }
    }

    public static final class TimeSlot {
        public int section;
        public String start = "";
        public String end = "";
        public String label = "";

        public TimeSlot(int section, String start, String end, String label) {
            this.section = section;
            this.start = start;
            this.end = end;
            this.label = label;
        }

        public static List<TimeSlot> standard() {
            List<TimeSlot> list = new ArrayList<TimeSlot>();
            list.add(new TimeSlot(1, "08:00", "08:40", "第 1 节"));
            list.add(new TimeSlot(2, "08:50", "09:30", "第 2 节"));
            list.add(new TimeSlot(3, "09:45", "10:25", "第 3 节"));
            list.add(new TimeSlot(4, "10:35", "11:15", "第 4 节"));
            list.add(new TimeSlot(5, "11:30", "12:10", "第 5 节"));
            list.add(new TimeSlot(6, "14:00", "14:40", "第 6 节"));
            list.add(new TimeSlot(7, "14:50", "15:30", "第 7 节"));
            list.add(new TimeSlot(8, "15:45", "16:25", "第 8 节"));
            list.add(new TimeSlot(9, "16:35", "17:15", "第 9 节"));
            list.add(new TimeSlot(10, "19:00", "19:40", "第 10 节"));
            list.add(new TimeSlot(11, "19:50", "20:30", "第 11 节"));
            list.add(new TimeSlot(12, "20:40", "21:20", "第 12 节"));
            return list;
        }

        public static TimeSlot fallback(int section) {
            for (TimeSlot slot : standard()) {
                if (slot.section == section) return slot;
            }
            return new TimeSlot(section, "", "", "第 " + section + " 节");
        }

        public static TimeSlot find(List<TimeSlot> slots, int section) {
            if (slots != null) {
                for (TimeSlot slot : slots) {
                    if (slot.section == section) return slot;
                }
            }
            return fallback(section);
        }

        public static List<TimeSlot> fromJsonList(Object value) {
            List<TimeSlot> list = new ArrayList<TimeSlot>();
            for (Map<String, Object> map : Json.mapList(value)) {
                TimeSlot slot = new TimeSlot(
                        Json.integer(map, "section", 0),
                        Json.str(map, "start"),
                        Json.str(map, "end"),
                        Json.str(map, "label"));
                if (slot.section > 0) list.add(slot);
            }
            return list;
        }

        public Map<String, Object> toMap() {
            Map<String, Object> map = m();
            map.put("section", section);
            map.put("start", start);
            map.put("end", end);
            map.put("label", label);
            return map;
        }
    }

    public static final class StudentProfile {
        public String name = "";
        public String id = "";
        public String className = "";
        public String major = "";

        public boolean isEmpty() {
            return name.isEmpty() && id.isEmpty() && className.isEmpty() && major.isEmpty();
        }

        public Map<String, Object> toMap() {
            Map<String, Object> map = m();
            map.put("name", name);
            map.put("id", id);
            map.put("className", className);
            map.put("major", major);
            return map;
        }

        public static StudentProfile fromMap(Map<String, Object> map) {
            if (map == null || map.isEmpty()) return null;
            StudentProfile p = new StudentProfile();
            p.name = Json.str(map, "name");
            p.id = Json.str(map, "id");
            p.className = Json.str(map, "className");
            p.major = Json.str(map, "major");
            return p.isEmpty() ? null : p;
        }
    }

    // MARK: - 考试

    public static final class Exam {
        public String id = "";
        public String name = "";
        public String examName = "";
        public String code = "";
        public String date = "";
        public String startTime = "";
        public String endTime = "";
        public String room = "";
        public String campus = "";
        public String seat = "";
        public String format = "";
        public String note = "";
        public String teacher = "";

        public Map<String, Object> toMap() {
            Map<String, Object> map = m();
            map.put("id", id);
            map.put("name", name);
            map.put("examName", examName);
            map.put("code", code);
            map.put("date", date);
            map.put("startTime", startTime);
            map.put("endTime", endTime);
            map.put("room", room);
            map.put("campus", campus);
            map.put("seat", seat);
            map.put("format", format);
            map.put("note", note);
            map.put("teacher", teacher);
            return map;
        }

        public static Exam fromMap(Map<String, Object> map) {
            Exam e = new Exam();
            e.id = Json.str(map, "id");
            e.name = Json.str(map, "name");
            e.examName = Json.str(map, "examName");
            e.code = Json.str(map, "code");
            e.date = Json.str(map, "date");
            e.startTime = Json.str(map, "startTime");
            e.endTime = Json.str(map, "endTime");
            e.room = Json.str(map, "room");
            e.campus = Json.str(map, "campus");
            e.seat = Json.str(map, "seat");
            e.format = Json.str(map, "format");
            e.note = Json.str(map, "note");
            e.teacher = Json.str(map, "teacher");
            return e;
        }
    }

    public static final class TimetableSnapshot {
        public List<Course> courses = new ArrayList<Course>();
        public List<Exam> exams = new ArrayList<Exam>();
        public List<TimeSlot> slots = new ArrayList<TimeSlot>();
        public StudentProfile profile;
        public long fetchedAt;

        public Map<String, Object> toMap() {
            Map<String, Object> map = m();
            List<Object> courseList = new ArrayList<Object>();
            for (Course c : courses) courseList.add(c.toMap());
            map.put("courses", courseList);
            List<Object> examList = new ArrayList<Object>();
            for (Exam e : exams) examList.add(e.toMap());
            map.put("exams", examList);
            List<Object> slotList = new ArrayList<Object>();
            for (TimeSlot s : slots) slotList.add(s.toMap());
            map.put("slots", slotList);
            if (profile != null) map.put("profile", profile.toMap());
            map.put("fetchedAt", fetchedAt);
            return map;
        }

        public static TimetableSnapshot fromMap(Map<String, Object> map) {
            if (map == null || map.isEmpty()) return null;
            TimetableSnapshot snap = new TimetableSnapshot();
            for (Map<String, Object> item : Json.mapList(map.get("courses"))) {
                snap.courses.add(Course.fromMap(item));
            }
            for (Map<String, Object> item : Json.mapList(map.get("exams"))) {
                snap.exams.add(Exam.fromMap(item));
            }
            snap.slots = TimeSlot.fromJsonList(map.get("slots"));
            snap.profile = StudentProfile.fromMap(Json.asMap(map.get("profile")));
            snap.fetchedAt = (long) Json.num(map, "fetchedAt", 0);
            return snap;
        }
    }

    // MARK: - 成绩

    public static final class GradeRecord {
        public String id = "";
        public String course = "";
        public String code = "";
        public String score = "";
        public String gpa = "";
        public double credit;
        public String category = "";
        public String year = "";
        public String termName = "";
        public String nature = "";
        public String teacher = "";
        public String examType = "";
        public String teachingClass = "";

        public double numericScore() {
            try {
                return Double.parseDouble(score.trim());
            } catch (Exception ex) {
                return Double.NaN;
            }
        }

        public boolean isFailed() {
            if (score.contains("不及格") || score.contains("不合格") || score.contains("未通过")
                    || score.contains("缺考") || score.contains("作弊") || score.contains("无效")) {
                return true;
            }
            double value = numericScore();
            return !Double.isNaN(value) && value < 60;
        }

        public String termLabel() {
            if (termName.isEmpty()) return year;
            try {
                Integer.parseInt(termName);
                return year + " 学年 · 第 " + termName + " 学期";
            } catch (NumberFormatException ex) {
                return year + " · " + termName;
            }
        }

        public Map<String, Object> toMap() {
            Map<String, Object> map = m();
            map.put("id", id);
            map.put("course", course);
            map.put("code", code);
            map.put("score", score);
            map.put("gpa", gpa);
            map.put("credit", credit);
            map.put("category", category);
            map.put("year", year);
            map.put("termName", termName);
            map.put("nature", nature);
            map.put("teacher", teacher);
            map.put("examType", examType);
            map.put("teachingClass", teachingClass);
            return map;
        }

        public static GradeRecord fromMap(Map<String, Object> map) {
            GradeRecord g = new GradeRecord();
            g.id = Json.str(map, "id");
            g.course = Json.str(map, "course");
            g.code = Json.str(map, "code");
            g.score = Json.str(map, "score");
            g.gpa = Json.str(map, "gpa");
            g.credit = Json.num(map, "credit", 0);
            g.category = Json.str(map, "category");
            g.year = Json.str(map, "year");
            g.termName = Json.str(map, "termName");
            g.nature = Json.str(map, "nature");
            g.teacher = Json.str(map, "teacher");
            g.examType = Json.str(map, "examType");
            g.teachingClass = Json.str(map, "teachingClass");
            return g;
        }

        public static String encodeList(List<GradeRecord> records) {
            List<Object> list = new ArrayList<Object>();
            for (GradeRecord r : records) list.add(r.toMap());
            return Json.stringify(list);
        }

        public static List<GradeRecord> decodeList(String json) {
            List<GradeRecord> out = new ArrayList<GradeRecord>();
            if (json == null || json.isEmpty()) return out;
            try {
                for (Map<String, Object> item : Json.mapList(Json.parse(json))) {
                    out.add(GradeRecord.fromMap(item));
                }
            } catch (RuntimeException ignored) {
            }
            return out;
        }
    }

    // MARK: - 天气

    public static final class WeatherSnapshot {
        public int temperature;
        public int apparent;
        public String label = "";
        public int high;
        public int low;
        public int humidity;
        public double windSpeed;
        public double windGust;
        public double windDirection;
        public double uvIndex;
        public String sunrise = "";
        public String sunset = "";
        public double pressure;
        public int cloudCover;
        public double precipitation;
        public int precipitationProbability;
        public long updatedAt;

        public String windDirectionLabel() {
            String[] labels = {"北", "东北", "东", "东南", "南", "西南", "西", "西北"};
            int index = ((int) ((windDirection + 22.5) / 45.0)) % 8;
            return labels[(index + 8) % 8];
        }

        public Map<String, Object> toMap() {
            Map<String, Object> map = m();
            map.put("temperature", temperature);
            map.put("apparent", apparent);
            map.put("label", label);
            map.put("high", high);
            map.put("low", low);
            map.put("humidity", humidity);
            map.put("windSpeed", windSpeed);
            map.put("windGust", windGust);
            map.put("windDirection", windDirection);
            map.put("uvIndex", uvIndex);
            map.put("sunrise", sunrise);
            map.put("sunset", sunset);
            map.put("pressure", pressure);
            map.put("cloudCover", cloudCover);
            map.put("precipitation", precipitation);
            map.put("precipitationProbability", precipitationProbability);
            map.put("updatedAt", updatedAt);
            return map;
        }

        public static WeatherSnapshot fromMap(Map<String, Object> map) {
            if (map == null || map.isEmpty()) return null;
            WeatherSnapshot w = new WeatherSnapshot();
            w.temperature = Json.integer(map, "temperature", 0);
            w.apparent = Json.integer(map, "apparent", 0);
            w.label = Json.str(map, "label");
            w.high = Json.integer(map, "high", 0);
            w.low = Json.integer(map, "low", 0);
            w.humidity = Json.integer(map, "humidity", 0);
            w.windSpeed = Json.num(map, "windSpeed", 0);
            w.windGust = Json.num(map, "windGust", 0);
            w.windDirection = Json.num(map, "windDirection", 0);
            w.uvIndex = Json.num(map, "uvIndex", 0);
            w.sunrise = Json.str(map, "sunrise");
            w.sunset = Json.str(map, "sunset");
            w.pressure = Json.num(map, "pressure", 0);
            w.cloudCover = Json.integer(map, "cloudCover", 0);
            w.precipitation = Json.num(map, "precipitation", 0);
            w.precipitationProbability = Json.integer(map, "precipitationProbability", 0);
            w.updatedAt = (long) Json.num(map, "updatedAt", 0);
            return w;
        }
    }

    public static final class DailyForecast {
        public String dayKey = "";
        public String label = "";
        public int high;
        public int low;
        public int precipitationProbability;

        public String brief() {
            String text = label + " " + low + "°~" + high + "°";
            if (precipitationProbability >= 30) {
                text += "，降水概率 " + precipitationProbability + "%";
            }
            return text;
        }

        public Map<String, Object> toMap() {
            Map<String, Object> map = m();
            map.put("dayKey", dayKey);
            map.put("label", label);
            map.put("high", high);
            map.put("low", low);
            map.put("precipitationProbability", precipitationProbability);
            return map;
        }

        public static DailyForecast fromMap(Map<String, Object> map) {
            DailyForecast f = new DailyForecast();
            f.dayKey = Json.str(map, "dayKey");
            f.label = Json.str(map, "label");
            f.high = Json.integer(map, "high", 0);
            f.low = Json.integer(map, "low", 0);
            f.precipitationProbability = Json.integer(map, "precipitationProbability", 0);
            return f;
        }

        public static String encodeList(List<DailyForecast> list) {
            List<Object> out = new ArrayList<Object>();
            for (DailyForecast f : list) out.add(f.toMap());
            return Json.stringify(out);
        }

        public static List<DailyForecast> decodeList(String json) {
            List<DailyForecast> out = new ArrayList<DailyForecast>();
            if (json == null || json.isEmpty()) return out;
            try {
                for (Map<String, Object> item : Json.mapList(Json.parse(json))) {
                    out.add(DailyForecast.fromMap(item));
                }
            } catch (RuntimeException ignored) {
            }
            return out;
        }
    }

    // MARK: - 鼓励语

    public static final class DailyQuote {
        public final String text;
        public final String author;

        public DailyQuote(String text, String author) {
            this.text = text;
            this.author = author;
        }

        public Map<String, Object> toMap() {
            Map<String, Object> map = m();
            map.put("text", text);
            map.put("author", author);
            return map;
        }

        public static DailyQuote fromMap(Map<String, Object> map) {
            return new DailyQuote(Json.str(map, "text"), Json.str(map, "author"));
        }

        public static String encodeMap(Map<String, DailyQuote> cache) {
            Map<String, Object> out = new LinkedHashMap<String, Object>();
            for (Map.Entry<String, DailyQuote> entry : cache.entrySet()) {
                out.put(entry.getKey(), entry.getValue().toMap());
            }
            return Json.stringify(out);
        }

        public static Map<String, DailyQuote> decodeMap(String json) {
            Map<String, DailyQuote> out = new LinkedHashMap<String, DailyQuote>();
            if (json == null || json.isEmpty()) return out;
            try {
                for (Map.Entry<String, Object> entry : Json.parseObject(json).entrySet()) {
                    if (entry.getValue() instanceof Map) {
                        out.put(entry.getKey(), DailyQuote.fromMap(Json.asMap(entry.getValue())));
                    }
                }
            } catch (RuntimeException ignored) {
            }
            return out;
        }
    }

    // MARK: - 学校通知

    public static final class NoticeAdjustment {
        public String dayKey = "";
        public int month;
        public int day;
        public String text = "";

        public Map<String, Object> toMap() {
            Map<String, Object> map = m();
            map.put("dayKey", dayKey);
            map.put("month", month);
            map.put("day", day);
            map.put("text", text);
            return map;
        }

        public static NoticeAdjustment fromMap(Map<String, Object> map) {
            NoticeAdjustment a = new NoticeAdjustment();
            a.dayKey = Json.str(map, "dayKey");
            a.month = Json.integer(map, "month", 0);
            a.day = Json.integer(map, "day", 0);
            a.text = Json.str(map, "text");
            return a;
        }
    }

    public static final class SchoolNotice {
        public String id = "";
        public String title = "";
        public String date = "";
        public String url = "";
        public String summary = "";
        public boolean isAdjustment;
        public List<NoticeAdjustment> adjustments = new ArrayList<NoticeAdjustment>();

        public String shortDate() {
            String[] parts = date.split("-");
            if (parts.length != 3) return date;
            return parts[1] + "-" + parts[2];
        }

        public Map<String, Object> toMap() {
            Map<String, Object> map = m();
            map.put("id", id);
            map.put("title", title);
            map.put("date", date);
            map.put("url", url);
            map.put("summary", summary);
            map.put("isAdjustment", isAdjustment);
            List<Object> list = new ArrayList<Object>();
            for (NoticeAdjustment a : adjustments) list.add(a.toMap());
            map.put("adjustments", list);
            return map;
        }

        public static SchoolNotice fromMap(Map<String, Object> map) {
            SchoolNotice n = new SchoolNotice();
            n.id = Json.str(map, "id");
            n.title = Json.str(map, "title");
            n.date = Json.str(map, "date");
            n.url = Json.str(map, "url");
            n.summary = Json.str(map, "summary");
            n.isAdjustment = Json.bool(map, "isAdjustment", false);
            for (Map<String, Object> item : Json.mapList(map.get("adjustments"))) {
                n.adjustments.add(NoticeAdjustment.fromMap(item));
            }
            return n;
        }

        public static String encodeList(List<SchoolNotice> list) {
            List<Object> out = new ArrayList<Object>();
            for (SchoolNotice n : list) out.add(n.toMap());
            return Json.stringify(out);
        }

        public static List<SchoolNotice> decodeList(String json) {
            List<SchoolNotice> out = new ArrayList<SchoolNotice>();
            if (json == null || json.isEmpty()) return out;
            try {
                for (Map<String, Object> item : Json.mapList(Json.parse(json))) {
                    out.add(SchoolNotice.fromMap(item));
                }
            } catch (RuntimeException ignored) {
            }
            return out;
        }
    }

    // MARK: - 每天早晨推送所需的当天数据

    public static final class MorningBriefDay {
        public String dayKey = "";
        public long date;
        public List<Course> courses = new ArrayList<Course>();
        public List<TimeSlot> slots = new ArrayList<TimeSlot>();
        public DailyForecast weather;
        public DailyQuote quote;
        public List<String> notices = new ArrayList<String>();
    }
}
