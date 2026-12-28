package com.nuownqyyy688.campusbox;

import android.content.Context;
import android.graphics.Typeface;
import android.util.TypedValue;
import android.view.Gravity;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.TextView;

/** 分段切换条（选中项为白色胶囊或主色胶囊），用于课表/考试、学期、单词方向、书本切换。 */
public final class SegmentedView extends LinearLayout {
    public interface OnSelect {
        void onSelect(int index);
    }

    private final String[] labels;
    private final boolean filled;
    private final int accent;
    private final OnSelect callback;
    private int selected;
    private final TextView[] items;

    public SegmentedView(Context context, String[] labels, int selectedIndex, int accentColor, boolean filledStyle, OnSelect callback) {
        super(context);
        this.labels = labels;
        this.filled = filledStyle;
        this.accent = accentColor;
        this.callback = callback;
        this.selected = selectedIndex;
        setOrientation(HORIZONTAL);
        setBackground(Ui.rounded(context, Theme.withAlpha(0xFF000000, 0.055f), 100, 0, 0));
        setPadding(Theme.dp(context, 3), Theme.dp(context, 3), Theme.dp(context, 3), Theme.dp(context, 3));
        items = new TextView[labels.length];
        for (int i = 0; i < labels.length; i++) {
            final int index = i;
            TextView item = new TextView(context);
            item.setText(labels[i]);
            item.setTextSize(TypedValue.COMPLEX_UNIT_SP, 12.5f);
            item.setGravity(Gravity.CENTER);
            item.setPadding(Theme.dp(context, 6), Theme.dp(context, 7), Theme.dp(context, 6), Theme.dp(context, 7));
            item.setSingleLine(true);
            item.setOnClickListener(new OnClickListener() {
                @Override
                public void onClick(View v) {
                    if (selected == index) return;
                    selected = index;
                    applyStyle();
                    if (callback != null) callback.onSelect(index);
                }
            });
            items[i] = item;
            addView(item, new LayoutParams(0, LayoutParams.WRAP_CONTENT, 1f));
        }
        applyStyle();
    }

    public int getSelected() {
        return selected;
    }

    public void setSelected(int index) {
        if (index < 0 || index >= items.length) return;
        selected = index;
        applyStyle();
    }

    private void applyStyle() {
        Context context = getContext();
        for (int i = 0; i < items.length; i++) {
            TextView item = items[i];
            boolean isSelected = i == selected;
            if (isSelected) {
                if (filled) {
                    item.setBackground(Ui.pill(context, accent));
                    item.setTextColor(0xFFFFFFFF);
                } else {
                    item.setBackground(Ui.pill(context, 0xFFFFFFFF));
                    item.setTextColor(accent);
                    item.setElevation(Theme.dp(context, 1.5f));
                }
                item.setTypeface(Ui.BOLD);
            } else {
                item.setBackgroundColor(0x00000000);
                item.setTextColor(filled ? 0xFFFFFFFF : Theme.TEXT_SECONDARY);
                item.setTypeface(Typeface.create("sans-serif-medium", Typeface.NORMAL));
                item.setElevation(0f);
            }
        }
    }

    public static LayoutParams params(int width, int height) {
        return new LayoutParams(width, height);
    }
}
