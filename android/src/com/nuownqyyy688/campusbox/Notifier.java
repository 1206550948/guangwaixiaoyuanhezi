package com.nuownqyyy688.campusbox;

import android.Manifest;
import android.app.AlarmManager;
import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.os.Build;

import com.nuownqyyy688.campusbox.core.Dates;
import com.nuownqyyy688.campusbox.core.Models;
import com.nuownqyyy688.campusbox.core.Planner;

import java.util.List;

/**
 * 本机通知：每日晨间简报（天气 + 课程 + 调课提醒 + 鼓励语）与第一节课提前 30 分钟提醒。
 * 用 AlarmManager 预排未来 7 天；每次课表 / 天气 / 通知 / 设置变化后重建。
 * 只依赖系统框架，兼容 Android 5.0 起的所有机型。
 */
public final class Notifier {
    private Notifier() {}

    public static final String CHANNEL_ID = "campus_reminders";
    public static final String ACTION_SHOW = "com.nuownqyyy688.campusbox.action.SHOW_REMINDER";
    public static final String EXTRA_TITLE = "title";
    public static final String EXTRA_BODY = "body";
    public static final String EXTRA_ID = "notify_id";
    private static final int MORNING_REQUEST_BASE = 1000;
    private static final int FIRST_CLASS_REQUEST_BASE = 2000;
    private static final int MAX_DAYS = 7;

    private static int pendingFlags() {
        int flags = PendingIntent.FLAG_UPDATE_CURRENT;
        if (Build.VERSION.SDK_INT >= 23) flags |= PendingIntent.FLAG_IMMUTABLE;
        return flags;
    }

    public static void ensureChannel(Context context) {
        if (Build.VERSION.SDK_INT < 26) return;
        NotificationManager manager = (NotificationManager) context.getSystemService(Context.NOTIFICATION_SERVICE);
        if (manager == null) return;
        NotificationChannel channel = new NotificationChannel(CHANNEL_ID, "每日晨间简报与上课提醒", NotificationManager.IMPORTANCE_HIGH);
        channel.setDescription("每天早晨推送天气、课程、调课提醒和一句鼓励语；第一节课前 30 分钟提醒。");
        channel.enableVibration(true);
        manager.createNotificationChannel(channel);
    }

    /** 系统通知总开关是否可用（含 Android 13+ 的通知运行时权限）。 */
    public static boolean areNotificationsEnabled(Context context) {
        if (Build.VERSION.SDK_INT >= 33) {
            if (context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
                return false;
            }
        }
        NotificationManager manager = (NotificationManager) context.getSystemService(Context.NOTIFICATION_SERVICE);
        if (manager == null) return false;
        if (Build.VERSION.SDK_INT >= 24) return manager.areNotificationsEnabled();
        return true;
    }

    private static void cancelSlot(Context context, AlarmManager alarmManager, int requestCode) {
        Intent intent = new Intent(context, ReminderReceiver.class);
        intent.setAction(ACTION_SHOW);
        PendingIntent existing = PendingIntent.getBroadcast(context, requestCode, intent,
                PendingIntent.FLAG_NO_CREATE | (Build.VERSION.SDK_INT >= 23 ? PendingIntent.FLAG_IMMUTABLE : 0));
        if (existing != null) {
            alarmManager.cancel(existing);
            existing.cancel();
        }
    }

    /** 取消旧排程并按最新数据重排；enabled 为 false 时只取消不排。 */
    public static void schedule(Context context, List<Models.MorningBriefDay> days, boolean enabled,
                                boolean morningEnabled, int morningMinutes, boolean firstClassEnabled, long now) {
        ensureChannel(context);
        AlarmManager alarmManager = (AlarmManager) context.getSystemService(Context.ALARM_SERVICE);
        if (alarmManager == null) return;
        for (int offset = 0; offset < MAX_DAYS; offset++) {
            cancelSlot(context, alarmManager, MORNING_REQUEST_BASE + offset);
            cancelSlot(context, alarmManager, FIRST_CLASS_REQUEST_BASE + offset);
        }
        if (!enabled || !areNotificationsEnabled(context)) return;
        if (!morningEnabled && !firstClassEnabled) return;
        if (days == null) return;
        int minutes = Math.max(0, Math.min(23 * 60 + 59, morningMinutes));
        int count = Math.min(MAX_DAYS, days.size());
        for (int offset = 0; offset < count; offset++) {
            Models.MorningBriefDay day = days.get(offset);
            long dayStart = Dates.startOfDay(day.date);

            if (morningEnabled) {
                long fire = dayStart + minutes * 60_000L;
                if (fire > now) {
                    String[] message = Planner.morningBriefMessage(day);
                    setAlarm(context, alarmManager, MORNING_REQUEST_BASE + offset, 3100 + offset, fire,
                            message[0], message[1]);
                }
            }

            if (firstClassEnabled && !day.courses.isEmpty()) {
                Models.Course first = day.courses.get(0);
                String startText = Models.TimeSlot.find(day.slots, first.startSection).start;
                long start = Dates.combine(dayStart, startText);
                if (start > 0) {
                    long fire = start - 30 * 60_000L;
                    if (fire > now) {
                        String[] message = Planner.firstClassMessage(day);
                        if (message != null) {
                            setAlarm(context, alarmManager, FIRST_CLASS_REQUEST_BASE + offset, 3200 + offset, fire,
                                    message[0], message[1]);
                        }
                    }
                }
            }
        }
    }

    private static void setAlarm(Context context, AlarmManager alarmManager, int requestCode, int notifyId,
                                 long fireAt, String title, String body) {
        Intent intent = new Intent(context, ReminderReceiver.class);
        intent.setAction(ACTION_SHOW);
        intent.putExtra(EXTRA_TITLE, title);
        intent.putExtra(EXTRA_BODY, body);
        intent.putExtra(EXTRA_ID, notifyId);
        PendingIntent pendingIntent = PendingIntent.getBroadcast(context, requestCode, intent, pendingFlags());
        try {
            if (Build.VERSION.SDK_INT >= 23) {
                boolean exact = true;
                if (Build.VERSION.SDK_INT >= 31 && !alarmManager.canScheduleExactAlarms()) exact = false;
                if (exact) {
                    alarmManager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, fireAt, pendingIntent);
                } else {
                    alarmManager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, fireAt, pendingIntent);
                }
            } else {
                alarmManager.setExact(AlarmManager.RTC_WAKEUP, fireAt, pendingIntent);
            }
        } catch (SecurityException ex) {
            // 精确闹钟被系统拒绝时退回普通闹钟，仍然能收到提醒（可能晚几分钟）。
            try {
                alarmManager.set(AlarmManager.RTC_WAKEUP, fireAt, pendingIntent);
            } catch (RuntimeException ignored) {
            }
        } catch (RuntimeException ignored) {
            alarmManager.set(AlarmManager.RTC_WAKEUP, fireAt, pendingIntent);
        }
    }

    /** 实际弹出一条通知。 */
    @SuppressWarnings("deprecation")
    public static void show(Context context, String title, String body, int notifyId) {
        ensureChannel(context);
        NotificationManager manager = (NotificationManager) context.getSystemService(Context.NOTIFICATION_SERVICE);
        if (manager == null) return;
        Intent launch = new Intent(context, MainActivity.class);
        launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP);
        PendingIntent contentIntent = PendingIntent.getActivity(context, 0, launch, pendingFlags());
        Notification.Builder builder;
        if (Build.VERSION.SDK_INT >= 26) {
            builder = new Notification.Builder(context, CHANNEL_ID);
        } else {
            builder = new Notification.Builder(context);
        }
        builder.setSmallIcon(R.drawable.ic_stat_notify)
                .setContentTitle(title)
                .setContentText(body.replace('\n', ' '))
                .setStyle(new Notification.BigTextStyle().bigText(body))
                .setColor(Theme.current.primary)
                .setAutoCancel(true)
                .setContentIntent(contentIntent);
        if (Build.VERSION.SDK_INT < 26) {
            builder.setPriority(Notification.PRIORITY_HIGH);
        }
        try {
            manager.notify(notifyId, builder.build());
        } catch (SecurityException ignored) {
        }
    }
}
