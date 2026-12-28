package com.nuownqyyy688.campusbox;

import android.content.Context;
import android.graphics.Color;

/** 视觉规范：浅色液态玻璃风格，四套配色（与 iOS 版同源）。 */
public final class Theme {
    private Theme() {}

    public static final class Palette {
        public final String id;
        public final String name;
        public final int primary;
        public final int secondary;
        public final int tertiary;
        public final int bgTop;
        public final int bgBottom;
        public final int onPrimary;

        Palette(String id, String name, String primary, String secondary, String tertiary, String bgTop, String bgBottom) {
            this.id = id;
            this.name = name;
            this.primary = Color.parseColor(primary);
            this.secondary = Color.parseColor(secondary);
            this.tertiary = Color.parseColor(tertiary);
            this.bgTop = Color.parseColor(bgTop);
            this.bgBottom = Color.parseColor(bgBottom);
            this.onPrimary = Color.WHITE;
        }
    }

    public static final Palette[] PALETTES = {
            new Palette("aurora", "极光", "#3B62FF", "#39C7B6", "#F0A4D4", "#F4F7FF", "#EAF1FF"),
            new Palette("sunset", "晚霞", "#E85E36", "#F3A13E", "#F07CA8", "#FFF6EF", "#FFECE2"),
            new Palette("sea", "海盐", "#0B7ED4", "#34C6DA", "#82B2FF", "#F1F9FF", "#E7F4FF"),
            new Palette("mint", "青柠", "#0C9B6B", "#9FCE4D", "#EFD57C", "#F4FAEF", "#ECF6E4"),
    };

    public static Palette current = PALETTES[0];

    public static Palette byId(String id) {
        if (id != null) {
            for (Palette palette : PALETTES) {
                if (palette.id.equals(id)) return palette;
            }
        }
        return PALETTES[0];
    }

    // 文本颜色
    public static final int TEXT = Color.parseColor("#0E1726");
    public static final int TEXT_SECONDARY = Color.parseColor("#5B6475");
    public static final int TEXT_TERTIARY = Color.parseColor("#98A1B0");
    public static final int ACCENT_RED = Color.parseColor("#E5533D");
    public static final int SUCCESS = Color.parseColor("#12A150");
    public static final int WARNING = Color.parseColor("#C2710C");
    public static final int CARD_FILL = Color.parseColor("#E8FFFFFF");
    public static final int CARD_FILL_SOLID = Color.parseColor("#F7FAFF");
    public static final int CARD_STROKE = Color.parseColor("#B3FFFFFF");
    public static final int DIVIDER = Color.parseColor("#14000000");

    public static int dp(Context context, float value) {
        return Math.round(value * context.getResources().getDisplayMetrics().density);
    }

    public static float sp(Context context, float value) {
        return value * context.getResources().getDisplayMetrics().scaledDensity;
    }

    /** 把 #AARRGGBB 颜色乘上 alpha（0..1）。 */
    public static int withAlpha(int color, float alpha) {
        int a = (int) (255 * Math.max(0f, Math.min(1f, alpha)));
        return (a << 24) | (color & 0x00FFFFFF);
    }
}
