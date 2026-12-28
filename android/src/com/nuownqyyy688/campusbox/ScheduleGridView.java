package com.nuownqyyy688.campusbox;

import android.content.Context;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.RectF;
import android.view.MotionEvent;
import android.view.View;

import com.nuownqyyy688.campusbox.core.Dates;
import com.nuownqyyy688.campusbox.core.Models;
import com.nuownqyyy688.campusbox.core.Planner;

import java.util.ArrayList;
import java.util.List;

/** 整周一页的课表网格：周一至周日 × 12 节，课程块按节次排布，考试以红色「考试」块直接排在对应格子。 */
public final class ScheduleGridView extends View {
    public interface OnBlockTap {
        void onCourseTap(Models.Course course);
        void onExamTap(Models.Exam exam);
    }

    private static final int COLUMNS = 7;

    private final Paint paint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Paint textPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Paint linePaint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final RectF rect = new RectF();

    private float leftWidth;
    private float headerHeight;
    private float rowHeight;
    private int rows = 12;

    private List<Models.Course> courses = new ArrayList<Models.Course>();
    private List<Planner.ExamPlacement> exams = new ArrayList<Planner.ExamPlacement>();
    private List<Models.TimeSlot> slots = Models.TimeSlot.standard();
    private long[] weekDays = new long[7];
    private long todayStart;
    private OnBlockTap listener;

    public ScheduleGridView(Context context) {
        super(context);
        setBackgroundColor(0x00FFFFFF);
        leftWidth = Theme.dp(context, 26);
        headerHeight = Theme.dp(context, 42);
        rowHeight = Theme.dp(context, 50);
        linePaint.setColor(0x14000000);
        linePaint.setStrokeWidth(Math.max(1f, Theme.dp(context, 0.6f)));
    }

    public void setListener(OnBlockTap listener) {
        this.listener = listener;
    }

    public void setData(List<Models.Course> weekCourses, List<Planner.ExamPlacement> placements,
                        List<Models.TimeSlot> timeSlots, long[] days, long today) {
        this.courses = weekCourses == null ? new ArrayList<Models.Course>() : weekCourses;
        this.exams = placements == null ? new ArrayList<Planner.ExamPlacement>() : placements;
        this.slots = timeSlots == null ? Models.TimeSlot.standard() : timeSlots;
        this.weekDays = days == null ? new long[7] : days;
        this.todayStart = today;
        int max = 12;
        for (Models.Course course : this.courses) max = Math.max(max, course.endSection);
        for (Planner.ExamPlacement placement : this.exams) max = Math.max(max, placement.endSection);
        this.rows = max;
        requestLayout();
        invalidate();
    }

    public boolean isEmptyWeek() {
        return courses.isEmpty() && exams.isEmpty();
    }

    @Override
    protected void onMeasure(int widthMeasureSpec, int heightMeasureSpec) {
        int width = MeasureSpec.getSize(widthMeasureSpec);
        int height = (int) (headerHeight + rows * rowHeight + Theme.dp(getContext(), 10));
        setMeasuredDimension(width, resolveSize(height, heightMeasureSpec));
    }

    private float columnWidth() {
        return (getWidth() - leftWidth) / COLUMNS;
    }

    @Override
    protected void onDraw(Canvas canvas) {
        super.onDraw(canvas);
        int width = getWidth();
        if (width <= 0) return;
        Context context = getContext();
        float colW = columnWidth();
        Theme.Palette palette = Theme.current;
        int todayColumn = -1;
        for (int i = 0; i < 7; i++) {
            if (weekDays[i] == todayStart) todayColumn = i;
        }

        // 今天的列底色
        if (todayColumn >= 0) {
            paint.setColor(Theme.withAlpha(palette.primary, 0.06f));
            rect.set(leftWidth + todayColumn * colW, headerHeight, leftWidth + (todayColumn + 1) * colW,
                    headerHeight + rows * rowHeight);
            canvas.drawRect(rect, paint);
        }

        // 表头：星期 + 日期
        for (int col = 0; col < 7; col++) {
            float centerX = leftWidth + col * colW + colW / 2f;
            boolean isToday = col == todayColumn;
            textPaint.setTypeface(Ui.MEDIUM);
            textPaint.setTextAlign(Paint.Align.CENTER);
            textPaint.setTextSize(Theme.sp(context, 10f));
            textPaint.setColor(isToday ? palette.primary : Theme.TEXT_SECONDARY);
            canvas.drawText(Dates.weekdayShort(col + 1), centerX, Theme.dp(context, 15), textPaint);

            if (weekDays[col] > 0) {
                String dayText = Dates.day(weekDays[col]);
                textPaint.setTextSize(Theme.sp(context, 11f));
                textPaint.setTypeface(isToday ? Ui.BOLD : Ui.MEDIUM);
                if (isToday) {
                    paint.setColor(palette.primary);
                    float radius = Theme.dp(context, 9.5f);
                    canvas.drawCircle(centerX, Theme.dp(context, 29), radius, paint);
                    textPaint.setColor(0xFFFFFFFF);
                } else {
                    textPaint.setColor(Theme.TEXT);
                }
                canvas.drawText(dayText, centerX, Theme.dp(context, 33), textPaint);
            }
        }

        // 网格线
        float gridLeft = leftWidth;
        float gridTop = headerHeight;
        float gridBottom = headerHeight + rows * rowHeight;
        for (int row = 0; row <= rows; row++) {
            float y = gridTop + row * rowHeight;
            canvas.drawLine(gridLeft, y, width, y, linePaint);
        }
        for (int col = 0; col <= COLUMNS; col++) {
            float x = gridLeft + col * colW;
            canvas.drawLine(x, gridTop, x, gridBottom, linePaint);
        }

        // 左侧节次与作息
        textPaint.setTextAlign(Paint.Align.CENTER);
        for (int section = 1; section <= rows; section++) {
            float centerY = gridTop + (section - 1) * rowHeight + rowHeight / 2f;
            Models.TimeSlot slot = Models.TimeSlot.find(slots, section);
            textPaint.setTypeface(Ui.MEDIUM);
            textPaint.setTextSize(Theme.sp(context, 10.5f));
            textPaint.setColor(Theme.TEXT_SECONDARY);
            canvas.drawText(String.valueOf(section), leftWidth / 2f, centerY - Theme.dp(context, 2f), textPaint);
            if (!slot.start.isEmpty()) {
                textPaint.setTypeface(Ui.REGULAR);
                textPaint.setTextSize(Theme.sp(context, 7.5f));
                textPaint.setColor(Theme.TEXT_TERTIARY);
                canvas.drawText(slot.start, leftWidth / 2f, centerY + Theme.dp(context, 9f), textPaint);
            }
        }

        // 课程块
        for (Models.Course course : courses) {
            if (course.weekday < 1 || course.weekday > 7) continue;
            drawCourse(canvas, course, colW, gridTop);
        }
        // 考试块
        for (Planner.ExamPlacement placement : exams) {
            drawExam(canvas, placement, colW, gridTop);
        }

        if (courses.isEmpty() && exams.isEmpty()) {
            textPaint.setTextAlign(Paint.Align.CENTER);
            textPaint.setTypeface(Ui.MEDIUM);
            textPaint.setTextSize(Theme.sp(context, 13f));
            textPaint.setColor(Theme.TEXT_TERTIARY);
            canvas.drawText("这一周没有排课", width / 2f + leftWidth / 2f, gridTop + Theme.dp(context, 70), textPaint);
        }
    }

    private void drawCourse(Canvas canvas, Models.Course course, float colW, float gridTop) {
        Context context = getContext();
        Theme.Palette palette = Theme.current;
        int start = Math.max(1, Math.min(course.startSection, rows));
        int end = Math.max(start, Math.min(course.endSection, rows));
        float left = leftWidth + (course.weekday - 1) * colW + Theme.dp(context, 1.5f);
        float right = leftWidth + course.weekday * colW - Theme.dp(context, 1.5f);
        float top = gridTop + (start - 1) * rowHeight + Theme.dp(context, 1.5f);
        float bottom = gridTop + end * rowHeight - Theme.dp(context, 1.5f);
        float radius = Theme.dp(context, 8f);
        rect.set(left, top, right, bottom);
        paint.setColor(Theme.withAlpha(palette.primary, 0.13f));
        canvas.drawRoundRect(rect, radius, radius, paint);
        paint.setStyle(Paint.Style.STROKE);
        paint.setStrokeWidth(Math.max(1f, Theme.dp(context, 0.9f)));
        paint.setColor(Theme.withAlpha(palette.primary, 0.34f));
        canvas.drawRoundRect(rect, radius, radius, paint);
        paint.setStyle(Paint.Style.FILL);

        float textX = left + Theme.dp(context, 3.5f);
        float maxWidth = right - left - Theme.dp(context, 6f);
        float textTop = top + Theme.dp(context, 4f);
        float lineHeight = Theme.sp(context, 9.2f) + Theme.dp(context, 2f);
        float height = bottom - top;
        int maxLines = Math.max(1, (int) ((height - Theme.dp(context, 4f)) / lineHeight));
        textPaint.setTextAlign(Paint.Align.LEFT);
        textPaint.setTypeface(Ui.BOLD);
        textPaint.setTextSize(Theme.sp(context, 9.2f));
        textPaint.setColor(Theme.TEXT);
        int used = drawWrapped(canvas, course.name, textX, textTop + Theme.sp(context, 9.2f), maxWidth, Math.min(maxLines, 3), lineHeight);

        float remainingTop = textTop + used * lineHeight;
        if (!course.room.isEmpty() && bottom - remainingTop > Theme.sp(context, 8f)) {
            textPaint.setTypeface(Ui.MEDIUM);
            textPaint.setTextSize(Theme.sp(context, 7.6f));
            textPaint.setColor(Theme.TEXT_SECONDARY);
            drawWrapped(canvas, course.room, textX, remainingTop + Theme.sp(context, 7.6f), maxWidth, 1, Theme.sp(context, 8.6f));
        }
    }

    private void drawExam(Canvas canvas, Planner.ExamPlacement placement, float colW, float gridTop) {
        Context context = getContext();
        int accent = Theme.ACCENT_RED;
        int start = Math.max(1, Math.min(placement.startSection, rows));
        int end = Math.max(start, Math.min(placement.endSection, rows));
        float left = leftWidth + (placement.weekday - 1) * colW + Theme.dp(context, 1.5f);
        float right = leftWidth + placement.weekday * colW - Theme.dp(context, 1.5f);
        float top = gridTop + (start - 1) * rowHeight + Theme.dp(context, 1.5f);
        float bottom = gridTop + end * rowHeight - Theme.dp(context, 1.5f);
        float radius = Theme.dp(context, 8f);
        rect.set(left, top, right, bottom);
        paint.setColor(Theme.withAlpha(accent, 0.14f));
        canvas.drawRoundRect(rect, radius, radius, paint);
        paint.setStyle(Paint.Style.STROKE);
        paint.setStrokeWidth(Math.max(1f, Theme.dp(context, 1.2f)));
        paint.setColor(Theme.withAlpha(accent, 0.62f));
        canvas.drawRoundRect(rect, radius, radius, paint);
        paint.setStyle(Paint.Style.FILL);

        float textX = left + Theme.dp(context, 3.5f);
        float badgeTop = top + Theme.dp(context, 4f);
        textPaint.setTextAlign(Paint.Align.LEFT);
        textPaint.setTypeface(Ui.HEAVY);
        textPaint.setTextSize(Theme.sp(context, 7.2f));
        float badgeWidth = textPaint.measureText("考试") + Theme.dp(context, 6f);
        rect.set(textX, badgeTop, textX + badgeWidth, badgeTop + Theme.dp(context, 11f));
        paint.setColor(accent);
        canvas.drawRoundRect(rect, Theme.dp(context, 4f), Theme.dp(context, 4f), paint);
        textPaint.setColor(0xFFFFFFFF);
        textPaint.setTextAlign(Paint.Align.CENTER);
        canvas.drawText("考试", textX + badgeWidth / 2f, badgeTop + Theme.sp(context, 7.2f) + Theme.dp(context, 0.8f), textPaint);

        float nameTop = badgeTop + Theme.dp(context, 14f);
        float maxWidth = right - left - Theme.dp(context, 6f);
        float lineHeight = Theme.sp(context, 9f) + Theme.dp(context, 2f);
        textPaint.setTextAlign(Paint.Align.LEFT);
        textPaint.setTypeface(Ui.BOLD);
        textPaint.setTextSize(Theme.sp(context, 9f));
        textPaint.setColor(Theme.TEXT);
        int maxLines = Math.max(1, (int) ((bottom - nameTop) / lineHeight));
        drawWrapped(canvas, placement.exam.name, textX, nameTop + Theme.sp(context, 9f), maxWidth, Math.min(maxLines, 3), lineHeight);
    }

    /** 按字符折行绘制，返回用了几行。 */
    private int drawWrapped(Canvas canvas, String text, float x, float firstBaseline, float maxWidth, int maxLines, float lineHeight) {
        if (text == null || text.isEmpty() || maxLines <= 0) return 0;
        int index = 0;
        int line = 0;
        while (index < text.length() && line < maxLines) {
            int count = textPaint.breakText(text, index, text.length(), true, maxWidth, null);
            if (count <= 0) break;
            int end = index + count;
            String segment = text.substring(index, end);
            if (line == maxLines - 1 && end < text.length()) {
                segment = segment.substring(0, Math.max(0, segment.length() - 1)) + "…";
            }
            canvas.drawText(segment, x, firstBaseline + line * lineHeight, textPaint);
            index = end;
            line++;
        }
        return Math.max(1, line);
    }

    private float lastX;
    private float lastY;

    @Override
    public boolean onTouchEvent(MotionEvent event) {
        switch (event.getActionMasked()) {
            case MotionEvent.ACTION_DOWN:
                lastX = event.getX();
                lastY = event.getY();
                return true;
            case MotionEvent.ACTION_UP:
                float dx = Math.abs(event.getX() - lastX);
                float dy = Math.abs(event.getY() - lastY);
                if (dx < Theme.dp(getContext(), 10) && dy < Theme.dp(getContext(), 10)) {
                    handleTap(event.getX(), event.getY());
                }
                return true;
            default:
                return super.onTouchEvent(event);
        }
    }

    private void handleTap(float x, float y) {
        if (listener == null) return;
        if (x < leftWidth || y < headerHeight) return;
        float colW = columnWidth();
        int weekday = (int) Math.floor((x - leftWidth) / colW) + 1;
        int section = (int) Math.floor((y - headerHeight) / rowHeight) + 1;
        if (weekday < 1 || weekday > 7 || section < 1 || section > rows) return;
        Models.Course best = null;
        for (Models.Course course : courses) {
            if (course.weekday != weekday) continue;
            if (section < course.startSection || section > course.endSection) continue;
            if (best == null || course.startSection < best.startSection) best = course;
        }
        if (best != null) {
            listener.onCourseTap(best);
            return;
        }
        for (Planner.ExamPlacement placement : exams) {
            if (placement.weekday == weekday && section >= placement.startSection && section <= placement.endSection) {
                listener.onExamTap(placement.exam);
                return;
            }
        }
    }
}
