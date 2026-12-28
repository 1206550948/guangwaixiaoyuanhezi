package com.nuownqyyy688.campusbox.core;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 极简 JSON 解析 / 序列化，纯 Java 实现，不依赖 org.json 或第三方库，
 * 这样核心逻辑可以直接在桌面 JVM 上做单元测试。
 * 解析结果：对象 → LinkedHashMap&lt;String,Object&gt;，数组 → ArrayList&lt;Object&gt;，
 * 数字 → Long（无小数点）或 Double，字符串 → String，布尔 → Boolean。
 */
public final class Json {
    private Json() {}

    // MARK: - 解析

    public static Object parse(String text) {
        if (text == null) throw new JsonException("empty json");
        Parser parser = new Parser(text);
        parser.skipWhitespace();
        Object value = parser.readValue();
        parser.skipWhitespace();
        if (!parser.atEnd()) throw new JsonException("trailing content at " + parser.pos);
        return value;
    }

    @SuppressWarnings("unchecked")
    public static Map<String, Object> parseObject(String text) {
        Object value = parse(text);
        if (value instanceof Map) return (Map<String, Object>) value;
        throw new JsonException("expected object");
    }

    @SuppressWarnings("unchecked")
    public static Map<String, Object> asMap(Object value) {
        if (value instanceof Map) return (Map<String, Object>) value;
        return new LinkedHashMap<String, Object>();
    }

    @SuppressWarnings("unchecked")
    public static List<Object> asList(Object value) {
        if (value instanceof List) return (List<Object>) value;
        return new ArrayList<Object>();
    }

    /** 取对象数组里的每个对象成员，跳过非对象元素。 */
    public static List<Map<String, Object>> mapList(Object value) {
        List<Map<String, Object>> out = new ArrayList<Map<String, Object>>();
        for (Object item : asList(value)) {
            if (item instanceof Map) out.add(asMap(item));
        }
        return out;
    }

    public static String str(Map<String, Object> map, String key) {
        if (map == null) return "";
        Object value = map.get(key);
        if (value == null) return "";
        if (value instanceof String) return ((String) value).trim();
        if (value instanceof Double) {
            double d = (Double) value;
            if (d == Math.rint(d) && !Double.isInfinite(d) && Math.abs(d) < 1e15) {
                return String.valueOf((long) d);
            }
            return String.valueOf(d);
        }
        return String.valueOf(value).trim();
    }

    public static double num(Map<String, Object> map, String key, double fallback) {
        if (map == null) return fallback;
        Object value = map.get(key);
        if (value instanceof Number) return ((Number) value).doubleValue();
        if (value instanceof String) {
            try {
                return Double.parseDouble(((String) value).trim());
            } catch (NumberFormatException ignored) {
                return fallback;
            }
        }
        return fallback;
    }

    public static int integer(Map<String, Object> map, String key, int fallback) {
        double value = num(map, key, Double.NaN);
        if (Double.isNaN(value)) return fallback;
        return (int) Math.rint(value);
    }

    public static boolean bool(Map<String, Object> map, String key, boolean fallback) {
        if (map == null) return fallback;
        Object value = map.get(key);
        if (value instanceof Boolean) return (Boolean) value;
        return fallback;
    }

    public static Map<String, Object> map() {
        return new LinkedHashMap<String, Object>();
    }

    // MARK: - 序列化

    public static String stringify(Object value) {
        StringBuilder sb = new StringBuilder();
        write(sb, value);
        return sb.toString();
    }

    private static void write(StringBuilder sb, Object value) {
        if (value == null) {
            sb.append("null");
        } else if (value instanceof String) {
            writeString(sb, (String) value);
        } else if (value instanceof Boolean) {
            sb.append(((Boolean) value) ? "true" : "false");
        } else if (value instanceof Number) {
            Number number = (Number) value;
            if (number instanceof Double || number instanceof Float) {
                double d = number.doubleValue();
                if (Double.isNaN(d) || Double.isInfinite(d)) {
                    sb.append("null");
                } else if (d == Math.rint(d) && Math.abs(d) < 1e15) {
                    sb.append((long) d);
                } else {
                    sb.append(d);
                }
            } else {
                sb.append(number.longValue());
            }
        } else if (value instanceof Map) {
            sb.append('{');
            boolean first = true;
            for (Map.Entry<?, ?> entry : ((Map<?, ?>) value).entrySet()) {
                if (!first) sb.append(',');
                first = false;
                writeString(sb, String.valueOf(entry.getKey()));
                sb.append(':');
                write(sb, entry.getValue());
            }
            sb.append('}');
        } else if (value instanceof Iterable) {
            sb.append('[');
            boolean first = true;
            for (Object item : (Iterable<?>) value) {
                if (!first) sb.append(',');
                first = false;
                write(sb, item);
            }
            sb.append(']');
        } else {
            writeString(sb, String.valueOf(value));
        }
    }

    private static void writeString(StringBuilder sb, String text) {
        sb.append('"');
        for (int i = 0; i < text.length(); i++) {
            char c = text.charAt(i);
            switch (c) {
                case '"': sb.append("\\\""); break;
                case '\\': sb.append("\\\\"); break;
                case '\n': sb.append("\\n"); break;
                case '\r': sb.append("\\r"); break;
                case '\t': sb.append("\\t"); break;
                case '\b': sb.append("\\b"); break;
                case '\f': sb.append("\\f"); break;
                default:
                    if (c < 0x20) {
                        sb.append(String.format("\\u%04x", (int) c));
                    } else {
                        sb.append(c);
                    }
            }
        }
        sb.append('"');
    }

    public static final class JsonException extends RuntimeException {
        public JsonException(String message) {
            super(message);
        }
    }

    private static final class Parser {
        private final String text;
        int pos = 0;

        Parser(String text) {
            this.text = text;
        }

        boolean atEnd() {
            return pos >= text.length();
        }

        void skipWhitespace() {
            while (pos < text.length()) {
                char c = text.charAt(pos);
                if (c == ' ' || c == '\t' || c == '\n' || c == '\r' || c == '\ufeff') pos++;
                else break;
            }
        }

        Object readValue() {
            skipWhitespace();
            if (atEnd()) throw new JsonException("unexpected end");
            char c = text.charAt(pos);
            if (c == '{') return readObject();
            if (c == '[') return readArray();
            if (c == '"') return readString();
            if (c == 't' && text.startsWith("true", pos)) { pos += 4; return Boolean.TRUE; }
            if (c == 'f' && text.startsWith("false", pos)) { pos += 5; return Boolean.FALSE; }
            if (c == 'n' && text.startsWith("null", pos)) { pos += 4; return null; }
            if (c == '-' || (c >= '0' && c <= '9')) return readNumber();
            throw new JsonException("unexpected char '" + c + "' at " + pos);
        }

        private Map<String, Object> readObject() {
            Map<String, Object> map = new LinkedHashMap<String, Object>();
            pos++; // {
            skipWhitespace();
            if (!atEnd() && text.charAt(pos) == '}') {
                pos++;
                return map;
            }
            while (true) {
                skipWhitespace();
                if (atEnd() || text.charAt(pos) != '"') throw new JsonException("expected key at " + pos);
                String key = readString();
                skipWhitespace();
                if (atEnd() || text.charAt(pos) != ':') throw new JsonException("expected ':' at " + pos);
                pos++;
                Object value = readValue();
                map.put(key, value);
                skipWhitespace();
                if (atEnd()) throw new JsonException("unterminated object");
                char c = text.charAt(pos);
                if (c == ',') {
                    pos++;
                } else if (c == '}') {
                    pos++;
                    return map;
                } else {
                    throw new JsonException("expected ',' or '}' at " + pos);
                }
            }
        }

        private List<Object> readArray() {
            List<Object> list = new ArrayList<Object>();
            pos++; // [
            skipWhitespace();
            if (!atEnd() && text.charAt(pos) == ']') {
                pos++;
                return list;
            }
            while (true) {
                list.add(readValue());
                skipWhitespace();
                if (atEnd()) throw new JsonException("unterminated array");
                char c = text.charAt(pos);
                if (c == ',') {
                    pos++;
                } else if (c == ']') {
                    pos++;
                    return list;
                } else {
                    throw new JsonException("expected ',' or ']' at " + pos);
                }
            }
        }

        private String readString() {
            StringBuilder sb = new StringBuilder();
            pos++; // opening quote
            while (true) {
                if (atEnd()) throw new JsonException("unterminated string");
                char c = text.charAt(pos++);
                if (c == '"') return sb.toString();
                if (c != '\\') {
                    sb.append(c);
                    continue;
                }
                if (atEnd()) throw new JsonException("unterminated escape");
                char e = text.charAt(pos++);
                switch (e) {
                    case '"': sb.append('"'); break;
                    case '\\': sb.append('\\'); break;
                    case '/': sb.append('/'); break;
                    case 'b': sb.append('\b'); break;
                    case 'f': sb.append('\f'); break;
                    case 'n': sb.append('\n'); break;
                    case 'r': sb.append('\r'); break;
                    case 't': sb.append('\t'); break;
                    case 'u':
                        if (pos + 4 > text.length()) throw new JsonException("bad unicode escape");
                        String hex = text.substring(pos, pos + 4);
                        pos += 4;
                        try {
                            sb.append((char) Integer.parseInt(hex, 16));
                        } catch (NumberFormatException ex) {
                            throw new JsonException("bad unicode escape");
                        }
                        break;
                    default:
                        throw new JsonException("bad escape \\" + e);
                }
            }
        }

        private Object readNumber() {
            int start = pos;
            if (text.charAt(pos) == '-') pos++;
            while (pos < text.length() && Character.isDigit(text.charAt(pos))) pos++;
            boolean isDouble = false;
            if (pos < text.length() && text.charAt(pos) == '.') {
                isDouble = true;
                pos++;
                while (pos < text.length() && Character.isDigit(text.charAt(pos))) pos++;
            }
            if (pos < text.length() && (text.charAt(pos) == 'e' || text.charAt(pos) == 'E')) {
                isDouble = true;
                pos++;
                if (pos < text.length() && (text.charAt(pos) == '+' || text.charAt(pos) == '-')) pos++;
                while (pos < text.length() && Character.isDigit(text.charAt(pos))) pos++;
            }
            String raw = text.substring(start, pos);
            try {
                if (isDouble) return Double.valueOf(raw);
                return Long.valueOf(raw);
            } catch (NumberFormatException ex) {
                try {
                    return Double.valueOf(raw);
                } catch (NumberFormatException ex2) {
                    throw new JsonException("bad number " + raw);
                }
            }
        }
    }
}
