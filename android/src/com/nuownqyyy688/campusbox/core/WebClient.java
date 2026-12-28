package com.nuownqyyy688.campusbox.core;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.security.MessageDigest;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 纯 java.net 的 HTTP 客户端：手动跟随重定向、自带 Cookie 罐（按 Set-Cookie 记录），
 * 不依赖 Android API，也不依赖第三方库。
 */
public final class WebClient {
    public static final String UA_MOBILE =
            "Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1";
    public static final String UA_APP = "GuangwaiCampusBox/2.0 (Android)";

    private final Map<String, String> cookies = new LinkedHashMap<String, String>();

    public static final class Response {
        public final int code;
        public final byte[] data;
        public final String url;
        public final Map<String, List<String>> headers;

        Response(int code, byte[] data, String url, Map<String, List<String>> headers) {
            this.code = code;
            this.data = data;
            this.url = url;
            this.headers = headers;
        }

        public String text() {
            return new String(data, java.nio.charset.Charset.forName("UTF-8"));
        }

        public String header(String name) {
            if (headers == null || name == null) return "";
            for (Map.Entry<String, List<String>> entry : headers.entrySet()) {
                if (entry.getKey() != null && entry.getKey().equalsIgnoreCase(name)
                        && entry.getValue() != null && !entry.getValue().isEmpty()) {
                    return entry.getValue().get(0);
                }
            }
            return "";
        }

        public String host() {
            try {
                return new URL(url).getHost();
            } catch (Exception ex) {
                return "";
            }
        }

        public String path() {
            try {
                String path = new URL(url).getPath();
                return path == null ? "" : path;
            } catch (Exception ex) {
                return "";
            }
        }
    }

    public Response get(String url, Map<String, String> headers) throws ApiException {
        return request("GET", url, null, null, headers);
    }

    public Response postForm(String url, Map<String, String> form, Map<String, String> headers) throws ApiException {
        StringBuilder body = new StringBuilder();
        if (form != null) {
            boolean first = true;
            for (Map.Entry<String, String> entry : form.entrySet()) {
                if (!first) body.append('&');
                first = false;
                body.append(formEncode(entry.getKey())).append('=').append(formEncode(entry.getValue()));
            }
        }
        return request("POST", url, body.toString().getBytes(java.nio.charset.Charset.forName("UTF-8")),
                "application/x-www-form-urlencoded; charset=UTF-8", headers);
    }

    public Response request(String method, String url, byte[] body, String contentType, Map<String, String> headers)
            throws ApiException {
        String currentUrl = url;
        String currentMethod = method;
        byte[] currentBody = body;
        for (int hop = 0; hop < 7; hop++) {
            HttpURLConnection connection = null;
            try {
                URL target = new URL(currentUrl);
                connection = (HttpURLConnection) target.openConnection();
                connection.setInstanceFollowRedirects(false);
                connection.setConnectTimeout(15000);
                connection.setReadTimeout(25000);
                connection.setRequestMethod(currentMethod);
                connection.setRequestProperty("Accept-Language", "zh-CN,zh;q=0.9,en;q=0.8");
                boolean hasUserAgent = false;
                if (headers != null) {
                    for (Map.Entry<String, String> entry : headers.entrySet()) {
                        if ("User-Agent".equalsIgnoreCase(entry.getKey())) hasUserAgent = true;
                        connection.setRequestProperty(entry.getKey(), entry.getValue());
                    }
                }
                if (!hasUserAgent) connection.setRequestProperty("User-Agent", UA_MOBILE);
                String cookie = cookieHeader();
                if (!cookie.isEmpty()) connection.setRequestProperty("Cookie", cookie);
                if (currentBody != null) {
                    if (contentType != null) connection.setRequestProperty("Content-Type", contentType);
                    connection.setDoOutput(true);
                    connection.setFixedLengthStreamingMode(currentBody.length);
                    OutputStream out = connection.getOutputStream();
                    out.write(currentBody);
                    out.flush();
                    out.close();
                }

                int code = connection.getResponseCode();
                absorbCookies(connection);
                Map<String, List<String>> responseHeaders = connection.getHeaderFields();

                if (code == 301 || code == 302 || code == 303 || code == 307 || code == 308) {
                    String location = connection.getHeaderField("Location");
                    closeQuietly(connection);
                    if (location == null || location.isEmpty()) {
                        throw new ApiException(ApiException.NETWORK, "服务器返回了无效的跳转");
                    }
                    currentUrl = new URL(target, location).toString();
                    if (code == 303 || ((code == 301 || code == 302) && "POST".equalsIgnoreCase(currentMethod))) {
                        currentMethod = "GET";
                        currentBody = null;
                    }
                    continue;
                }

                byte[] data;
                InputStream stream = code >= 400 ? connection.getErrorStream() : connection.getInputStream();
                if (stream == null) {
                    data = new byte[0];
                } else {
                    data = readAll(stream);
                    stream.close();
                }
                return new Response(code, data, currentUrl, responseHeaders);
            } catch (ApiException ex) {
                throw ex;
            } catch (IOException ex) {
                throw new ApiException(ApiException.NETWORK, describeNetworkError(ex));
            } finally {
                if (connection != null) connection.disconnect();
            }
        }
        throw new ApiException(ApiException.NETWORK, "重定向次数过多");
    }

    private static void closeQuietly(HttpURLConnection connection) {
        InputStream stream = null;
        try {
            stream = connection.getInputStream();
            if (stream != null) {
                while (stream.read(new byte[1024]) >= 0) {
                    // drain
                }
            }
        } catch (IOException ignored) {
        } finally {
            if (stream != null) {
                try {
                    stream.close();
                } catch (IOException ignored) {
                }
            }
        }
    }

    private static String describeNetworkError(IOException ex) {
        String name = ex.getClass().getSimpleName();
        String message = ex.getMessage() == null ? "" : ex.getMessage();
        if (message.contains("timeout") || message.contains("timed out")) return "网络超时，请检查网络后重试";
        if (name.contains("UnknownHost")) return "网络不可用或域名解析失败，请稍后重试";
        if (name.contains("SSL") || name.contains("Cert")) return "HTTPS 证书校验失败，请检查手机时间是否正确";
        return "网络请求失败，请稍后重试";
    }

    public static byte[] readAll(InputStream stream) throws IOException {
        ByteArrayOutputStream buffer = new ByteArrayOutputStream();
        byte[] chunk = new byte[8192];
        int read;
        while ((read = stream.read(chunk)) != -1) buffer.write(chunk, 0, read);
        return buffer.toByteArray();
    }

    // MARK: - Cookie

    private void absorbCookies(HttpURLConnection connection) {
        Map<String, List<String>> headers = connection.getHeaderFields();
        if (headers == null) return;
        for (Map.Entry<String, List<String>> entry : headers.entrySet()) {
            if (entry.getKey() == null || !entry.getKey().equalsIgnoreCase("Set-Cookie")) continue;
            if (entry.getValue() == null) continue;
            for (String raw : entry.getValue()) setCookie(raw);
        }
    }

    public void setCookie(String raw) {
        if (raw == null) return;
        String first = raw.split(";", 2)[0].trim();
        int eq = first.indexOf('=');
        if (eq <= 0) return;
        String name = first.substring(0, eq).trim();
        String value = first.substring(eq + 1).trim();
        String lower = raw.toLowerCase();
        if (value.isEmpty() || value.equalsIgnoreCase("deleted") || value.equals("null")
                || lower.contains("max-age=0") || lower.contains("max-age=-")) {
            cookies.remove(name);
        } else {
            cookies.put(name, value);
        }
    }

    private String cookieHeader() {
        StringBuilder sb = new StringBuilder();
        for (Map.Entry<String, String> entry : cookies.entrySet()) {
            if (sb.length() > 0) sb.append("; ");
            sb.append(entry.getKey()).append('=').append(entry.getValue());
        }
        return sb.toString();
    }

    public String exportCookies() {
        return Json.stringify(cookies);
    }

    public void importCookies(String json) {
        try {
            cookies.clear();
            if (json == null || json.isEmpty()) return;
            for (Map.Entry<String, Object> entry : Json.parseObject(json).entrySet()) {
                if (entry.getValue() != null) cookies.put(entry.getKey(), String.valueOf(entry.getValue()));
            }
        } catch (RuntimeException ignored) {
        }
    }

    public void clearCookies() {
        cookies.clear();
    }

    // MARK: - 编码工具

    private static final String HEX = "0123456789ABCDEF";

    /** RFC 3986 表单编码：除 A-Za-z0-9-._~ 外全部百分号转义。 */
    public static String formEncode(String value) {
        if (value == null) return "";
        byte[] bytes = value.getBytes(java.nio.charset.Charset.forName("UTF-8"));
        StringBuilder sb = new StringBuilder();
        for (byte b : bytes) {
            int c = b & 0xFF;
            if ((c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z') || (c >= '0' && c <= '9')
                    || c == '-' || c == '.' || c == '_' || c == '~') {
                sb.append((char) c);
            } else {
                sb.append('%').append(HEX.charAt(c >> 4)).append(HEX.charAt(c & 0x0F));
            }
        }
        return sb.toString();
    }

    public static String md5Hex(String text) {
        try {
            MessageDigest digest = MessageDigest.getInstance("MD5");
            byte[] bytes = digest.digest(text.getBytes(java.nio.charset.Charset.forName("UTF-8")));
            StringBuilder sb = new StringBuilder();
            for (byte b : bytes) {
                sb.append(HEX.charAt((b >> 4) & 0x0F)).append(HEX.charAt(b & 0x0F));
            }
            return sb.toString().toLowerCase();
        } catch (Exception ex) {
            throw new IllegalStateException(ex);
        }
    }
}
