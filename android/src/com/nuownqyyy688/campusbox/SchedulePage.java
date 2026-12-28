package com.nuownqyyy688.campusbox;

import android.content.Context;
import android.graphics.Typeface;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;

import com.nuownqyyy688.campusbox.core.Dates;
import com.nuownqyyy688.campusbox.core.Models;
import com.nuownqyyy688.campusbox.core.Planner;

import java.util.ArrayList;
import java.util.List;

/** 课表页：秋季/春季切换、周次切换、整周一页网格（含内嵌考试块）与考试安排列表。 */
public final class SchedulePage extends LinearLayout implements TabPage {
    private final MainActivity host;
    private final AppState state;
    private final LinearLayout headerBox;
    private final FrameLayout body;
    private int mode = 0; // 0 = 课程表, 1 = 考试安排
    private int displayWeek;
    private String lastTermId = "";

    public SchedulePage(MainActivity host) {
        super(host);
        this.host = host;
        this.state = host.state;
        setOrientation(VERTICAL);
        setClipToPadding(false);
        setPadding(Ui.dp(host, 14), Ui.dp(host, 8), Ui.dp(host, 14), Ui.dp(host, 84));

        headerBox = Ui.column(host);
        addView(headerBox, Ui.matchWrap());

        body = new FrameLayout(host);
        LayoutParams bodyParams = new LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f);
        bodyParams.topMargin = Ui.dp(host, 4);
        addView(body, bodyParams);
        displayWeek = state.currentWeek();
    }

    @Override
    public View getView() {
        return this;
    }

    @Override
    public void refresh() {
        if (!state.selectedTerm.id().equals(lastTermId)) {
            lastTermId = state.selectedTerm.id();
            displayWeek = state.currentWeek();
        }
        rebuildHeader();
        rebuildBody();
    }

    @Override
    public void tick() {
        // 课表不需要每秒刷新
    }

    // MARK: - 头部

    private void rebuildHeader() {
        Context context = host;
        headerBox.removeAllViews();
        Theme.Palette palette = Theme.current;

        LinearLayout top = Ui.row(context);
        top.setLayoutParams(Ui.matchWrap());
        LinearLayout titleCol = Ui.column(context);
        titleCol.addView(Ui.heavy(context, "课表", 23f, Theme.TEXT));
        Models.TimetableSnapshot snapshot = state.currentSnapshot();
        String sub;
        if (snapshot == null) {
            sub = state.selectedTerm.label() + " · 尚未同步";
        } else {
            sub = state.selectedTerm.label() + " · " + Dates.shortDateTime(snapshot.fetchedAt);
        }
        TextView subView = Ui.medium(context, sub, 11f, Theme.TEXT_SECONDARY);
        Ui.margins(subView, 0, Ui.dp(context, 4), 0, 0);
        titleCol.addView(subView);
        top.addView(titleCol, Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));

        final boolean needsLogin = !state.isAuthenticated;
        String label = state.isSyncing ? "同步中…" : (needsLogin ? "登录同步" : "同步");
        TextView sync = Ui.pillButton(context, label, palette.primary, 0xFFFFFFFF, 12.5f, new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                if (needsLogin) {
                    Dialogs.showLogin(host);
                } else if (!state.isSyncing) {
                    state.refreshTimetable(false);
                }
            }
        });
        if (state.isSyncing) sync.setAlpha(0.6f);
        top.addView(sync);
        headerBox.addView(top);

        if (state.syncError != null && !state.syncError.isEmpty()) {
            TextView error = Ui.medium(context, state.syncError, 11.5f, Theme.ACCENT_RED);
            Ui.margins(error, 0, Ui.dp(context, 6), 0, 0);
            headerBox.addView(error);
        }
        headerBox.addView(Ui.spacer(context, 10));

        // 模式切换：课程表 / 考试安排
        SegmentedView modeSwitch = new SegmentedView(context, new String[]{"课程表", "考试安排"}, mode, palette.primary, true,
                new SegmentedView.OnSelect() {
                    @Override
                    public void onSelect(int index) {
                        mode = index;
                        refresh();
                    }
                });
        headerBox.addView(modeSwitch, Ui.matchWrap());
        headerBox.addView(Ui.spacer(context, 9));

        if (mode == 0) {
            // 学期切换 + 周次导航
            List<Models.TermKey> options = state.termOptions();
            int selectedTerm = 0;
            for (int i = 0; i < options.size(); i++) {
                if (options.get(i).id().equals(state.selectedTerm.id())) selectedTerm = i;
            }
            String[] termLabels = new String[options.size()];
            for (int i = 0; i < options.size(); i++) termLabels[i] = options.get(i).shortName();
            SegmentedView termSwitch = new SegmentedView(context, termLabels, selectedTerm, palette.primary, false,
                    new SegmentedView.OnSelect() {
                        @Override
                        public void onSelect(int index) {
                            List<Models.TermKey> opts = state.termOptions();
                            if (index >= 0 && index < opts.size()) state.selectTerm(opts.get(index));
                        }
                    });
            LinearLayout.LayoutParams tp = Ui.lp(Ui.dp(context, 116), ViewGroup.LayoutParams.WRAP_CONTENT);
            headerBox.addView(termSwitch, tp);
        }
    }

    private TextView navButton(String label, View.OnClickListener listener) {
        TextView view = Ui.medium(host, label, 16f, Theme.TEXT);
        view.setGravity(Gravity.CENTER);
        view.setBackground(Ui.rounded(host, 0xFFFFFFFF, 12, 0x1A000000, 1f));
        view.setClickable(true);
        view.setOnClickListener(listener);
        view.setLayoutParams(Ui.lp(Ui.dp(host, 38), Ui.dp(host, 38)));
        return view;
    }

    // MARK: - 主体

    private void rebuildBody() {
        body.removeAllViews();
        if (mode == 1) {
            buildExamList();
        } else {
            buildWeekGrid();
        }
    }

    private void buildWeekGrid() {
        Context context = host;
        LinearLayout column = Ui.column(context);
        column.setLayoutParams(Ui.matchWrap());

        Models.TimetableSnapshot snapshot = state.currentSnapshot();
        long start = state.selectedStartDate();
        int currentWeek = state.currentWeek();

        // 周次导航行（重排进主体上方以保持可读）
        LinearLayout navRow = Ui.row(context);
        navRow.setLayoutParams(Ui.matchWrap());
        final int week = displayWeek;
        navRow.addView(Ui.bold(context, "第 " + week + " 周", 16f, Theme.TEXT));
        if (week == currentWeek) {
            TextView nowChip = Ui.chip(context, "本周", 10f, Theme.current.primary, Theme.withAlpha(Theme.current.primary, 0.12f));
            LinearLayout.LayoutParams cp = Ui.wrapWrap();
            cp.leftMargin = Ui.dp(context, 8);
            navRow.addView(nowChip, cp);
        } else {
            TextView back = Ui.pillButton(context, "回到本周", Theme.withAlpha(Theme.current.primary, 0.12f), Theme.current.primary, 11f, new View.OnClickListener() {
                @Override
                public void onClick(View v) {
                    displayWeek = state.currentWeek();
                    refresh();
                }
            });
            LinearLayout.LayoutParams bp = Ui.wrapWrap();
            bp.leftMargin = Ui.dp(context, 8);
            navRow.addView(back, bp);
        }
        navRow.addView(new View(context), Ui.lp(0, 1, 1f));
        if (week > 1) {
            TextView prev = navButton("‹", new View.OnClickListener() {
                @Override
                public void onClick(View v) {
                    if (displayWeek > 1) {
                        displayWeek--;
                        refresh();
                    }
                }
            });
            navRow.addView(prev);
        }
        TextView next = navButton("›", new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                displayWeek++;
                refresh();
            }
        });
        LinearLayout.LayoutParams np = Ui.wrapWrap();
        np.leftMargin = Ui.dp(context, 8);
        navRow.addView(next, np);
        Ui.margins(navRow, 0, Ui.dp(context, 2), 0, Ui.dp(context, 8));
        column.addView(navRow);

        if (snapshot == null) {
            LinearLayout card = Ui.column(context);
            card.setLayoutParams(Ui.matchWrap());
            Ui.paddingDp(card, 16, 16, 16, 16);
            Ui.card(card, 24);
            card.addView(Ui.bold(context, state.isAuthenticated ? "还没有同步这学期的课表" : "登录教务后同步课表", 16f, Theme.TEXT));
            card.addView(Ui.spacer(context, 6));
            card.addView(Ui.text(context, "支持秋季 / 春季学期切换，课表、考试会按学期分别缓存；没有网络时也能查看已同步的内容。", 12.5f, Theme.TEXT_SECONDARY, Ui.REGULAR));
            card.addView(Ui.spacer(context, 12));
            card.addView(Ui.pillButton(context, state.isAuthenticated ? "立即同步" : "登录教务系统", Theme.current.primary, 0xFFFFFFFF, 13f, new View.OnClickListener() {
                @Override
                public void onClick(View v) {
                    if (!state.isAuthenticated) {
                        Dialogs.showLogin(host);
                    } else if (!state.isSyncing) {
                        state.refreshTimetable(false);
                    }
                }
            }));
            column.addView(card);
            ScrollView wrapper = new ScrollView(context);
            wrapper.setVerticalScrollBarEnabled(false);
            wrapper.addView(column);
            body.addView(wrapper, new FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));
            return;
        }

        long weekStart = Dates.addDays(Dates.weekStart(start), (week - 1) * 7);
        long[] days = new long[7];
        for (int i = 0; i < 7; i++) days[i] = Dates.addDays(weekStart, i);
        List<Models.Course> weekCourses = new ArrayList<Models.Course>();
        for (int weekday = 1; weekday <= 7; weekday++) {
            weekCourses.addAll(Planner.coursesOn(state.courses(), weekday, week));
        }
        List<Planner.ExamPlacement> placements = Planner.examPlacementsForWeek(state.exams(), state.slots(), start, week);

        LinearLayout gridCard = Ui.column(context);
        gridCard.setLayoutParams(Ui.matchWrap());
        Ui.paddingDp(gridCard, 4, 8, 4, 4);
        Ui.card(gridCard, 22);

        ScheduleGridView grid = new ScheduleGridView(context);
        grid.setData(weekCourses, placements, state.slots(), days, Dates.startOfDay(Dates.now()));
        grid.setListener(new ScheduleGridView.OnBlockTap() {
            @Override
            public void onCourseTap(Models.Course course) {
                Dialogs.showCourse(host, course, state.slots());
            }

            @Override
            public void onExamTap(Models.Exam exam) {
                Dialogs.showExam(host, exam);
            }
        });
        gridCard.addView(grid, Ui.matchWrap());
        column.addView(gridCard);

        int examCount = placements.size();
        TextView legend = Ui.text(context, "课程 " + weekCourses.size() + " 门" + (examCount > 0 ? " · 本周考试 " + examCount + " 场（红色块）" : " · 点击课程块查看详情"),
                10.5f, Theme.TEXT_TERTIARY, Ui.REGULAR);
        Ui.margins(legend, Ui.dp(context, 4), Ui.dp(context, 8), 0, 0);
        column.addView(legend);

        ScrollView wrapper = new ScrollView(context);
        wrapper.setVerticalScrollBarEnabled(false);
        wrapper.setClipToPadding(false);
        wrapper.addView(column, new ViewGroup.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT));
        body.addView(wrapper, new FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));
    }

    private void buildExamList() {
        Context context = host;
        List<Models.Exam> exams = state.exams();
        ScrollView wrapper = new ScrollView(context);
        wrapper.setVerticalScrollBarEnabled(false);
        wrapper.setClipToPadding(false);
        LinearLayout column = Ui.column(context);
        column.setLayoutParams(Ui.matchWrap());
        Ui.paddingDp(column, 0, 4, 0, 8);

        if (exams.isEmpty()) {
            LinearLayout card = Ui.column(context);
            card.setLayoutParams(Ui.matchWrap());
            Ui.paddingDp(card, 16, 16, 16, 16);
            Ui.card(card, 24);
            card.addView(Ui.bold(context, "暂无考试安排", 15.5f, Theme.TEXT));
            card.addView(Ui.spacer(context, 6));
            card.addView(Ui.text(context, state.currentSnapshot() == null ? "同步课表后，考试也会一并拉取并排进课表。"
                    : "这学期教务系统里还没有发布考试，发布后同步即可看到。", 12.5f, Theme.TEXT_SECONDARY, Ui.REGULAR));
            column.addView(card);
        } else {
            long now = Dates.now();
            for (int i = 0; i < exams.size(); i++) {
                final Models.Exam exam = exams.get(i);
                if (i > 0) column.addView(Ui.spacer(context, 9));
                column.addView(examCard(exam, now));
            }
            column.addView(Ui.spacer(context, 8));
            TextView note = Ui.text(context, "已同步 " + exams.size() + " 场考试；考试同时会排在「课程表」对应日期与节次的格子里。", 10.5f, Theme.TEXT_TERTIARY, Ui.REGULAR);
            Ui.margins(note, Ui.dp(context, 4), 0, 0, 0);
            column.addView(note);
        }
        wrapper.addView(column);
        body.addView(wrapper, new FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));
    }

    private View examCard(final Models.Exam exam, long now) {
        Context context = host;
        LinearLayout card = Ui.row(context);
        card.setLayoutParams(Ui.matchWrap());
        card.setGravity(Gravity.TOP);
        Ui.paddingDp(card, 14, 13, 14, 13);
        Ui.tintedCard(card, 22, Theme.withAlpha(Theme.ACCENT_RED, 0.065f));
        card.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                Dialogs.showExam(host, exam);
            }
        });

        LinearLayout dateCol = Ui.column(context);
        dateCol.setGravity(Gravity.CENTER_HORIZONTAL);
        long dayMillis = Dates.parseDayKey(exam.date);
        String monthDay = dayMillis > 0 ? Dates.monthDay(dayMillis) : "待定";
        dateCol.addView(Ui.heavy(context, monthDay, 14.5f, Theme.ACCENT_RED));
        String wd = dayMillis > 0 ? Dates.weekdayShort(dayMillis) : "";
        TextView wdView = Ui.medium(context, wd, 10.5f, Theme.ACCENT_RED);
        Ui.margins(wdView, 0, Ui.dp(context, 3), 0, 0);
        dateCol.addView(wdView);
        card.addView(dateCol, Ui.lp(Ui.dp(context, 54), ViewGroup.LayoutParams.WRAP_CONTENT));

        LinearLayout info = Ui.column(context);
        info.addView(Ui.bold(context, exam.name, 15f, Theme.TEXT));
        if (!exam.examName.isEmpty() && !exam.examName.equals(exam.name)) {
            info.addView(Ui.text(context, exam.examName, 11.5f, Theme.TEXT_SECONDARY, Ui.REGULAR));
        }
        StringBuilder meta = new StringBuilder();
        if (!exam.startTime.isEmpty()) {
            meta.append(exam.startTime);
            if (!exam.endTime.isEmpty()) meta.append("–").append(exam.endTime);
        }
        if (!exam.room.isEmpty()) meta.append(meta.length() > 0 ? " · " : "").append(exam.room);
        if (!exam.seat.isEmpty()) meta.append(" · 座位 ").append(exam.seat);
        if (meta.length() > 0) {
            TextView metaView = Ui.medium(context, meta.toString(), 12f, Theme.TEXT_SECONDARY);
            Ui.margins(metaView, 0, Ui.dp(context, 5), 0, 0);
            info.addView(metaView);
        }
        LinearLayout.LayoutParams ip = Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f);
        ip.leftMargin = Ui.dp(context, 10);
        card.addView(info, ip);

        long examAt = Planner.examDateTime(exam);
        if (examAt > 0) {
            TextView countdown = Ui.bold(context, Dates.examCountdown(examAt, now), 11.5f, Theme.ACCENT_RED);
            card.addView(countdown);
        }
        return card;
    }
}
