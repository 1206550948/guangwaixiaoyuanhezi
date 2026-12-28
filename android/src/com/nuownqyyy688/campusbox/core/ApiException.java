package com.nuownqyyy688.campusbox.core;

/** 带分类的业务异常；message 直接是给用户看的中文提示。 */
public class ApiException extends Exception {
    public static final int NETWORK = 0;
    public static final int CAPTCHA = 1;
    public static final int CREDENTIALS = 2;
    public static final int SESSION_EXPIRED = 3;
    public static final int BAD_RESPONSE = 4;
    public static final int SERVER = 5;
    public static final int INVALID_INPUT = 6;
    /** 统一缴费中心（电费）需要重新登录。 */
    public static final int NEED_LOGIN = 7;

    public final int kind;

    public ApiException(int kind, String message) {
        super(message);
        this.kind = kind;
    }

    public boolean isSessionExpired() {
        return kind == SESSION_EXPIRED;
    }

    public boolean isCaptcha() {
        return kind == CAPTCHA;
    }

    public boolean needsLogin() {
        return kind == NEED_LOGIN;
    }
}
