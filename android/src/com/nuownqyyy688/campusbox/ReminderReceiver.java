package com.nuownqyyy688.campusbox;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;

/** 闹钟到点后弹出通知（晨间简报 / 第一节课提醒）。 */
public final class ReminderReceiver extends BroadcastReceiver {
    @Override
    public void onReceive(Context context, Intent intent) {
        if (intent == null || !Notifier.ACTION_SHOW.equals(intent.getAction())) return;
        String title = intent.getStringExtra(Notifier.EXTRA_TITLE);
        String body = intent.getStringExtra(Notifier.EXTRA_BODY);
        int notifyId = intent.getIntExtra(Notifier.EXTRA_ID, 3100);
        if (title == null || body == null) return;
        Notifier.show(context, title, body, notifyId);
    }
}
