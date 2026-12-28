package com.nuownqyyy688.campusbox;

import android.content.Context;
import android.graphics.Color;

/** 视觉规范：浅色液态玻璃风格，八套配色（与 iOS 版同源）：四套基础配色 + 蝴蝶结 / 小狗 / 蜜桃 / 星夜四套主题。 */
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
        /** 背景点缀图案：plain / bow / paw / hearts / stars，与 iOS 的 BackdropMotif 对应。 */
        public final String motif;

        Palette(String id, String name, String primary, String secondary, String tertiary, String bgTop, String bgBottom, String motif) {
            this.id = id;
            this.name = name;
            this.primary = Color.parseColor(primary);
            this.secondary = Color.parseColor(secondary);
            this.tertiary = Color.parseColor(tertiary);
            this.bgTop = Color.parseColor(bgTop);
            this.bgBottom = Color.parseColor(bgBottom);
            this.onPrimary = Color.WHITE;
            this.motif = motif;
        }
    }

    public static final Palette[] PALETTES = {
            new Palette("aurora", "极光", "#3B62FF", "#39C7B6", "#F0A4D4", "#F4F7FF", "#EAF1FF", "plain"),
            new Palette("sunset", "晚霞", "#E85E36", "#F3A13E", "#F07CA8", "#FFF6EF", "#FFECE2", "plain"),
            new Palette("sea", "海盐", "#0B7ED4", "#34C6DA", "#82B2FF", "#F1F9FF", "#E7F4FF", "plain"),
            new Palette("mint", "青柠", "#0C9B6B", "#9FCE4D", "#EFD57C", "#F4FAEF", "#ECF6E4", "plain"),
            new Palette("bow", "蝴蝶结", "#E94F91", "#FFA8CC", "#FFD86E", "#FFF5FA", "#FFE3F0", "bow"),
            new Palette("puppy", "小狗", "#B06A38", "#F2C27C", "#FFE6BE", "#FFFBF4", "#FFF0DC", "paw"),
            new Palette("peach", "蜜桃", "#F96B86", "#FFB4A2", "#FFE59A", "#FFF4F2", "#FFE4E6", "hearts"),
            new Palette("starry", "星夜", "#5357D9", "#8C7BFF", "#FFD36B", "#F5F4FF", "#E9E7FF", "stars"),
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

    // 文本颜色（TEXT 会随「字体颜色」设置变化，所以不是 final）
    public static final int TEXT_DEFAULT = Color.parseColor("#0E1726");
    public static int TEXT = TEXT_DEFAULT;
    public static final int TEXT_SECONDARY = Color.parseColor("#5B6475");
    public static final int TEXT_TERTIARY = Color.parseColor("#98A1B0");
    public static final int ACCENT_RED = Color.parseColor("#E5533D");
    public static final int SUCCESS = Color.parseColor("#12A150");
    public static final int WARNING = Color.parseColor("#C2710C");
    /** 卡片底色 / 描边：随「界面透明度」变化，由 applySurface() 重算。 */
    public static int CARD_FILL = Color.parseColor("#E8FFFFFF");
    public static final int CARD_FILL_SOLID = Color.parseColor("#F7FAFF");
    public static int CARD_STROKE = Color.parseColor("#B3FFFFFF");
    public static final int DIVIDER = Color.parseColor("#14000000");

    /** 字体颜色选项（与 iOS 版 TextTone 对齐）。 */
    public static final class TextTone {
        public final String id;
        public final String name;
        public final int color;

        TextTone(String id, String name, String color) {
            this.id = id;
            this.name = name;
            this.color = (color == null || color.isEmpty()) ? Color.BLACK : Color.parseColor(color);
        }

        /** 主题色跟随当前配色主色，其余用固定色。 */
        public int resolve() {
            return "accent".equals(id) ? current.primary : color;
        }
    }

    public static final TextTone[] TONES = {
            new TextTone("standard", "默认", "#0E1726"),
            new TextTone("ink", "墨黑", "#121318"),
            new TextTone("slate", "深灰", "#4B5262"),
            new TextTone("navy", "藏蓝", "#1D3B6F"),
            new TextTone("cocoa", "咖啡", "#5B3A22"),
            new TextTone("plum", "梅紫", "#5E2A5C"),
            new TextTone("accent", "主题色", ""),
    };

    public static TextTone currentTone = TONES[0];
    /** 界面透明度：1 = 最通透（默认液态玻璃效果），0.3 = 卡底最实、背景光斑与图案最淡。 */
    public static float transparency = 1f;

    public static TextTone toneById(String id) {
        if (id != null) {
            for (TextTone tone : TONES) {
                if (tone.id.equals(id)) return tone;
            }
        }
        return TONES[0];
    }

    /** 按当前配色与所选字体颜色刷新正文色（选「主题色」时换配色也要调用）。 */
    public static void applyTextTone() {
        TEXT = currentTone.resolve();
    }

    /** 按透明度刷新卡片白底与描边：透明度越低，卡片越实。 */
    public static void applySurface() {
        float t = Math.max(0.3f, Math.min(1f, transparency));
        int fillAlpha = Math.round(255f * (0.91f + (1f - t) * 0.09f));
        int strokeAlpha = Math.round(255f * (0.70f + (1f - t) * 0.30f));
        CARD_FILL = (fillAlpha << 24) | 0x00FFFFFF;
        CARD_STROKE = (strokeAlpha << 24) | 0x00FFFFFF;
    }

    /** 背景光斑与点缀图案的整体强度：100% 时保持原样，30% 时约为原来的 0.615。 */
    public static float backdropFactor() {
        float t = Math.max(0.3f, Math.min(1f, transparency));
        return 0.45f + 0.55f * t;
    }

    /** 底部标签栏底色：随透明度略微变实（0x949 → 1.0 不透明）。 */
    public static int tabBarFill() {
        float t = Math.max(0.3f, Math.min(1f, transparency));
        int alpha = Math.round(255f * (0.949f + (1f - t) * 0.051f));
        return (alpha << 24) | 0x00FFFFFF;
    }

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
