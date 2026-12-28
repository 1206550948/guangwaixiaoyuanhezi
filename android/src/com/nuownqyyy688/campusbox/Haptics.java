package com.nuownqyyy688.campusbox;

import android.content.Context;
import android.os.Build;
import android.os.VibrationEffect;
import android.os.Vibrator;
import android.os.VibratorManager;
import android.provider.Settings;

/**
 * 轻量触感反馈：点击 / 切换 / 确认时给一下很短的震动，对应 iOS 的 Taptic Engine。
 *
 * 兼容性（小米 MIUI / HyperOS、vivo、OPPO、三星与老机型）：
 * - Android 12+ 通过 VibratorManager 取默认振动器（多振动器机型也能用）；旧系统退回 VIBRATOR_SERVICE；
 * - 有振幅控制的机型（多数 2019 年后的手机）用短促低振幅脉冲，没有的机型退回系统默认强度；
 * - 遵循系统「触感反馈 / 触感与振动」开关与本应用「触感反馈」开关，任何一步失败都静默跳过，不影响功能；
 * - 只使用 VIBRATE 普通权限（安装时自动授予，无需弹窗）。
 */
public final class Haptics {
    private Haptics() {}

    /** 应用内「触感反馈」开关，由 AppState 从 SharedPreferences 同步过来。 */
    public static boolean enabled = true;

    /** 系统设置里的触感反馈总开关是否打开（部分机型没有该设置项时默认视为打开）。 */
    public static boolean systemEnabled(Context context) {
        try {
            return Settings.System.getInt(context.getContentResolver(), Settings.System.HAPTIC_FEEDBACK_ENABLED, 1) != 0;
        } catch (Exception ex) {
            return true;
        }
    }

    private static Vibrator vibrator(Context context) {
        try {
            if (Build.VERSION.SDK_INT >= 31) {
                VibratorManager manager = (VibratorManager) context.getSystemService(Context.VIBRATOR_MANAGER_SERVICE);
                if (manager != null) return manager.getDefaultVibrator();
            }
            return (Vibrator) context.getSystemService(Context.VIBRATOR_SERVICE);
        } catch (Exception ex) {
            return null;
        }
    }

    @SuppressWarnings("deprecation")
    private static void play(Context context, long millis, int amplitude) {
        if (context == null || !enabled) return;
        if (!systemEnabled(context)) return;
        Vibrator vibrator = vibrator(context);
        if (vibrator == null || !vibrator.hasVibrator()) return;
        try {
            if (Build.VERSION.SDK_INT >= 26) {
                int power = vibrator.hasAmplitudeControl() ? amplitude : VibrationEffect.DEFAULT_AMPLITUDE;
                vibrator.vibrate(VibrationEffect.createOneShot(millis, power));
            } else {
                vibrator.vibrate(millis);
            }
        } catch (Exception ignored) {
            // 有些机型在省电 / 静音模式下会抛异常，直接忽略，不能影响点击本身
        }
    }

    /** 轻选震：切换标签、点选配色 / 字体颜色、开关切换（约 12ms，接近 iOS UISelectionFeedbackGenerator）。 */
    public static void tick(Context context) {
        play(context, 12L, 110);
    }

    /** 软触感：松手、完成、确认（约 18ms）。 */
    public static void soft(Context context) {
        play(context, 18L, 80);
    }

    /** 硬触感：进入长按、重要操作（约 28ms，稍微重一点）。 */
    public static void rigid(Context context) {
        play(context, 28L, 200);
    }
}
