package com.nuownqyyy688.campusbox;

import android.app.Activity;
import android.content.ActivityNotFoundException;
import android.content.Context;
import android.content.Intent;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.net.Uri;
import android.text.TextUtils;
import android.util.TypedValue;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.widget.LinearLayout;
import android.widget.TextView;
import android.widget.Toast;

/** 视图与绘图小工具：圆角卡片、胶囊、文字样式、外链打开等。 */
public final class Ui {
    private Ui() {}

    public static final Typeface REGULAR = Typeface.create("sans-serif", Typeface.NORMAL);
    public static final Typeface MEDIUM = Typeface.create("sans-serif-medium", Typeface.NORMAL);
    public static final Typeface BOLD = Typeface.create("sans-serif", Typeface.BOLD);
    public static final Typeface HEAVY = Typeface.create("sans-serif-black", Typeface.NORMAL);

    public static int dp(Context context, float value) {
        return Theme.dp(context, value);
    }

    public static GradientDrawable rounded(Context context, int fill, float radiusDp, int strokeColor, float strokeDp) {
        GradientDrawable drawable = new GradientDrawable();
        drawable.setShape(GradientDrawable.RECTANGLE);
        drawable.setColor(fill);
        drawable.setCornerRadius(dp(context, radiusDp));
        if (strokeDp > 0) drawable.setStroke(dp(context, strokeDp), strokeColor);
        return drawable;
    }

    public static GradientDrawable pill(Context context, int fill) {
        GradientDrawable drawable = new GradientDrawable();
        drawable.setShape(GradientDrawable.RECTANGLE);
        drawable.setColor(fill);
        drawable.setCornerRadius(dp(context, 100));
        return drawable;
    }

    /** 玻璃卡片：半透明白底 + 细白描边 + 轻微投影。 */
    public static void card(View view, float radiusDp) {
        view.setBackground(rounded(view.getContext(), Theme.CARD_FILL, radiusDp, Theme.CARD_STROKE, 1f));
        view.setElevation(dp(view.getContext(), 1.5f));
    }

    public static void tintedCard(View view, float radiusDp, int tint) {
        view.setBackground(rounded(view.getContext(), tint, radiusDp, Theme.withAlpha(tint, 0.55f), 1f));
    }

    public static TextView text(Context context, CharSequence value, float sp, int color, Typeface typeface) {
        TextView view = new TextView(context);
        view.setText(value);
        view.setTextSize(TypedValue.COMPLEX_UNIT_SP, sp);
        view.setTextColor(color);
        view.setTypeface(typeface);
        view.setIncludeFontPadding(false);
        view.setLineSpacing(dp(context, 2), 1f);
        return view;
    }

    public static TextView medium(Context context, CharSequence value, float sp, int color) {
        return text(context, value, sp, color, MEDIUM);
    }

    public static TextView bold(Context context, CharSequence value, float sp, int color) {
        return text(context, value, sp, color, BOLD);
    }

    public static TextView heavy(Context context, CharSequence value, float sp, int color) {
        return text(context, value, sp, color, HEAVY);
    }

    public static LinearLayout column(Context context) {
        LinearLayout layout = new LinearLayout(context);
        layout.setOrientation(LinearLayout.VERTICAL);
        return layout;
    }

    public static LinearLayout row(Context context) {
        LinearLayout layout = new LinearLayout(context);
        layout.setOrientation(LinearLayout.HORIZONTAL);
        layout.setGravity(Gravity.CENTER_VERTICAL);
        return layout;
    }

    public static LinearLayout.LayoutParams lp(int width, int height) {
        return new LinearLayout.LayoutParams(width, height);
    }

    public static LinearLayout.LayoutParams lp(int width, int height, float weight) {
        return new LinearLayout.LayoutParams(width, height, weight);
    }

    public static LinearLayout.LayoutParams matchWrap() {
        return new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
    }

    public static LinearLayout.LayoutParams wrapWrap() {
        return new LinearLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
    }

    public static void margins(View view, int left, int top, int right, int bottom) {
        ViewGroup.LayoutParams raw = view.getLayoutParams();
        if (raw instanceof ViewGroup.MarginLayoutParams) {
            ((ViewGroup.MarginLayoutParams) raw).setMargins(left, top, right, bottom);
        } else if (raw != null) {
            ViewGroup.MarginLayoutParams params = new ViewGroup.MarginLayoutParams(raw);
            params.setMargins(left, top, right, bottom);
            view.setLayoutParams(params);
        }
    }

    public static void marginDp(View view, float left, float top, float right, float bottom) {
        Context context = view.getContext();
        margins(view, dp(context, left), dp(context, top), dp(context, right), dp(context, bottom));
    }

    public static void paddingDp(View view, float left, float top, float right, float bottom) {
        Context context = view.getContext();
        view.setPadding(dp(context, left), dp(context, top), dp(context, right), dp(context, bottom));
    }

    public static View spacer(Context context, int heightDp) {
        View view = new View(context);
        view.setLayoutParams(lp(ViewGroup.LayoutParams.MATCH_PARENT, dp(context, heightDp)));
        return view;
    }

    public static View divider(Context context) {
        View view = new View(context);
        view.setBackgroundColor(Theme.DIVIDER);
        LinearLayout.LayoutParams params = lp(ViewGroup.LayoutParams.MATCH_PARENT, Math.max(1, dp(context, 0.8f)));
        params.setMargins(0, dp(context, 10), 0, dp(context, 10));
        view.setLayoutParams(params);
        return view;
    }

    public static void toast(Context context, String message) {
        Toast.makeText(context.getApplicationContext(), message, Toast.LENGTH_SHORT).show();
    }

    public static void openUrl(Context context, String url) {
        try {
            Intent intent = new Intent(Intent.ACTION_VIEW, Uri.parse(url));
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            context.startActivity(intent);
        } catch (ActivityNotFoundException ex) {
            toast(context, "没有找到可以打开链接的应用");
        } catch (Exception ex) {
            toast(context, "暂时无法打开链接");
        }
    }

    /** 优先唤起 App 的官方页面（深链），没有安装时回退网页版。 */
    public static void openExternal(Context context, String deepLink, String webUrl) {
        try {
            Intent deep = new Intent(Intent.ACTION_VIEW, Uri.parse(deepLink));
            deep.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            if (deep.resolveActivity(context.getPackageManager()) != null) {
                context.startActivity(deep);
                return;
            }
        } catch (Exception ignored) {
        }
        openUrl(context, webUrl);
    }

    public static String maskStudentId(String id) {
        if (id == null || id.length() <= 4) return id == null ? "" : id;
        return id.substring(0, 2) + "****" + id.substring(id.length() - 2);
    }

    /** 胶囊按钮：主色实心或浅色底。 */
    public static TextView pillButton(Context context, String label, int fill, int textColor, float sp, View.OnClickListener onClick) {
        TextView view = new TextView(context);
        view.setText(label);
        view.setTextSize(TypedValue.COMPLEX_UNIT_SP, sp);
        view.setTextColor(textColor);
        view.setTypeface(MEDIUM);
        view.setGravity(Gravity.CENTER);
        view.setSingleLine(true);
        view.setIncludeFontPadding(false);
        view.setPadding(dp(context, 14), dp(context, 8), dp(context, 14), dp(context, 8));
        view.setBackground(pill(context, fill));
        view.setClickable(true);
        view.setOnClickListener(onClick);
        return view;
    }

    /** 小标签（如「重点」「考试」「当前周」）。 */
    public static TextView chip(Context context, String label, float sp, int textColor, int fill) {
        TextView view = new TextView(context);
        view.setText(label);
        view.setTextSize(TypedValue.COMPLEX_UNIT_SP, sp);
        view.setTextColor(textColor);
        view.setTypeface(BOLD);
        view.setSingleLine(true);
        view.setIncludeFontPadding(false);
        view.setPadding(dp(context, 7), dp(context, 3), dp(context, 7), dp(context, 3));
        view.setBackground(pill(context, fill));
        return view;
    }

    /** 输入框样式（浅色圆角底，无下划线）。 */
    public static void input(android.widget.EditText edit, float radiusDp) {
        edit.setBackground(rounded(edit.getContext(), 0xFFF1F4FA, radiusDp, 0x22000000, 0.8f));
        edit.setTextColor(Theme.TEXT);
        edit.setHintTextColor(Theme.TEXT_TERTIARY);
        edit.setTextSize(TypedValue.COMPLEX_UNIT_SP, 14f);
        edit.setPadding(dp(edit.getContext(), 12), dp(edit.getContext(), 10), dp(edit.getContext(), 12), dp(edit.getContext(), 10));
        edit.setSingleLine(true);
    }

    public static int statusBarColor() {
        return Theme.current.bgTop;
    }

    public static String orDash(String value) {
        return TextUtils.isEmpty(value) ? "—" : value;
    }
}
