package com.nuownqyyy688.campusbox.core;

import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * 广西外国语学院统一认证（SSO）登录与教务系统（正方）课表 / 考试 / 成绩查询。
 * 全部逻辑从 iOS 版 CampusService.swift 逐条移植；只读，不做任何写操作。
 */
public final class CampusClient {
    public static final String SSO = "https://sso.gxufl.edu.cn";
    public static final String JWXT = "https://jwxt.gxufl.com";

    public static final String AUTHORIZE_URL = SSO + "/oauth2/authorize?response_type=code&client_id=1000&scope=userinfo&redirect_uri="
            + WebClient.formEncode(JWXT + "/sso/gxwgylogin");
    public static final String LOGIN_URL = SSO + "/oauth2/doLogin";
    public static final String CONFIRM_URL = SSO + "/oauth2/doConfirm?client_id=1000&scope=userinfo";
    public static final String GRADE_URL = JWXT + "/cjcx/cjcx_cxXsgrcj.html?doType=query&gnmkdm=N305005";
    public static final String TIMETABLE_URL = JWXT + "/kbcx/xskbcx_cxXsgrkb.html?gnmkdm=N2151";
    public static final String SLOT_URL = JWXT + "/kbcx/xskbcx_cxRjc.html";
    public static final String EXAM_URL = JWXT + "/kwgl/kscx_cxXsksxxIndex.html?doType=query";

    private final WebClient web;

    public CampusClient() {
        this(new WebClient());
    }

    public CampusClient(WebClient web) {
        this.web = web;
    }

    public String exportCookies() {
        return web.exportCookies();
    }

    public void importCookies(String json) {
        web.importCookies(json);
    }

    // MARK: - SSO

    public byte[] loadCaptcha() throws ApiException {
        Map<String, String> headers = new LinkedHashMap<String, String>();
        headers.put("Accept", "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8");
        WebClient.Response page = web.get(AUTHORIZE_URL, headers);
        if (page.code >= 500 || page.code == 429) {
            throw new ApiException(ApiException.SERVER, "统一认证暂时不可用，请稍后重试");
        }
        Map<String, String> imageHeaders = new LinkedHashMap<String, String>();
        imageHeaders.put("Accept", "image/avif,image/webp,image/apng,image/svg+xml,image/*,*/*;q=0.8");
        imageHeaders.put("Referer", AUTHORIZE_URL);
        WebClient.Response captcha = web.get(SSO + "/captcha?_t=" + System.currentTimeMillis(), imageHeaders);
        if (captcha.code != 200 || captcha.data.length <= 80) {
            throw new ApiException(ApiException.SERVER, "验证码加载失败，请重试");
        }
        return captcha.data;
    }

    public void login(String username, String password, String captcha) throws ApiException {
        String account = username == null ? "" : username.trim();
        String secret = password == null ? "" : password;
        String code = captcha == null ? "" : captcha.trim().toUpperCase();
        if (account.isEmpty() || secret.isEmpty() || code.isEmpty()) {
            throw new ApiException(ApiException.INVALID_INPUT, "请填写学号、密码和验证码");
        }
        Map<String, String> form = new LinkedHashMap<String, String>();
        form.put("name", account);
        form.put("pwd", WebClient.md5Hex(secret));
        form.put("captcha", code);
        form.put("agree", "on");
        Map<String, String> headers = new LinkedHashMap<String, String>();
        headers.put("Origin", SSO);
        headers.put("Referer", AUTHORIZE_URL);
        headers.put("X-Requested-With", "XMLHttpRequest");
        headers.put("Accept", "application/json, text/javascript, */*; q=0.01");
        WebClient.Response result = web.postForm(LOGIN_URL, form, headers);
        if (result.code == 429 || result.code >= 500) {
            throw new ApiException(ApiException.SERVER, "统一认证暂时不可用，请稍后重试");
        }
        Map<String, Object> json;
        try {
            json = Json.parseObject(result.text());
        } catch (RuntimeException ex) {
            throw new ApiException(ApiException.BAD_RESPONSE, "统一认证返回异常，请稍后重试");
        }
        if (!"200".equals(Json.str(json, "code"))) {
            String message = Json.str(json, "msg");
            if (message.contains("验证码")) {
                throw new ApiException(ApiException.CAPTCHA, "验证码错误，请重新输入");
            }
            if (message.contains("账号") || message.contains("密码")) {
                throw new ApiException(ApiException.CREDENTIALS, "账号或密码错误，请核对后重试");
            }
            throw new ApiException(ApiException.SERVER, message.isEmpty() ? "登录失败，请稍后重试" : message);
        }

        Map<String, String> htmlHeaders = new LinkedHashMap<String, String>();
        htmlHeaders.put("Accept", "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8");
        WebClient.Response callback = web.get(AUTHORIZE_URL, htmlHeaders);
        if (callback.text().contains("确认授权")) {
            Map<String, String> confirmHeaders = new LinkedHashMap<String, String>();
            confirmHeaders.put("Accept", "application/json, text/javascript, */*; q=0.01");
            confirmHeaders.put("X-Requested-With", "XMLHttpRequest");
            confirmHeaders.put("Referer", AUTHORIZE_URL);
            confirmHeaders.put("Origin", SSO);
            WebClient.Response confirm = web.get(CONFIRM_URL, confirmHeaders);
            boolean confirmed = false;
            try {
                confirmed = "200".equals(Json.str(Json.parseObject(confirm.text()), "code"));
            } catch (RuntimeException ignored) {
            }
            if (!confirmed) {
                throw new ApiException(ApiException.BAD_RESPONSE, "统一认证授权确认失败，请稍后重试");
            }
            callback = web.get(AUTHORIZE_URL, htmlHeaders);
        }

        String body = callback.text();
        boolean ok = callback.code == 200
                && "jwxt.gxufl.com".equals(callback.host())
                && !callback.path().contains("login_slogin")
                && !body.contains("统一身份认证");
        if (!ok) {
            throw new ApiException(ApiException.BAD_RESPONSE, "教务系统单点登录失败，请稍后重试");
        }
    }

    public void logout() {
        web.clearCookies();
    }

    // MARK: - 课表与考试

    public Models.TimetableSnapshot fetchTimetable(Models.TermKey term) throws ApiException {
        Map<String, String> form = new LinkedHashMap<String, String>();
        form.put("xnm", String.valueOf(term.year));
        form.put("xqm", term.xqm);
        WebClient.Response result = web.postForm(TIMETABLE_URL, form,
                jwxtHeaders(JWXT + "/kbcx/xskbcx_cxXskbcxIndex.html?gnmkdm=N2151"));
        validateJwxt(result);

        Map<String, Object> root;
        try {
            root = Json.parseObject(result.text());
        } catch (RuntimeException ex) {
            throw new ApiException(ApiException.BAD_RESPONSE, "课表返回格式异常");
        }
        if (!root.containsKey("kbList")) {
            throw new ApiException(ApiException.BAD_RESPONSE, "课表返回格式异常");
        }
        List<Map<String, Object>> list = Json.mapList(root.get("kbList"));
        Map<String, Object> xsxx = Json.asMap(root.get("xsxx"));

        Models.TimetableSnapshot snapshot = new Models.TimetableSnapshot();
        for (int index = 0; index < list.size(); index++) {
            Map<String, Object> raw = list.get(index);
            String name = Json.str(raw, "kcmc");
            if (name.isEmpty()) continue;
            String sectionText = firstNonEmpty(Json.str(raw, "jcs"), Json.str(raw, "jc"), Json.str(raw, "jcor"));
            List<Integer> sections = parseSections(sectionText);
            int start = sections.isEmpty() ? 0 : sections.get(0);
            int end = sections.isEmpty() ? start : sections.get(sections.size() - 1);
            int day = Json.integer(raw, "xqj", 0);
            String teacher = firstNonEmpty(Json.str(raw, "xm"), Json.str(raw, "jsxm"));
            String campus = firstNonEmpty(Json.str(raw, "xqmc"), Json.str(raw, "lh"));
            String type = firstNonEmpty(Json.str(raw, "kcxz"), Json.str(raw, "kclbmc"));
            String code = Json.str(raw, "kch");
            String weekText = Json.str(raw, "zcd");

            Models.Course course = new Models.Course();
            course.id = term.id() + "-" + index + "-" + code + "-" + day + "-" + start;
            course.name = name;
            course.teacher = teacher;
            course.room = Json.str(raw, "cdmc");
            course.campus = campus;
            course.weekday = day;
            course.startSection = start;
            course.endSection = end;
            course.weeks = parseWeeks(weekText);
            course.rawWeeks = weekText;
            course.credit = Json.num(raw, "xf", 0);
            course.code = code;
            course.type = type;
            course.teachingClass = Json.str(raw, "jxbmc");
            snapshot.courses.add(course);
        }

        Models.StudentProfile profile = new Models.StudentProfile();
        profile.name = Json.str(xsxx, "XM");
        profile.id = firstNonEmpty(Json.str(xsxx, "XH"), Json.str(xsxx, "XH_ID"));
        profile.className = Json.str(xsxx, "BJMC");
        profile.major = Json.str(xsxx, "ZYMC");
        snapshot.profile = profile.isEmpty() ? null : profile;
        snapshot.slots = fetchSlots(term, snapshot.courses);
        snapshot.fetchedAt = System.currentTimeMillis();
        return snapshot;
    }

    public List<Models.Exam> fetchExams(Models.TermKey term) throws ApiException {
        Map<String, String> form = new LinkedHashMap<String, String>();
        form.put("xnm", String.valueOf(term.year));
        form.put("xqm", term.xqm);
        form.put("ksmcdmb_id", "");
        form.put("kch", "");
        form.put("kc", "");
        form.put("ksrq", "");
        form.put("kkbm_id", "");
        form.put("zd_fzdm", "N358105-xs");
        form.put("_search", "false");
        form.put("nd", String.valueOf(System.currentTimeMillis()));
        form.put("rows", "200");
        form.put("page", "1");
        form.put("sidx", "");
        form.put("sord", "asc");
        WebClient.Response result = web.postForm(EXAM_URL, form,
                jwxtHeaders(JWXT + "/kwgl/kscx_cxXsksxxIndex.html?gnmkdm=N358105&layout=default"));
        validateJwxt(result);

        Map<String, Object> root;
        try {
            root = Json.parseObject(result.text());
        } catch (RuntimeException ex) {
            throw new ApiException(ApiException.BAD_RESPONSE, "考试信息返回格式异常");
        }
        List<Map<String, Object>> items = Json.mapList(root.get("items"));
        List<Models.Exam> exams = new ArrayList<Models.Exam>();
        for (int index = 0; index < items.size(); index++) {
            Map<String, Object> raw = items.get(index);
            String name = Json.str(raw, "kcmc");
            if (name.isEmpty()) continue;
            String whenText = Json.str(raw, "kssj");
            String dateText = Json.str(raw, "ksrq");
            String date = firstNonEmpty(firstDate(whenText), firstDate(dateText));
            List<String> allTimes = times(joinNonEmpty(whenText, dateText));
            String startTime = allTimes.isEmpty() ? "" : allTimes.get(0);
            String endTime = allTimes.size() > 1 ? allTimes.get(1) : "";
            String code = Json.str(raw, "kch");

            Models.Exam exam = new Models.Exam();
            exam.id = "exam-" + term.xqm + "-" + index + "-" + code + "-" + date;
            exam.name = name;
            exam.examName = Json.str(raw, "ksmc");
            exam.code = code;
            exam.date = date;
            exam.startTime = startTime;
            exam.endTime = endTime;
            exam.room = Json.str(raw, "cdmc");
            exam.campus = firstNonEmpty(Json.str(raw, "cdxqmc"), Json.str(raw, "xqmc"));
            exam.seat = firstNonEmpty(Json.str(raw, "zwh"), Json.str(raw, "kszw"), Json.str(raw, "zwhmc"));
            exam.format = Json.str(raw, "ksfs");
            exam.note = firstNonEmpty(Json.str(raw, "bzxx"), Json.str(raw, "bz1"));
            exam.teacher = firstNonEmpty(Json.str(raw, "jsxx"), Json.str(raw, "zjkjs"));
            exams.add(exam);
        }
        Collections.sort(exams, new Comparator<Models.Exam>() {
            @Override
            public int compare(Models.Exam a, Models.Exam b) {
                if (!a.date.equals(b.date)) return a.date.compareTo(b.date);
                if (!a.startTime.equals(b.startTime)) return a.startTime.compareTo(b.startTime);
                return a.name.compareTo(b.name);
            }
        });
        return exams;
    }

    /** 为了兼容 iOS 端旧调用而保留的别名。 */
    public List<Models.Exam> fetchExamsCompat(Models.TermKey term) throws ApiException {
        return fetchExams(term);
    }

    // MARK: - 成绩

    public List<Models.GradeRecord> fetchGrades() throws ApiException {
        Map<String, String> form = new LinkedHashMap<String, String>();
        form.put("xnm", "");
        form.put("xqm", "");
        form.put("sfzgcj", "");
        form.put("cxbkjgcj", "");
        form.put("kcbj", "");
        form.put("pkey", "");
        form.put("_search", "false");
        form.put("nd", String.valueOf(System.currentTimeMillis()));
        form.put("queryModel.showCount", "200");
        form.put("queryModel.currentPage", "1");
        form.put("queryModel.sortName", " ");
        form.put("queryModel.sortOrder", "asc");
        form.put("time", "0");
        WebClient.Response result = web.postForm(GRADE_URL, form,
                jwxtHeaders(JWXT + "/cjcx/cjcx_cxDgXscj.html?gnmkdm=N305005&layout=default"));
        validateJwxt(result);
        Object payload;
        try {
            payload = Json.parse(result.text());
        } catch (RuntimeException ex) {
            throw new ApiException(ApiException.BAD_RESPONSE, "成绩返回格式异常");
        }
        List<Map<String, Object>> items = gradeItems(payload);
        if (items.isEmpty() && payload instanceof Map) {
            Map<String, Object> root = Json.asMap(payload);
            if (!root.containsKey("items")) {
                String message = firstNonEmpty(Json.str(root, "errorMessage"), Json.str(root, "message"), Json.str(root, "msg"));
                if (!message.isEmpty()) {
                    throw new ApiException(ApiException.SERVER, "成绩查询失败：" + message);
                }
            }
        }
        List<Models.GradeRecord> records = new ArrayList<Models.GradeRecord>();
        for (int index = 0; index < items.size(); index++) {
            Map<String, Object> raw = items.get(index);
            if ("1".equals(Json.str(raw, "sfcjzf"))) continue;
            String course = Json.str(raw, "kcmc");
            String score = Json.str(raw, "cj");
            if (score.isEmpty()) score = Json.str(raw, "bfzcj");
            if (course.isEmpty() || score.isEmpty()) continue;
            String year = firstNonEmpty(Json.str(raw, "xnmmc"), Json.str(raw, "xnm"));
            String termName = firstNonEmpty(Json.str(raw, "xqmmc"), Json.str(raw, "xqm"));
            String code = Json.str(raw, "kch");
            String teachingClass = Json.str(raw, "jxbmc");
            Models.GradeRecord record = new Models.GradeRecord();
            record.id = year + "|" + termName + "|" + code + "|" + teachingClass + "|" + index;
            record.course = course;
            record.code = code;
            record.score = score;
            record.gpa = Json.str(raw, "jd");
            record.credit = Json.num(raw, "xf", 0);
            record.category = Json.str(raw, "kcxzmc");
            record.year = year;
            record.termName = termName;
            record.nature = Json.str(raw, "ksxz");
            record.teacher = Json.str(raw, "jsxm");
            record.examType = Json.str(raw, "khfsmc");
            record.teachingClass = teachingClass;
            records.add(record);
        }
        Collections.sort(records, new Comparator<Models.GradeRecord>() {
            @Override
            public int compare(Models.GradeRecord a, Models.GradeRecord b) {
                String ta = a.year + "|" + a.termName;
                String tb = b.year + "|" + b.termName;
                if (!ta.equals(tb)) return tb.compareTo(ta);
                return a.course.compareTo(b.course);
            }
        });
        return records;
    }

    // MARK: - 解析辅助

    public static List<Map<String, Object>> gradeItems(Object payload) {
        List<Map<String, Object>> out = new ArrayList<Map<String, Object>>();
        if (payload instanceof List) {
            for (Object item : Json.asList(payload)) {
                if (item instanceof Map) out.add(Json.asMap(item));
            }
            return out;
        }
        if (!(payload instanceof Map)) return out;
        Map<String, Object> root = Json.asMap(payload);
        if (root.get("items") instanceof List) return Json.mapList(root.get("items"));
        Object data = root.get("data");
        if (data instanceof List) {
            for (Object item : Json.asList(data)) {
                if (item instanceof Map) out.add(Json.asMap(item));
            }
            return out;
        }
        if (data instanceof Map) return Json.mapList(Json.asMap(data).get("items"));
        return out;
    }

    public static List<Integer> parseSections(String text) {
        List<Integer> result = new ArrayList<Integer>();
        List<Integer> numbers = ints(text);
        if (numbers.isEmpty()) return result;
        int first = numbers.get(0);
        int last = numbers.size() > 1 ? numbers.get(1) : first;
        int low = Math.min(first, last);
        int high = Math.max(first, last);
        if (low <= 0 || high <= 0) return result;
        if (high - low > 30) {
            result.add(first);
            return result;
        }
        for (int i = low; i <= high; i++) result.add(i);
        return result;
    }

    public static List<Integer> parseWeeks(String raw) {
        List<Integer> sorted = new ArrayList<Integer>();
        if (raw == null || raw.isEmpty()) return sorted;
        String normalized = raw.replace('{', ',').replace('｛', ',').replace('}', ',').replace('｝', ',');
        Set<Integer> weeks = new LinkedHashSet<Integer>();
        for (String part : normalized.split("[,，;；、]")) {
            String token = part.trim();
            if (token.isEmpty()) continue;
            boolean isOdd = token.contains("单");
            boolean isEven = token.contains("双");
            String cleaned = token.replaceAll("[（(][^）)]*[）)]", "");
            cleaned = cleaned.replaceAll("[第周单双\\s]", "");
            List<Integer> numbers = ints(cleaned);
            if (numbers.isEmpty()) continue;
            int first = numbers.get(0);
            int last = numbers.size() > 1 ? numbers.get(1) : first;
            int low = Math.min(first, last);
            int high = Math.max(first, last);
            if (high - low > 60) continue;
            for (int week = low; week <= high; week++) {
                if (week <= 0) continue;
                if (isOdd && week % 2 == 0) continue;
                if (isEven && week % 2 != 0) continue;
                weeks.add(week);
            }
        }
        sorted.addAll(weeks);
        Collections.sort(sorted);
        return sorted;
    }

    public static List<Integer> ints(String text) {
        List<Integer> out = new ArrayList<Integer>();
        if (text == null) return out;
        Matcher matcher = Pattern.compile("\\d+").matcher(text);
        while (matcher.find()) {
            try {
                out.add(Integer.parseInt(matcher.group()));
            } catch (NumberFormatException ignored) {
            }
        }
        return out;
    }

    public static String firstDate(String text) {
        if (text == null) return "";
        Matcher matcher = Pattern.compile("(\\d{4})\\D+(\\d{1,2})\\D+(\\d{1,2})").matcher(text);
        if (!matcher.find()) return "";
        try {
            int year = Integer.parseInt(matcher.group(1));
            int month = Integer.parseInt(matcher.group(2));
            int day = Integer.parseInt(matcher.group(3));
            if (month < 1 || month > 12 || day < 1 || day > 31) return "";
            return String.format("%04d-%02d-%02d", year, month, day);
        } catch (NumberFormatException ex) {
            return "";
        }
    }

    public static List<String> times(String text) {
        List<String> result = new ArrayList<String>();
        if (text == null) return result;
        Matcher matcher = Pattern.compile("(\\d{1,2})\\s*[:：]\\s*(\\d{2})").matcher(text);
        while (matcher.find() && result.size() < 4) {
            int hour;
            int minute;
            try {
                hour = Integer.parseInt(matcher.group(1));
                minute = Integer.parseInt(matcher.group(2));
            } catch (NumberFormatException ex) {
                continue;
            }
            if (hour < 0 || hour >= 24 || minute < 0 || minute >= 60) continue;
            String value = String.format("%02d:%02d", hour, minute);
            if (result.isEmpty() || !result.get(result.size() - 1).equals(value)) result.add(value);
        }
        return result;
    }

    private List<Models.TimeSlot> fetchSlots(Models.TermKey term, List<Models.Course> courses) {
        Map<Integer, Models.TimeSlot> slotMap = new LinkedHashMap<Integer, Models.TimeSlot>();
        for (Models.TimeSlot slot : Models.TimeSlot.standard()) slotMap.put(slot.section, slot);
        try {
            Map<String, String> form = new LinkedHashMap<String, String>();
            form.put("xnm", String.valueOf(term.year));
            form.put("xqm", term.xqm);
            WebClient.Response result = web.postForm(SLOT_URL, form,
                    jwxtHeaders(JWXT + "/kbcx/xskbcx_cxXskbcxIndex.html?gnmkdm=N2151"));
            Object parsed = Json.parse(result.text());
            for (Object item : Json.asList(parsed)) {
                if (!(item instanceof Map)) continue;
                Map<String, Object> raw = Json.asMap(item);
                List<Integer> sectionNumbers = ints(Json.str(raw, "jcmc"));
                int section = sectionNumbers.isEmpty() ? 0 : sectionNumbers.get(0);
                String start = Dates.normalizeTime(Json.str(raw, "qssj"));
                String end = Dates.normalizeTime(Json.str(raw, "jssj"));
                if (section <= 0 || start.isEmpty() || end.isEmpty()) continue;
                slotMap.put(section, new Models.TimeSlot(section, start, end,
                        firstNonEmpty(Json.str(raw, "rsdmc"), "第 " + section + " 节")));
            }
        } catch (Exception ignored) {
            // 节次时间只是增强信息，失败时回退到内置标准作息。
        }
        int highest = 12;
        for (Models.Course course : courses) highest = Math.max(highest, course.endSection);
        for (int section = 1; section <= highest; section++) {
            if (!slotMap.containsKey(section)) slotMap.put(section, Models.TimeSlot.fallback(section));
        }
        List<Models.TimeSlot> slots = new ArrayList<Models.TimeSlot>(slotMap.values());
        Collections.sort(slots, new Comparator<Models.TimeSlot>() {
            @Override
            public int compare(Models.TimeSlot a, Models.TimeSlot b) {
                return a.section < b.section ? -1 : (a.section > b.section ? 1 : 0);
            }
        });
        return slots;
    }

    private static Map<String, String> jwxtHeaders(String referer) {
        Map<String, String> headers = new LinkedHashMap<String, String>();
        headers.put("Origin", JWXT);
        headers.put("Referer", referer);
        headers.put("X-Requested-With", "XMLHttpRequest");
        headers.put("Accept", "application/json, text/javascript, */*; q=0.01");
        return headers;
    }

    private static void validateJwxt(WebClient.Response result) throws ApiException {
        int status = result.code;
        String text = result.text();
        String path = result.path();
        String host = result.host();
        if (status == 401 || status == 403 || status == 901 || (status >= 300 && status < 400)
                || path.contains("login_slogin") || !"jwxt.gxufl.com".equals(host)
                || text.contains("请重新登录") || text.contains("登录状态已失效")
                || (text.contains("统一身份认证") && text.contains("密码"))) {
            throw new ApiException(ApiException.SESSION_EXPIRED, "登录状态已过期，请重新登录");
        }
        if (status == 429 || status >= 500) {
            throw new ApiException(ApiException.SERVER, "教务系统暂时不可用，请稍后重试");
        }
        if (text.contains("系统正在维护") || text.contains("系统维护中") || text.contains("正在升级维护") || text.contains("暂停服务")) {
            throw new ApiException(ApiException.SERVER, "教务系统维护中，请稍后再试");
        }
        if (status != 200) {
            throw new ApiException(ApiException.BAD_RESPONSE, "教务系统返回异常（" + status + "）");
        }
    }

    private static String firstNonEmpty(String... values) {
        for (String value : values) {
            if (value != null && !value.trim().isEmpty()) return value.trim();
        }
        return "";
    }

    private static String joinNonEmpty(String a, String b) {
        StringBuilder sb = new StringBuilder();
        if (a != null && !a.isEmpty()) sb.append(a);
        if (b != null && !b.isEmpty()) {
            if (sb.length() > 0) sb.append(' ');
            sb.append(b);
        }
        return sb.toString();
    }
}
