package com.nuownqyyy688.campusbox.core;

import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

/**
 * 宿舍电费查询：广西外国语学院统一缴费中心（https://ipay.gxufl.com）后端接口。
 * 流程与旧版 H5 / dianfei_query.py 一致：学号+密码换 JWT → 拉电表树 → 按房间号搜索 → 查实时余额。
 * 只读查询，不调用任何充值 / 下单接口。
 */
public final class ElectricityClient {
    public static final String API_BASE = "https://ipayapi.gxufl.com/api";
    private static final String ORIGIN = "https://ipay.gxufl.com";

    private final WebClient web;

    public ElectricityClient() {
        this(new WebClient());
    }

    public ElectricityClient(WebClient web) {
        this.web = web;
    }

    public static final class Meter {
        public String id = "";
        public String system = "";
        public String name = "";
        public String path = "";
    }

    public static final class Balance {
        public double balance;
        public String time = "";
        public Meter meter;
    }

    private static Map<String, String> headers(String token) {
        Map<String, String> headers = new LinkedHashMap<String, String>();
        headers.put("Accept", "application/json, text/plain, */*");
        headers.put("Tenant-Id", "1");
        headers.put("Origin", ORIGIN);
        headers.put("Referer", ORIGIN + "/");
        headers.put("User-Agent", WebClient.UA_APP);
        if (token != null && !token.isEmpty()) headers.put("Authorization", token); // 原样放 JWT，不加 Bearer 前缀
        return headers;
    }

    private Map<String, Object> postResult(String path, Map<String, String> form, String token) throws ApiException {
        WebClient.Response response = web.postForm(API_BASE + path, form == null ? new LinkedHashMap<String, String>() : form, headers(token));
        if (response.code == 401 || response.code == 403) {
            throw new ApiException(ApiException.NEED_LOGIN, "电费系统登录已失效，请重新登录");
        }
        if (response.code >= 500) {
            throw new ApiException(ApiException.SERVER, "电费系统暂时不可用，请稍后重试");
        }
        Map<String, Object> payload;
        try {
            payload = Json.parseObject(response.text());
        } catch (RuntimeException ex) {
            throw new ApiException(ApiException.BAD_RESPONSE, "电费系统返回异常，请稍后重试");
        }
        int code = (int) Json.num(payload, "code", -1);
        if (code != 0) {
            String message = Json.str(payload, "message");
            if (message.isEmpty()) message = "电费系统暂时不可用，请稍后重试";
            String lower = message.toLowerCase(Locale.ROOT);
            if (lower.contains("token") || message.contains("登录") || message.contains("授权") || message.contains("认证")
                    || lower.contains("401")) {
                throw new ApiException(ApiException.NEED_LOGIN, "电费系统登录已失效，请重新登录");
            }
            if (message.contains("密码") || message.contains("账号") || message.contains("用户")) {
                throw new ApiException(ApiException.CREDENTIALS, "缴费中心登录失败：" + message);
            }
            throw new ApiException(ApiException.SERVER, message);
        }
        Object result = payload.get("result");
        return result instanceof Map ? Json.asMap(result) : new LinkedHashMap<String, Object>();
    }

    /** 用学校统一认证的学号与密码向缴费中心换取查询凭据（密码只随本次请求发送，不保存）。 */
    public String login(String username, String password) throws ApiException {
        Map<String, String> form = new LinkedHashMap<String, String>();
        form.put("username", username);
        form.put("password", password);
        Map<String, Object> result = postResult("/user/ssoUsernameAndPasswordLogin", form, null);
        String token = Json.str(result, "token");
        if (token.isEmpty()) throw new ApiException(ApiException.BAD_RESPONSE, "电费系统没有返回登录凭据");
        return token;
    }

    /** 拉取电表树并摊平成叶子电表列表（约 7000 多个房间）。 */
    public List<Meter> fetchMeters(String token) throws ApiException {
        Map<String, Object> result = postResult("/user/ele/tree", new LinkedHashMap<String, String>(), token);
        List<Meter> meters = new ArrayList<Meter>();
        flatten(Json.asList(result.get("tree")), new ArrayList<String>(), meters);
        if (meters.isEmpty()) throw new ApiException(ApiException.BAD_RESPONSE, "电费系统没有返回电表数据");
        return meters;
    }

    private static void flatten(List<Object> nodes, List<String> parents, List<Meter> out) {
        for (Object raw : nodes) {
            if (!(raw instanceof Map)) continue;
            Map<String, Object> node = Json.asMap(raw);
            String name = Json.str(node, "name");
            List<String> path = new ArrayList<String>(parents);
            if (!name.isEmpty()) path.add(name);
            List<Object> children = Json.asList(node.get("children"));
            if (!children.isEmpty()) {
                flatten(children, path, out);
                continue;
            }
            String value = Json.str(node, "value");
            String system = Json.str(node, "system");
            if (value.isEmpty() || system.isEmpty()) continue;
            Meter meter = new Meter();
            meter.id = value;
            meter.system = system;
            meter.name = name.isEmpty() ? value : name;
            StringBuilder sb = new StringBuilder();
            for (int i = 0; i < path.size(); i++) {
                if (i > 0) sb.append(" / ");
                sb.append(path.get(i));
            }
            meter.path = sb.toString();
            out.add(meter);
        }
    }

    /** 查询某个电表的实时余额。 */
    public Balance fetchBalance(String token, Meter meter) throws ApiException {
        Map<String, String> form = new LinkedHashMap<String, String>();
        form.put("system", meter.system);
        form.put("id", meter.id);
        Map<String, Object> result = postResult("/user/ele/balanceV2", form, token);
        double balance = Json.num(result, "balance", Double.NaN);
        if (Double.isNaN(balance)) throw new ApiException(ApiException.BAD_RESPONSE, "电费系统返回的余额格式异常");
        Balance value = new Balance();
        value.balance = balance;
        value.time = Json.str(result, "time");
        value.meter = meter;
        return value;
    }

    /** 按房间号关键词搜索电表：先按「名称完全匹配 → 名称包含 → 其他」排序，再按路径层级与字典序。 */
    public static List<Meter> search(List<Meter> meters, String query) {
        List<Meter> matches = new ArrayList<Meter>();
        if (meters == null) return matches;
        String term = query == null ? "" : query.trim().toLowerCase(Locale.ROOT);
        if (term.isEmpty()) return matches;
        String[] tokens = term.split("[\\s/|,，]+");
        for (Meter meter : meters) {
            String haystack = (meter.name + " " + meter.path).toLowerCase(Locale.ROOT);
            boolean all = true;
            for (String token : tokens) {
                if (!token.isEmpty() && !haystack.contains(token)) {
                    all = false;
                    break;
                }
            }
            if (all) matches.add(meter);
        }
        final String sortTerm = term;
        Collections.sort(matches, new Comparator<Meter>() {
            @Override
            public int compare(Meter a, Meter b) {
                String an = a.name.toLowerCase(Locale.ROOT);
                String bn = b.name.toLowerCase(Locale.ROOT);
                int ra = rank(an, sortTerm);
                int rb = rank(bn, sortTerm);
                if (ra != rb) return ra - rb;
                if (a.path.length() != b.path.length()) return a.path.length() - b.path.length();
                return a.path.compareTo(b.path);
            }
        });
        return matches;
    }

    private static int rank(String name, String term) {
        if (name.equals(term)) return 0;
        if (name.contains(term)) return 1;
        return 2;
    }
}
