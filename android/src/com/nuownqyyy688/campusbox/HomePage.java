package com.nuownqyyy688.campusbox;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.Context;
import android.graphics.drawable.GradientDrawable;
import android.text.TextUtils;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;

import com.nuownqyyy688.campusbox.core.Dates;
import com.nuownqyyy688.campusbox.core.Models;
import com.nuownqyyy688.campusbox.core.Planner;

import java.util.List;

/** 首页：问候、下一节课倒计时、今日课表、天气、下一场考试、校园通知（调课重点）。 */
public final class HomePage extends ScrollView implements TabPage {
    private final MainActivity host;
    private final AppState state;
    private final LinearLayout content;

    private TextView heroCountdown;
    private String heroSignature = "";

    public HomePage(MainActivity host) {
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
    public void refresh() {
        content.removeAllViews();
        heroSignature = "";
        heroCountdown = null;
        build();
    }

    @Override
    public void tick() {
        long now = Dates.now();
        List<Planner.Occurrence> list = Planner.upcomingOccurrences(state.courses(), state.slots(), state.selectedStartDate(), now, 1);
        Planner.Occurrence occ = list.isEmpty() ? null : list.get(0);
        String sig = occ == null ? "none" : occ.course.id + "|" + occ.start + "|" + occ.isNow;
        if (!sig.equals(heroSignature)) {
            refresh();
            return;
        }
        if (occ != null && heroCountdown != null) {
            if (occ.isNow) {
                heroCountdown.setText("距离下课还有 " + Dates.durationText((occ.end - now) / 1000));
            } else {
                heroCountdown.setText("还有 " + Dates.countdown(occ.start, now) + " 上课");
            }
        }
    }

    // MARK: - 构建

    private void build() {
        Context context = host;
        long now = Dates.now();
        boolean hasSnapshot = state.currentSnapshot() != null;

        // 顶部问候
        LinearLayout header = Ui.row(context);
        header.setLayoutParams(Ui.matchWrap());
        TextView avatar = Ui.heavy(context, firstChar(state.displayName()), 20f, 0xFFFFFFFF);
        avatar.setGravity(Gravity.CENTER);
        GradientDrawable avatarBg = new GradientDrawable(GradientDrawable.Orientation.TL_BR,
                new int[]{Theme.current.primary, Theme.current.secondary});
        avatarBg.setShape(GradientDrawable.OVAL);
        avatar.setBackground(avatarBg);
        header.addView(avatar, Ui.lp(Ui.dp(context, 46), Ui.dp(context, 46)));

        LinearLayout greetingCol = Ui.column(context);
        greetingCol.addView(Ui.heavy(context, state.greeting() + "，" + state.displayName(), 21f, Theme.TEXT));
        String weekText = "第 " + state.currentWeek() + " 周";
        String sub = Dates.monthDay(now) + " " + Dates.weekdayShort(now) + " · " + weekText + " · " + state.selectedTerm.shortName() + "学期";
        TextView subView = Ui.medium(context, sub, 11.5f, Theme.TEXT_SECONDARY);
        Ui.margins(subView, 0, Ui.dp(context, 5), 0, 0);
        greetingCol.addView(subView);
        Ui.margins(greetingCol, Ui.dp(context, 12), 0, 0, 0);
        header.addView(greetingCol, Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        content.addView(header);
        content.addView(Ui.spacer(context, 16));

        if (!TextUtils.isEmpty(state.syncError)) {
            TextView error = Ui.medium(context, state.syncError, 12f, Theme.ACCENT_RED);
            Ui.paddingDp(error, 14, 10, 14, 10);
            error.setBackground(Ui.rounded(context, Theme.withAlpha(Theme.ACCENT_RED, 0.08f), 16, Theme.withAlpha(Theme.ACCENT_RED, 0.30f), 1f));
            content.addView(error);
            content.addView(Ui.spacer(context, 12));
        }

        buildHero(now, hasSnapshot);
        content.addView(Ui.spacer(context, 12));
        buildTodayCourses(now, hasSnapshot);
        content.addView(Ui.spacer(context, 12));
        buildWeather(now);
        content.addView(Ui.spacer(context, 12));
        buildNextExam(now);
        content.addView(Ui.spacer(context, 18));
        buildNotices();
    }

    private void buildHero(long now, boolean hasSnapshot) {
        Context context = host;
        Theme.Palette palette = Theme.current;
        LinearLayout card = Ui.column(context);
        card.setLayoutParams(Ui.matchWrap());
        Ui.paddingDp(card, 16, 15, 16, 15);
        Ui.card(card, 24);

        List<Planner.Occurrence> list = Planner.upcomingOccurrences(state.courses(), state.slots(), state.selectedStartDate(), now, 1);
        Planner.Occurrence occ = list.isEmpty() ? null : list.get(0);

        LinearLayout topRow = Ui.row(context);
        topRow.setLayoutParams(Ui.matchWrap());
        if (occ != null) {
            topRow.addView(Ui.chip(context, occ.isNow ? "正在上课" : "下一节课", 10f, 0xFFFFFFFF,
                    occ.isNow ? palette.secondary : palette.primary));
            heroCountdown = Ui.bold(context, "", 12f, palette.primary);
            heroCountdown.setGravity(Gravity.RIGHT);
            LinearLayout.LayoutParams cp = Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f);
            topRow.addView(heroCountdown, cp);
            heroSignature = occ.course.id + "|" + occ.start + "|" + (occ.isNow ? "now" : "next");
            if (occ.isNow) {
                heroCountdown.setText("距离下课还有 " + Dates.durationText((occ.end - now) / 1000));
            } else {
                heroCountdown.setText("还有 " + Dates.countdown(occ.start, now) + " 上课");
            }
            card.addView(topRow);

            TextView name = Ui.heavy(context, occ.course.name, 21f, Theme.TEXT);
            Ui.margins(name, 0, Ui.dp(context, 12), 0, 0);
            card.addView(name);

            Models.TimeSlot startSlot = Models.TimeSlot.find(state.slots(), occ.course.startSection);
            Models.TimeSlot endSlot = Models.TimeSlot.find(state.slots(), occ.course.endSection);
            String when = startSlot.start + "–" + endSlot.end + " · 第 " + occ.course.startSection + "–" + occ.course.endSection + " 节";
            if (!Dates.dayKey(occ.start).equals(Dates.dayKey(now))) when = Dates.dayLabel(occ.start, now) + " " + when;
            TextView time = Ui.medium(context, when, 12.5f, Theme.TEXT_SECONDARY);
            Ui.margins(time, 0, Ui.dp(context, 7), 0, 0);
            card.addView(time);

            String place = (occ.course.room.isEmpty() ? "地点待定" : occ.course.room)
                    + (occ.course.teacher.isEmpty() ? "" : " · " + occ.course.teacher);
            TextView loc = Ui.medium(context, place, 12.5f, Theme.TEXT_SECONDARY);
            Ui.margins(loc, 0, Ui.dp(context, 4), 0, 0);
            card.addView(loc);

            int todayCount = Planner.coursesOn(state.courses(), Dates.isoWeekday(now), state.currentWeek()).size();
            if (todayCount > 0) {
                TextView foot = Ui.text(context, "今天共 " + todayCount + " 节课", 11f, Theme.TEXT_TERTIARY, Ui.REGULAR);
                Ui.margins(foot, 0, Ui.dp(context, 10), 0, 0);
                card.addView(foot);
            }
        } else {
            heroSignature = "none";
            card.addView(topRow);
            String title;
            String subtitle;
            String action = null;
            if (!state.isAuthenticated && !hasSnapshot) {
                title = "登录教务，同步你的课表";
                subtitle = "同步后这里会显示下一节课、倒计时与今日课程。";
                action = "登录教务系统";
            } else if (!hasSnapshot) {
                title = "还没有同步课表";
                subtitle = "点击下方按钮，从教务系统拉取本学期课表。";
                action = "立即同步";
            } else {
                title = "今天没有课了";
                subtitle = "接下来的几天也没有安排，好好休息。";
            }
            TextView name = Ui.heavy(context, title, 19f, Theme.TEXT);
            name.setLayoutParams(Ui.matchWrap());
            card.addView(name);
            TextView sub = Ui.medium(context, subtitle, 12.5f, Theme.TEXT_SECONDARY);
            Ui.margins(sub, 0, Ui.dp(context, 7), 0, 0);
            card.addView(sub);
            if (action != null) {
                final boolean login = !state.isAuthenticated && !hasSnapshot;
                TextView button = Ui.pillButton(context, action, palette.primary, 0xFFFFFFFF, 13f, new View.OnClickListener() {
                    @Override
                    public void onClick(View v) {
                        if (login) {
                            Dialogs.showLogin(host);
                        } else {
                            state.refreshTimetable(false);
                        }
                    }
                });
                LinearLayout.LayoutParams bp = Ui.wrapWrap();
                bp.topMargin = Ui.dp(context, 12);
                card.addView(button, bp);
            }
        }
        content.addView(card);
    }

    private void buildTodayCourses(long now, boolean hasSnapshot) {
        Context context = host;
        LinearLayout card = Ui.column(context);
        card.setLayoutParams(Ui.matchWrap());
        Ui.paddingDp(card, 16, 14, 16, 14);
        Ui.card(card, 24);

        LinearLayout titleRow = Ui.row(context);
        titleRow.setLayoutParams(Ui.matchWrap());
        titleRow.addView(Ui.bold(context, "今日课表", 15.5f, Theme.TEXT));
        TextView count = Ui.medium(context, hasSnapshot ? "第 " + state.currentWeek() + " 周" : "", 11f, Theme.TEXT_TERTIARY);
        LinearLayout.LayoutParams cp = Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f);
        cp.leftMargin = Ui.dp(context, 8);
        count.setGravity(Gravity.LEFT | Gravity.CENTER_VERTICAL);
        titleRow.addView(count, cp);
        card.addView(titleRow);

        List<Models.Course> today = Planner.coursesOn(state.courses(), Dates.isoWeekday(now), state.currentWeek());
        if (today.isEmpty()) {
            TextView empty = Ui.medium(context, hasSnapshot ? "今天没有课，去享受一点空闲时间吧。" : "同步课表后会显示今天的课程。", 12.5f, Theme.TEXT_SECONDARY);
            Ui.margins(empty, 0, Ui.dp(context, 10), 0, 0);
            card.addView(empty);
        } else {
            for (int i = 0; i < today.size(); i++) {
                Models.Course course = today.get(i);
                LinearLayout row = Ui.row(context);
                row.setLayoutParams(Ui.matchWrap());
                row.setGravity(Gravity.TOP);
                LinearLayout.LayoutParams rp = Ui.matchWrap();
                rp.topMargin = Ui.dp(context, i == 0 ? 10 : 9);
                row.setLayoutParams(rp);

                Models.TimeSlot startSlot = Models.TimeSlot.find(state.slots(), course.startSection);
                Models.TimeSlot endSlot = Models.TimeSlot.find(state.slots(), course.endSection);
                TextView time = Ui.medium(context, startSlot.start + "\n" + endSlot.end, 11f, Theme.TEXT_SECONDARY);
                time.setLineSpacing(Ui.dp(context, 2), 1f);
                row.addView(time, Ui.lp(Ui.dp(context, 46), ViewGroup.LayoutParams.WRAP_CONTENT));

                LinearLayout info = Ui.column(context);
                info.addView(Ui.medium(context, course.name, 13.5f, Theme.TEXT));
                String meta = (course.room.isEmpty() ? "地点待定" : course.room)
                        + (course.teacher.isEmpty() ? "" : " · " + course.teacher);
                TextView metaView = Ui.text(context, meta, 11f, Theme.TEXT_TERTIARY, Ui.REGULAR);
                Ui.margins(metaView, 0, Ui.dp(context, 3), 0, 0);
                info.addView(metaView);
                LinearLayout.LayoutParams ip = Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f);
                ip.leftMargin = Ui.dp(context, 8);
                row.addView(info, ip);
                card.addView(row);
            }
        }
        content.addView(card);
    }

    private void buildWeather(long now) {
        Context context = host;
        LinearLayout card = Ui.column(context);
        card.setLayoutParams(Ui.matchWrap());
        Ui.paddingDp(card, 16, 14, 16, 14);
        Ui.card(card, 24);
        card.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                showWeatherDialog();
            }
        });

        LinearLayout titleRow = Ui.row(context);
        titleRow.setLayoutParams(Ui.matchWrap());
        titleRow.addView(Ui.bold(context, "天气", 15.5f, Theme.TEXT));
        TextView updated = Ui.medium(context, "", 10.5f, Theme.TEXT_TERTIARY);
        updated.setGravity(Gravity.RIGHT);
        titleRow.addView(updated, Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        card.addView(titleRow);

        Models.WeatherSnapshot weather = state.weather;
        if (weather == null) {
            TextView loading = Ui.medium(context, state.weatherLoading ? "天气加载中…" : "天气暂不可用，稍后会自动重试", 12.5f, Theme.TEXT_SECONDARY);
            Ui.margins(loading, 0, Ui.dp(context, 10), 0, 0);
            card.addView(loading);
            return;
        }
        updated.setText("更新于 " + Dates.time(weather.updatedAt > 0 ? weather.updatedAt : now));

        LinearLayout body = Ui.row(context);
        body.setLayoutParams(Ui.matchWrap());
        body.setGravity(Gravity.BOTTOM);
        LinearLayout.LayoutParams bp = Ui.matchWrap();
        bp.topMargin = Ui.dp(context, 8);
        body.setLayoutParams(bp);

        LinearLayout left = Ui.column(context);
        LinearLayout tempRow = Ui.row(context);
        tempRow.addView(Ui.heavy(context, weather.temperature + "°", 36f, Theme.TEXT));
        LinearLayout tempInfo = Ui.column(context);
        tempInfo.addView(Ui.bold(context, weather.label, 13.5f, Theme.TEXT));
        TextView range = Ui.medium(context, weather.low + "° ~ " + weather.high + "°", 11.5f, Theme.TEXT_SECONDARY);
        Ui.margins(range, 0, Ui.dp(context, 3), 0, 0);
        tempInfo.addView(range);
        LinearLayout.LayoutParams tp = Ui.wrapWrap();
        tp.leftMargin = Ui.dp(context, 10);
        tempRow.addView(tempInfo, tp);
        left.addView(tempRow);

        TextView extra = Ui.text(context, "体感 " + weather.apparent + "° · 湿度 " + weather.humidity + "%", 11.5f, Theme.TEXT_SECONDARY, Ui.REGULAR);
        Ui.margins(extra, 0, Ui.dp(context, 6), 0, 0);
        left.addView(extra);
        body.addView(left, Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));

        LinearLayout right = Ui.column(context);
        right.setGravity(Gravity.RIGHT);
        TextView wind = Ui.medium(context, weather.windDirectionLabel() + "风 · " + Math.round(weather.windSpeed) + " km/h", 11.5f, Theme.TEXT_SECONDARY);
        wind.setGravity(Gravity.RIGHT);
        right.addView(wind);
        TextView cloud = Ui.text(context, "云量 " + weather.cloudCover + "%", 11f, Theme.TEXT_TERTIARY, Ui.REGULAR);
        cloud.setGravity(Gravity.RIGHT);
        Ui.margins(cloud, 0, Ui.dp(context, 4), 0, 0);
        right.addView(cloud);
        if (weather.precipitationProbability > 0) {
            TextView rain = Ui.text(context, "降水概率 " + weather.precipitationProbability + "%", 11f, Theme.TEXT_TERTIARY, Ui.REGULAR);
            rain.setGravity(Gravity.RIGHT);
            Ui.margins(rain, 0, Ui.dp(context, 4), 0, 0);
            right.addView(rain);
        }
        body.addView(right);
        card.addView(body);
        content.addView(card);
    }

    private void buildNextExam(long now) {
        List<Planner.ExamPair> pairs = Planner.upcomingExams(state.exams(), now, 1);
        if (pairs.isEmpty()) return;
        final Models.Exam exam = pairs.get(0).exam;
        Context context = host;
        LinearLayout card = Ui.column(context);
        card.setLayoutParams(Ui.matchWrap());
        Ui.paddingDp(card, 16, 14, 16, 14);
        Ui.tintedCard(card, 24, Theme.withAlpha(Theme.ACCENT_RED, 0.07f));
        card.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                Dialogs.showExam(host, exam);
            }
        });

        LinearLayout top = Ui.row(context);
        top.setLayoutParams(Ui.matchWrap());
        top.addView(Ui.chip(context, "下一场考试", 10f, Theme.ACCENT_RED, Theme.withAlpha(Theme.ACCENT_RED, 0.14f)));
        TextView count = Ui.bold(context, Dates.examCountdown(pairs.get(0).start, now), 12f, Theme.ACCENT_RED);
        count.setGravity(Gravity.RIGHT);
        top.addView(count, Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        card.addView(top);

        TextView name = Ui.bold(context, exam.name, 16.5f, Theme.TEXT);
        Ui.margins(name, 0, Ui.dp(context, 10), 0, 0);
        card.addView(name);

        StringBuilder meta = new StringBuilder();
        if (!exam.date.isEmpty()) meta.append(exam.date);
        if (!exam.startTime.isEmpty()) {
            meta.append(' ').append(exam.startTime);
            if (!exam.endTime.isEmpty()) meta.append("–").append(exam.endTime);
        }
        if (!exam.room.isEmpty()) meta.append(" · ").append(exam.room);
        if (!exam.seat.isEmpty()) meta.append(" · 座位 ").append(exam.seat);
        TextView metaView = Ui.medium(context, meta.toString(), 12f, Theme.TEXT_SECONDARY);
        Ui.margins(metaView, 0, Ui.dp(context, 6), 0, 0);
        card.addView(metaView);
        content.addView(card);
    }

    private void buildNotices() {
        Context context = host;
        LinearLayout header = Ui.row(context);
        header.setLayoutParams(Ui.matchWrap());
        header.addView(Ui.bold(context, "校园通知", 17f, Theme.TEXT));
        TextView chip = Ui.chip(context, "调课重点", 10f, Theme.ACCENT_RED, Theme.withAlpha(Theme.ACCENT_RED, 0.12f));
        LinearLayout.LayoutParams cp = Ui.wrapWrap();
        cp.leftMargin = Ui.dp(context, 8);
        header.addView(chip, cp);
        header.addView(new View(context), Ui.lp(0, 1, 1f));
        if (state.noticesLoading) {
            TextView loading = Ui.medium(context, "刷新中…", 11.5f, Theme.current.primary);
            header.addView(loading);
        } else {
            TextView refresh = Ui.pillButton(context, "刷新", Theme.withAlpha(Theme.current.primary, 0.12f), Theme.current.primary, 11.5f, new View.OnClickListener() {
                @Override
                public void onClick(View v) {
                    state.refreshNotices(true);
                }
            });
            header.addView(refresh);
        }
        content.addView(header);
        content.addView(Ui.spacer(context, 10));

        if (state.schoolNotices.isEmpty()) {
            LinearLayout empty = Ui.column(context);
            empty.setLayoutParams(Ui.matchWrap());
            Ui.paddingDp(empty, 15, 14, 15, 14);
            Ui.card(empty, 22);
            empty.addView(Ui.medium(context, state.noticesLoading ? "正在读取学校通知…" : "暂时没有读到学校通知", 13.5f, Theme.TEXT));
            TextView tip = Ui.text(context, TextUtils.isEmpty(state.noticesError) ? "来源：广西外国语学院教育教学事务部" : state.noticesError, 11.5f, Theme.TEXT_SECONDARY, Ui.REGULAR);
            Ui.margins(tip, 0, Ui.dp(context, 5), 0, 0);
            empty.addView(tip);
            content.addView(empty);
            return;
        }

        int count = Math.min(5, state.schoolNotices.size());
        for (int i = 0; i < count; i++) {
            final Models.SchoolNotice notice = state.schoolNotices.get(i);
            if (i > 0) content.addView(Ui.spacer(context, 9));
            content.addView(noticeRow(notice));
        }
        TextView source = Ui.text(context, "来源：广西外国语学院教育教学事务部 · 共 " + state.schoolNotices.size() + " 条，点击查看摘要", 10.5f, Theme.TEXT_TERTIARY, Ui.REGULAR);
        Ui.margins(source, Ui.dp(context, 4), Ui.dp(context, 10), 0, 0);
        content.addView(source);
    }

    private View noticeRow(final Models.SchoolNotice notice) {
        Context context = host;
        LinearLayout row = Ui.row(context);
        row.setLayoutParams(Ui.matchWrap());
        row.setGravity(Gravity.TOP);
        Ui.paddingDp(row, 13, 11, 13, 11);
        if (notice.isAdjustment) {
            Ui.tintedCard(row, 20, Theme.withAlpha(Theme.ACCENT_RED, 0.07f));
        } else {
            Ui.card(row, 20);
        }
        row.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                Dialogs.showNotice(host, notice);
            }
        });

        if (notice.isAdjustment) {
            TextView badge = Ui.chip(context, "重点", 10f, 0xFFFFFFFF, Theme.ACCENT_RED);
            LinearLayout.LayoutParams bp = Ui.wrapWrap();
            bp.topMargin = Ui.dp(context, 1);
            row.addView(badge, bp);
        } else {
            TextView dot = Ui.bold(context, "文", 11f, Theme.current.primary);
            dot.setGravity(Gravity.CENTER);
            dot.setBackground(Ui.rounded(context, Theme.withAlpha(Theme.current.primary, 0.10f), 100, 0, 0));
            LinearLayout.LayoutParams dp = Ui.lp(Ui.dp(context, 26), Ui.dp(context, 26));
            dp.topMargin = Ui.dp(context, 1);
            row.addView(dot, dp);
        }

        LinearLayout textCol = Ui.column(context);
        TextView title = Ui.text(context, notice.title, 13.8f, Theme.TEXT, notice.isAdjustment ? Ui.BOLD : Ui.MEDIUM);
        title.setLineSpacing(Ui.dp(context, 2.5f), 1f);
        textCol.addView(title);
        LinearLayout metaRow = Ui.row(context);
        TextView date = Ui.text(context, notice.date, 10.5f, Theme.TEXT_SECONDARY, Ui.REGULAR);
        metaRow.addView(date);
        if (notice.isAdjustment && !notice.adjustments.isEmpty()) {
            Models.NoticeAdjustment first = notice.adjustments.get(0);
            TextView span = Ui.medium(context, " · 涉及 " + first.month + "月" + first.day + "日", 10.5f, Theme.ACCENT_RED);
            metaRow.addView(span);
        }
        Ui.margins(metaRow, 0, Ui.dp(context, 5), 0, 0);
        textCol.addView(metaRow);

        LinearLayout.LayoutParams tp = Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f);
        tp.leftMargin = Ui.dp(context, 10);
        row.addView(textCol, tp);
        row.addView(Ui.medium(context, "›", 16f, Theme.TEXT_TERTIARY));
        return row;
    }

    // MARK: - 天气详情

    private void showWeatherDialog() {
        Models.WeatherSnapshot weather = state.weather;
        if (weather == null) {
            Ui.toast(host, "天气还在加载中");
            return;
        }
        LinearLayout root = Ui.column(host);
        Ui.paddingDp(root, 20, 8, 20, 8);
        root.addView(Ui.heavy(host, weather.temperature + "° · " + weather.label, 26f, Theme.TEXT));
        root.addView(Ui.medium(host, "体感 " + weather.apparent + "° · 今日 " + weather.low + "° ~ " + weather.high + "°", 12.5f, Theme.TEXT_SECONDARY));
        root.addView(Ui.spacer(host, 10));
        String detail = "湿度 " + weather.humidity + "% · 云量 " + weather.cloudCover + "%\n"
                + "风 " + weather.windDirectionLabel() + "风 " + Math.round(weather.windSpeed) + " km/h（阵风 " + Math.round(weather.windGust) + " km/h）\n"
                + "气压 " + Math.round(weather.pressure) + " hPa · 紫外线指数 " + trimNumber(weather.uvIndex) + "\n"
                + "日出 " + weather.sunrise + " · 日落 " + weather.sunset + "\n"
                + "降水概率 " + weather.precipitationProbability + "% · 降水量 " + trimNumber(weather.precipitation) + " mm";
        TextView detailView = Ui.text(host, detail, 12.5f, Theme.TEXT_SECONDARY, Ui.REGULAR);
        detailView.setLineSpacing(Ui.dp(host, 4), 1f);
        root.addView(detailView);
        root.addView(Ui.spacer(host, 12));
        root.addView(Ui.bold(host, "未来 7 天", 14f, Theme.TEXT));
        root.addView(Ui.spacer(host, 6));
        if (state.forecast.isEmpty()) {
            root.addView(Ui.text(host, "暂未获取到逐日预报", 12f, Theme.TEXT_TERTIARY, Ui.REGULAR));
        } else {
            for (int i = 0; i < state.forecast.size(); i++) {
                Models.DailyForecast day = state.forecast.get(i);
                LinearLayout row = Ui.row(host);
                row.setLayoutParams(Ui.matchWrap());
                Ui.paddingDp(row, 0, 5, 0, 5);
                long dayMillis = Dates.parseDayKey(day.dayKey);
                String label = dayMillis > 0 ? Dates.monthDay(dayMillis) + " " + Dates.weekdayShort(dayMillis) : day.dayKey;
                row.addView(Ui.medium(host, label, 12.5f, Theme.TEXT), Ui.lp(Ui.dp(host, 92), ViewGroup.LayoutParams.WRAP_CONTENT));
                row.addView(Ui.text(host, day.label, 12.5f, Theme.TEXT_SECONDARY, Ui.REGULAR), Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
                String rain = day.precipitationProbability >= 30 ? " · " + day.precipitationProbability + "%" : "";
                row.addView(Ui.medium(host, day.low + "°~" + day.high + "°" + rain, 12f, Theme.TEXT_SECONDARY));
                root.addView(row);
            }
        }
        new AlertDialog.Builder(host).setTitle("天气详情").setView(root).setPositiveButton("关闭", null).show();
    }

    private static String trimNumber(double value) {
        if (value == Math.rint(value)) return String.valueOf((long) value);
        return String.format("%.1f", value);
    }

    private static String firstChar(String text) {
        if (text == null || text.isEmpty()) return "广";
        return text.substring(0, 1);
    }
}
