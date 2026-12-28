package com.nuownqyyy688.campusbox;

import android.Manifest;
import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.provider.Settings;
import android.view.Gravity;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewConfiguration;
import android.view.ViewGroup;
import android.view.Window;
import android.view.WindowManager;
import android.view.animation.DecelerateInterpolator;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.TextView;

/**
 * 唯一 Activity：极光背景 + 五个页面（首页 / 课表 / 学习 / 校园 / 我的）+ 悬浮胶囊标签栏。
 * 支持左右滑动切换标签，选中胶囊带滑动动画；纯系统控件实现，无第三方依赖，兼容 Android 5.0+。
 */
public final class MainActivity extends Activity implements AppState.Listener {
    private static final String[] TAB_LABELS = {"首页", "课表", "学习", "校园", "我的"};
    private static final int REQUEST_NOTIFICATIONS = 4101;

    public AppState state;

    private SwipeRoot root;
    private BackdropView backdrop;
    private FrameLayout stage;
    private LinearLayout tabBar;
    private final TextView[] tabViews = new TextView[TAB_LABELS.length];
    private final TabPage[] pages = new TabPage[TAB_LABELS.length];
    private final boolean[] dirty = {true, true, true, true, true};
    private int currentTab = 0;
    private boolean animating = false;

    private final Handler handler = new Handler(Looper.getMainLooper());
    private Runnable pendingPermissionAction;
    private final Runnable ticker = new Runnable() {
        @Override
        public void run() {
            TabPage page = pages[currentTab];
            if (page != null) {
                try {
                    page.tick();
                } catch (RuntimeException ignored) {
                }
            }
            handler.postDelayed(this, 1000);
        }
    };

    /** 根布局：拦截横向滑动，用来切换标签页；不影响竖向滚动与点击。 */
    private final class SwipeRoot extends FrameLayout {
        private float downX;
        private float downY;
        private boolean dragging;
        private final int touchSlop;

        SwipeRoot(Context context) {
            super(context);
            touchSlop = ViewConfiguration.get(context).getScaledTouchSlop();
        }

        @Override
        public boolean onInterceptTouchEvent(MotionEvent event) {
            switch (event.getActionMasked()) {
                case MotionEvent.ACTION_DOWN:
                    downX = event.getX();
                    downY = event.getY();
                    dragging = false;
                    break;
                case MotionEvent.ACTION_MOVE:
                    float dx = event.getX() - downX;
                    float dy = event.getY() - downY;
                    if (Math.abs(dx) > touchSlop * 2 && Math.abs(dx) > Math.abs(dy) * 1.9f) {
                        dragging = true;
                        return true;
                    }
                    break;
                case MotionEvent.ACTION_UP:
                case MotionEvent.ACTION_CANCEL:
                    dragging = false;
                    break;
                default:
                    break;
            }
            return false;
        }

        @Override
        public boolean onTouchEvent(MotionEvent event) {
            float threshold = Theme.dp(getContext(), 64);
            if (event.getActionMasked() == MotionEvent.ACTION_UP && dragging) {
                float dx = event.getX() - downX;
                dragging = false;
                if (dx <= -threshold && currentTab < TAB_LABELS.length - 1) {
                    switchTab(currentTab + 1, 1);
                } else if (dx >= threshold && currentTab > 0) {
                    switchTab(currentTab - 1, -1);
                }
                return true;
            }
            if (event.getActionMasked() == MotionEvent.ACTION_CANCEL) dragging = false;
            return true;
        }
    }

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        state = AppState.get(this);

        root = new SwipeRoot(this);
        root.setLayoutParams(new ViewGroup.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));
        backdrop = new BackdropView(this);
        root.addView(backdrop, new FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));

        stage = new FrameLayout(this);
        stage.setClipChildren(false);
        root.addView(stage, new FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));

        buildTabBar();
        setContentView(root);
        applySystemBars();

        state.addListener(this);
        pages[0] = new HomePage(this);
        pages[1] = new SchedulePage(this);
        pages[2] = new StudyPage(this);
        pages[3] = new CampusPage(this);
        pages[4] = new SettingsPage(this);
        showPage(0, 0, false);
        state.ensureWordStatsDay();
        state.bootstrap();
    }

    @Override
    protected void onDestroy() {
        state.removeListener(this);
        handler.removeCallbacks(ticker);
        super.onDestroy();
    }

    @Override
    protected void onResume() {
        super.onResume();
        handler.removeCallbacks(ticker);
        handler.postDelayed(ticker, 1000);
    }

    @Override
    protected void onPause() {
        handler.removeCallbacks(ticker);
        super.onPause();
    }

    @Override
    public void onBackPressed() {
        if (currentTab != 0) {
            switchTab(0, -1);
        } else {
            super.onBackPressed();
        }
    }

    // MARK: - 系统栏

    private void applySystemBars() {
        Window window = getWindow();
        window.addFlags(WindowManager.LayoutParams.FLAG_DRAWS_SYSTEM_BAR_BACKGROUNDS);
        window.setStatusBarColor(Theme.current.bgTop);
        window.setNavigationBarColor(Theme.current.bgBottom);
        if (Build.VERSION.SDK_INT >= 23) {
            View decor = window.getDecorView();
            int flags = decor.getSystemUiVisibility();
            flags |= View.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR;
            decor.setSystemUiVisibility(flags);
        }
    }

    // MARK: - 标签栏

    private void buildTabBar() {
        tabBar = new LinearLayout(this);
        tabBar.setOrientation(LinearLayout.HORIZONTAL);
        tabBar.setGravity(Gravity.CENTER_VERTICAL);
        tabBar.setPadding(Ui.dp(this, 5), Ui.dp(this, 5), Ui.dp(this, 5), Ui.dp(this, 5));
        tabBar.setBackground(Ui.pill(this, 0xF2FFFFFF));
        tabBar.setElevation(Ui.dp(this, 10));
        for (int i = 0; i < TAB_LABELS.length; i++) {
            final int index = i;
            TextView tab = new TextView(this);
            tab.setText(TAB_LABELS[i]);
            tab.setGravity(Gravity.CENTER);
            tab.setSingleLine(true);
            tab.setIncludeFontPadding(false);
            tab.setPadding(Ui.dp(this, 15), Ui.dp(this, 11), Ui.dp(this, 15), Ui.dp(this, 11));
            tab.setOnClickListener(new View.OnClickListener() {
                @Override
                public void onClick(View v) {
                    if (currentTab != index) {
                        Haptics.tick(v.getContext());
                        switchTab(index, index > currentTab ? 1 : -1);
                    }
                }
            });
            tabViews[i] = tab;
            tabBar.addView(tab, Ui.lp(ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT));
        }
        FrameLayout.LayoutParams lp = new FrameLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT,
                Gravity.BOTTOM | Gravity.CENTER_HORIZONTAL);
        lp.bottomMargin = Ui.dp(this, 12);
        root.addView(tabBar, lp);
        styleTabs();
    }

    private void styleTabs() {
        Theme.Palette palette = Theme.current;
        if (tabBar != null) tabBar.setBackground(Ui.pill(this, Theme.tabBarFill()));
        for (int i = 0; i < tabViews.length; i++) {
            TextView tab = tabViews[i];
            boolean selected = i == currentTab;
            tab.setTextSize(android.util.TypedValue.COMPLEX_UNIT_SP, selected ? 14f : 13f);
            if (selected) {
                tab.setTextColor(0xFFFFFFFF);
                tab.setTypeface(Ui.BOLD);
                tab.setBackground(Ui.pill(this, palette.primary));
                tab.setElevation(Ui.dp(this, 2));
            } else {
                tab.setTextColor(Theme.TEXT_SECONDARY);
                tab.setTypeface(Ui.MEDIUM);
                tab.setBackgroundColor(0x00000000);
                tab.setElevation(0f);
            }
        }
    }

    // MARK: - 页面切换

    private void showPage(int index, int direction, boolean animate) {
        TabPage page = pages[index];
        if (page == null) return;
        if (dirty[index]) {
            dirty[index] = false;
            page.refresh();
        }
        View view = page.getView();
        stage.removeAllViews();
        if (view.getParent() instanceof ViewGroup) {
            ((ViewGroup) view.getParent()).removeView(view);
        }
        stage.addView(view, new FrameLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));
        if (animate && direction != 0) {
            int width = stage.getWidth() > 0 ? stage.getWidth() : getResources().getDisplayMetrics().widthPixels;
            view.setTranslationX(direction * width * 0.22f);
            view.setAlpha(0.35f);
            view.animate().translationX(0f).alpha(1f).setDuration(230).setInterpolator(new DecelerateInterpolator()).start();
        } else {
            view.setTranslationX(0f);
            view.setAlpha(1f);
        }
    }

    public void switchTab(int index, int direction) {
        if (index < 0 || index >= TAB_LABELS.length || animating) return;
        currentTab = index;
        styleTabs();
        showPage(index, direction, true);
    }

    public void goTab(int index) {
        if (index < 0 || index >= TAB_LABELS.length) return;
        if (index != currentTab) Haptics.tick(this);
        switchTab(index, index > currentTab ? 1 : -1);
    }

    // MARK: - 状态回调

    @Override
    public void onStateChanged() {
        runOnUiThread(new Runnable() {
            @Override
            public void run() {
                applySystemBars();
                backdrop.invalidate();
                styleTabs();
                for (int i = 0; i < dirty.length; i++) dirty[i] = true;
                TabPage page = pages[currentTab];
                if (page != null) {
                    dirty[currentTab] = false;
                    page.refresh();
                }
            }
        });
    }

    public void onLoginSuccess() {
        onStateChanged();
    }

    // MARK: - 通知权限

    /** 打开系统通知：Android 13+ 先申请运行时权限；被系统设置禁用时引导去设置页。 */
    public void requestEnableNotifications(final Runnable onGranted) {
        if (Build.VERSION.SDK_INT >= 33) {
            if (checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
                pendingPermissionAction = onGranted;
                requestPermissions(new String[]{Manifest.permission.POST_NOTIFICATIONS}, REQUEST_NOTIFICATIONS);
                return;
            }
        }
        if (Notifier.areNotificationsEnabled(this)) {
            if (onGranted != null) onGranted.run();
            return;
        }
        Ui.toast(this, "系统关闭了本应用的通知，请在弹出的设置页里允许通知");
        try {
            Intent intent;
            if (Build.VERSION.SDK_INT >= 26) {
                intent = new Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS);
                intent.putExtra(Settings.EXTRA_APP_PACKAGE, getPackageName());
            } else {
                intent = new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:" + getPackageName()));
            }
            startActivity(intent);
        } catch (Exception ignored) {
        }
    }

    @Override
    public void onRequestPermissionsResult(int requestCode, String[] permissions, int[] grantResults) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults);
        if (requestCode != REQUEST_NOTIFICATIONS) return;
        boolean granted = grantResults.length > 0 && grantResults[0] == PackageManager.PERMISSION_GRANTED;
        Runnable action = pendingPermissionAction;
        pendingPermissionAction = null;
        if (granted && action != null) {
            action.run();
        } else if (!granted) {
            Ui.toast(this, "系统未授予通知权限，可在系统设置里重新开启");
            // 开关在等待授权时已被拨到开启，这里重绘界面让它回到真实状态
            onStateChanged();
        }
    }
}
