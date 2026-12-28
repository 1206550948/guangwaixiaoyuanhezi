package com.nuownqyyy688.campusbox.core;

import java.io.File;
import java.io.FileOutputStream;
import java.io.PrintStream;
import java.nio.charset.Charset;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * 纯 Java 核心层的桌面端自测（不依赖 Android，也不依赖 JUnit）。
 * 运行方式见 android/README.md：
 *   java -cp <classes> com.nuownqyyy688.campusbox.core.CoreTests offline <pdf> <list.html> <assetsDir>
 *   java -cp <classes> com.nuownqyyy688.campusbox.core.CoreTests live
 *   java -cp <classes> com.nuownqyyy688.campusbox.core.CoreTests captcha <out.png> <cookies.txt>
 *   java -cp <classes> com.nuownqyyy688.campusbox.core.CoreTests login <user> <pass> <captcha> <cookies.txt>
 */
public final class CoreTests {
    private static PrintStream out;
    private static int passed = 0;
    private static int failed = 0;

    public static void main(String[] args) throws Exception {
        out = new PrintStream(new FileOutputStream(java.io.FileDescriptor.out), true, "UTF-8");
        String mode = args.length > 0 ? args[0] : "offline";
        if ("offline".equals(mode)) {
            String pdf = args.length > 1 ? args[1] : "";
            String listHtml = args.length > 2 ? args[2] : "";
            String assets = args.length > 3 ? args[3] : "";
            testJson();
            testDates();
            testParsingHelpers();
            testPdf(pdf);
            testNoticeList(listHtml);
            testNoticeExtraction();
            testAssets(assets);
            testPlanner();
        } else if ("live".equals(mode)) {
            testWeather();
            testQuotes();
            testNoticesLive();
        } else if ("captcha".equals(mode)) {
            saveCaptcha(args[1], args[2]);
        } else if ("login".equals(mode)) {
            testLogin(args[1], args[2], args[3], args[4]);
        } else if ("power".equals(mode)) {
            testPower(args[1], args[2], args.length > 3 ? args[3] : "101");
        } else {
            out.println("unknown mode " + mode);
        }
        out.println("== passed=" + passed + " failed=" + failed);
        if (failed > 0) System.exit(1);
    }

    private static void check(boolean condition, String name) {
        if (condition) {
            passed++;
            out.println("  PASS  " + name);
        } else {
            failed++;
            out.println("  FAIL  " + name);
        }
    }

    private static void section(String name) {
        out.println("\n## " + name);
    }

    // MARK: - 离线

    private static void testJson() {
        section("Json");
        String src = "{\"a\":1,\"b\":[true,false,null,2.5,-3],\"c\":\"中文\\n\\\"引号\\\"\",\"d\":{\"k\":\"v\"}}";
        Map<String, Object> map = Json.parseObject(src);
        check(Json.integer(map, "a", 0) == 1, "int parse");
        check(Json.asList(map.get("b")).size() == 5, "array size");
        check("中文\n\"引号\"".equals(Json.str(map, "c")), "string escape");
        String again = Json.stringify(map);
        Map<String, Object> round = Json.parseObject(again);
        check("v".equals(Json.str(Json.asMap(round.get("d")), "k")), "round trip");
        check(Json.num(Json.asMap(round), "a", 0) == 1, "round trip number");
    }

    private static void testDates() {
        section("Dates");
        long now = Dates.dayMillis(2026, 12, 28); // 周一
        check("2026-12-28".equals(Dates.dayKey(now)), "dayKey");
        check(Dates.isoWeekday(now) == 1, "isoWeekday monday");
        check("周一".equals(Dates.weekdayShort(now)), "weekdayShort");
        long sunday = Dates.dayMillis(2026, 12, 27);
        check(Dates.isoWeekday(sunday) == 7, "isoWeekday sunday");
        check(Dates.weekStart(sunday) == Dates.dayMillis(2026, 12, 21), "weekStart sunday -> monday");
        Models.TermKey autumn2026 = new Models.TermKey(2026, "3");
        long start = Models.TermKey.defaultStart(autumn2026);
        check("2026-08-31".equals(Dates.dayKey(start)), "2026 autumn starts 2026-08-31, got " + Dates.dayKey(start));
        check(Planner.weekNumber(Dates.dayMillis(2026, 12, 28), start) == 18, "2026-12-28 is week 18");
        Models.TermKey spring = new Models.TermKey(2026, "12");
        long springStart = Models.TermKey.defaultStart(spring);
        out.println("  spring default start = " + Dates.dayKey(springStart) + " " + Dates.weekdayShort(springStart));
        check(Dates.isoWeekday(springStart) == 1, "spring starts on monday");
        check("08:05".equals(Dates.normalizeTime("8：5")), "normalizeTime full-width");
        check(Dates.combine(Dates.dayMillis(2026, 12, 28), "08:00") == Dates.dayMillis(2026, 12, 28) + 8 * 3600000L, "combine");
        Calendar c = Dates.calendar();
        c.setTimeInMillis(Dates.dayMillis(2026, 12, 28));
        check(c.get(Calendar.YEAR) == 2026 && c.get(Calendar.MONTH) == Calendar.DECEMBER, "shanghai calendar");
        check("2026-12-28".equals(Dates.dayKey(Dates.startOfDay(now))), "startOfDay");
    }

    private static void testParsingHelpers() {
        section("Campus parsing helpers");
        List<Integer> weeks = CampusClient.parseWeeks("{第1-4周,6-8周(双),10周}");
        check(weeks.toString().equals("[1, 2, 3, 4, 6, 8, 10]"), "parseWeeks got " + weeks);
        List<Integer> weeks2 = CampusClient.parseWeeks("1-16周(单)");
        check(weeks2.toString().equals("[1, 3, 5, 7, 9, 11, 13, 15]"), "parseWeeks odd got " + weeks2);
        check(CampusClient.parseSections("3-4节").toString().equals("[3, 4]"), "parseSections 3-4");
        check(CampusClient.parseSections("10-12").toString().equals("[10, 11, 12]"), "parseSections 10-12");
        check("".equals(CampusClient.firstDate("11月13日")), "firstDate without year returns empty, got " + CampusClient.firstDate("11月13日"));
        check("2026-11-13".equals(CampusClient.firstDate("2026年11月13日 8:30-17:50")), "firstDate date");
        check(CampusClient.times("2026-11-13 8:30-17:50").toString().equals("[08:30, 17:50]"), "times");
        check(CampusClient.parseWeeks("").isEmpty(), "empty weeks");
    }

    private static void testPdf(String path) throws Exception {
        section("PdfText");
        if (path == null || path.isEmpty() || !new File(path).isFile()) {
            out.println("  (skipped: no pdf)");
            return;
        }
        byte[] data = Files.readAllBytes(Paths.get(path));
        String text = PdfText.extract(data);
        String oneLine = text.replaceAll("\\s+", " ").trim();
        out.println("  extracted " + text.length() + " chars: " + oneLine.substring(0, Math.min(160, oneLine.length())));
        check(text.length() > 80, "pdf text length > 80");
        check(oneLine.contains("运动会"), "pdf contains 运动会");
        check(oneLine.contains("11") && oneLine.contains("13") && oneLine.contains("14"), "pdf contains dates 13/14");
        check(oneLine.contains("调课") || oneLine.contains("暂停"), "pdf contains 调课/暂停");
        String normalized = NoticeClient.normalizeText(text);
        List<Models.NoticeAdjustment> adjustments = NoticeClient.extractAdjustments(text, "2026-11-11");
        out.println("  adjustments: " + adjustments.size());
        for (Models.NoticeAdjustment a : adjustments) {
            out.println("    " + a.dayKey + " | " + a.text);
        }
        check(!adjustments.isEmpty(), "adjustments extracted from pdf");
        boolean has13 = false;
        for (Models.NoticeAdjustment a : adjustments) {
            if ("2026-11-13".equals(a.dayKey)) has13 = true;
        }
        check(has13, "has 2026-11-13 adjustment");
        check(NoticeClient.isAdjustmentNotice("关于做好广西外国语学院第十七届运动会期间课程调整的通知", ""), "title keyword detection");
        out.println("  normalized head: " + normalized.substring(0, Math.min(120, normalized.length())));
    }

    private static void testNoticeList(String path) throws Exception {
        section("NoticeClient.parseList");
        if (path == null || path.isEmpty() || !new File(path).isFile()) {
            out.println("  (skipped: no list html)");
            return;
        }
        String html = new String(Files.readAllBytes(Paths.get(path)), Charset.forName("UTF-8"));
        List<Models.SchoolNotice> items = NoticeClient.parseList(html, 12);
        out.println("  parsed " + items.size() + " items");
        if (!items.isEmpty()) {
            out.println("  first: " + items.get(0).date + " " + items.get(0).title + " -> " + items.get(0).url);
        }
        check(items.size() == 12, "12 notices parsed");
        check(!items.isEmpty() && items.get(0).url.startsWith("https://jwc.gxufl.edu.cn/info/"), "url normalized");
        boolean hasAdjust = false;
        for (Models.SchoolNotice n : items) {
            if (n.isAdjustment) hasAdjust = true;
        }
        check(hasAdjust, "运动会 notice flagged as adjustment by title");
    }

    private static void testNoticeExtraction() {
        section("NoticeClient extraction");
        String text = "各二级学院：根据学校工作安排，我校将于 2026 年 11 月 13 日、14 日举行广西外国语学院第十七届运动会。"
                + "经研究决定，五合校区、空港校区 11 月 13 日（星期五全天）、 11 月 14 日（星期六 8:30-17:50）的课程将暂停。"
                + "请各教学单位须通知任课教师在教务管理信息系统办理调课手续，调课原因标明“学校运动会调课”，并妥善落实补课。";
        String normalized = NoticeClient.normalizeText(text);
        check(!normalized.contains("11 月 13"), "normalizeText removes spaces in dates");
        List<Models.NoticeAdjustment> list = NoticeClient.extractAdjustments(text, "2026-11-11");
        for (Models.NoticeAdjustment a : list) out.println("    " + a.dayKey + " | " + a.text);
        Set<String> keys = new LinkedHashSet<String>();
        for (Models.NoticeAdjustment a : list) keys.add(a.dayKey);
        check(keys.contains("2026-11-13"), "extract 11-13");
        check(keys.contains("2026-11-14"), "extract 11-14");
        List<String> lines = Planner.adjustmentLines(singleNotice(list), "2026-11-13");
        check(lines.size() == 1, "adjustmentLines size 1");
        String html = "<div id=\"docContent\"><p>各学院：</p><p>11月13日课程暂停。</p></div>";
        String plain = NoticeClient.plainText(html);
        check(plain.contains("11月13日课程暂停"), "plainText");
        check(NoticeClient.isAdjustmentNotice("关于运动会期间课程调整的通知", ""), "title adjust");
        check(!NoticeClient.isAdjustmentNotice("关于全国计算机等级考试报名工作的通知", ""), "non-adjust notice");
    }

    private static List<Models.SchoolNotice> singleNotice(List<Models.NoticeAdjustment> adjustments) {
        Models.SchoolNotice n = new Models.SchoolNotice();
        n.id = "1";
        n.title = "t";
        n.adjustments = adjustments;
        List<Models.SchoolNotice> list = new ArrayList<Models.SchoolNotice>();
        list.add(n);
        return list;
    }

    private static void testAssets(String dir) throws Exception {
        section("Assets");
        if (dir == null || dir.isEmpty()) {
            out.println("  (skipped: no assets dir)");
            return;
        }
        File words = new File(dir, "words.json");
        File quotes = new File(dir, "quotes.json");
        check(words.isFile() && quotes.isFile(), "assets exist");
        if (!words.isFile() || !quotes.isFile()) return;
        List<WordData.WordBook> books = WordData.parse(new String(Files.readAllBytes(words.toPath()), Charset.forName("UTF-8")));
        check(books.size() == 2, "2 books");
        int units = 0;
        int wordCount = 0;
        for (WordData.WordBook book : books) {
            units += book.units.size();
            for (WordData.WordUnit unit : book.units) wordCount += unit.words.size();
        }
        out.println("  books=" + books.size() + " units=" + units + " words=" + wordCount);
        check(units == 16, "16 units");
        check(wordCount == 538, "538 words");
        WordData.WordItem first = books.get(0).units.get(0).words.get(0);
        check("coke".equals(first.english), "first word is coke, got " + first.english);
        check(first.acceptsEnglish(" Coke "), "acceptsEnglish case-insensitive");
        check(first.acceptsChinese("可口可乐"), "acceptsChinese");
        check(!first.acceptsChinese("雪碧"), "rejects wrong chinese");
        boolean noEmptyExample = true;
        for (WordData.WordBook book : books) {
            for (WordData.WordUnit unit : book.units) {
                for (WordData.WordItem item : unit.words) {
                    if (item.chinese.isEmpty() || item.example.isEmpty()) noEmptyExample = false;
                }
            }
        }
        check(noEmptyExample, "all words have chinese and example");

        DailyQuotes.load(new String(Files.readAllBytes(quotes.toPath()), Charset.forName("UTF-8")));
        check(DailyQuotes.size() == 120, "120 built-in quotes, got " + DailyQuotes.size());
        Set<String> texts = new LinkedHashSet<String>();
        for (int i = 0; i < 120; i++) {
            Models.DailyQuote quote = DailyQuotes.quoteFor(Dates.addDays(Dates.dayMillis(2026, 1, 1), i));
            texts.add(quote.text);
        }
        check(texts.size() == 120, "quotes rotate without repeat in one cycle, unique=" + texts.size());
        Models.DailyQuote same = DailyQuotes.quoteFor(Dates.dayMillis(2026, 12, 28));
        Models.DailyQuote same2 = DailyQuotes.quoteFor(Dates.dayMillis(2026, 12, 28));
        check(same.text.equals(same2.text), "quote stable within a day");
    }

    private static Models.TimeSlot slot(int section, String start, String end) {
        return new Models.TimeSlot(section, start, end, "第 " + section + " 节");
    }

    private static Models.Course course(String id, String name, int weekday, int start, int end, int[] weeks, String room) {
        Models.Course c = new Models.Course();
        c.id = id;
        c.name = name;
        c.weekday = weekday;
        c.startSection = start;
        c.endSection = end;
        for (int w : weeks) c.weeks.add(w);
        c.room = room;
        c.teacher = "张老师";
        return c;
    }

    private static void testPlanner() {
        section("Planner");
        long start = Dates.dayMillis(2026, 8, 31);
        List<Models.TimeSlot> slots = Models.TimeSlot.standard();
        List<Models.Course> courses = new ArrayList<Models.Course>();
        int[] all = new int[20];
        for (int i = 0; i < 20; i++) all[i] = i + 1;
        courses.add(course("c1", "高等数学", 1, 1, 2, all, "A101"));   // 周一 1-2 节
        courses.add(course("c2", "大学英语", 1, 3, 4, all, "B203"));   // 周一 3-4 节
        courses.add(course("c3", "体育", 3, 6, 7, new int[]{18}, "操场")); // 第 18 周 周三
        long monday = Dates.dayMillis(2026, 12, 28); // 第 18 周周一
        check(Planner.coursesOn(courses, 1, 18).size() == 2, "monday week 18 has 2 courses");
        check(Planner.coursesOn(courses, 3, 17).isEmpty(), "wednesday week 17 empty");
        check(Planner.coursesOn(courses, 3, 18).size() == 1, "wednesday week 18 has 1");

        long now = Dates.combine(monday, "08:20");
        List<Planner.Occurrence> occ = Planner.upcomingOccurrences(courses, slots, start, now, 4);
        check(occ.size() == 4, "4 upcoming occurrences, got " + occ.size());
        check(occ.get(0).course.name.equals("高等数学") && occ.get(0).isNow, "first occurrence is current math class");
        check(occ.get(1).course.name.equals("大学英语") && !occ.get(1).isNow, "second occurrence is english");
        check(occ.get(2).course.name.equals("体育"), "third occurrence is PE on wednesday");
        long now2 = Dates.combine(monday, "09:40");
        List<Planner.Occurrence> occ2 = Planner.upcomingOccurrences(courses, slots, start, now2, 1);
        check(occ2.size() == 1 && occ2.get(0).course.name.equals("大学英语"), "in gap next is english");

        Planner.FreeGap gap = Planner.nextFreeGap(courses, slots, start, now);
        check(gap != null && Dates.time(gap.start).equals("11:15") && Dates.time(gap.end).equals("22:00"), "free gap after english class, gap=" + (gap == null ? "null" : Dates.time(gap.start) + "-" + Dates.time(gap.end)));
        Planner.FreeGap lunch = Planner.nextFreeGap(courses, slots, start, Dates.combine(monday, "11:20"));
        check(lunch != null && Dates.time(lunch.start).equals("11:20") && Dates.time(lunch.end).equals("22:00"), "free gap from 11:20 to 22:00");

        List<Models.Exam> exams = new ArrayList<Models.Exam>();
        Models.Exam e1 = new Models.Exam();
        e1.id = "e1"; e1.name = "高等数学"; e1.date = "2027-01-04"; e1.startTime = "09:00"; e1.endTime = "11:00"; e1.room = "A101";
        Models.Exam e2 = new Models.Exam();
        e2.id = "e2"; e2.name = "大学英语"; e2.date = "2026-12-30"; e2.startTime = "14:30"; e2.endTime = "16:30"; e2.room = "B203";
        exams.add(e1);
        exams.add(e2);
        int[] range = Planner.examSectionRange(e2, slots);
        out.println("  exam 14:30-16:30 -> sections " + range[0] + "-" + range[1]);
        check(range[0] == 6 && range[1] == 8, "exam 14:30-16:30 maps to sections 6-8");
        List<Planner.ExamPlacement> placements = Planner.examPlacementsForWeek(exams, slots, start, 18);
        check(placements.size() == 1 && placements.get(0).weekday == 3 && placements.get(0).exam.name.equals("大学英语"), "exam placement week 18 wednesday");
        List<Planner.ExamPlacement> placements19 = Planner.examPlacementsForWeek(exams, slots, start, 19);
        check(placements19.size() == 1 && placements19.get(0).weekday == 1, "exam placement week 19 monday");
        List<Planner.ExamPair> upcoming = Planner.upcomingExams(exams, Dates.dayMillis(2026, 12, 28), 3);
        check(upcoming.size() == 2 && upcoming.get(0).exam.name.equals("大学英语"), "upcoming exams sorted");

        // 晨间简报
        List<Models.DailyForecast> forecast = new ArrayList<Models.DailyForecast>();
        for (int i = 0; i < 7; i++) {
            Models.DailyForecast f = new Models.DailyForecast();
            f.dayKey = Dates.dayKey(Dates.addDays(monday, i));
            f.label = "多云"; f.high = 20; f.low = 11; f.precipitationProbability = 40;
            forecast.add(f);
        }
        DailyQuotes.load("[{\"text\":\"路虽远，行则将至。\",\"author\":\"《荀子》\"}]");
        Map<String, Models.DailyQuote> cache = new LinkedHashMap<String, Models.DailyQuote>();
        cache.put("2026-12-28", new Models.DailyQuote("在线鼓励语", "一言"));
        List<Models.SchoolNotice> notices = singleNotice(SampleAdjustments.forDay("2026-12-28", "11月13日课程暂停"));
        List<Models.MorningBriefDay> days = Planner.notificationDays(courses, slots, start, forecast, cache, notices,
                new Planner.QuoteFallback() {
                    @Override
                    public Models.DailyQuote quoteFor(long dayMillis) {
                        return new Models.DailyQuote("兜底鼓励语", "内置");
                    }
                }, now, 7);
        check(days.size() == 7, "7 notification days");
        Models.MorningBriefDay today = days.get(0);
        check(today.courses.size() == 2, "today has 2 courses");
        check(today.quote.text.equals("在线鼓励语"), "quote cache preferred");
        check(today.notices.size() == 1, "today has 1 adjustment line");
        String[] msg = Planner.morningBriefMessage(today);
        out.println("  morning title: " + msg[0]);
        for (String line : msg[1].split("\n")) out.println("    | " + line);
        check(msg[0].contains("今天有 2 节课") && msg[0].contains("有调课"), "morning title with courses+adjustment");
        check(msg[1].contains("调课提醒：11月13日课程暂停"), "morning body has adjustment");
        check(msg[1].contains("在线鼓励语 —— 一言"), "morning body has quote");
        check(msg[1].contains("08:00–09:30 高等数学 · A101"), "morning body has course line");
        check(msg[1].contains("多云 11°~20°，降水概率 40%"), "morning body has weather");
        Models.MorningBriefDay tomorrow = days.get(1);
        check(tomorrow.courses.isEmpty(), "tomorrow no courses");
        String[] msg2 = Planner.morningBriefMessage(tomorrow);
        out.println("  no-class title: " + msg2[0]);
        check(msg2[0].equals("早安 · 今天没有课"), "no-class title");
        check(msg2[1].contains("兜底鼓励语 —— 内置"), "no-class body has fallback quote");
        String[] fc = Planner.firstClassMessage(today);
        check(fc != null && fc[0].equals("30 分钟后上课 · 高等数学"), "first class title");
        out.println("  first class: " + fc[0] + " / " + fc[1].replace('\n', ' '));
        check(Planner.firstClassMessage(tomorrow) == null, "no first class when no courses");
    }

    private static final class SampleAdjustments {
        static List<Models.NoticeAdjustment> forDay(String dayKey, String text) {
            Models.NoticeAdjustment a = new Models.NoticeAdjustment();
            a.dayKey = dayKey;
            a.month = 12;
            a.day = 28;
            a.text = text;
            List<Models.NoticeAdjustment> list = new ArrayList<Models.NoticeAdjustment>();
            list.add(a);
            return list;
        }
    }

    // MARK: - 在线

    private static void testWeather() {
        section("Live weather");
        try {
            WebClient web = new WebClient();
            Models.WeatherSnapshot w = PublicApis.fetchWeather(web);
            out.println("  now " + w.temperature + "° " + w.label + " 体感" + w.apparent + "° " + w.low + "~" + w.high
                    + " 湿度" + w.humidity + "% 风 " + w.windDirectionLabel() + " 气压" + w.pressure + " 云量" + w.cloudCover + "%");
            check(w.label.length() > 0 && w.high >= w.low, "weather parsed");
            List<Models.DailyForecast> forecast = PublicApis.fetchForecast(web);
            out.println("  forecast " + forecast.size() + " days, first=" + forecast.get(0).dayKey + " " + forecast.get(0).brief());
            check(forecast.size() == 7, "7-day forecast");
        } catch (Exception ex) {
            check(false, "weather live failed: " + ex.getMessage());
        }
    }

    private static void testQuotes() {
        section("Live hitokoto");
        WebClient web = new WebClient();
        Models.DailyQuote q = PublicApis.fetchQuote(web);
        check(q != null && !q.text.isEmpty(), "quote fetched: " + (q == null ? "null" : q.text + " —— " + q.author));
        List<Models.DailyQuote> batch = PublicApis.fetchQuoteBatch(web, 3, new LinkedHashSet<String>());
        out.println("  batch:");
        for (Models.DailyQuote item : batch) out.println("    " + item.text + " —— " + item.author);
        check(batch.size() == 3, "quote batch of 3");
    }

    private static void testNoticesLive() {
        section("Live notices");
        try {
            long started = System.currentTimeMillis();
            List<Models.SchoolNotice> items = new NoticeClient().fetchNotices(12);
            out.println("  fetched " + items.size() + " notices in " + (System.currentTimeMillis() - started) + "ms");
            for (Models.SchoolNotice n : items) {
                out.println("  " + (n.isAdjustment ? "[重点]" : "      ") + n.date + " " + n.title);
                if (n.isAdjustment) {
                    out.println("         summary: " + n.summary.substring(0, Math.min(120, n.summary.length())));
                    for (Models.NoticeAdjustment a : n.adjustments) out.println("         adjust " + a.dayKey + " | " + a.text);
                }
            }
            check(items.size() == 12, "12 notices fetched live");
            Models.SchoolNotice adjust = null;
            for (Models.SchoolNotice n : items) {
                if (n.isAdjustment) adjust = n;
            }
            check(adjust != null, "found adjustment notice live");
            if (adjust != null) {
                check(adjust.summary.length() > 30, "adjustment summary not empty (pdf or html)");
                check(!adjust.adjustments.isEmpty(), "adjustment dates extracted live");
            }
        } catch (Exception ex) {
            check(false, "notices live failed: " + ex);
        }
    }

    // MARK: - 宿舍电费

    private static void testPower(String user, String pass, String query) {
        section("Live electricity");
        try {
            ElectricityClient client = new ElectricityClient();
            String token = client.login(user, pass);
            out.println("  ipay login ok, token len=" + token.length());
            check(token.length() > 20, "ipay login returns token");
            long started = System.currentTimeMillis();
            List<ElectricityClient.Meter> meters = client.fetchMeters(token);
            out.println("  meters=" + meters.size() + " in " + (System.currentTimeMillis() - started) + "ms");
            check(meters.size() > 100, "meter tree flattened");

            // 层级选择：电表树保留 校区 → 楼栋 → 房间 → 电表，并支持当前层关键词筛选（含下级命中）
            List<ElectricityClient.Node> tree = client.fetchTree(token);
            out.println("  tree roots=" + tree.size());
            for (int i = 0; i < tree.size(); i++) {
                ElectricityClient.Node root = tree.get(i);
                out.println("    root: " + root.name + " children=" + root.children.size() + " path=" + root.path + " meter=" + root.isMeter);
                check(!root.isMeter && !root.children.isEmpty(), "root is a branch: " + root.name);
            }
            check(tree.size() == 4, "four campuses at root");
            List<ElectricityClient.Node> hitCampus = ElectricityClient.filter(tree, "328");
            out.println("  filter '328' at root -> " + hitCampus.size() + " campuses");
            check(!hitCampus.isEmpty(), "filter '328' keeps the campus that contains room 328");
            List<ElectricityClient.Node> hitBuilding = ElectricityClient.filter(hitCampus.get(0).children, "328");
            out.println("  filter '328' in " + hitCampus.get(0).name + " -> " + hitBuilding.size() + " buildings: " + hitBuilding.get(0).name);
            check(!hitBuilding.isEmpty(), "filter '328' keeps the building");
            // 一直下钻到叶子应能拿到 328 房间的电表
            List<ElectricityClient.Node> level = hitBuilding;
            ElectricityClient.Node leaf = null;
            StringBuilder trail = new StringBuilder();
            while (!level.isEmpty() && leaf == null) {
                List<ElectricityClient.Node> filtered = ElectricityClient.filter(level, "328");
                if (filtered.isEmpty()) filtered = level;
                ElectricityClient.Node next = null;
                for (int i = 0; i < filtered.size(); i++) {
                    if (filtered.get(i).isMeter) { next = filtered.get(i); break; }
                    if (next == null || filtered.get(i).children.size() < next.children.size()) next = filtered.get(i);
                }
                if (next == null) break;
                trail.append(next.name).append(" > ");
                if (next.isMeter) { leaf = next; break; }
                level = next.children;
            }
            check(leaf != null, "drill down to a leaf meter");
            if (leaf != null) {
                ElectricityClient.Meter picked = ElectricityClient.toMeter(leaf);
                out.println("  picked leaf: " + leaf.path + " | name=" + picked.name + " | id=" + picked.id);
                check(!picked.id.isEmpty() && !picked.system.isEmpty(), "leaf converts to meter");
                ElectricityClient.Balance leafBalance = client.fetchBalance(token, picked);
                out.println("  leaf balance " + leafBalance.balance + " at " + leafBalance.time);
                check(leafBalance.time.length() > 4, "balance for tree-picked meter");
            }
            // 全量摊平与树叶子数量一致
            check(meters.size() == countLeaves(tree), "flatten matches tree leaves");
            for (int i = 0; i < Math.min(3, meters.size()); i++) {
                ElectricityClient.Meter m = meters.get(i);
                out.println("    sample: " + m.name + " | " + m.path + " | " + m.system + " | " + m.id);
            }
            List<ElectricityClient.Meter> matches = ElectricityClient.search(meters, query);
            out.println("  search '" + query + "' -> " + matches.size() + " matches");
            for (int i = 0; i < Math.min(8, matches.size()); i++) {
                ElectricityClient.Meter m = matches.get(i);
                out.println("    match: " + m.name + " | " + m.path + " | " + m.system);
            }
            check(!matches.isEmpty(), "search finds meters for " + query);
            if (!matches.isEmpty()) {
                ElectricityClient.Balance balance = client.fetchBalance(token, matches.get(0));
                out.println("  balance " + balance.balance + " at " + balance.time + " for " + balance.meter.path);
                check(balance.time.length() > 4, "balance timestamp parsed");
            }
            // 错误凭据应返回可读错误
            try {
                client.login(user, pass + "-wrong");
                check(false, "wrong password should fail");
            } catch (ApiException ex) {
                out.println("  wrong password -> kind=" + ex.kind + " msg=" + ex.getMessage());
                check(ex.kind == ApiException.CREDENTIALS || ex.kind == ApiException.SERVER, "wrong password rejected with readable message");
            }
        } catch (Exception ex) {
            check(false, "power live failed: " + ex);
        }
    }

    private static int countLeaves(List<ElectricityClient.Node> nodes) {
        int total = 0;
        for (ElectricityClient.Node node : nodes) {
            if (node.isMeter) total++;
            else total += countLeaves(node.children);
        }
        return total;
    }

    // MARK: - 教务登录

    private static void saveCaptcha(String pngPath, String cookiePath) throws Exception {
        WebClient web = new WebClient();
        CampusClient client = new CampusClient(web);
        byte[] data = client.loadCaptcha();
        Files.write(Paths.get(pngPath), data);
        Files.write(Paths.get(cookiePath), client.exportCookies().getBytes("UTF-8"));
        out.println("captcha bytes=" + data.length + " cookies len=" + client.exportCookies().length());
    }

    private static void testLogin(String user, String pass, String captcha, String cookiePath) throws Exception {
        section("Live campus login");
        WebClient web = new WebClient();
        CampusClient client = new CampusClient(web);
        String cookies = new String(Files.readAllBytes(Paths.get(cookiePath)), "UTF-8");
        client.importCookies(cookies);
        try {
            client.login(user, pass, captcha);
            out.println("  login ok, cookies len=" + client.exportCookies().length());
            check(true, "login");
        } catch (ApiException ex) {
            out.println("  login failed kind=" + ex.kind + " msg=" + ex.getMessage());
            check(false, "login: " + ex.getMessage());
            return;
        }
        Models.TermKey term = Models.TermKey.current(System.currentTimeMillis());
        out.println("  current term: " + term.label());
        Models.TimetableSnapshot snapshot = client.fetchTimetable(term);
        out.println("  courses: " + snapshot.courses.size() + " slots: " + snapshot.slots.size());
        if (snapshot.profile != null) {
            out.println("  profile: " + snapshot.profile.name + " " + snapshot.profile.id + " " + snapshot.profile.className + " " + snapshot.profile.major);
        }
        for (int i = 0; i < Math.min(snapshot.courses.size(), 8); i++) {
            Models.Course c = snapshot.courses.get(i);
            out.println("    " + c.name + " | 周" + c.weekday + " " + c.startSection + "-" + c.endSection + "节 | " + c.room + " | " + c.rawWeeks + " | weeks=" + c.weeks.size() + " | " + c.teacher);
        }
        check(true, "timetable fetched, courses=" + snapshot.courses.size());
        List<Models.Exam> exams = client.fetchExams(term);
        out.println("  exams: " + exams.size());
        for (Models.Exam e : exams) {
            out.println("    " + e.name + " | " + e.date + " " + e.startTime + "-" + e.endTime + " | " + e.room + " | seat " + e.seat);
        }
        check(true, "exams fetched, exams=" + exams.size());
        List<Models.GradeRecord> grades = client.fetchGrades();
        out.println("  grades: " + grades.size());
        for (int i = 0; i < Math.min(grades.size(), 5); i++) {
            Models.GradeRecord g = grades.get(i);
            out.println("    " + g.termLabel() + " | " + g.course + " | " + g.score + " | " + g.credit);
        }
        check(true, "grades fetched, grades=" + grades.size());
        String json = Json.stringify(snapshot.toMap());
        Files.write(Paths.get("campus_snapshot.json"), json.getBytes("UTF-8"));
        out.println("  snapshot json bytes=" + json.length());
    }
}
