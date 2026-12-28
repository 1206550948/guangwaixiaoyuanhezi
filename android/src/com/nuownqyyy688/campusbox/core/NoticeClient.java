package com.nuownqyyy688.campusbox.core;

import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.Callable;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * 广西外国语学院教育教学事务部「通知公告」抓取与调课信息摘抄。
 * 列表与详情都是公开页面，正文若为 PDF 附件则用 {@link PdfText} 提取文字。
 * 逻辑与 iOS 版 NoticeService.swift 一致。
 */
public final class NoticeClient {
    public static final String LIST_URL = "https://jwc.gxufl.edu.cn/node/tzgg";
    private static final String BASE_URL = "https://jwc.gxufl.edu.cn";

    private static final String[] ADJUSTMENT_KEYWORDS = {
            "调课", "停课", "补课", "课程调整", "调停课", "教学调整", "课程暂停", "暂停", "调休", "放假"
    };

    private final WebClient web;

    public NoticeClient() {
        this(new WebClient());
    }

    public NoticeClient(WebClient web) {
        this.web = web;
    }

    // MARK: - 抓取

    public List<Models.SchoolNotice> fetchNotices(int limit) throws ApiException {
        String html = fetchText(LIST_URL);
        List<Models.SchoolNotice> items = parseList(html, limit);
        if (items.isEmpty()) return items;

        final List<Models.SchoolNotice> base = items;
        int threads = Math.min(4, Math.max(1, base.size()));
        ExecutorService pool = Executors.newFixedThreadPool(threads);
        List<Future<Models.SchoolNotice>> futures = new ArrayList<Future<Models.SchoolNotice>>();
        try {
            for (final Models.SchoolNotice item : base) {
                futures.add(pool.submit(new Callable<Models.SchoolNotice>() {
                    @Override
                    public Models.SchoolNotice call() {
                        return enrich(item);
                    }
                }));
            }
            List<Models.SchoolNotice> results = new ArrayList<Models.SchoolNotice>();
            for (Future<Models.SchoolNotice> future : futures) {
                try {
                    results.add(future.get());
                } catch (Exception ex) {
                    // enrich 内部已经兜底，这里只防万一
                }
            }
            Collections.sort(results, new Comparator<Models.SchoolNotice>() {
                @Override
                public int compare(Models.SchoolNotice a, Models.SchoolNotice b) {
                    if (!a.date.equals(b.date)) return b.date.compareTo(a.date);
                    return b.id.compareTo(a.id);
                }
            });
            return results;
        } finally {
            pool.shutdown();
            try {
                pool.awaitTermination(2, TimeUnit.SECONDS);
            } catch (InterruptedException ignored) {
                Thread.currentThread().interrupt();
            }
        }
    }

    private Models.SchoolNotice enrich(Models.SchoolNotice item) {
        Models.SchoolNotice notice = item;
        String detailHtml;
        try {
            detailHtml = fetchText(notice.url);
        } catch (Exception ex) {
            notice.isAdjustment = isAdjustmentNotice(notice.title, "");
            return notice;
        }
        String content = firstGroup(detailHtml, "<div[^>]*id=\"docContent\"[^>]*>(.*?)</div>", true);
        if (content == null) content = detailHtml;
        String htmlText = plainText(content).replaceAll("(?i)\\S+\\.pdf", " ").replaceAll("[ \\t]+", " ").trim();
        StringBuilder body = new StringBuilder(htmlText);

        String pdfHref = firstGroup(content, "href=\"([^\"]+\\.pdf)\"", false);
        if (pdfHref == null) pdfHref = firstGroup(content, "href='([^']+\\.pdf)'", false);
        if (pdfHref != null && !pdfHref.trim().isEmpty()) {
            String normalized = normalizeURL(pdfHref);
            try {
                byte[] data = fetchData(normalized);
                if (data != null && data.length > 0) {
                    String pdfText = PdfText.extract(data);
                    if (pdfText != null && !pdfText.trim().isEmpty()) {
                        body.append('\n').append(pdfText);
                    }
                }
            } catch (Exception ignored) {
                // PDF 下载或解析失败时，仍保留 HTML 正文
            }
        }

        String trimmed = body.toString().trim();
        String flat = trimmed.replace('\n', ' ').replace('\r', ' ').trim();
        notice.summary = flat.length() > 120 ? flat.substring(0, 120) : flat;
        notice.isAdjustment = isAdjustmentNotice(notice.title, trimmed);
        notice.adjustments = extractAdjustments(trimmed, notice.date);
        return notice;
    }

    private static String normalizeURL(String raw) {
        String value = raw == null ? "" : raw.trim();
        if (value.startsWith("//")) return "https:" + value;
        if (value.startsWith("/")) return BASE_URL + value;
        return value;
    }

    // MARK: - 列表解析

    public static List<Models.SchoolNotice> parseList(String html, int limit) {
        Pattern pattern = Pattern.compile(
                "<div class=\"time hidden-xs\">\\s*<span>(\\d{4}-\\d{1,2})</span>\\s*<span class=\"day\">(\\d{1,2})</span>.*?<h4>\\s*<a href=\"([^\"]+)\">\\s*(.*?)\\s*</a>",
                Pattern.DOTALL);
        Matcher matcher = pattern.matcher(html);
        Set<String> seen = new LinkedHashSet<String>();
        List<Models.SchoolNotice> items = new ArrayList<Models.SchoolNotice>();
        while (matcher.find()) {
            String monthText = matcher.group(1);
            String dayText = matcher.group(2);
            String href = matcher.group(3);
            String rawTitle = matcher.group(4);
            String title = decodeEntities(rawTitle).replaceAll("\\s+", " ").trim();
            if (title.isEmpty()) continue;

            String[] parts = monthText.split("-");
            if (parts.length != 2) continue;
            int month;
            int day;
            try {
                month = Integer.parseInt(parts[1].trim());
            } catch (NumberFormatException ex) {
                month = 1;
            }
            try {
                day = Integer.parseInt(dayText.trim());
            } catch (NumberFormatException ex) {
                day = 1;
            }
            String date = String.format("%s-%02d-%02d", parts[0].trim(), month, day);
            String url = href.startsWith("http") ? href : BASE_URL + href;
            String[] segments = href.split("/");
            String id = segments.length > 0 ? segments[segments.length - 1] : url;
            if (id.isEmpty()) id = url;
            if (!seen.add(id)) continue;

            Models.SchoolNotice notice = new Models.SchoolNotice();
            notice.id = id;
            notice.title = title;
            notice.date = date;
            notice.url = url;
            notice.summary = "";
            notice.isAdjustment = isAdjustmentNotice(title, "");
            items.add(notice);
            if (items.size() >= limit) break;
        }
        return items;
    }

    // MARK: - 调课识别与摘抄

    public static boolean isAdjustmentNotice(String title, String text) {
        String t = title == null ? "" : title;
        String body = text == null ? "" : text;
        for (String keyword : ADJUSTMENT_KEYWORDS) {
            if (t.contains(keyword)) return true;
        }
        String combined = t + "\n" + body;
        boolean hasKeyword = combined.contains("停课") || combined.contains("调课") || combined.contains("补课")
                || combined.contains("课程暂停") || combined.contains("课程调整") || combined.contains("暂停")
                || combined.contains("调休");
        return hasKeyword && !extractDateTokens(body).isEmpty();
    }

    public static final class DateToken {
        public final int month;
        public final int day;
        public final String sentence;

        DateToken(int month, int day, String sentence) {
            this.month = month;
            this.day = day;
            this.sentence = sentence;
        }
    }

    public static List<DateToken> extractDateTokens(String text) {
        List<DateToken> tokens = new ArrayList<DateToken>();
        String normalized = normalizeText(text);
        List<String> clauses = splitClauses(normalized);
        Pattern datePattern = Pattern.compile("(\\d{1,2})\\s*月\\s*(\\d{1,2})\\s*日");
        Pattern extraDayPattern = Pattern.compile("^[、，,]\\s*(\\d{1,2})\\s*日");
        for (String clause : clauses) {
            if (clause == null || clause.isEmpty()) continue;
            Matcher matcher = datePattern.matcher(clause);
            if (!matcher.find()) continue;
            String sentence = clause.trim();
            int searchFrom = 0;
            while (true) {
                if (!matcher.find(searchFrom)) break;
                int month;
                int day;
                try {
                    month = Integer.parseInt(matcher.group(1));
                    day = Integer.parseInt(matcher.group(2));
                } catch (NumberFormatException ex) {
                    searchFrom = matcher.end();
                    continue;
                }
                searchFrom = matcher.end();
                if (month < 1 || month > 12 || day < 1 || day > 31) continue;
                tokens.add(new DateToken(month, day, sentence));

                String after = clause.substring(matcher.end());
                Matcher extra = extraDayPattern.matcher(after);
                if (extra.find()) {
                    try {
                        int extraDay = Integer.parseInt(extra.group(1));
                        if (extraDay >= 1 && extraDay <= 31) {
                            tokens.add(new DateToken(month, extraDay, sentence));
                        }
                    } catch (NumberFormatException ignored) {
                    }
                }
            }
        }
        return tokens;
    }

    public static List<Models.NoticeAdjustment> extractAdjustments(String text, String publishDate) {
        List<Models.NoticeAdjustment> results = new ArrayList<Models.NoticeAdjustment>();
        String normalized = normalizeText(text);
        List<String> clauses = splitClauses(normalized);
        String[] keywords = {"停课", "调课", "补课", "课程暂停", "课程调整", "暂停", "调停课", "放假", "调休"};
        Pattern datePattern = Pattern.compile("(\\d{1,2})\\s*月\\s*(\\d{1,2})\\s*日");
        Pattern extraDayPattern = Pattern.compile("^[、，,]\\s*(\\d{1,2})\\s*日");
        int publishYear = 2026;
        int publishMonth = 1;
        if (publishDate != null && publishDate.length() >= 7) {
            try {
                publishYear = Integer.parseInt(publishDate.substring(0, 4));
                publishMonth = Integer.parseInt(publishDate.substring(5, 7));
            } catch (NumberFormatException ignored) {
            }
        }
        Set<String> seen = new LinkedHashSet<String>();
        for (String clause : clauses) {
            String sentence = clause == null ? "" : clause.trim();
            // 正文里常夹着附件名（如「……的通知.pdf」），它不是调课内容，跳过以免混进摘抄。
            if (sentence.toLowerCase().contains(".pdf")) continue;
            boolean hasKeyword = false;
            for (String keyword : keywords) {
                if (sentence.contains(keyword)) {
                    hasKeyword = true;
                    break;
                }
            }
            if (!hasKeyword) continue;
            Matcher matcher = datePattern.matcher(sentence);
            if (!matcher.find()) continue;

            List<int[]> pairs = new ArrayList<int[]>();
            int searchFrom = 0;
            while (true) {
                if (!matcher.find(searchFrom)) break;
                int month;
                int day;
                try {
                    month = Integer.parseInt(matcher.group(1));
                    day = Integer.parseInt(matcher.group(2));
                } catch (NumberFormatException ex) {
                    searchFrom = matcher.end();
                    continue;
                }
                searchFrom = matcher.end();
                if (month < 1 || month > 12 || day < 1 || day > 31) continue;
                pairs.add(new int[]{month, day});

                String after = sentence.substring(matcher.end());
                Matcher extra = extraDayPattern.matcher(after);
                if (extra.find()) {
                    try {
                        int extraDay = Integer.parseInt(extra.group(1));
                        if (extraDay >= 1 && extraDay <= 31) pairs.add(new int[]{month, extraDay});
                    } catch (NumberFormatException ignored) {
                    }
                }
            }

            String note = cleanSentence(sentence);
            for (int[] pair : pairs) {
                int month = pair[0];
                int day = pair[1];
                int year = publishYear;
                if (month + 6 < publishMonth) year += 1;
                String dayKey = String.format("%04d-%02d-%02d", year, month, day);
                String key = dayKey + "|" + (note.length() > 24 ? note.substring(0, 24) : note);
                if (!seen.add(key)) continue;
                Models.NoticeAdjustment adjustment = new Models.NoticeAdjustment();
                adjustment.dayKey = dayKey;
                adjustment.month = month;
                adjustment.day = day;
                adjustment.text = note;
                results.add(adjustment);
            }
        }
        return results;
    }

    private static String cleanSentence(String sentence) {
        String value = sentence == null ? "" : sentence;
        value = value.replaceAll("^\\s*[（(]?[一二三四五六七八九十\\d]+[）)、.．]\\s*", "");
        value = value.replaceAll("\\s+", " ").trim();
        if (value.length() > 78) value = value.substring(0, 76) + "…";
        return value;
    }

    public static String normalizeText(String text) {
        if (text == null) return "";
        String value = text.replace('\u00a0', ' ').replace('\u3000', ' ')
                .replace("\r\n", " ").replace("\n", " ").replace("\r", " ");
        // PDF 抽取常在数字与「月 / 日」之间插入空格，这里压掉。
        value = value.replaceAll("(?<=\\d)\\s+(?=[年月日])", "");
        value = value.replaceAll("(?<=[年月日])\\s+(?=\\d)", "");
        return value;
    }

    private static List<String> splitClauses(String text) {
        List<String> clauses = new ArrayList<String>();
        StringBuilder current = new StringBuilder();
        for (int i = 0; i < text.length(); i++) {
            char ch = text.charAt(i);
            if (ch == '。' || ch == '；' || ch == ';' || ch == '！' || ch == '!' || ch == '？' || ch == '?') {
                if (current.toString().trim().length() > 0) clauses.add(current.toString());
                current.setLength(0);
            } else {
                current.append(ch);
            }
        }
        if (current.toString().trim().length() > 0) clauses.add(current.toString());
        return clauses;
    }

    // MARK: - 网络与 HTML 工具

    public String fetchText(String url) throws ApiException {
        byte[] data = fetchData(url);
        return new String(data, java.nio.charset.Charset.forName("UTF-8"));
    }

    public byte[] fetchData(String url) throws ApiException {
        Map<String, String> headers = new LinkedHashMap<String, String>();
        headers.put("Accept", "text/html,application/xhtml+xml,application/pdf,*/*;q=0.8");
        WebClient.Response response = web.get(url, headers);
        if (response.code < 200 || response.code >= 300) {
            throw new ApiException(ApiException.NETWORK, "学校网站暂时无法访问（" + response.code + "）");
        }
        return response.data;
    }

    private static String firstGroup(String text, String regex, boolean dotAll) {
        if (text == null) return null;
        try {
            Pattern pattern = dotAll ? Pattern.compile(regex, Pattern.DOTALL) : Pattern.compile(regex, Pattern.CASE_INSENSITIVE);
            Matcher matcher = pattern.matcher(text);
            if (matcher.find() && matcher.groupCount() >= 1) return matcher.group(1);
        } catch (RuntimeException ignored) {
        }
        return null;
    }

    public static String plainText(String html) {
        if (html == null) return "";
        String value = html;
        value = value.replaceAll("(?is)<(script|style)[^>]*>.*?</\\1>", "");
        value = value.replaceAll("(?i)<br\\s*/?>", "\n");
        value = value.replaceAll("(?i)</(p|div|li|tr|h[1-6])>", "\n");
        value = value.replaceAll("<[^>]+>", "");
        value = decodeEntities(value);
        value = value.replaceAll("[ \\t]+", " ");
        value = value.replaceAll("\\n\\s*\\n+", "\n");
        return value.trim();
    }

    public static String decodeEntities(String raw) {
        if (raw == null) return "";
        String value = raw;
        String[][] map = {
                {"&nbsp;", " "}, {"&amp;", "&"}, {"&lt;", "<"}, {"&gt;", ">"}, {"&quot;", "\""},
                {"&#39;", "'"}, {"&apos;", "'"}, {"&ldquo;", "“"}, {"&rdquo;", "”"},
                {"&mdash;", "—"}, {"&hellip;", "…"}
        };
        for (String[] pair : map) value = value.replace(pair[0], pair[1]);
        return value;
    }
}
