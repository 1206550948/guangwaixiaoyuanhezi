package com.nuownqyyy688.campusbox;

import android.app.AlertDialog;
import android.app.DatePickerDialog;
import android.app.TimePickerDialog;
import android.content.Context;
import android.content.DialogInterface;
import android.content.pm.PackageInfo;
import android.content.res.ColorStateList;
import android.graphics.Color;
import android.graphics.drawable.GradientDrawable;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.widget.CompoundButton;
import android.widget.DatePicker;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.SeekBar;
import android.widget.Switch;
import android.widget.TextView;
import android.widget.TimePicker;

import com.nuownqyyy688.campusbox.core.Dates;
import com.nuownqyyy688.campusbox.core.Models;

import java.util.List;

/** 我的页：资料卡（点击登录教务）、学期切换与开学日期、教务同步、通知设置、主题配色与关于。 */
public final class SettingsPage extends ScrollView implements TabPage {
    private final MainActivity host;
    private final AppState state;
    private final LinearLayout content;

    public SettingsPage(MainActivity host) {
        super(host);
        this.host = host;
        this.state = host.state;
        setFillViewport(true);
        setVerticalScrollBarEnabled(false);
        setOverScrollMode(OVER_SCROLL_NEVER);
        setClipToPadding(false);
        setPadding(0, 0, 0, Ui.dp(host, 86));
        content = Ui.column(host);
        Ui.paddingDp(content, 18, 8, 18, 16);
        addView(content, new ViewGroup.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT));
    }

    @Override
    public View getView() {
        return this;
    }

    @Override
    public void tick() {
    }

    @Override
    public void refresh() {
        Context context = host;
        content.removeAllViews();

        LinearLayout header = Ui.column(context);
        header.addView(Ui.heavy(context, "我的", 23f, Theme.TEXT));
        TextView sub = Ui.medium(context, "账号、学期、通知与外观", 11.5f, Theme.TEXT_SECONDARY);
        Ui.margins(sub, 0, Ui.dp(context, 5), 0, 0);
        header.addView(sub);
        content.addView(header);
        content.addView(Ui.spacer(context, 14));

        content.addView(profileCard());
        content.addView(Ui.spacer(context, 12));
        content.addView(termCard());
        content.addView(Ui.spacer(context, 12));
        content.addView(accountCard());
        content.addView(Ui.spacer(context, 12));
        content.addView(notificationCard());
        content.addView(Ui.spacer(context, 12));
        content.addView(hapticsCard());
        content.addView(Ui.spacer(context, 12));
        content.addView(appearanceCard());
        content.addView(Ui.spacer(context, 12));
        content.addView(aboutCard());
    }

    // MARK: - 资料卡

    private View profileCard() {
        Context context = host;
        Theme.Palette palette = Theme.current;
        LinearLayout card = Ui.row(context);
        card.setLayoutParams(Ui.matchWrap());
        Ui.paddingDp(card, 16, 16, 16, 16);
        Ui.card(card, 26);
        card.setClickable(true);
        card.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                Dialogs.showLogin(host);
            }
        });

        TextView avatar = Ui.heavy(context, firstChar(state.displayName()), 22f, 0xFFFFFFFF);
        avatar.setGravity(Gravity.CENTER);
        GradientDrawable bg = new GradientDrawable(GradientDrawable.Orientation.TL_BR, new int[]{palette.primary, palette.secondary});
        bg.setShape(GradientDrawable.OVAL);
        avatar.setBackground(bg);
        card.addView(avatar, Ui.lp(Ui.dp(context, 54), Ui.dp(context, 54)));

        Models.StudentProfile profile = state.profile();
        LinearLayout col = Ui.column(context);
        col.addView(Ui.heavy(context, state.displayName(), 19f, Theme.TEXT));
        String info;
        if (profile != null) {
            info = (profile.className + " " + profile.major).trim();
            if (info.isEmpty()) info = state.selectedTerm.label();
        } else {
            info = state.isAuthenticated ? "已登录教务，等待同步资料" : "还没有登录教务";
        }
        TextView infoView = Ui.medium(context, info, 12f, Theme.TEXT_SECONDARY);
        infoView.setLineSpacing(Ui.dp(context, 2), 1f);
        Ui.margins(infoView, 0, Ui.dp(context, 3), 0, 0);
        col.addView(infoView);
        TextView action = Ui.medium(context, state.isAuthenticated ? "点击可重新登录教务系统" : "点击登录教务系统", 11f, palette.primary);
        Ui.margins(action, 0, Ui.dp(context, 5), 0, 0);
        col.addView(action);
        LinearLayout.LayoutParams cp = Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f);
        cp.leftMargin = Ui.dp(context, 12);
        card.addView(col, cp);

        LinearLayout rightCol = Ui.column(context);
        rightCol.setGravity(Gravity.RIGHT);
        if (profile != null && !profile.id.isEmpty()) {
            TextView idChip = Ui.medium(context, Ui.maskStudentId(profile.id), 10.5f, Theme.TEXT_SECONDARY);
            idChip.setBackground(Ui.pill(context, Theme.withAlpha(0xFF000000, 0.055f)));
            Ui.paddingDp(idChip, 8, 5, 8, 5);
            rightCol.addView(idChip);
        }
        TextView chevron = Ui.medium(context, "›", 18f, Theme.TEXT_TERTIARY);
        Ui.margins(chevron, 0, Ui.dp(context, 4), 0, 0);
        rightCol.addView(chevron);
        card.addView(rightCol);
        return card;
    }

    // MARK: - 学期

    private View termCard() {
        Context context = host;
        Theme.Palette palette = Theme.current;
        LinearLayout card = Ui.column(context);
        card.setLayoutParams(Ui.matchWrap());
        Ui.paddingDp(card, 16, 15, 16, 15);
        Ui.card(card, 24);

        card.addView(Ui.bold(context, "当前学期", 15f, Theme.TEXT));
        TextView hint = Ui.text(context, "切换秋季 / 春季学期，课表与考试同步切换并按学期缓存", 11f, Theme.TEXT_SECONDARY, Ui.REGULAR);
        Ui.margins(hint, 0, Ui.dp(context, 4), 0, 0);
        card.addView(hint);
        card.addView(Ui.spacer(context, 10));

        List<Models.TermKey> options = state.termOptions();
        int selected = 0;
        for (int i = 0; i < options.size(); i++) {
            if (options.get(i).id().equals(state.selectedTerm.id())) selected = i;
        }
        String[] labels = new String[options.size()];
        for (int i = 0; i < options.size(); i++) labels[i] = options.get(i).shortName();
        SegmentedView termSwitch = new SegmentedView(context, labels, selected, palette.primary, true, new SegmentedView.OnSelect() {
            @Override
            public void onSelect(int index) {
                List<Models.TermKey> opts = state.termOptions();
                if (index >= 0 && index < opts.size()) state.selectTerm(opts.get(index));
            }
        });
        card.addView(termSwitch, Ui.matchWrap());
        card.addView(Ui.divider(context));

        LinearLayout startRow = Ui.row(context);
        startRow.setLayoutParams(Ui.matchWrap());
        LinearLayout startCol = Ui.column(context);
        startCol.addView(Ui.medium(context, "第 1 周周一", 13.5f, Theme.TEXT));
        long startDate = state.selectedStartDate();
        TextView dateView = Ui.text(context, Dates.dayKey(startDate) + "（" + Dates.weekdayShort(startDate) + "）", 11.5f, Theme.TEXT_SECONDARY, Ui.REGULAR);
        Ui.margins(dateView, 0, Ui.dp(context, 3), 0, 0);
        startCol.addView(dateView);
        startRow.addView(startCol, Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));

        TextView adjust = Ui.pillButton(context, "调整", Theme.withAlpha(palette.primary, 0.12f), palette.primary, 11.5f, new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                pickStartDate();
            }
        });
        startRow.addView(adjust);
        if (state.termStarts.containsKey(state.selectedTerm.id())) {
            TextView reset = Ui.medium(context, "恢复默认", 11.5f, Theme.TEXT_SECONDARY);
            Ui.paddingDp(reset, 8, 8, 4, 8);
            reset.setOnClickListener(new View.OnClickListener() {
                @Override
                public void onClick(View v) {
                    state.resetTermStart();
                    Ui.toast(host, "已恢复默认开学日期");
                }
            });
            startRow.addView(reset);
        }
        card.addView(startRow);
        return card;
    }

    private void pickStartDate() {
        long current = state.selectedStartDate();
        java.util.Calendar calendar = Dates.calendar();
        calendar.setTimeInMillis(current);
        DatePickerDialog dialog = new DatePickerDialog(host, new DatePickerDialog.OnDateSetListener() {
            @Override
            public void onDateSet(DatePicker view, int year, int month, int dayOfMonth) {
                state.setTermStart(Dates.dayMillis(year, month + 1, dayOfMonth));
                Ui.toast(host, "已把第 1 周周一定为 " + Dates.dayKey(state.selectedStartDate()));
            }
        }, calendar.get(java.util.Calendar.YEAR), calendar.get(java.util.Calendar.MONTH), calendar.get(java.util.Calendar.DAY_OF_MONTH));
        dialog.show();
    }

    // MARK: - 教务账号

    private View accountCard() {
        Context context = host;
        LinearLayout card = Ui.column(context);
        card.setLayoutParams(Ui.matchWrap());
        Ui.paddingDp(card, 16, 14, 16, 10);
        Ui.card(card, 24);
        card.addView(Ui.bold(context, "教务账号", 15f, Theme.TEXT));
        card.addView(Ui.spacer(context, 4));

        card.addView(settingRow("同步课表与考试", "从教务系统只读拉取当前学期的课表、节次与考试", null, true, new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                if (!state.isAuthenticated) {
                    Dialogs.showLogin(host);
                } else if (!state.isSyncing) {
                    Ui.toast(host, "正在同步课表…");
                    state.refreshTimetable(false);
                }
            }
        }));
        card.addView(Ui.divider(context));
        card.addView(settingRow("刷新成绩", state.grades.isEmpty() ? "登录后可查询各学期成绩与加权平均" : "已缓存 " + state.grades.size() + " 门课程成绩", null, true, new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                if (!state.isAuthenticated) {
                    Dialogs.showLogin(host);
                } else {
                    state.refreshGrades();
                    Ui.toast(host, "正在刷新成绩…");
                }
            }
        }));
        if (state.isAuthenticated) {
            card.addView(Ui.divider(context));
            card.addView(settingRow("退出登录", "清除本机保存的登录状态、课表与成绩缓存", null, true, new View.OnClickListener() {
                @Override
                public void onClick(View v) {
                    confirmLogout();
                }
            }));
        }
        return card;
    }

    private void confirmLogout() {
        new AlertDialog.Builder(host)
                .setTitle("退出登录？")
                .setMessage("会清除本机缓存的课表、考试与成绩，并停止新的课表同步。已排好的通知会更新为无课表状态。")
                .setPositiveButton("退出登录", new DialogInterface.OnClickListener() {
                    @Override
                    public void onClick(DialogInterface dialog, int which) {
                        state.logout();
                        Ui.toast(host, "已退出教务登录");
                    }
                })
                .setNegativeButton("取消", null)
                .show();
    }

    // MARK: - 通知

    private View notificationCard() {
        Context context = host;
        Theme.Palette palette = Theme.current;
        LinearLayout card = Ui.column(context);
        card.setLayoutParams(Ui.matchWrap());
        Ui.paddingDp(card, 16, 14, 16, 12);
        Ui.card(card, 24);
        card.addView(Ui.bold(context, "通知与晨间简报", 15f, Theme.TEXT));
        card.addView(Ui.spacer(context, 6));

        final boolean master = state.notificationsEnabled;
        Switch masterSwitch = toggle(master, palette, new CompoundButton.OnCheckedChangeListener() {
            @Override
            public void onCheckedChanged(CompoundButton buttonView, boolean isChecked) {
                if (isChecked) {
                    host.requestEnableNotifications(new Runnable() {
                        @Override
                        public void run() {
                            state.setNotificationsEnabled(true);
                            Ui.toast(host, "系统通知已开启");
                        }
                    });
                } else {
                    state.setNotificationsEnabled(false);
                }
            }
        });
        card.addView(settingRow("系统通知", "总开关：允许应用推送本机通知", masterSwitch, true, null));
        card.addView(Ui.divider(context));

        boolean childEnabled = master;
        if (!master) {
            TextView note = Ui.text(context, "打开上面的系统通知后，才能设置晨间简报与第一节课提醒。", 11f, Theme.TEXT_TERTIARY, Ui.REGULAR);
            Ui.margins(note, 0, 0, 0, Ui.dp(context, 8));
            card.addView(note);
        }

        Switch morningSwitch = toggle(state.morningBriefEnabled, palette, new CompoundButton.OnCheckedChangeListener() {
            @Override
            public void onCheckedChanged(CompoundButton buttonView, boolean isChecked) {
                state.setMorningBriefEnabled(isChecked);
            }
        });
        morningSwitch.setEnabled(childEnabled);
        card.addView(settingRow("每日晨间简报", "设定时间推送天气、当天课程与一句鼓励语；有课没课都附鼓励语，调课当天追加调课提醒",
                morningSwitch, childEnabled, null));

        int minutes = state.morningBriefMinutes;
        String timeText = Dates.pad2(minutes / 60) + ":" + Dates.pad2(minutes % 60);
        TextView timeButton = Ui.pillButton(context, timeText, Theme.withAlpha(palette.primary, 0.12f), palette.primary, 13f, new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                pickMorningTime();
            }
        });
        card.addView(settingRow("简报时间", "每天按这个时间推送（建议 06:30–08:00）", timeButton, childEnabled, null));
        card.addView(Ui.divider(context));

        Switch firstSwitch = toggle(state.firstClassReminderEnabled, palette, new CompoundButton.OnCheckedChangeListener() {
            @Override
            public void onCheckedChanged(CompoundButton buttonView, boolean isChecked) {
                state.setFirstClassReminderEnabled(isChecked);
            }
        });
        firstSwitch.setEnabled(childEnabled);
        card.addView(settingRow("第一节课提醒", "每天第一节课前 30 分钟推送课程、时间与教室", firstSwitch, childEnabled, null));

        TextView note = Ui.text(context, "通知由手机本机排程（AlarmManager），不依赖服务器推送；重启手机后自动重排。部分机型的省电策略可能让通知晚几分钟，可在系统设置里允许自启动 / 关闭电池优化。",
                10.8f, Theme.TEXT_TERTIARY, Ui.REGULAR);
        note.setLineSpacing(Ui.dp(context, 2), 1f);
        Ui.margins(note, 0, Ui.dp(context, 8), 0, Ui.dp(context, 2));
        card.addView(note);
        return card;
    }

    private void pickMorningTime() {
        int minutes = state.morningBriefMinutes;
        TimePickerDialog dialog = new TimePickerDialog(host, new TimePickerDialog.OnTimeSetListener() {
            @Override
            public void onTimeSet(TimePicker view, int hourOfDay, int minute) {
                state.setMorningBriefMinutes(hourOfDay * 60 + minute);
                Ui.toast(host, "简报时间已设为 " + Dates.pad2(hourOfDay) + ":" + Dates.pad2(minute));
            }
        }, minutes / 60, minutes % 60, true);
        dialog.show();
    }

    // MARK: - 触感反馈

    private View hapticsCard() {
        Context context = host;
        Theme.Palette palette = Theme.current;
        LinearLayout card = Ui.column(context);
        card.setLayoutParams(Ui.matchWrap());
        Ui.paddingDp(card, 16, 6, 16, 6);
        Ui.card(card, 24);
        Switch hapticsSwitch = toggle(state.hapticsEnabled, palette, new CompoundButton.OnCheckedChangeListener() {
            @Override
            public void onCheckedChanged(CompoundButton buttonView, boolean isChecked) {
                state.setHapticsEnabled(isChecked);
            }
        });
        card.addView(settingRow("触感反馈", "切换标签、点选配色 / 字体颜色、开关与确认电表时轻震一下；遵循系统「触感反馈」开关，小米 / vivo / OPPO / 三星等机型通用", hapticsSwitch, true, null));
        return card;
    }

    // MARK: - 外观

    private View appearanceCard() {
        Context context = host;
        Theme.Palette active = Theme.current;
        LinearLayout card = Ui.column(context);
        card.setLayoutParams(Ui.matchWrap());
        Ui.paddingDp(card, 16, 14, 16, 16);
        Ui.card(card, 24);
        card.addView(Ui.bold(context, "主题配色", 15f, Theme.TEXT));
        card.addView(Ui.spacer(context, 12));

        // 八套配色按每行 4 个排成两行（四套基础配色 + 蝴蝶结 / 小狗 / 蜜桃 / 星夜）
        final int columns = 4;
        LinearLayout row = null;
        for (int i = 0; i < Theme.PALETTES.length; i++) {
            if (i % columns == 0) {
                row = Ui.row(context);
                row.setLayoutParams(Ui.matchWrap());
                if (i > 0) Ui.margins(row, 0, Ui.dp(context, 12), 0, 0);
                card.addView(row);
            }
            final Theme.Palette palette = Theme.PALETTES[i];
            boolean selected = palette.id.equals(Theme.current.id);
            LinearLayout item = Ui.column(context);
            item.setGravity(Gravity.CENTER_HORIZONTAL);
            TextView dot = new TextView(context);
            dot.setText(selected ? "✓" : motifGlyph(palette.motif));
            dot.setTextColor(Color.WHITE);
            dot.setTextSize(12f);
            dot.setGravity(Gravity.CENTER);
            GradientDrawable circle = new GradientDrawable(GradientDrawable.Orientation.TL_BR, new int[]{palette.primary, palette.secondary});
            circle.setShape(GradientDrawable.OVAL);
            if (selected) circle.setStroke(Ui.dp(context, 2.5f), Theme.withAlpha(palette.primary, 0.35f));
            dot.setBackground(circle);
            item.addView(dot, Ui.lp(Ui.dp(context, 34), Ui.dp(context, 34)));
            TextView name = Ui.medium(context, palette.name, 11.5f, selected ? palette.primary : Theme.TEXT_SECONDARY);
            Ui.margins(name, 0, Ui.dp(context, 6), 0, 0);
            item.addView(name);
            item.setClickable(true);
            item.setOnClickListener(new View.OnClickListener() {
                @Override
                public void onClick(View v) {
                    Haptics.tick(host);
                    state.setPalette(palette.id);
                }
            });
            row.addView(item, Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        }
        TextView note = Ui.text(context, "当前使用浅色外观（护眼、省电，也兼容老机型）。", 10.8f, Theme.TEXT_TERTIARY, Ui.REGULAR);
        Ui.margins(note, 0, Ui.dp(context, 10), 0, 0);
        card.addView(note);

        // 字体颜色：七个色点（默认 / 墨黑 / 深灰 / 藏蓝 / 咖啡 / 梅紫 / 主题色）
        card.addView(Ui.spacer(context, 14));
        LinearLayout toneHead = Ui.row(context);
        toneHead.setLayoutParams(Ui.matchWrap());
        toneHead.addView(Ui.bold(context, "字体颜色", 15f, Theme.TEXT), Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        toneHead.addView(Ui.medium(context, Theme.currentTone.name, 11.5f, Theme.TEXT_SECONDARY));
        card.addView(toneHead);
        card.addView(Ui.spacer(context, 10));

        LinearLayout toneRow = Ui.row(context);
        toneRow.setLayoutParams(Ui.matchWrap());
        for (int i = 0; i < Theme.TONES.length; i++) {
            final Theme.TextTone tone = Theme.TONES[i];
            boolean toneSelected = tone.id.equals(Theme.currentTone.id);
            LinearLayout item = Ui.column(context);
            item.setGravity(Gravity.CENTER_HORIZONTAL);
            TextView dot = new TextView(context);
            dot.setText("文");
            dot.setTextColor(Color.WHITE);
            dot.setTextSize(12f);
            dot.setTypeface(Ui.BOLD);
            dot.setGravity(Gravity.CENTER);
            dot.setIncludeFontPadding(false);
            GradientDrawable circle = new GradientDrawable();
            circle.setShape(GradientDrawable.OVAL);
            circle.setColor(tone.resolve());
            if (toneSelected) circle.setStroke(Ui.dp(context, 2.5f), active.primary);
            dot.setBackground(circle);
            item.addView(dot, Ui.lp(Ui.dp(context, 30), Ui.dp(context, 30)));
            TextView name = Ui.medium(context, tone.name, 10.5f, toneSelected ? active.primary : Theme.TEXT_SECONDARY);
            Ui.margins(name, 0, Ui.dp(context, 6), 0, 0);
            item.addView(name);
            item.setClickable(true);
            item.setOnClickListener(new View.OnClickListener() {
                @Override
                public void onClick(View v) {
                    Haptics.tick(host);
                    state.setTextTone(tone.id);
                }
            });
            toneRow.addView(item, Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        }
        card.addView(toneRow);

        // 界面透明度：30% ~ 100%，默认 100% 保持纯液态玻璃效果
        card.addView(Ui.spacer(context, 14));
        LinearLayout transHead = Ui.row(context);
        transHead.setLayoutParams(Ui.matchWrap());
        transHead.addView(Ui.bold(context, "界面透明度", 15f, Theme.TEXT), Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        final TextView transValue = Ui.heavy(context, Math.round(state.transparency * 100f) + "%", 14f, active.primary);
        transHead.addView(transValue);
        card.addView(transHead);

        SeekBar bar = new SeekBar(context);
        bar.setLayoutParams(Ui.matchWrap());
        bar.setMax(70);
        bar.setProgress(Math.round((state.transparency - 0.3f) * 100f));
        bar.setProgressTintList(ColorStateList.valueOf(active.primary));
        bar.setThumbTintList(ColorStateList.valueOf(active.primary));
        bar.setProgressBackgroundTintList(ColorStateList.valueOf(Theme.withAlpha(active.primary, 0.16f)));
        bar.setOnSeekBarChangeListener(new SeekBar.OnSeekBarChangeListener() {
            @Override
            public void onProgressChanged(SeekBar seekBar, int progress, boolean fromUser) {
                transValue.setText((30 + progress) + "%");
            }

            @Override
            public void onStartTrackingTouch(SeekBar seekBar) {
            }

            @Override
            public void onStopTrackingTouch(SeekBar seekBar) {
                Haptics.soft(host);
                state.setTransparency(0.3f + seekBar.getProgress() * 0.01f);
            }
        });
        card.addView(bar);

        LinearLayout transEnds = Ui.row(context);
        transEnds.setLayoutParams(Ui.matchWrap());
        transEnds.addView(Ui.medium(context, "更实", 10.5f, Theme.TEXT_TERTIARY), Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        transEnds.addView(Ui.medium(context, "更通透", 10.5f, Theme.TEXT_TERTIARY));
        card.addView(transEnds);

        TextView transNote = Ui.text(context, "100% 保持现在的纯液态玻璃效果；调低后卡片更实、背景光斑与点缀图案变淡，文字更清楚。", 10.8f, Theme.TEXT_TERTIARY, Ui.REGULAR);
        transNote.setLineSpacing(Ui.dp(context, 2), 1f);
        Ui.margins(transNote, 0, Ui.dp(context, 6), 0, 0);
        card.addView(transNote);
        return card;
    }

    /** 主题配色在色板上的小标记（普通配色留空，与背景图案呼应）。 */
    private String motifGlyph(String motif) {
        if ("bow".equals(motif) || "hearts".equals(motif)) return "♥";
        if ("stars".equals(motif)) return "★";
        if ("paw".equals(motif)) return "❀";
        return "";
    }

    // MARK: - 关于

    private View aboutCard() {
        Context context = host;
        String version = "2.1.0";
        int code = 5;
        try {
            PackageInfo info = context.getPackageManager().getPackageInfo(context.getPackageName(), 0);
            version = info.versionName;
            code = info.versionCode;
        } catch (Exception ignored) {
        }
        LinearLayout card = Ui.column(context);
        card.setLayoutParams(Ui.matchWrap());
        Ui.paddingDp(card, 16, 14, 16, 8);
        Ui.card(card, 24);
        card.addView(Ui.bold(context, "关于", 15f, Theme.TEXT));
        card.addView(Ui.spacer(context, 4));

        card.addView(settingRow("版本", version + "（" + code + "） · Android 原生版", null, true, null));
        card.addView(Ui.divider(context));
        card.addView(settingRow("数据来源", "学校统一认证与教务系统（只读）、教育教学事务部公开通知、Open-Meteo 天气、一言 API", null, true, null));
        card.addView(Ui.divider(context));
        card.addView(settingRow("开源仓库", "github.com/1206550948/guangwaixiaoyuanhezi", null, true, new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                Ui.openUrl(host, "https://github.com/1206550948/guangwaixiaoyuanhezi");
            }
        }));

        TextView note = Ui.text(context, "非官方工具，与学校官方无关。密码只用于当次登录提交，不写入本机存储；课表、考试、成绩与通知缓存都只保存在本机。",
                10.8f, Theme.TEXT_TERTIARY, Ui.REGULAR);
        note.setLineSpacing(Ui.dp(context, 2), 1f);
        Ui.margins(note, 0, Ui.dp(context, 8), 0, Ui.dp(context, 4));
        card.addView(note);
        return card;
    }

    // MARK: - 控件辅助

    private Switch toggle(boolean checked, Theme.Palette palette, final CompoundButton.OnCheckedChangeListener listener) {
        Switch toggle = new Switch(host);
        toggle.setShowText(false);
        int[][] states = new int[][]{
                new int[]{android.R.attr.state_checked},
                new int[]{}
        };
        toggle.setThumbTintList(new ColorStateList(states, new int[]{palette.primary, 0xFFC9D0DC}));
        toggle.setTrackTintList(new ColorStateList(states, new int[]{Theme.withAlpha(palette.primary, 0.42f), 0x2E000000}));
        toggle.setChecked(checked);
        toggle.setOnCheckedChangeListener(new CompoundButton.OnCheckedChangeListener() {
            @Override
            public void onCheckedChanged(CompoundButton buttonView, boolean isChecked) {
                Haptics.tick(host);
                listener.onCheckedChanged(buttonView, isChecked);
            }
        });
        return toggle;
    }

    private LinearLayout settingRow(String title, String subtitle, View right, boolean enabled, View.OnClickListener onClick) {
        Context context = host;
        LinearLayout row = Ui.row(context);
        row.setLayoutParams(Ui.matchWrap());
        Ui.paddingDp(row, 0, 11, 0, 11);
        LinearLayout col = Ui.column(context);
        col.addView(Ui.medium(context, title, 14f, Theme.TEXT));
        if (subtitle != null && !subtitle.isEmpty()) {
            TextView sub = Ui.text(context, subtitle, 11f, Theme.TEXT_SECONDARY, Ui.REGULAR);
            sub.setLineSpacing(Ui.dp(context, 2), 1f);
            Ui.margins(sub, 0, Ui.dp(context, 3), 0, 0);
            col.addView(sub);
        }
        LinearLayout.LayoutParams cp = Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f);
        if (right != null) cp.rightMargin = Ui.dp(context, 10);
        row.addView(col, cp);
        if (right != null) row.addView(right);
        else if (onClick != null) row.addView(Ui.medium(context, "›", 17f, Theme.TEXT_TERTIARY));
        if (!enabled) row.setAlpha(0.42f);
        if (enabled && onClick != null) {
            row.setClickable(true);
            row.setOnClickListener(new View.OnClickListener() {
                @Override
                public void onClick(View v) {
                    Haptics.tick(host);
                    onClick.onClick(v);
                }
            });
        }
        return row;
    }

    private static String firstChar(String text) {
        if (text == null || text.isEmpty()) return "广";
        return text.substring(0, 1);
    }
}
