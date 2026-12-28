package com.nuownqyyy688.campusbox;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.Context;
import android.content.DialogInterface;
import android.graphics.BitmapFactory;
import android.text.Editable;
import android.text.InputType;
import android.text.TextUtils;
import android.text.TextWatcher;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.widget.EditText;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.ScrollView;
import android.widget.TextView;

import com.nuownqyyy688.campusbox.core.Dates;
import com.nuownqyyy688.campusbox.core.ElectricityClient;
import com.nuownqyyy688.campusbox.core.Models;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** 统一管理各类弹窗：登录、课程详情、考试详情、通知摘要、成绩单、选择电表。 */
public final class Dialogs {
    private Dialogs() {}

    public static void showCourse(Activity activity, Models.Course course, List<Models.TimeSlot> slots) {
        StringBuilder sb = new StringBuilder();
        if (!course.teacher.isEmpty()) sb.append("教师：").append(course.teacher).append('\n');
        String start = Models.TimeSlot.find(slots, course.startSection).start;
        String end = Models.TimeSlot.find(slots, course.endSection).end;
        sb.append("时间：").append(Dates.weekdayShort(course.weekday)).append(" 第 ").append(course.startSection)
                .append("–").append(course.endSection).append(" 节");
        if (!start.isEmpty() || !end.isEmpty()) sb.append("（").append(start).append("–").append(end).append("）");
        sb.append('\n');
        sb.append("地点：").append(course.room.isEmpty() ? "地点待定" : course.room);
        if (!course.campus.isEmpty()) sb.append(" · ").append(course.campus);
        sb.append('\n');
        sb.append("周次：").append(!course.rawWeeks.isEmpty() ? course.rawWeeks
                : (course.weeks.isEmpty() ? "全学期" : "第 " + course.weeks.get(0) + "–" + course.weeks.get(course.weeks.size() - 1) + " 周"));
        if (course.credit > 0) sb.append('\n').append("学分：").append(course.credit);
        if (!course.type.isEmpty()) sb.append('\n').append("性质：").append(course.type);
        if (!course.teachingClass.isEmpty()) sb.append('\n').append("教学班：").append(course.teachingClass);
        if (!course.code.isEmpty()) sb.append('\n').append("课程代码：").append(course.code);
        new AlertDialog.Builder(activity)
                .setTitle(course.name)
                .setMessage(sb.toString())
                .setPositiveButton("知道了", null)
                .show();
    }

    public static void showExam(Activity activity, Models.Exam exam) {
        StringBuilder sb = new StringBuilder();
        if (!exam.examName.isEmpty()) sb.append("考试名称：").append(exam.examName).append('\n');
        sb.append("日期：").append(exam.date.isEmpty() ? "待定" : exam.date);
        if (!exam.startTime.isEmpty()) {
            sb.append(" ").append(exam.startTime);
            if (!exam.endTime.isEmpty()) sb.append("–").append(exam.endTime);
        }
        sb.append('\n');
        sb.append("考场：").append(exam.room.isEmpty() ? "考场待定" : exam.room);
        if (!exam.campus.isEmpty()) sb.append(" · ").append(exam.campus);
        sb.append('\n');
        if (!exam.seat.isEmpty()) sb.append("座位：").append(exam.seat).append('\n');
        if (!exam.format.isEmpty()) sb.append("形式：").append(exam.format).append('\n');
        if (!exam.teacher.isEmpty()) sb.append("教师：").append(exam.teacher).append('\n');
        if (!exam.note.isEmpty()) sb.append("备注：").append(exam.note).append('\n');
        new AlertDialog.Builder(activity)
                .setTitle(exam.name)
                .setMessage(sb.toString().trim())
                .setPositiveButton("知道了", null)
                .show();
    }

    public static void showNotice(Activity activity, final Models.SchoolNotice notice) {
        StringBuilder sb = new StringBuilder();
        sb.append("发布日期：").append(notice.date).append('\n');
        if (notice.isAdjustment) sb.append("类型：调课 / 停课相关（重点）\n");
        if (!notice.summary.isEmpty()) sb.append('\n').append(notice.summary);
        new AlertDialog.Builder(activity)
                .setTitle(notice.title)
                .setMessage(sb.toString())
                .setPositiveButton("打开原文", new DialogInterface.OnClickListener() {
                    @Override
                    public void onClick(DialogInterface dialog, int which) {
                        Ui.openUrl(activity, notice.url);
                    }
                })
                .setNegativeButton("关闭", null)
                .show();
    }

    public static void showInfo(Activity activity, String title, String message) {
        new AlertDialog.Builder(activity).setTitle(title).setMessage(message).setPositiveButton("知道了", null).show();
    }

    // MARK: - 登录教务

    public static void showLogin(final MainActivity host) {
        final AppState state = host.state;
        final Activity activity = host;
        Context context = host;

        LinearLayout root = Ui.column(context);
        Ui.paddingDp(root, 22, 10, 22, 4);

        TextView tip = Ui.text(context, "使用学校统一认证账号，只读同步课表、考试与成绩。密码只用于本次登录，不会保存在手机里。", 11.5f, Theme.TEXT_SECONDARY, Ui.REGULAR);
        tip.setLineSpacing(Ui.dp(context, 3), 1f);
        root.addView(tip);

        final EditText account = new EditText(context);
        account.setHint("学号");
        account.setInputType(InputType.TYPE_CLASS_TEXT);
        Ui.input(account, 12);
        Ui.margins(account, 0, Ui.dp(context, 12), 0, 0);
        root.addView(account);

        final EditText password = new EditText(context);
        password.setHint("统一认证密码");
        password.setInputType(InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_VARIATION_PASSWORD);
        Ui.input(password, 12);
        Ui.margins(password, 0, Ui.dp(context, 9), 0, 0);
        root.addView(password);

        LinearLayout captchaRow = Ui.row(context);
        captchaRow.setLayoutParams(Ui.matchWrap());
        Ui.margins(captchaRow, 0, Ui.dp(context, 9), 0, 0);
        final EditText captcha = new EditText(context);
        captcha.setHint("验证码");
        captcha.setInputType(InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_FLAG_NO_SUGGESTIONS | InputType.TYPE_TEXT_FLAG_CAP_CHARACTERS);
        Ui.input(captcha, 12);
        captchaRow.addView(captcha, Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));

        final ImageView captchaImage = new ImageView(context);
        captchaImage.setScaleType(ImageView.ScaleType.FIT_XY);
        captchaImage.setBackground(Ui.rounded(context, 0xFFF1F4FA, 10, 0x22000000, 0.8f));
        captchaImage.setPadding(Ui.dp(context, 4), Ui.dp(context, 4), Ui.dp(context, 4), Ui.dp(context, 4));
        captchaImage.setContentDescription("验证码图片，点击更换");
        Ui.margins(captchaImage, Ui.dp(context, 8), 0, 0, 0);
        captchaRow.addView(captchaImage, Ui.lp(Ui.dp(context, 104), Ui.dp(context, 42)));
        root.addView(captchaRow);

        final TextView captchaHint = Ui.text(context, "看不清？点图片换一张", 10.5f, Theme.TEXT_TERTIARY, Ui.REGULAR);
        Ui.margins(captchaHint, 0, Ui.dp(context, 5), 0, 0);
        root.addView(captchaHint);

        final TextView error = Ui.medium(context, "", 12f, Theme.ACCENT_RED);
        error.setVisibility(View.GONE);
        Ui.margins(error, 0, Ui.dp(context, 8), 0, 0);
        root.addView(error);

        final LinearLayout loadingRow = Ui.row(context);
        loadingRow.setVisibility(View.GONE);
        Ui.margins(loadingRow, 0, Ui.dp(context, 10), 0, 0);
        ProgressBar progress = new ProgressBar(context);
        progress.setIndeterminate(true);
        loadingRow.addView(progress, Ui.lp(Ui.dp(context, 22), Ui.dp(context, 22)));
        TextView loadingText = Ui.medium(context, " 正在登录教务并同步课表…", 12f, Theme.TEXT_SECONDARY);
        loadingRow.addView(loadingText);
        root.addView(loadingRow);

        final AlertDialog dialog = new AlertDialog.Builder(context)
                .setTitle("登录教务系统")
                .setView(root)
                .setPositiveButton("登录", null)
                .setNegativeButton("取消", null)
                .create();
        dialog.setOnShowListener(new DialogInterface.OnShowListener() {
            @Override
            public void onShow(DialogInterface d) {
                dialog.getButton(AlertDialog.BUTTON_POSITIVE).setOnClickListener(new View.OnClickListener() {
                    @Override
                    public void onClick(View v) {
                        final String user = account.getText().toString().trim();
                        final String pass = password.getText().toString();
                        final String code = captcha.getText().toString().trim();
                        if (user.isEmpty() || pass.isEmpty() || code.isEmpty()) {
                            error.setText("请填写学号、密码和验证码");
                            error.setVisibility(View.VISIBLE);
                            return;
                        }
                        error.setVisibility(View.GONE);
                        loadingRow.setVisibility(View.VISIBLE);
                        dialog.getButton(AlertDialog.BUTTON_POSITIVE).setEnabled(false);
                        captchaImage.setEnabled(false);
                        state.loginAndSync(user, pass, code, new AppState.LoginCallback() {
                            @Override
                            public void onLoginResult(boolean success, String message, boolean captchaError) {
                                if (dialog.isShowing()) {
                                    loadingRow.setVisibility(View.GONE);
                                    dialog.getButton(AlertDialog.BUTTON_POSITIVE).setEnabled(true);
                                    captchaImage.setEnabled(true);
                                }
                                if (success) {
                                    Ui.toast(host, message);
                                    if (dialog.isShowing()) dialog.dismiss();
                                    host.onLoginSuccess();
                                } else {
                                    error.setText(message);
                                    error.setVisibility(View.VISIBLE);
                                    if (captchaError) {
                                        captcha.setText("");
                                        loadCaptchaInto(host, captchaImage, error);
                                    }
                                }
                            }
                        });
                    }
                });
            }
        });
        dialog.show();

        captchaImage.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                captcha.setText("");
                loadCaptchaInto(host, captchaImage, error);
            }
        });
        loadCaptchaInto(host, captchaImage, error);
    }

    private static void loadCaptchaInto(MainActivity host, final ImageView imageView, final TextView error) {
        imageView.setImageDrawable(null);
        imageView.setAlpha(0.35f);
        host.state.fetchCaptcha(new AppState.BytesCallback() {
            @Override
            public void onBytes(byte[] data, String message) {
                imageView.setAlpha(1f);
                if (data == null) {
                    if (error != null) {
                        error.setText(TextUtils.isEmpty(message) ? "验证码加载失败，点图片重试" : message);
                        error.setVisibility(View.VISIBLE);
                    }
                    return;
                }
                imageView.setImageBitmap(BitmapFactory.decodeByteArray(data, 0, data.length));
            }
        });
    }

    // MARK: - 成绩单

    public static void showGrades(final MainActivity host) {
        final AppState state = host.state;
        Context context = host;
        LinearLayout content = Ui.column(context);
        Ui.paddingDp(content, 20, 8, 20, 8);

        if (!state.isAuthenticated && state.grades.isEmpty()) {
            content.addView(Ui.text(context, "登录教务后即可查询成绩。", 13f, Theme.TEXT_SECONDARY, Ui.REGULAR));
        } else if (state.grades.isEmpty()) {
            content.addView(Ui.text(context, state.gradeLoading ? "正在读取成绩…" : (state.gradeError.isEmpty() ? "暂时没有读到成绩" : state.gradeError),
                    13f, Theme.TEXT_SECONDARY, Ui.REGULAR));
        } else {
            double weighted = 0;
            double weight = 0;
            double credits = 0;
            for (Models.GradeRecord record : state.grades) {
                double numeric = record.numericScore();
                if (!Double.isNaN(numeric)) {
                    double credit = record.credit > 0 ? record.credit : 1;
                    weighted += numeric * credit;
                    weight += credit;
                }
                if (!record.isFailed()) credits += record.credit;
            }
            String summary = "共 " + state.grades.size() + " 门 · 已修学分 " + trimNumber(credits);
            if (weight > 0) summary += " · 加权平均 " + String.format("%.2f", weighted / weight);
            content.addView(Ui.medium(context, summary, 12.5f, Theme.current.primary));

            // 按学期分组
            Map<String, List<Models.GradeRecord>> groups = new LinkedHashMap<String, List<Models.GradeRecord>>();
            for (Models.GradeRecord record : state.grades) {
                List<Models.GradeRecord> list = groups.get(record.termLabel());
                if (list == null) {
                    list = new ArrayList<Models.GradeRecord>();
                    groups.put(record.termLabel(), list);
                }
                list.add(record);
            }
            for (Map.Entry<String, List<Models.GradeRecord>> group : groups.entrySet()) {
                TextView header = Ui.bold(context, group.getKey(), 12.5f, Theme.TEXT_SECONDARY);
                Ui.margins(header, 0, Ui.dp(context, 14), 0, Ui.dp(context, 4));
                content.addView(header);
                for (Models.GradeRecord record : group.getValue()) {
                    LinearLayout row = Ui.row(context);
                    row.setLayoutParams(Ui.matchWrap());
                    Ui.paddingDp(row, 0, 6, 0, 6);
                    LinearLayout left = Ui.column(context);
                    left.addView(Ui.medium(context, record.course, 13.5f, Theme.TEXT));
                    String meta = "";
                    if (record.credit > 0) meta += "学分 " + trimNumber(record.credit);
                    if (!record.gpa.isEmpty()) meta += (meta.isEmpty() ? "" : " · ") + "绩点 " + record.gpa;
                    if (!record.teacher.isEmpty()) meta += (meta.isEmpty() ? "" : " · ") + record.teacher;
                    if (!meta.isEmpty()) {
                        TextView metaView = Ui.text(context, meta, 10.5f, Theme.TEXT_TERTIARY, Ui.REGULAR);
                        Ui.margins(metaView, 0, Ui.dp(context, 2), 0, 0);
                        left.addView(metaView);
                    }
                    row.addView(left, Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
                    TextView score = Ui.heavy(context, record.score, 15f, record.isFailed() ? Theme.ACCENT_RED : Theme.SUCCESS);
                    score.setGravity(Gravity.RIGHT);
                    row.addView(score);
                    content.addView(row);
                }
            }
        }

        ScrollView scrollView = new ScrollView(context);
        scrollView.addView(content);
        new AlertDialog.Builder(context)
                .setTitle("成绩单")
                .setView(scrollView)
                .setPositiveButton("关闭", null)
                .setNeutralButton("刷新", new DialogInterface.OnClickListener() {
                    @Override
                    public void onClick(DialogInterface dialog, int which) {
                        state.refreshGrades();
                        Ui.toast(host, "正在刷新成绩…");
                    }
                })
                .show();
    }

    // MARK: - 选择电表（校区 → 楼栋 / 园区 → 房间 → 电表）

    /** 电费「选择电表」：弹出与缴费中心同级的电表树，可逐级点选，也可在当前层按关键词筛选。 */
    public static void showMeterPicker(final MainActivity host) {
        new MeterPicker(host).show();
    }

    private static final class MeterPicker {
        private final MainActivity host;
        private final Context context;
        private final AppState state;
        private final List<ElectricityClient.Node> stack = new ArrayList<ElectricityClient.Node>();
        private final List<ElectricityClient.Node> tree = new ArrayList<ElectricityClient.Node>();
        private final LinearLayout list;
        private final TextView pathView;
        private final TextView back;
        private final EditText filter;
        private final TextView hint;
        private AlertDialog dialog;
        private boolean loading = true;
        private String error = "";

        MeterPicker(MainActivity host) {
            this.host = host;
            this.context = host;
            this.state = host.state;

            list = Ui.column(context);
            Ui.paddingDp(list, 0, 2, 0, 8);

            back = Ui.pillButton(context, "‹ 上一级", Theme.withAlpha(Theme.current.primary, 0.13f), Theme.current.primary, 12f,
                    new View.OnClickListener() {
                        @Override
                        public void onClick(View v) {
                            Haptics.tick(context);
                            goUp();
                        }
                    });
            back.setVisibility(View.GONE);

            pathView = Ui.medium(context, "", 11.5f, Theme.TEXT_SECONDARY);
            pathView.setSingleLine(true);
            pathView.setEllipsize(TextUtils.TruncateAt.START);
            pathView.setVisibility(View.GONE);

            filter = new EditText(context);
            filter.setHint("输入房间号或楼栋筛选，如 328");
            filter.setInputType(InputType.TYPE_CLASS_TEXT);
            Ui.input(filter, 12);
            filter.addTextChangedListener(new TextWatcher() {
                @Override
                public void beforeTextChanged(CharSequence s, int start, int count, int after) {
                }

                @Override
                public void onTextChanged(CharSequence s, int start, int before, int count) {
                }

                @Override
                public void afterTextChanged(Editable s) {
                    render();
                }
            });

            hint = Ui.medium(context, "", 12f, Theme.TEXT_SECONDARY);
            hint.setLineSpacing(Ui.dp(context, 2), 1f);
            hint.setVisibility(View.GONE);
        }

        void show() {
            LinearLayout root = Ui.column(context);
            Ui.paddingDp(root, 20, 8, 20, 2);

            LinearLayout navRow = Ui.row(context);
            navRow.setLayoutParams(Ui.matchWrap());
            navRow.setGravity(Gravity.CENTER_VERTICAL);
            navRow.addView(back);
            LinearLayout.LayoutParams pathParams = Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f);
            pathParams.leftMargin = Ui.dp(context, 8);
            navRow.addView(pathView, pathParams);
            root.addView(navRow);

            LinearLayout.LayoutParams filterParams = Ui.matchWrap();
            filterParams.topMargin = Ui.dp(context, 8);
            root.addView(filter, filterParams);

            LinearLayout.LayoutParams hintParams = Ui.matchWrap();
            hintParams.topMargin = Ui.dp(context, 8);
            hintParams.bottomMargin = Ui.dp(context, 4);
            root.addView(hint, hintParams);

            ScrollView scroll = new ScrollView(context);
            scroll.addView(list, new ScrollView.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT));
            int screenHeight = context.getResources().getDisplayMetrics().heightPixels;
            int listHeight = Math.min(Ui.dp(context, 380), (int) (screenHeight * 0.48f));
            LinearLayout.LayoutParams listParams = Ui.lp(ViewGroup.LayoutParams.MATCH_PARENT, listHeight);
            listParams.topMargin = Ui.dp(context, 2);
            root.addView(scroll, listParams);

            dialog = new AlertDialog.Builder(context)
                    .setTitle("请选择电表")
                    .setView(root)
                    .setNegativeButton("关闭", null)
                    .create();
            dialog.show();
            load();
        }

        private void load() {
            loading = true;
            error = "";
            render();
            state.loadElectricityTree(new AppState.ElectricityTreeCallback() {
                @Override
                public void onTree(List<ElectricityClient.Node> nodes, String message) {
                    loading = false;
                    if (nodes == null || nodes.isEmpty()) {
                        error = TextUtils.isEmpty(message) ? "暂时没有读到电表列表" : message;
                    } else {
                        tree.clear();
                        tree.addAll(nodes);
                    }
                    render();
                }
            });
        }

        private void goUp() {
            if (stack.isEmpty()) return;
            stack.remove(stack.size() - 1);
            if (!filter.getText().toString().isEmpty()) {
                filter.setText(""); // 触发 afterTextChanged -> render()
            } else {
                render();
            }
        }

        private void render() {
            List<ElectricityClient.Node> level = stack.isEmpty() ? tree : stack.get(stack.size() - 1).children;
            boolean rootLevel = stack.isEmpty();
            back.setVisibility(rootLevel ? View.GONE : View.VISIBLE);
            pathView.setVisibility(rootLevel ? View.GONE : View.VISIBLE);
            if (!rootLevel) {
                StringBuilder sb = new StringBuilder();
                for (int i = 0; i < stack.size(); i++) {
                    if (i > 0) sb.append(" / ");
                    sb.append(stack.get(i).name);
                }
                pathView.setText(sb.toString());
            }

            list.removeAllViews();
            if (loading) {
                hint.setText("正在加载校区与楼栋…");
                hint.setVisibility(View.VISIBLE);
                return;
            }
            if (tree.isEmpty()) {
                hint.setText(TextUtils.isEmpty(error) ? "暂时没有读到电表列表" : error);
                hint.setVisibility(View.VISIBLE);
                return;
            }

            final String keyword = filter.getText().toString();
            List<ElectricityClient.Node> nodes = ElectricityClient.filter(level, keyword);
            if (nodes.isEmpty()) {
                hint.setText("「" + keyword.trim() + "」在当前目录没有找到，试试上一级或换个关键词");
                hint.setVisibility(View.VISIBLE);
                return;
            }
            hint.setVisibility(View.GONE);

            final Theme.Palette palette = Theme.current;
            for (int i = 0; i < nodes.size(); i++) {
                final ElectricityClient.Node node = nodes.get(i);
                LinearLayout row = Ui.row(context);
                row.setLayoutParams(Ui.matchWrap());
                row.setGravity(Gravity.CENTER_VERTICAL);
                Ui.paddingDp(row, 11, 10, 11, 10);
                row.setBackground(Ui.rounded(context, node.isMeter ? Theme.withAlpha(0xFFF5A623, 0.10f) : 0x0F000000, 14, 0, 0));

                LinearLayout col = Ui.column(context);
                TextView title = Ui.medium(context, node.name.isEmpty() ? node.value : node.name, 14f, Theme.TEXT);
                title.setSingleLine(true);
                title.setEllipsize(TextUtils.TruncateAt.END);
                col.addView(title);
                TextView meta;
                if (node.isMeter) {
                    meta = Ui.text(context, node.path, 10.8f, Theme.TEXT_SECONDARY, Ui.REGULAR);
                } else {
                    meta = Ui.text(context, countMeters(node) + " 个电表", 10.8f, Theme.TEXT_TERTIARY, Ui.REGULAR);
                }
                meta.setSingleLine(true);
                meta.setEllipsize(TextUtils.TruncateAt.MIDDLE);
                Ui.margins(meta, 0, Ui.dp(context, 2), 0, 0);
                col.addView(meta);
                row.addView(col, Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));

                TextView indicator = Ui.medium(context, node.isMeter ? "查询" : "›", 13f, node.isMeter ? 0xFFF5A623 : Theme.TEXT_TERTIARY);
                LinearLayout.LayoutParams indicatorParams = Ui.wrapWrap();
                indicatorParams.leftMargin = Ui.dp(context, 8);
                row.addView(indicator, indicatorParams);

                row.setClickable(true);
                row.setOnClickListener(new View.OnClickListener() {
                    @Override
                    public void onClick(View v) {
                        Haptics.tick(context);
                        if (node.isMeter) {
                            ElectricityClient.Meter meter = ElectricityClient.toMeter(node);
                            if (dialog != null && dialog.isShowing()) dialog.dismiss();
                            state.selectElectricityMeter(meter);
                        } else {
                            boolean keepKeyword = !ElectricityClient.filter(node.children, filter.getText().toString()).isEmpty();
                            stack.add(node);
                            if (!keepKeyword) {
                                filter.setText(""); // 关键词只命中了这一级名称，进入下一级时清空，避免空列表
                            } else {
                                render();
                            }
                        }
                    }
                });
                LinearLayout.LayoutParams rowParams = Ui.matchWrap();
                rowParams.topMargin = Ui.dp(context, i == 0 ? 0 : 6);
                list.addView(row, rowParams);
            }
        }

        private static int countMeters(ElectricityClient.Node node) {
            if (node.isMeter) return 1;
            int total = 0;
            for (int i = 0; i < node.children.size(); i++) {
                total += countMeters(node.children.get(i));
            }
            return total;
        }
    }

    private static String trimNumber(double value) {
        if (value == Math.rint(value)) return String.valueOf((long) value);
        return String.format("%.1f", value);
    }
}
