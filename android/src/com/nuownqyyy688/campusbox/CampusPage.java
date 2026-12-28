package com.nuownqyyy688.campusbox;

import android.app.AlertDialog;
import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Color;
import android.graphics.drawable.GradientDrawable;
import android.text.TextUtils;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.view.inputmethod.EditorInfo;
import android.widget.EditText;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;

import com.nuownqyyy688.campusbox.core.Dates;
import com.nuownqyyy688.campusbox.core.ElectricityClient;
import com.nuownqyyy688.campusbox.core.Planner;

/** 校园页：空港校区离线地图、取件身份码（拼多多 / 淘宝官方入口）、今天空档与常用入口。 */
public final class CampusPage extends ScrollView implements TabPage {
    private final MainActivity host;
    private final AppState state;
    private final LinearLayout content;
    private Bitmap mapBitmap;
    private boolean mapLoaded = false;

    private static final String PDD_DEEP = "pinduoduo://com.xunmeng.pinduoduo/mdkd/package?tab=ID_CODE&entry_source=11";
    private static final String PDD_WEB = "https://m.pinduoduo.net/mdkd/identificationCode";
    private static final String TB_DEEP = "taobao://m.taobao.com/tbopen/index.html?h5Url=https://pages-fast.m.taobao.com/wow/z/uniapp/1011717/last-mile-fe/end-collect-platform/identity-code";
    private static final String TB_WEB = "https://pages-fast.m.taobao.com/wow/z/uniapp/1011717/last-mile-fe/end-collect-platform/identity-code";
    private static final String JWXT = "https://jwxt.gxufl.com";
    private static final String JWC = "https://jwc.gxufl.edu.cn/node/tzgg";
    private static final String SCHOOL = "https://www.gxufl.edu.cn/";

    public CampusPage(MainActivity host) {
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

    private Bitmap map() {
        if (!mapLoaded) {
            mapLoaded = true;
            try {
                mapBitmap = BitmapFactory.decodeStream(host.getAssets().open("campus_map.png"));
            } catch (Exception ignored) {
                mapBitmap = null;
            }
        }
        return mapBitmap;
    }

    @Override
    public void refresh() {
        Context context = host;
        Theme.Palette palette = Theme.current;
        content.removeAllViews();

        LinearLayout header = Ui.column(context);
        header.addView(Ui.heavy(context, "校园", 23f, Theme.TEXT));
        TextView sub = Ui.medium(context, "空港校区离线地图 · 取件身份码 · 常用入口", 11.5f, Theme.TEXT_SECONDARY);
        Ui.margins(sub, 0, Ui.dp(context, 5), 0, 0);
        header.addView(sub);
        content.addView(header);
        content.addView(Ui.spacer(context, 14));

        // 地图卡片
        FrameLayout mapCard = new FrameLayout(context);
        mapCard.setLayoutParams(Ui.matchWrap());
        mapCard.setBackground(Ui.rounded(context, 0xFFDCE6F5, 24, Theme.CARD_STROKE, 1f));
        mapCard.setElevation(Ui.dp(context, 2));
        mapCard.setClipToOutline(true);
        android.graphics.Outline outline = new android.graphics.Outline();
        // API 21+：直接让卡片背景形状裁切圆角
        mapCard.setClipToOutline(true);

        final Bitmap bitmap = map();
        if (bitmap != null) {
            ImageView image = new ImageView(context);
            image.setScaleType(ImageView.ScaleType.CENTER_CROP);
            image.setImageBitmap(bitmap);
            mapCard.addView(image, new FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, Ui.dp(context, 150)));
        } else {
            View placeholder = new View(context);
            mapCard.addView(placeholder, new FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, Ui.dp(context, 150)));
        }

        View scrim = new View(context);
        GradientDrawable scrimDrawable = new GradientDrawable(GradientDrawable.Orientation.BOTTOM_TOP,
                new int[]{0xCC0B1B33, 0x000B1B33});
        scrim.setBackground(scrimDrawable);
        mapCard.addView(scrim, new FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, Ui.dp(context, 86), Gravity.BOTTOM));

        LinearLayout mapText = Ui.column(context);
        mapText.addView(Ui.bold(context, "空港校区", 17f, Color.WHITE));
        TextView mapSub = Ui.medium(context, "离线地图 · 点击放大查看，可双指缩放", 11f, 0xE6FFFFFF);
        Ui.margins(mapSub, 0, Ui.dp(context, 4), 0, 0);
        mapText.addView(mapSub);
        FrameLayout.LayoutParams mtp = new FrameLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT, Gravity.BOTTOM | Gravity.LEFT);
        mtp.leftMargin = Ui.dp(context, 16);
        mtp.bottomMargin = Ui.dp(context, 14);
        mapCard.addView(mapText, mtp);
        mapCard.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                showMapDialog();
            }
        });
        content.addView(mapCard);
        content.addView(Ui.spacer(context, 12));

        // 取件身份码
        LinearLayout identityCard = Ui.column(context);
        identityCard.setLayoutParams(Ui.matchWrap());
        Ui.paddingDp(identityCard, 16, 14, 16, 16);
        Ui.card(identityCard, 24);
        identityCard.addView(Ui.bold(context, "取件身份码", 16f, Theme.TEXT));
        TextView idSub = Ui.text(context, "只唤起拼多多 / 淘宝官方身份码页，不生成、不保存、不截屏任何身份码。", 11.5f, Theme.TEXT_SECONDARY, Ui.REGULAR);
        idSub.setLineSpacing(Ui.dp(context, 2), 1f);
        Ui.margins(idSub, 0, Ui.dp(context, 6), 0, 0);
        identityCard.addView(idSub);
        identityCard.addView(Ui.spacer(context, 12));

        LinearLayout idRow = Ui.row(context);
        idRow.setLayoutParams(Ui.matchWrap());
        TextView pdd = Ui.pillButton(context, "拼多多身份码", Color.parseColor("#E93B2E"), Color.WHITE, 13.5f, new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                Ui.openExternal(host, PDD_DEEP, PDD_WEB);
            }
        });
        Ui.paddingDp(pdd, 16, 11, 16, 11);
        idRow.addView(pdd, Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        TextView tb = Ui.pillButton(context, "淘宝身份码", Color.parseColor("#FF6A00"), Color.WHITE, 13.5f, new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                Ui.openExternal(host, TB_DEEP, TB_WEB);
            }
        });
        Ui.paddingDp(tb, 16, 11, 16, 11);
        LinearLayout.LayoutParams tbp = Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f);
        tbp.leftMargin = Ui.dp(context, 10);
        idRow.addView(tb, tbp);
        identityCard.addView(idRow);
        content.addView(identityCard);
        content.addView(Ui.spacer(context, 12));

        buildElectricityCard();
        content.addView(Ui.spacer(context, 12));

        // 今天空档
        LinearLayout gapCard = Ui.column(context);
        gapCard.setLayoutParams(Ui.matchWrap());
        Ui.paddingDp(gapCard, 16, 14, 16, 15);
        Ui.card(gapCard, 24);
        gapCard.addView(Ui.bold(context, "今天空档", 16f, Theme.TEXT));
        if (state.currentSnapshot() == null) {
            TextView hint = Ui.medium(context, "同步课表后显示", 14f, Theme.TEXT_SECONDARY);
            Ui.margins(hint, 0, Ui.dp(context, 9), 0, 0);
            gapCard.addView(hint);
            TextView note = Ui.text(context, "没有课表数据时，不会凭空猜测你的空档。", 11.5f, Theme.TEXT_TERTIARY, Ui.REGULAR);
            Ui.margins(note, 0, Ui.dp(context, 5), 0, 0);
            gapCard.addView(note);
        } else {
            Planner.FreeGap gap = Planner.nextFreeGap(state.courses(), state.slots(), state.selectedStartDate(), Dates.now());
            if (gap == null) {
                TextView hint = Ui.medium(context, "今天没有更长的空档", 14f, Theme.TEXT_SECONDARY);
                Ui.margins(hint, 0, Ui.dp(context, 9), 0, 0);
                gapCard.addView(hint);
                TextView note = Ui.text(context, "课程之间的零碎时间不足 45 分钟。", 11.5f, Theme.TEXT_TERTIARY, Ui.REGULAR);
                Ui.margins(note, 0, Ui.dp(context, 5), 0, 0);
                gapCard.addView(note);
            } else {
                TextView span = Ui.heavy(context, Dates.time(gap.start) + "–" + Dates.time(gap.end), 22f, palette.primary);
                Ui.margins(span, 0, Ui.dp(context, 9), 0, 0);
                gapCard.addView(span);
                TextView note = Ui.text(context, "按课表估算，至少 45 分钟的空档；临时安排、吃饭和通勤没有计入。", 11.5f, Theme.TEXT_TERTIARY, Ui.REGULAR);
                note.setLineSpacing(Ui.dp(context, 2), 1f);
                Ui.margins(note, 0, Ui.dp(context, 6), 0, 0);
                gapCard.addView(note);
            }
        }
        content.addView(gapCard);
        content.addView(Ui.spacer(context, 12));

        // 常用入口
        LinearLayout linksCard = Ui.column(context);
        linksCard.setLayoutParams(Ui.matchWrap());
        Ui.paddingDp(linksCard, 16, 14, 16, 8);
        Ui.card(linksCard, 24);
        linksCard.addView(Ui.bold(context, "常用入口", 16f, Theme.TEXT));
        linksCard.addView(linkRow("教务系统", "jwxt.gxufl.com · 成绩、课表、考试", JWXT));
        linksCard.addView(linkRow("教育教学事务部通知", "jwc.gxufl.edu.cn · 调课与教务公告", JWC));
        linksCard.addView(linkRow("学校官网", "www.gxufl.edu.cn", SCHOOL));
        content.addView(linksCard);
        content.addView(Ui.spacer(context, 12));

        TextView footer = Ui.text(context, "非官方工具，与学校官方无关。只读课表、考试、成绩与公开通知，不提供选课、退课、评教、缴费等写操作。", 10.8f, Theme.TEXT_TERTIARY, Ui.REGULAR);
        footer.setLineSpacing(Ui.dp(context, 2), 1f);
        Ui.margins(footer, Ui.dp(context, 4), 0, Ui.dp(context, 4), 0);
        content.addView(footer);
    }

    // MARK: - 宿舍电费（统一缴费中心）

    private void buildElectricityCard() {
        Context context = host;
        Theme.Palette palette = Theme.current;
        LinearLayout card = Ui.column(context);
        card.setLayoutParams(Ui.matchWrap());
        Ui.paddingDp(card, 16, 14, 16, 16);
        Ui.card(card, 24);

        card.addView(Ui.bold(context, "宿舍电费", 16f, Theme.TEXT));
        TextView sub = Ui.text(context, "实时余额来自学校统一缴费中心（ipay.gxufl.com），仅供参考，以官方账单为准。", 11.5f, Theme.TEXT_SECONDARY, Ui.REGULAR);
        sub.setLineSpacing(Ui.dp(context, 2), 1f);
        Ui.margins(sub, 0, Ui.dp(context, 6), 0, 0);
        card.addView(sub);
        card.addView(Ui.spacer(context, 12));

        if (state.electricityNeedsLogin()) {
            TextView tip = Ui.medium(context, "登录教务后即可查询：用同一学号和密码向缴费中心换取查询凭据，密码只保留在本次运行的内存里，不写入手机。", 12f, Theme.TEXT_SECONDARY);
            tip.setLineSpacing(Ui.dp(context, 2.5f), 1f);
            card.addView(tip);
            card.addView(Ui.spacer(context, 12));
            card.addView(Ui.pillButton(context, state.isAuthenticated ? "重新登录教务账号" : "登录教务系统", palette.primary, 0xFFFFFFFF, 13f,
                    new View.OnClickListener() {
                        @Override
                        public void onClick(View v) {
                            Dialogs.showLogin(host);
                        }
                    }));
            content.addView(card);
            return;
        }

        LinearLayout inputRow = Ui.row(context);
        inputRow.setLayoutParams(Ui.matchWrap());
        final EditText room = new EditText(context);
        room.setHint("宿舍房间号，如 1号宿舍楼101");
        room.setInputType(android.text.InputType.TYPE_CLASS_TEXT);
        room.setImeOptions(EditorInfo.IME_ACTION_SEARCH);
        Ui.input(room, 13);
        String prefill = state.electricityQuery.isEmpty() ? state.electricityRoom : state.electricityQuery;
        room.setText(prefill);
        room.setSelection(room.getText().length());
        room.setOnEditorActionListener(new TextView.OnEditorActionListener() {
            @Override
            public boolean onEditorAction(TextView v, int actionId, android.view.KeyEvent event) {
                if (actionId == EditorInfo.IME_ACTION_SEARCH) {
                    state.queryElectricity(room.getText().toString());
                    return true;
                }
                return false;
            }
        });
        inputRow.addView(room, Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));

        TextView queryButton = Ui.pillButton(context, state.electricityLoading ? "查询中…" : "查询", palette.primary, 0xFFFFFFFF, 13f,
                new View.OnClickListener() {
                    @Override
                    public void onClick(View v) {
                        Haptics.tick(v.getContext());
                        state.queryElectricity(room.getText().toString());
                    }
                });
        Ui.paddingDp(queryButton, 18, 11, 18, 11);
        if (state.electricityLoading) queryButton.setAlpha(0.6f);
        LinearLayout.LayoutParams qp = Ui.wrapWrap();
        qp.leftMargin = Ui.dp(context, 8);
        inputRow.addView(queryButton, qp);
        card.addView(inputRow);

        // 不知道怎么填房间号时：点这里按「校区 → 楼栋 / 园区 → 房间 → 电表」逐级选择
        LinearLayout pickerRow = Ui.row(context);
        pickerRow.setLayoutParams(Ui.matchWrap());
        pickerRow.setGravity(Gravity.CENTER_VERTICAL);
        Ui.paddingDp(pickerRow, 12, 10, 12, 10);
        Ui.margins(pickerRow, 0, Ui.dp(context, 9), 0, 0);
        pickerRow.setBackground(Ui.rounded(context, Theme.withAlpha(palette.primary, 0.07f), 16, 0, 0));

        LinearLayout pickerCol = Ui.column(context);
        pickerCol.addView(Ui.medium(context, "选择电表", 13.5f, Theme.TEXT));
        String pickerSubtitle;
        if (state.electricityBalance != null && state.electricityBalance.meter != null) {
            pickerSubtitle = state.electricityBalance.meter.path;
        } else if (!state.electricityRoom.isEmpty()) {
            pickerSubtitle = "上次查询：" + state.electricityRoom;
        } else {
            pickerSubtitle = "按校区 / 楼栋 / 房间逐级挑选，不用记房间号";
        }
        TextView pickerMeta = Ui.text(context, pickerSubtitle, 10.8f, Theme.TEXT_SECONDARY, Ui.REGULAR);
        pickerMeta.setSingleLine(true);
        pickerMeta.setEllipsize(TextUtils.TruncateAt.MIDDLE);
        Ui.margins(pickerMeta, 0, Ui.dp(context, 2), 0, 0);
        pickerCol.addView(pickerMeta);
        pickerRow.addView(pickerCol, Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        pickerRow.addView(Ui.medium(context, "›", 18f, Theme.TEXT_TERTIARY));
        pickerRow.setClickable(true);
        pickerRow.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                Haptics.tick(v.getContext());
                Dialogs.showMeterPicker(host);
            }
        });
        card.addView(pickerRow);

        if (state.electricityLoading) {
            TextView loading = Ui.medium(context, "正在查找电表并读取余额…", 12f, Theme.TEXT_SECONDARY);
            Ui.margins(loading, 0, Ui.dp(context, 10), 0, 0);
            card.addView(loading);
        }
        if (state.electricityError != null && !state.electricityError.isEmpty()) {
            TextView error = Ui.medium(context, state.electricityError, 12f, Theme.ACCENT_RED);
            error.setLineSpacing(Ui.dp(context, 2), 1f);
            Ui.margins(error, 0, Ui.dp(context, 10), 0, 0);
            card.addView(error);
        }

        if (!state.electricityMatches.isEmpty()) {
            TextView choose = Ui.medium(context, "找到 " + state.electricityMatches.size() + " 个可能的电表，点选你的房间：", 12f, Theme.TEXT_SECONDARY);
            Ui.margins(choose, 0, Ui.dp(context, 12), 0, Ui.dp(context, 2));
            card.addView(choose);
            for (int i = 0; i < state.electricityMatches.size(); i++) {
                final ElectricityClient.Meter meter = state.electricityMatches.get(i);
                LinearLayout row = Ui.row(context);
                row.setLayoutParams(Ui.matchWrap());
                Ui.paddingDp(row, 0, 9, 0, 9);
                LinearLayout col = Ui.column(context);
                col.addView(Ui.medium(context, meter.name, 13.5f, Theme.TEXT));
                TextView path = Ui.text(context, meter.path, 10.8f, Theme.TEXT_TERTIARY, Ui.REGULAR);
                Ui.margins(path, 0, Ui.dp(context, 3), 0, 0);
                col.addView(path);
                row.addView(col, Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
                row.addView(Ui.medium(context, "›", 17f, Theme.TEXT_TERTIARY));
                row.setClickable(true);
                row.setOnClickListener(new View.OnClickListener() {
                    @Override
                    public void onClick(View v) {
                        Haptics.tick(v.getContext());
                        state.selectElectricityMeter(meter);
                    }
                });
                card.addView(row);
                if (i < state.electricityMatches.size() - 1) card.addView(Ui.divider(context));
            }
        }

        ElectricityClient.Balance balance = state.electricityBalance;
        if (balance != null) {
            boolean negative = balance.balance < 0;
            int tint = negative ? Theme.withAlpha(Theme.ACCENT_RED, 0.08f) : Theme.withAlpha(palette.primary, 0.08f);
            LinearLayout box = Ui.column(context);
            box.setLayoutParams(Ui.matchWrap());
            Ui.paddingDp(box, 14, 13, 14, 13);
            Ui.margins(box, 0, Ui.dp(context, 12), 0, 0);
            box.setBackground(Ui.rounded(context, tint, 18, Theme.withAlpha(negative ? Theme.ACCENT_RED : palette.primary, 0.28f), 1f));

            LinearLayout row = Ui.row(context);
            row.setLayoutParams(Ui.matchWrap());
            row.setGravity(Gravity.BOTTOM);
            TextView amount = Ui.heavy(context, "¥ " + String.format(java.util.Locale.US, "%.2f", balance.balance), 28f, negative ? Theme.ACCENT_RED : palette.primary);
            row.addView(amount);
            TextView unit = Ui.medium(context, "  元 · 当前余额", 11.5f, Theme.TEXT_SECONDARY);
            LinearLayout.LayoutParams up = Ui.wrapWrap();
            up.bottomMargin = Ui.dp(context, 3);
            row.addView(unit, up);
            box.addView(row);

            if (balance.meter != null) {
                TextView meterView = Ui.medium(context, balance.meter.name + " · " + balance.meter.path, 11.8f, Theme.TEXT_SECONDARY);
                meterView.setLineSpacing(Ui.dp(context, 2), 1f);
                Ui.margins(meterView, 0, Ui.dp(context, 7), 0, 0);
                box.addView(meterView);
            }
            if (!balance.time.isEmpty()) {
                TextView time = Ui.text(context, "读表时间 " + balance.time, 10.8f, Theme.TEXT_TERTIARY, Ui.REGULAR);
                Ui.margins(time, 0, Ui.dp(context, 4), 0, 0);
                box.addView(time);
            }
            if (negative) {
                TextView warn = Ui.medium(context, "余额已为负，请尽快通过官方渠道充值。", 11.5f, Theme.ACCENT_RED);
                Ui.margins(warn, 0, Ui.dp(context, 6), 0, 0);
                box.addView(warn);
            }

            LinearLayout actions = Ui.row(context);
            actions.setLayoutParams(Ui.matchWrap());
            Ui.margins(actions, 0, Ui.dp(context, 11), 0, 0);
            actions.addView(Ui.pillButton(context, "刷新余额", Theme.withAlpha(palette.primary, 0.14f), palette.primary, 12f,
                    new View.OnClickListener() {
                        @Override
                        public void onClick(View v) {
                            state.refreshElectricityBalance();
                        }
                    }));
            TextView change = Ui.pillButton(context, "换个房间", Theme.withAlpha(0xFF000000, 0.06f), Theme.TEXT_SECONDARY, 12f,
                    new View.OnClickListener() {
                        @Override
                        public void onClick(View v) {
                            state.clearElectricityResult();
                        }
                    });
            LinearLayout.LayoutParams cp = Ui.wrapWrap();
            cp.leftMargin = Ui.dp(context, 8);
            actions.addView(change, cp);
            box.addView(actions);
            card.addView(box);

            TextView note = Ui.text(context, "查询只读，不会充值或下单；房间号会保存在本机方便下次直接查询。", 10.8f, Theme.TEXT_TERTIARY, Ui.REGULAR);
            Ui.margins(note, 0, Ui.dp(context, 9), 0, 0);
            card.addView(note);
        }
        content.addView(card);
    }

    private View linkRow(final String title, final String subtitle, final String url) {
        Context context = host;
        LinearLayout row = Ui.row(context);
        row.setLayoutParams(Ui.matchWrap());
        Ui.paddingDp(row, 0, 11, 0, 11);
        LinearLayout textCol = Ui.column(context);
        textCol.addView(Ui.medium(context, title, 14f, Theme.TEXT));
        TextView sub = Ui.text(context, subtitle, 10.8f, Theme.TEXT_TERTIARY, Ui.REGULAR);
        Ui.margins(sub, 0, Ui.dp(context, 3), 0, 0);
        textCol.addView(sub);
        row.addView(textCol, Ui.lp(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
        row.addView(Ui.medium(context, "›", 17f, Theme.TEXT_TERTIARY));
        row.setClickable(true);
        row.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                Ui.openUrl(host, url);
            }
        });
        return row;
    }

    private void showMapDialog() {
        final Bitmap bitmap = map();
        if (bitmap == null) {
            Ui.toast(host, "离线地图加载失败");
            return;
        }
        ZoomImageView image = new ZoomImageView(host);
        image.setImageBitmap(bitmap);
        image.setBackgroundColor(0xFF0B1B33);
        AlertDialog dialog = new AlertDialog.Builder(host).setTitle("空港校区离线地图").setView(image)
                .setPositiveButton("关闭", null).create();
        dialog.show();
        if (dialog.getWindow() != null) {
            dialog.getWindow().setLayout(ViewGroup.LayoutParams.MATCH_PARENT, (int) (host.getResources().getDisplayMetrics().heightPixels * 0.72f));
        }
    }
}
