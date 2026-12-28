package com.nuownqyyy688.campusbox.core;

import java.io.ByteArrayOutputStream;
import java.nio.charset.Charset;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.zip.Inflater;

/**
 * 极简 PDF 文本抽取：只针对教务通知附件这类 Word 导出的文字型 PDF（Type0 / Identity-H 字体 + ToUnicode CMap）。
 * Android 没有 PDFKit，所以用纯 Java 解析：读取间接对象 → 解压 FlateDecode 流 → 解析 ToUnicode →
 * 扫描页面内容流里的 Tj / TJ 文本。扫描版 PDF（纯图片）会返回空字符串，由调用方降级处理。
 */
public final class PdfText {
    private PdfText() {}

    private static final Charset LATIN1 = Charset.forName("ISO-8859-1");

    private static final class PdfObj {
        int number;
        String dict = "";
        byte[] stream;
        String streamText;
    }

    public static String extract(byte[] data) {
        if (data == null || data.length < 8) return "";
        String raw = new String(data, LATIN1);
        if (!raw.startsWith("%PDF")) return "";
        Map<Integer, PdfObj> objects = parseObjects(raw);
        if (objects.isEmpty()) return "";
        List<PdfObj> pages = new ArrayList<PdfObj>();
        for (PdfObj obj : objects.values()) {
            if (Pattern.compile("/Type\\s*/Page\\b").matcher(obj.dict).find()) pages.add(obj);
        }
        if (pages.isEmpty()) pages.addAll(objects.values());
        sortByNumber(pages);

        StringBuilder out = new StringBuilder();
        int pagesRead = 0;
        for (PdfObj page : pages) {
            if (pagesRead >= 60) break;
            String pageText = extractPage(page, objects);
            if (pageText != null && !pageText.trim().isEmpty()) {
                if (out.length() > 0) out.append('\n');
                out.append(pageText.trim());
                pagesRead++;
            }
        }
        return out.toString();
    }

    private static void sortByNumber(List<PdfObj> list) {
        java.util.Collections.sort(list, new java.util.Comparator<PdfObj>() {
            @Override
            public int compare(PdfObj a, PdfObj b) {
                return a.number < b.number ? -1 : (a.number > b.number ? 1 : 0);
            }
        });
    }

    // MARK: - 对象解析

    private static Map<Integer, PdfObj> parseObjects(String raw) {
        Map<Integer, PdfObj> objects = new LinkedHashMap<Integer, PdfObj>();
        Pattern header = Pattern.compile("(\\d+)\\s+(\\d+)\\s+obj\\b");
        Matcher matcher = header.matcher(raw);
        int searchFrom = 0;
        int length = raw.length();
        while (searchFrom < length && matcher.find(searchFrom)) {
            int number;
            try {
                number = Integer.parseInt(matcher.group(1));
            } catch (NumberFormatException ex) {
                break;
            }
            int bodyStart = matcher.end();
            int streamPos = raw.indexOf("stream", bodyStart);
            int endObjPos = raw.indexOf("endobj", bodyStart);
            if (endObjPos < 0) endObjPos = length;
            PdfObj obj = new PdfObj();
            obj.number = number;
            if (streamPos >= 0 && streamPos < endObjPos) {
                obj.dict = raw.substring(bodyStart, streamPos);
                int dataStart = streamPos + 6;
                if (dataStart < length && raw.charAt(dataStart) == '\r') dataStart++;
                if (dataStart < length && raw.charAt(dataStart) == '\n') dataStart++;
                int declared = declaredLength(obj.dict);
                int endStreamPos = raw.indexOf("endstream", dataStart);
                int dataEnd;
                if (declared > 0 && dataStart + declared <= length
                        && raw.startsWith("endstream", skipWhitespace(raw, dataStart + declared))) {
                    dataEnd = dataStart + declared;
                } else if (endStreamPos >= 0) {
                    dataEnd = endStreamPos;
                    while (dataEnd > dataStart && (raw.charAt(dataEnd - 1) == '\n' || raw.charAt(dataEnd - 1) == '\r')) {
                        dataEnd--;
                    }
                } else {
                    dataEnd = Math.min(length, dataStart + 1);
                }
                byte[] streamBytes = new byte[Math.max(0, dataEnd - dataStart)];
                for (int i = 0; i < streamBytes.length; i++) streamBytes[i] = (byte) raw.charAt(dataStart + i);
                obj.stream = decodeStream(obj.dict, streamBytes);
                if (obj.stream != null) obj.streamText = new String(obj.stream, LATIN1);
                int next = raw.indexOf("endobj", dataEnd);
                searchFrom = next >= 0 ? next + 6 : length;
            } else {
                obj.dict = raw.substring(bodyStart, endObjPos);
                searchFrom = endObjPos + 6;
            }
            objects.put(number, obj);
        }
        return objects;
    }

    private static int skipWhitespace(String raw, int pos) {
        while (pos < raw.length()) {
            char c = raw.charAt(pos);
            if (c == ' ' || c == '\r' || c == '\n' || c == '\t' || c == '\f' || c == 0) pos++;
            else break;
        }
        return pos;
    }

    private static int declaredLength(String dict) {
        Matcher matcher = Pattern.compile("/Length\\s+(\\d+)(?!\\s+\\d+\\s+R)").matcher(dict);
        if (matcher.find()) {
            try {
                return Integer.parseInt(matcher.group(1));
            } catch (NumberFormatException ignored) {
            }
        }
        return -1;
    }

    private static byte[] decodeStream(String dict, byte[] data) {
        if (data == null || data.length == 0) return data;
        boolean flate = dict.contains("/FlateDecode");
        if (!flate) {
            if (dict.contains("/DCTDecode") || dict.contains("/JPXDecode") || dict.contains("/CCITTFaxDecode")
                    || dict.contains("/Image")) {
                return null;
            }
            return data;
        }
        if (dict.contains("/DCTDecode") || dict.contains("/JPXDecode")) return null;
        try {
            Inflater inflater = new Inflater();
            inflater.setInput(data);
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            byte[] buffer = new byte[16384];
            try {
                while (!inflater.finished()) {
                    int count = inflater.inflate(buffer);
                    if (count == 0) {
                        if (inflater.needsInput() || inflater.needsDictionary()) break;
                    }
                    out.write(buffer, 0, count);
                }
            } catch (java.util.zip.DataFormatException ex) {
                // 已经解压出来的部分仍可使用
            } finally {
                inflater.end();
            }
            return out.toByteArray();
        } catch (RuntimeException ex) {
            return null;
        }
    }

    // MARK: - 页面解析

    private static String extractPage(PdfObj page, Map<Integer, PdfObj> objects) {
        String resources = resolveSubDict(page.dict, "Resources", objects);
        Map<String, Map<Integer, String>> fontMaps = new LinkedHashMap<String, Map<Integer, String>>();
        Map<String, String> fontNames = new HashMap<String, String>();
        if (resources != null) {
            String fontDict = resolveSubDict(resources, "Font", objects);
            if (fontDict != null) {
                Matcher matcher = Pattern.compile("/([A-Za-z0-9_.+-]+)\\s+(\\d+)\\s+0\\s+R").matcher(fontDict);
                while (matcher.find()) {
                    String name = matcher.group(1);
                    int num;
                    try {
                        num = Integer.parseInt(matcher.group(2));
                    } catch (NumberFormatException ex) {
                        continue;
                    }
                    PdfObj fontObj = objects.get(num);
                    if (fontObj == null) continue;
                    fontNames.put(name, fontObj.dict);
                    Map<Integer, String> cmap = loadToUnicode(fontObj, objects);
                    fontMaps.put(name, cmap);
                }
            }
        }

        List<PdfObj> contents = new ArrayList<PdfObj>();
        Matcher single = Pattern.compile("/Contents\\s+(\\d+)\\s+0\\s+R").matcher(page.dict);
        if (single.find()) {
            PdfObj obj = objects.get(parseInt(single.group(1)));
            if (obj != null) contents.add(obj);
        } else {
            Matcher array = Pattern.compile("/Contents\\s*\\[(.*?)\\]", Pattern.DOTALL).matcher(page.dict);
            if (array.find()) {
                Matcher refs = Pattern.compile("(\\d+)\\s+0\\s+R").matcher(array.group(1));
                while (refs.find()) {
                    PdfObj obj = objects.get(parseInt(refs.group(1)));
                    if (obj != null) contents.add(obj);
                }
            }
        }
        StringBuilder text = new StringBuilder();
        for (PdfObj content : contents) {
            if (content.streamText == null) continue;
            scanContent(content.streamText, fontMaps, fontNames, text);
        }
        return text.toString();
    }

    private static int parseInt(String value) {
        try {
            return Integer.parseInt(value);
        } catch (NumberFormatException ex) {
            return -1;
        }
    }

    /** 从字典里取一个名字对应的值：可能是内联字典 <<...>>，也可能是指向另一个对象的引用。 */
    private static String resolveSubDict(String dict, String key, Map<Integer, PdfObj> objects) {
        if (dict == null) return null;
        Matcher ref = Pattern.compile("/" + key + "\\s+(\\d+)\\s+0\\s+R").matcher(dict);
        if (ref.find()) {
            PdfObj obj = objects.get(parseInt(ref.group(1)));
            return obj != null ? obj.dict : null;
        }
        Matcher inline = Pattern.compile("/" + key + "\\s*<<").matcher(dict);
        if (inline.find()) {
            int start = inline.end() - 2;
            int depth = 0;
            for (int i = start; i < dict.length() - 1; i++) {
                char c = dict.charAt(i);
                if (c == '<' && dict.charAt(i + 1) == '<') {
                    depth++;
                    i++;
                } else if (c == '>' && dict.charAt(i + 1) == '>') {
                    depth--;
                    i++;
                    if (depth == 0) return dict.substring(start, i + 1);
                }
            }
        }
        return null;
    }

    private static Map<Integer, String> loadToUnicode(PdfObj fontObj, Map<Integer, PdfObj> objects) {
        Map<Integer, String> map = new HashMap<Integer, String>();
        Matcher matcher = Pattern.compile("/ToUnicode\\s+(\\d+)\\s+0\\s+R").matcher(fontObj.dict);
        if (!matcher.find()) return map;
        PdfObj cmapObj = objects.get(parseInt(matcher.group(1)));
        if (cmapObj == null || cmapObj.streamText == null) return map;
        String cmap = cmapObj.streamText;

        Matcher bfcharBlock = Pattern.compile("beginbfchar(.*?)endbfchar", Pattern.DOTALL).matcher(cmap);
        while (bfcharBlock.find()) {
            Matcher pair = Pattern.compile("<([0-9A-Fa-f]+)>\\s*<([0-9A-Fa-f]+)>").matcher(bfcharBlock.group(1));
            while (pair.find()) {
                int code = hexToInt(pair.group(1));
                String value = hexToUnicode(pair.group(2));
                if (code >= 0 && !value.isEmpty()) map.put(code, value);
            }
        }
        Matcher bfrangeBlock = Pattern.compile("beginbfrange(.*?)endbfrange", Pattern.DOTALL).matcher(cmap);
        while (bfrangeBlock.find()) {
            String block = bfrangeBlock.group(1);
            Matcher item = Pattern.compile("<([0-9A-Fa-f]+)>\\s*<([0-9A-Fa-f]+)>\\s*(?:<([0-9A-Fa-f]+)>|\\[(.*?)\\])", Pattern.DOTALL).matcher(block);
            while (item.find()) {
                int low = hexToInt(item.group(1));
                int high = hexToInt(item.group(2));
                if (low < 0 || high < low || high - low > 65535) continue;
                if (item.group(3) != null) {
                    String startHex = item.group(3);
                    int startValue = hexToInt(startHex);
                    if (startValue < 0) continue;
                    int digits = startHex.length();
                    for (int code = low; code <= high; code++) {
                        map.put(code, hexToUnicode(padHex(startValue + (code - low), digits)));
                    }
                } else if (item.group(4) != null) {
                    List<String> values = new ArrayList<String>();
                    Matcher hex = Pattern.compile("<([0-9A-Fa-f]+)>").matcher(item.group(4));
                    while (hex.find()) values.add(hexToUnicode(hex.group(1)));
                    for (int code = low; code <= high && (code - low) < values.size(); code++) {
                        map.put(code, values.get(code - low));
                    }
                }
            }
        }
        return map;
    }

    private static String padHex(int value, int digits) {
        String hex = Integer.toHexString(Math.max(0, value)).toUpperCase();
        StringBuilder sb = new StringBuilder();
        for (int i = hex.length(); i < digits; i++) sb.append('0');
        sb.append(hex);
        return sb.toString();
    }

    private static int hexToInt(String hex) {
        if (hex == null || hex.isEmpty()) return -1;
        try {
            return (int) Long.parseLong(hex, 16);
        } catch (NumberFormatException ex) {
            return -1;
        }
    }

    private static String hexToUnicode(String hex) {
        if (hex == null || hex.isEmpty()) return "";
        String value = hex.length() % 4 == 0 ? hex : "0000".substring(hex.length() % 4) + hex;
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i + 4 <= value.length(); i += 4) {
            int code = hexToInt(value.substring(i, i + 4));
            if (code > 0) sb.append((char) code);
        }
        return sb.toString();
    }

    // MARK: - 内容流扫描

    private static final class TextState {
        double curY;
        double lastY;
        boolean hasLastY;
    }

    private static void scanContent(String content, Map<String, Map<Integer, String>> fontMaps,
                                    Map<String, String> fontNames, StringBuilder out) {
        String currentFont = "";
        TextState state = new TextState();
        List<Double> operands = new ArrayList<Double>();
        int i = 0;
        int length = content.length();
        String lastName = "";
        while (i < length) {
            char c = content.charAt(i);
            if (c == ' ' || c == '\n' || c == '\r' || c == '\t' || c == '\f' || c == 0) {
                i++;
                continue;
            }
            if (c == '%') {
                while (i < length && content.charAt(i) != '\n' && content.charAt(i) != '\r') i++;
                continue;
            }
            if (c == '/') {
                int start = i + 1;
                i++;
                while (i < length && !isDelimiter(content.charAt(i))) i++;
                lastName = content.substring(start, i);
                continue;
            }
            if (c == '(') {
                int[] next = new int[1];
                String literal = readLiteral(content, i, next);
                i = next[0];
                appendText(literal.getBytes(LATIN1), fontMaps.get(currentFont), out, state);
                continue;
            }
            if (c == '<') {
                if (i + 1 < length && content.charAt(i + 1) == '<') {
                    // 内联字典（BDC 属性等），跳过整段
                    int depth = 0;
                    while (i < length - 1) {
                        if (content.charAt(i) == '<' && content.charAt(i + 1) == '<') {
                            depth++;
                            i += 2;
                        } else if (content.charAt(i) == '>' && content.charAt(i + 1) == '>') {
                            depth--;
                            i += 2;
                            if (depth == 0) break;
                        } else {
                            i++;
                        }
                    }
                    continue;
                }
                int end = content.indexOf('>', i + 1);
                if (end < 0) break;
                String hex = content.substring(i + 1, end).replaceAll("[^0-9A-Fa-f]", "");
                i = end + 1;
                appendText(hexToBytes(hex), fontMaps.get(currentFont), out, state);
                continue;
            }
            if (c == '>' || c == '[' || c == ']' || c == '{' || c == '}') {
                i++;
                continue;
            }
            if (c == '-' || c == '+' || c == '.' || (c >= '0' && c <= '9')) {
                int start = i;
                while (i < length && !isDelimiter(content.charAt(i))) i++;
                try {
                    operands.add(Double.valueOf(content.substring(start, i)));
                    if (operands.size() > 8) operands.remove(0);
                } catch (NumberFormatException ignored) {
                }
                continue;
            }
            // 操作符
            int start = i;
            while (i < length && !isDelimiter(content.charAt(i))) i++;
            String word = content.substring(start, i);
            if ("Tf".equals(word)) {
                currentFont = lastName;
            } else if ("Tm".equals(word)) {
                if (operands.size() >= 6) state.curY = operands.get(5);
            } else if ("Td".equals(word) || "TD".equals(word)) {
                if (operands.size() >= 2) state.curY += operands.get(1);
            } else if ("T*".equals(word)) {
                state.curY -= 12;
            } else if ("BT".equals(word)) {
                state.curY = 0;
            }
            operands.clear();
        }
    }

    /** 按基线 Y 判断换行：Word 导出的 PDF 常把每个字单独用 TD 定位在同一行上。 */
    private static void appendText(byte[] bytes, Map<Integer, String> cmap, StringBuilder out, TextState state) {
        if (bytes == null || bytes.length == 0) return;
        if (!state.hasLastY) {
            state.hasLastY = true;
            state.lastY = state.curY;
        } else if (Math.abs(state.curY - state.lastY) > 2.5) {
            if (out.length() > 0 && out.charAt(out.length() - 1) != '\n') out.append('\n');
            state.lastY = state.curY;
        }
        int before = out.length();
        appendDecoded(bytes, cmap, out);
        if (out.length() == before) {
            // 没有解出字符时不更新 Y
            return;
        }
    }

    private static void appendDecoded(byte[] bytes, Map<Integer, String> cmap, StringBuilder out) {
        if (bytes == null || bytes.length == 0) return;
        if (cmap != null && !cmap.isEmpty()) {
            int maxKey = 0;
            for (Integer key : cmap.keySet()) maxKey = Math.max(maxKey, key);
            boolean twoByte = maxKey > 0xFF || bytes.length % 2 == 0;
            if (twoByte && bytes.length % 2 == 0) {
                for (int i = 0; i + 1 < bytes.length; i += 2) {
                    int code = ((bytes[i] & 0xFF) << 8) | (bytes[i + 1] & 0xFF);
                    String mapped = cmap.get(code);
                    if (mapped != null) out.append(mapped);
                }
                return;
            }
            for (byte b : bytes) {
                String mapped = cmap.get(b & 0xFF);
                if (mapped != null) out.append(mapped);
            }
            return;
        }
        if (bytes.length % 2 == 0) {
            StringBuilder sb = new StringBuilder();
            boolean plausible = true;
            for (int i = 0; i + 1 < bytes.length; i += 2) {
                int code = ((bytes[i] & 0xFF) << 8) | (bytes[i + 1] & 0xFF);
                if (code < 0x20 && code != 0x09 && code != 0x0A && code != 0x0D) {
                    plausible = false;
                    break;
                }
                sb.append((char) code);
            }
            if (plausible) {
                out.append(sb);
                return;
            }
        }
        out.append(new String(bytes, LATIN1));
    }

    private static boolean isDelimiter(char c) {
        return c == ' ' || c == '\n' || c == '\r' || c == '\t' || c == '\f' || c == 0
                || c == '(' || c == ')' || c == '<' || c == '>' || c == '[' || c == ']'
                || c == '{' || c == '}' || c == '/' || c == '%';
    }

    private static String readLiteral(String content, int start, int[] nextOut) {
        StringBuilder sb = new StringBuilder();
        int i = start + 1;
        int depth = 1;
        int length = content.length();
        while (i < length) {
            char c = content.charAt(i);
            if (c == '\\') {
                i++;
                if (i >= length) break;
                char e = content.charAt(i);
                switch (e) {
                    case 'n': sb.append('\n'); break;
                    case 'r': sb.append('\r'); break;
                    case 't': sb.append('\t'); break;
                    case 'b': sb.append('\b'); break;
                    case 'f': sb.append('\f'); break;
                    case '(': sb.append('('); break;
                    case ')': sb.append(')'); break;
                    case '\\': sb.append('\\'); break;
                    case '\r':
                        if (i + 1 < length && content.charAt(i + 1) == '\n') i++;
                        break;
                    case '\n': break;
                    default:
                        if (e >= '0' && e <= '7') {
                            int value = 0;
                            int count = 0;
                            while (count < 3 && i < length && content.charAt(i) >= '0' && content.charAt(i) <= '7') {
                                value = value * 8 + (content.charAt(i) - '0');
                                i++;
                                count++;
                            }
                            i--;
                            sb.append((char) (value & 0xFF));
                        } else {
                            sb.append(e);
                        }
                }
                i++;
                continue;
            }
            if (c == '(') {
                depth++;
                sb.append(c);
            } else if (c == ')') {
                depth--;
                if (depth == 0) {
                    i++;
                    break;
                }
                sb.append(c);
            } else {
                sb.append(c);
            }
            i++;
        }
        nextOut[0] = i;
        return sb.toString();
    }

    private static byte[] hexToBytes(String hex) {
        String value = hex.length() % 2 == 0 ? hex : hex + "0";
        byte[] out = new byte[value.length() / 2];
        for (int i = 0; i < out.length; i++) {
            int high = Character.digit(value.charAt(i * 2), 16);
            int low = Character.digit(value.charAt(i * 2 + 1), 16);
            if (high < 0 || low < 0) return new byte[0];
            out[i] = (byte) ((high << 4) | low);
        }
        return out;
    }
}
