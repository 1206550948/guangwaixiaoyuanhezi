package com.nuownqyyy688.campusbox.core;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

/**
 * 《新生代英语（第二版）》基础教程 1 / 2 词库（assets/words.json）。
 * 每册 8 个单元，共 538 词，字段：英文、中文释义、词性、例句与译文、可接受的中文/英文答案。
 */
public final class WordData {
    private WordData() {}

    public static final class WordItem {
        public final String english;
        public final String chinese;
        public final List<String> acceptedChinese;
        public final List<String> acceptedEnglish;
        public final String partOfSpeech;
        public final String example;
        public final String translation;

        WordItem(String english, String chinese, List<String> acceptedChinese, List<String> acceptedEnglish,
                 String partOfSpeech, String example, String translation) {
            this.english = english;
            this.chinese = chinese;
            this.acceptedChinese = acceptedChinese;
            this.acceptedEnglish = acceptedEnglish;
            this.partOfSpeech = partOfSpeech;
            this.example = example;
            this.translation = translation;
        }

        /** 检查英译中答案。 */
        public boolean acceptsChinese(String input) {
            String answer = normalizeCn(input);
            if (answer.isEmpty()) return false;
            for (String accepted : acceptedChinese) {
                String target = normalizeCn(accepted);
                if (target.isEmpty()) continue;
                if (answer.equals(target)) return true;
                // 允许只写出核心释义的一部分（如 “可口可乐” 的完整释义里包含答案）。
                if (target.contains(answer) && answer.length() >= 2) return true;
            }
            return false;
        }

        /** 检查中译英答案。 */
        public boolean acceptsEnglish(String input) {
            String answer = normalizeEn(input);
            if (answer.isEmpty()) return false;
            for (String accepted : acceptedEnglish) {
                if (answer.equals(normalizeEn(accepted))) return true;
            }
            return false;
        }

        private static String normalizeCn(String raw) {
            if (raw == null) return "";
            String value = raw.trim();
            StringBuilder sb = new StringBuilder();
            for (int i = 0; i < value.length(); i++) {
                char c = value.charAt(i);
                if (Character.isWhitespace(c)) continue;
                if (c == '；' || c == '，' || c == ',' || c == '、' || c == ';' || c == '。' || c == '.') continue;
                sb.append(c);
            }
            return sb.toString();
        }

        private static String normalizeEn(String raw) {
            if (raw == null) return "";
            String value = raw.trim().toLowerCase();
            while (value.endsWith(".") || value.endsWith("。")) value = value.substring(0, value.length() - 1).trim();
            return value.replace('’', '\'').replaceAll("\\s+", " ");
        }
    }

    public static final class WordUnit {
        public final String id;
        public final String title;
        public final List<WordItem> words;

        WordUnit(String id, String title, List<WordItem> words) {
            this.id = id;
            this.title = title;
            this.words = words;
        }
    }

    public static final class WordBook {
        public final String id;
        public final String title;
        public final String subtitle;
        public final List<WordUnit> units;

        WordBook(String id, String title, String subtitle, List<WordUnit> units) {
            this.id = id;
            this.title = title;
            this.subtitle = subtitle;
            this.units = units;
        }
    }

    public static List<WordBook> parse(String json) {
        List<WordBook> books = new ArrayList<WordBook>();
        Map<String, Object> root = Json.parseObject(json);
        for (Map<String, Object> b : Json.mapList(root.get("books"))) {
            List<WordUnit> units = new ArrayList<WordUnit>();
            for (Map<String, Object> u : Json.mapList(b.get("units"))) {
                List<WordItem> words = new ArrayList<WordItem>();
                for (Map<String, Object> w : Json.mapList(u.get("words"))) {
                    List<String> cn = new ArrayList<String>();
                    for (Object o : Json.asList(w.get("acceptedChinese"))) cn.add(String.valueOf(o));
                    List<String> en = new ArrayList<String>();
                    for (Object o : Json.asList(w.get("acceptedEnglish"))) en.add(String.valueOf(o));
                    String english = Json.str(w, "english");
                    if (english.isEmpty()) continue;
                    words.add(new WordItem(
                            english,
                            Json.str(w, "chinese"),
                            cn,
                            en,
                            Json.str(w, "partOfSpeech"),
                            Json.str(w, "example"),
                            Json.str(w, "translation")));
                }
                units.add(new WordUnit(Json.str(u, "id"), Json.str(u, "title"), words));
            }
            books.add(new WordBook(Json.str(b, "id"), Json.str(b, "title"), Json.str(b, "subtitle"), units));
        }
        return books;
    }

    public static WordBook findBook(List<WordBook> books, String id) {
        if (books != null) {
            for (WordBook b : books) {
                if (b.id.equals(id)) return b;
            }
        }
        return books == null || books.isEmpty() ? null : books.get(0);
    }

    public static WordUnit findUnitById(WordBook book, String id) {
        return findUnit(book, id);
    }

    public static WordUnit findUnit(WordBook book, String id) {
        if (book != null && id != null) {
            for (WordUnit u : book.units) {
                if (u.id.equals(id)) return u;
            }
        }
        return book == null || book.units.isEmpty() ? null : book.units.get(0);
    }
}
