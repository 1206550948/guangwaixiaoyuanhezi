package com.nuownqyyy688.campusbox;

import android.content.Context;
import android.text.Editable;
import android.text.TextWatcher;
import android.util.TypedValue;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.view.inputmethod.EditorInfo;
import android.widget.EditText;
import android.widget.HorizontalScrollView;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;

import com.nuownqyyy688.campusbox.core.Dates;
import com.nuownqyyy688.campusbox.core.Models;
import com.nuownqyyy688.campusbox.core.WordData;

import java.util.List;

/** 学习页：新生代英语单词练习（可选书本与单元，英译中 / 中译英）与成绩单入口。 */
public final class StudyPage extends ScrollView implements TabPage {
    private final MainActivity host;
    private final AppState state;
    private final LinearLayout content;

    private int mode;            // 0 英译中 1 中译英
    private int wordIndex;
    private int feedback;        // 0 未作答 1 正确 2 错误
    private String lastAnswer = "";

    private TextView statsChip;
    private LinearLayout questionBox;
    private TextView feedbackView;
    private EditText answerInput;

    public StudyPage(MainActivity host) {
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
        state.ensureWordStatsDay();
        content.removeAllViews();
        Context context = host;
        Theme.Palette palette = Theme.current;

        // 标题
        LinearLayout header = Ui.column(context);
        header.addView(Ui.heavy(context, "学习", 23f, Theme.TEXT));
        TextView sub = Ui.medium(context, "新生代英语 · 单词练习与成绩查询", 11.5f, Theme.TEXT_SECONDARY);
        Ui.margins(sub, 0, Ui.dp(context, 5), 0, 0);
        header.addView(sub);
        content.addView(header);
        content.addView(Ui.spacer(context, 14));

        buildWordCard();
        content.addView(Ui.spacer(context, 12));
        buildGradeCard();
    }

    @Override
    public void tick() {
    }

    private List<WordData.WordItem> words() {
        WordData.WordUnit unit = state.selectedWordUnit();
        return unit == null ? new java.util.ArrayList<WordData.WordItem>() : unit.words;
    }

    private void buildWordCard() {
        Context context = host;
        Theme.Palette palette = Theme.current;
        LinearLayout card = Ui.column(context);
        card.setLayoutParams(Ui.matchWrap());
        Ui.paddingDp(card, 16, 15, 16, 16);
        Ui.card(card, 24);

        LinearLayout titleRow = Ui.row(context);
        titleRow.setLayoutParams(Ui.matchWrap());
        titleRow.addView(Ui.bold(context, "单词练习", 16f, Theme.TEXT));
        titleRow.addView(new View(context), Ui.lp(0, 1, 1f));
        state.ensureWordStatsDay();
        statsChip = Ui.chip(context, "今日 " + state.wordCorrect + "/" + state.wordTotal, 10.5f, palette.secondary,
                Theme.withAlpha(palette.secondary, 0.14f));
        titleRow.addView(statsChip);
        card.addView(titleRow);
        card.addView(Ui.spacer(context, 11));

        // 书本切换
        List<WordData.WordBook> books = state.books;
        if (books.size() > 1) {
            int selectedBook = 0;
            for (int i = 0; i < books.size(); i++) {
                if (books.get(i).id.equals(state.wordBookId)) selectedBook = i;
            }
            String[] labels = new String[books.size()];
            for (int i = 0; i < books.size(); i++) labels[i] = books.get(i).title.replace("新生代英语", "");
            SegmentedView bookSwitch = new SegmentedView(context, labels, selectedBook, palette.primary, false,
                    new SegmentedView.OnSelect() {
                        @Override
                        public void onSelect(int index) {
                            if (index >= 0 && index < state.books.size()) {
                                resetQuestion();
                                state.setWordBook(state.books.get(index).id);
                            }
                        }
                    });
            card.addView(bookSwitch, Ui.matchWrap());
            card.addView(Ui.spacer(context, 9));
        }

        // 单元选择（横向滚动的小胶囊）
        WordData.WordBook book = state.selectedWordBook();
        if (book != null && !book.units.isEmpty()) {
            HorizontalScrollView unitScroll = new HorizontalScrollView(context);
            unitScroll.setHorizontalScrollBarEnabled(false);
            unitScroll.setOverScrollMode(OVER_SCROLL_NEVER);
            LinearLayout unitRow = Ui.row(context);
            for (int i = 0; i < book.units.size(); i++) {
                final WordData.WordUnit unit = book.units.get(i);
                boolean selected = unit.id.equals(state.wordUnitId);
                TextView chip = Ui.medium(context, unit.title, 12f, selected ? 0xFFFFFFFF : Theme.TEXT_SECONDARY);
                chip.setGravity(Gravity.CENTER);
                Ui.paddingDp(chip, 12, 7, 12, 7);
                chip.setBackground(Ui.pill(context, selected ? palette.primary : Theme.withAlpha(0xFF000000, 0.055f)));
                if (i > 0) {
                    LinearLayout.LayoutParams lp = Ui.wrapWrap();
                    lp.leftMargin = Ui.dp(context, 6);
                    unitRow.addView(chip, lp);
                } else {
                    unitRow.addView(chip);
                }
                chip.setOnClickListener(new View.OnClickListener() {
                    @Override
                    public void onClick(View v) {
                        if (!unit.id.equals(state.wordUnitId)) {
                            resetQuestion();
                            state.setWordUnit(unit.id);
                        }
                    }
                });
            }
            unitScroll.addView(unitRow);
            card.addView(unitScroll, Ui.matchWrap());
            card.addView(Ui.spacer(context, 10));
        }

        // 方向切换
        SegmentedView modeSwitch = new SegmentedView(context, new String[]{"英译中", "中译英"}, mode, palette.primary, false,
                new SegmentedView.OnSelect() {
                    @Override
                    public void onSelect(int index) {
                        mode = index;
                        feedback = 0;
                        lastAnswer = "";
                        rebuildQuestion();
                    }
                });
        card.addView(modeSwitch, Ui.matchWrap());
        card.addView(Ui.spacer(context, 12));

        // 题目区域（可局部重建）
        questionBox = Ui.column(context);
        questionBox.setLayoutParams(Ui.matchWrap());
        card.addView(questionBox);

        feedbackView = Ui.medium(context, "", 12.5f, Theme.SUCCESS);
        feedbackView.setVisibility(View.GONE);
        Ui.margins(feedbackView, 0, Ui.dp(context, 10), 0, 0);
        card.addView(feedbackView);

        content.addView(card);
        rebuildQuestion();
    }

    private void resetQuestion() {
        wordIndex = 0;
        feedback = 0;
        lastAnswer = "";
    }

    /** 局部刷新题目、输入框与按钮（不重建整页，避免切换方向/跳题时页面跳动）。 */
    private void rebuildQuestion() {
        if (questionBox == null) return;
        Context context = host;
        Theme.Palette palette = Theme.current;
        questionBox.removeAllViews();
        if (statsChip != null) {
            statsChip.setText("今日 " + state.wordCorrect + "/" + state.wordTotal);
        }
        List<WordData.WordItem> list = words();
        if (list.isEmpty()) {
            questionBox.addView(Ui.medium(context, "这个单元暂时没有整理到单词，换一个单元试试。", 12.5f, Theme.TEXT_SECONDARY));
            feedbackView.setVisibility(View.GONE);
            return;
        }
        WordData.WordItem word = list.get(wordIndex % list.size());
        boolean enToZh = mode == 0;

        questionBox.addView(Ui.bold(context, enToZh ? "看英文，写中文" : "看中文，写英文", 11f, Theme.TEXT_SECONDARY));
        TextView prompt = Ui.heavy(context, enToZh ? word.english : word.chinese, 31f, Theme.TEXT);
        prompt.setLineSpacing(Ui.dp(context, 4), 1f);
        Ui.margins(prompt, 0, Ui.dp(context, 8), 0, 0);
        questionBox.addView(prompt);
        String hint = enToZh ? word.partOfSpeech : "写英文单词即可，不必输入词性";
        if (!hint.isEmpty()) {
            TextView pos = Ui.medium(context, hint, 12.5f, Theme.TEXT_SECONDARY);
            Ui.margins(pos, 0, Ui.dp(context, 7), 0, 0);
            questionBox.addView(pos);
        }

        LinearLayout inputRow = Ui.row(context);
        inputRow.setLayoutParams(Ui.matchWrap());
        Ui.margins(inputRow, 0, Ui.dp(context, 14), 0, 0);
        final EditText input = new EditText(context);
        input.setHint(enToZh ? "输入中文释义" : "输入英文单词");
        input.setInputType(android.text.InputType.TYPE_CLASS_TEXT | (enToZh ? 0 : android.text.InputType.TYPE_TEXT_FLAG_NO_SUGGESTIONS));
        input.setImeOptions(EditorInfo.IME_ACTION_DONE);
        Ui.input(input, 13);
        input.setText(lastAnswer);
        input.setSelection(input.getText().length());
        inputRow.addView(input, Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));

        final TextView action = Ui.pillButton(context, feedback == 0 ? "检查" : "下一题", palette.primary, 0xFFFFFFFF, 13.5f, null);
        Ui.paddingDp(action, 18, 11, 18, 11);
        LinearLayout.LayoutParams ap = Ui.wrapWrap();
        ap.leftMargin = Ui.dp(context, 8);
        inputRow.addView(action, ap);
        questionBox.addView(inputRow);
        answerInput = input;

        final TextView skip = Ui.medium(context, "不会？跳过这道题", 11.5f, Theme.TEXT_TERTIARY);
        Ui.margins(skip, 0, Ui.dp(context, 10), 0, 0);
        skip.setVisibility(feedback == 0 ? View.VISIBLE : View.GONE);

        final WordData.WordItem current = word;
        input.addTextChangedListener(new TextWatcher() {
            @Override
            public void beforeTextChanged(CharSequence s, int start, int count, int after) {
            }

            @Override
            public void onTextChanged(CharSequence s, int start, int before, int count) {
            }

            @Override
            public void afterTextChanged(Editable s) {
                if (feedback == 0) lastAnswer = s.toString();
            }
        });
        input.setOnEditorActionListener(new TextView.OnEditorActionListener() {
            @Override
            public boolean onEditorAction(TextView v, int actionId, android.view.KeyEvent event) {
                if (actionId == EditorInfo.IME_ACTION_DONE) {
                    submitOrNext(current);
                    return true;
                }
                return false;
            }
        });
        action.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                submitOrNext(current);
            }
        });
        skip.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                skipQuestion(current);
            }
        });

        // 例句 / 译文、反馈文字
        if (feedback == 1 || feedback == 2) {
            String expected = enToZh ? word.chinese : word.english;
            String prefix = feedback == 1 ? "答对了！" : "正确答案：" + expected;
            feedbackView.setText(prefix);
            feedbackView.setTextColor(feedback == 1 ? Theme.SUCCESS : Theme.ACCENT_RED);
            feedbackView.setVisibility(View.VISIBLE);
            if (!word.example.isEmpty()) {
                TextView example = Ui.medium(context, word.example, 13f, Theme.TEXT);
                example.setLineSpacing(Ui.dp(context, 3), 1f);
                Ui.margins(example, 0, Ui.dp(context, 9), 0, 0);
                questionBox.addView(example);
                if (!word.translation.isEmpty()) {
                    TextView tr = Ui.text(context, word.translation, 12f, Theme.TEXT_SECONDARY, Ui.REGULAR);
                    Ui.margins(tr, 0, Ui.dp(context, 4), 0, 0);
                    questionBox.addView(tr);
                }
            }
            input.setEnabled(false);
            input.clearFocus();
        } else {
            feedbackView.setVisibility(View.GONE);
        }
    }

    private void submitOrNext(WordData.WordItem word) {
        if (feedback == 0) {
            String answer = answerInput == null ? "" : answerInput.getText().toString();
            boolean correct = mode == 0 ? word.acceptsChinese(answer) : word.acceptsEnglish(answer);
            if (answer.trim().isEmpty()) {
                Ui.toast(host, "先写下你的答案，或者点「跳过」看答案");
                return;
            }
            lastAnswer = answer;
            feedback = correct ? 1 : 2;
            state.recordWord(correct);
            rebuildQuestion();
        } else {
            wordIndex = (wordIndex + 1) % Math.max(1, words().size());
            feedback = 0;
            lastAnswer = "";
            rebuildQuestion();
        }
    }

    private void skipQuestion(WordData.WordItem word) {
        feedback = 2;
        lastAnswer = "";
        state.recordWord(false);
        rebuildQuestion();
    }

    private void buildGradeCard() {
        Context context = host;
        Theme.Palette palette = Theme.current;
        LinearLayout card = Ui.column(context);
        card.setLayoutParams(Ui.matchWrap());
        Ui.paddingDp(card, 16, 15, 16, 15);
        Ui.card(card, 24);

        LinearLayout titleRow = Ui.row(context);
        titleRow.setLayoutParams(Ui.matchWrap());
        titleRow.addView(Ui.bold(context, "成绩单", 16f, Theme.TEXT));
        titleRow.addView(new View(context), Ui.lp(0, 1, 1f));
        TextView open = Ui.pillButton(context, "查看全部", Theme.withAlpha(palette.primary, 0.12f), palette.primary, 11.5f, new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                if (!state.isAuthenticated && state.grades.isEmpty()) {
                    Dialogs.showLogin(host);
                } else {
                    Dialogs.showGrades(host);
                }
            }
        });
        titleRow.addView(open);
        card.addView(titleRow);
        card.addView(Ui.spacer(context, 8));

        if (!state.isAuthenticated && state.grades.isEmpty()) {
            card.addView(Ui.text(context, "登录教务后可查看成绩与加权平均。", 12.5f, Theme.TEXT_SECONDARY, Ui.REGULAR));
            card.addView(Ui.spacer(context, 10));
            card.addView(Ui.pillButton(context, "登录教务系统", palette.primary, 0xFFFFFFFF, 13f, new View.OnClickListener() {
                @Override
                public void onClick(View v) {
                    Dialogs.showLogin(host);
                }
            }));
            return;
        }
        if (state.grades.isEmpty()) {
            card.addView(Ui.text(context, state.gradeLoading ? "正在读取成绩…" : (state.gradeError.isEmpty() ? "暂时没有读到成绩，点击「查看全部」里的刷新重试。" : state.gradeError),
                    12.5f, Theme.TEXT_SECONDARY, Ui.REGULAR));
            return;
        }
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
        LinearLayout stats = Ui.row(context);
        stats.setLayoutParams(Ui.matchWrap());
        stats.addView(statBlock("已修学分", trim(credits)), Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        stats.addView(statBlock("加权平均", weight > 0 ? String.format("%.2f", weighted / weight) : "—"), Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        stats.addView(statBlock("课程数", String.valueOf(state.grades.size())), Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        card.addView(stats);
    }

    private View statBlock(String label, String value) {
        LinearLayout col = Ui.column(host);
        col.addView(Ui.heavy(host, value, 20f, Theme.current.primary));
        TextView labelView = Ui.medium(host, label, 10.5f, Theme.TEXT_SECONDARY);
        Ui.margins(labelView, 0, Ui.dp(host, 3), 0, 0);
        col.addView(labelView);
        return col;
    }

    private static String trim(double value) {
        if (value == Math.rint(value)) return String.valueOf((long) value);
        return String.format("%.1f", value);
    }
}
