package com.nuownqyyy688.campusbox;

import android.content.Context;
import android.content.SharedPreferences;
import android.os.Handler;
import android.os.Looper;

import com.nuownqyyy688.campusbox.core.ApiException;
import com.nuownqyyy688.campusbox.core.CampusClient;
import com.nuownqyyy688.campusbox.core.DailyQuotes;
import com.nuownqyyy688.campusbox.core.Dates;
import com.nuownqyyy688.campusbox.core.ElectricityClient;
import com.nuownqyyy688.campusbox.core.Json;
import com.nuownqyyy688.campusbox.core.Models;
import com.nuownqyyy688.campusbox.core.NoticeClient;
import com.nuownqyyy688.campusbox.core.Planner;
import com.nuownqyyy688.campusbox.core.PublicApis;
import com.nuownqyyy688.campusbox.core.WebClient;
import com.nuownqyyy688.campusbox.core.WordData;

import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.CopyOnWriteArrayList;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/**
 * 应用状态与数据操作：SharedPreferences 持久化、后台线程访问网络、主线程通知界面刷新。
 * 进程内单例；页面通过 {@link #addListener} 订阅状态变化。
 */
public final class AppState {
    public interface Listener {
        void onStateChanged();
    }

    public interface LoginCallback {
        void onLoginResult(boolean success, String message, boolean captchaError);
    }

    public interface BytesCallback {
        void onBytes(byte[] data, String error);
    }

    private static final String PREFS = "gxufl_campus_box";
    private static volatile AppState instance;

    public static AppState get(Context context) {
        if (instance == null) {
            synchronized (AppState.class) {
                if (instance == null) {
                    instance = new AppState(context.getApplicationContext());
                }
            }
        }
        return instance;
    }

    private final Context context;
    private final SharedPreferences prefs;
    private final Handler main = new Handler(Looper.getMainLooper());
    private final ExecutorService io = Executors.newSingleThreadExecutor();
    private final CopyOnWriteArrayList<Listener> listeners = new CopyOnWriteArrayList<Listener>();

    // 数据
    public Models.TermKey selectedTerm = Models.TermKey.current(System.currentTimeMillis());
    public final Map<String, Models.TimetableSnapshot> snapshots = new LinkedHashMap<String, Models.TimetableSnapshot>();
    public List<Models.GradeRecord> grades = new ArrayList<Models.GradeRecord>();
    public Models.WeatherSnapshot weather;
    public List<Models.DailyForecast> forecast = new ArrayList<Models.DailyForecast>();
    public final Map<String, Models.DailyQuote> quoteCache = new LinkedHashMap<String, Models.DailyQuote>();
    public List<Models.SchoolNotice> schoolNotices = new ArrayList<Models.SchoolNotice>();
    public long noticesFetchedAt;
    public final Map<String, Long> termStarts = new LinkedHashMap<String, Long>();
    public boolean isAuthenticated;
    public String cookies = "";
    public long weatherUpdatedAt;

    // 宿舍电费（统一缴费中心）：学号密码只在内存中保留到退出登录，不落盘
    public String electricityRoom = "";
    public String electricityQuery = "";
    public final List<ElectricityClient.Meter> electricityMatches = new ArrayList<ElectricityClient.Meter>();
    public ElectricityClient.Balance electricityBalance;
    public boolean electricityLoading;
    public String electricityError = "";
    private String sessionUsername = "";
    private String sessionPassword = "";
    private String ipayToken = "";
    private long ipayTokenAt;
    private List<ElectricityClient.Node> ipayTree = new ArrayList<ElectricityClient.Node>();
    private List<ElectricityClient.Meter> ipayMeters = new ArrayList<ElectricityClient.Meter>();
    private long ipayMetersAt;

    // 设置
    public boolean notificationsEnabled;
    public boolean morningBriefEnabled;
    public int morningBriefMinutes = 420;
    public boolean firstClassReminderEnabled;
    public String paletteId = "aurora";
    /** 字体颜色：默认 / 墨黑 / 深灰 / 藏蓝 / 咖啡 / 梅紫 / 主题色。 */
    public String textToneId = "standard";
    /** 界面透明度：1 = 最通透，0.3 = 最实。 */
    public float transparency = 1f;
    /** 应用内触感反馈（点击 / 切换 / 确认时轻震），默认开启。 */
    public boolean hapticsEnabled = true;
    public String wordBookId = "base1";
    public String wordUnitId = "base1-unit-1";
    public String wordDayKey = "";
    public int wordCorrect;
    public int wordTotal;

    // 运行状态
    public boolean weatherLoading;
    public boolean noticesLoading;
    public boolean isSyncing;
    public boolean quoteFetchInFlight;
    public boolean gradeLoading;
    public String noticesError = "";
    public String syncError = "";
    public String gradeError = "";
    public List<WordData.WordBook> books = new ArrayList<WordData.WordBook>();

    private boolean bootstrapped;

    private AppState(Context context) {
        this.context = context;
        this.prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE);
        load();
    }

    // MARK: - 持久化

    private void load() {
        paletteId = prefs.getString("native.palette", "aurora");
        Theme.current = Theme.byId(paletteId);
        textToneId = prefs.getString("native.textTone", "standard");
        Theme.currentTone = Theme.toneById(textToneId);
        Theme.applyTextTone();
        transparency = Math.max(0.3f, Math.min(1f, prefs.getFloat("native.transparency", 1f)));
        Theme.transparency = transparency;
        Theme.applySurface();
        hapticsEnabled = prefs.getBoolean("native.haptics", true);
        Haptics.enabled = hapticsEnabled;
        notificationsEnabled = prefs.getBoolean("native.notifications", false);
        morningBriefEnabled = prefs.getBoolean("native.morningBrief", false);
        morningBriefMinutes = prefs.getInt("native.morningBriefMinutes", 420);
        firstClassReminderEnabled = prefs.getBoolean("native.firstClassReminder", false);
        isAuthenticated = prefs.getBoolean("native.isAuthenticated", false);
        cookies = prefs.getString("native.cookies", "");
        noticesFetchedAt = prefs.getLong("native.noticesFetchedAt", 0);
        wordBookId = prefs.getString("native.wordBook", "base1");
        wordUnitId = prefs.getString("native.wordUnit", "base1-unit-1");
        wordDayKey = prefs.getString("native.wordDayKey", "");
        wordCorrect = prefs.getInt("native.wordCorrect", 0);
        wordTotal = prefs.getInt("native.wordTotal", 0);
        electricityRoom = prefs.getString("native.electricityRoom", "");

        try {
            Models.TermKey term = Models.TermKey.fromMap(Json.parseObject(prefs.getString("native.selectedTerm", "{}")));
            if (term != null) selectedTerm = term;
        } catch (RuntimeException ignored) {
        }
        try {
            Map<String, Object> snapMap = Json.parseObject(prefs.getString("native.snapshots", "{}"));
            for (Map.Entry<String, Object> entry : snapMap.entrySet()) {
                Models.TimetableSnapshot snapshot = Models.TimetableSnapshot.fromMap(Json.asMap(entry.getValue()));
                if (snapshot != null) snapshots.put(entry.getKey(), snapshot);
            }
        } catch (RuntimeException ignored) {
        }
        grades = Models.GradeRecord.decodeList(prefs.getString("native.grades", "[]"));
        try {
            weather = Models.WeatherSnapshot.fromMap(Json.parseObject(prefs.getString("native.weather", "{}")));
        } catch (RuntimeException ignored) {
        }
        forecast = Models.DailyForecast.decodeList(prefs.getString("native.forecast", "[]"));
        quoteCache.putAll(Models.DailyQuote.decodeMap(prefs.getString("native.quoteCache", "{}")));
        schoolNotices = Models.SchoolNotice.decodeList(prefs.getString("native.notices", "[]"));
        try {
            Map<String, Object> starts = Json.parseObject(prefs.getString("native.termStarts", "{}"));
            for (Map.Entry<String, Object> entry : starts.entrySet()) {
                if (entry.getValue() instanceof Number) {
                    termStarts.put(entry.getKey(), ((Number) entry.getValue()).longValue());
                }
            }
        } catch (RuntimeException ignored) {
        }

        books = loadBooks();
        DailyQuotes.load(readAsset("quotes.json"));
        ensureWordSelection();
    }

    private List<WordData.WordBook> loadBooks() {
        try {
            return WordData.parse(readAsset("words.json"));
        } catch (Exception ex) {
            return new ArrayList<WordData.WordBook>();
        }
    }

    private String readAsset(String name) {
        try {
            InputStream in = context.getAssets().open(name);
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            byte[] buffer = new byte[8192];
            int read;
            while ((read = in.read(buffer)) != -1) out.write(buffer, 0, read);
            in.close();
            return new String(out.toByteArray(), "UTF-8");
        } catch (Exception ex) {
            return "";
        }
    }

    private void ensureWordSelection() {
        if (books.isEmpty()) return;
        if (WordData.findBook(books, wordBookId) == null) wordBookId = books.get(0).id;
        WordData.WordBook book = WordData.findBook(books, wordBookId);
        if (WordData.findUnitById(book, wordUnitId) == null) {
            if (!book.units.isEmpty()) wordUnitId = book.units.get(0).id;
        }
    }

    private void saveSnapshots() {
        Map<String, Object> out = new LinkedHashMap<String, Object>();
        for (Map.Entry<String, Models.TimetableSnapshot> entry : snapshots.entrySet()) {
            out.put(entry.getKey(), entry.getValue().toMap());
        }
        prefs.edit().putString("native.snapshots", Json.stringify(out)).apply();
    }

    private void saveTermStarts() {
        Map<String, Object> out = new LinkedHashMap<String, Object>();
        for (Map.Entry<String, Long> entry : termStarts.entrySet()) {
            out.put(entry.getKey(), entry.getValue());
        }
        prefs.edit().putString("native.termStarts", Json.stringify(out)).apply();
    }

    private void saveGrades() {
        prefs.edit().putString("native.grades", Models.GradeRecord.encodeList(grades)).apply();
    }

    private void saveQuoteCache() {
        prefs.edit().putString("native.quoteCache", Models.DailyQuote.encodeMap(quoteCache)).apply();
    }

    // MARK: - 监听

    public void addListener(Listener listener) {
        if (listener != null && !listeners.contains(listener)) listeners.add(listener);
    }

    public void removeListener(Listener listener) {
        listeners.remove(listener);
    }

    private void notifyChanged() {
        main.post(new Runnable() {
            @Override
            public void run() {
                for (Listener listener : listeners) {
                    try {
                        listener.onStateChanged();
                    } catch (RuntimeException ignored) {
                    }
                }
            }
        });
    }

    private void post(Runnable runnable) {
        main.post(runnable);
    }

    // MARK: - 派生数据

    public Models.TimetableSnapshot currentSnapshot() {
        return snapshots.get(selectedTerm.id());
    }

    public List<Models.Course> courses() {
        Models.TimetableSnapshot snapshot = currentSnapshot();
        return snapshot == null ? new ArrayList<Models.Course>() : snapshot.courses;
    }

    public List<Models.Exam> exams() {
        Models.TimetableSnapshot snapshot = currentSnapshot();
        return snapshot == null ? new ArrayList<Models.Exam>() : snapshot.exams;
    }

    public List<Models.TimeSlot> slots() {
        Models.TimetableSnapshot snapshot = currentSnapshot();
        if (snapshot != null && !snapshot.slots.isEmpty()) return snapshot.slots;
        return Models.TimeSlot.standard();
    }

    public Models.StudentProfile profile() {
        Models.TimetableSnapshot snapshot = currentSnapshot();
        return snapshot == null ? null : snapshot.profile;
    }

    public String displayName() {
        Models.StudentProfile profile = profile();
        if (profile != null && !profile.name.isEmpty()) return profile.name;
        return "广外同学";
    }

    public long selectedStartDate() {
        Long stored = termStarts.get(selectedTerm.id());
        long value = stored != null ? stored : Models.TermKey.defaultStart(selectedTerm);
        return Dates.weekStart(value);
    }

    public int currentWeek() {
        return Planner.weekNumber(Dates.now(), selectedStartDate());
    }

    public String greeting() {
        java.util.Calendar calendar = Dates.calendar();
        calendar.setTimeInMillis(Dates.now());
        return Planner.greeting(calendar.get(java.util.Calendar.HOUR_OF_DAY));
    }

    public List<Models.TermKey> termOptions() {
        return Models.TermKey.options(selectedTerm);
    }

    public WordData.WordBook selectedWordBook() {
        return WordData.findBook(books, wordBookId);
    }

    public WordData.WordUnit selectedWordUnit() {
        return WordData.findUnitById(selectedWordBook(), wordUnitId);
    }

    public void ensureWordStatsDay() {
        String today = Dates.dayKey(Dates.now());
        if (!today.equals(wordDayKey)) {
            wordDayKey = today;
            wordCorrect = 0;
            wordTotal = 0;
            prefs.edit().putString("native.wordDayKey", today).putInt("native.wordCorrect", 0).putInt("native.wordTotal", 0).apply();
        }
    }

    // MARK: - 启动流程

    public void bootstrap() {
        if (bootstrapped) return;
        bootstrapped = true;
        io.execute(new Runnable() {
            @Override
            public void run() {
                doRefreshWeather();
                doRefreshNotices(false);
                if (isAuthenticated && currentSnapshot() == null) {
                    doRefreshTimetable(true);
                }
                doSyncNotifications();
                notifyChanged();
            }
        });
    }

    // MARK: - 天气

    public void refreshWeather() {
        io.execute(new Runnable() {
            @Override
            public void run() {
                doRefreshWeather();
                notifyChanged();
            }
        });
    }

    private void doRefreshWeather() {
        weatherLoading = true;
        notifyChanged();
        try {
            Models.WeatherSnapshot value = PublicApis.fetchWeather(new WebClient());
            weather = value;
            weatherUpdatedAt = System.currentTimeMillis();
            prefs.edit().putString("native.weather", Json.stringify(value.toMap())).apply();
        } catch (Exception ignored) {
        }
        try {
            List<Models.DailyForecast> daily = PublicApis.fetchForecast(new WebClient());
            forecast = daily;
            prefs.edit().putString("native.forecast", Models.DailyForecast.encodeList(daily)).apply();
            doSyncNotifications();
        } catch (Exception ignored) {
        }
        weatherLoading = false;
    }

    // MARK: - 学校通知

    public void refreshNotices(final boolean force) {
        io.execute(new Runnable() {
            @Override
            public void run() {
                doRefreshNotices(force);
                notifyChanged();
            }
        });
    }

    private boolean doRefreshNotices(boolean force) {
        if (noticesLoading) return false;
        if (!force && !schoolNotices.isEmpty() && noticesFetchedAt > 0
                && System.currentTimeMillis() - noticesFetchedAt < 6 * 3600 * 1000L) {
            return true;
        }
        noticesLoading = true;
        noticesError = "";
        notifyChanged();
        try {
            List<Models.SchoolNotice> items = new NoticeClient().fetchNotices(12);
            if (items.isEmpty()) {
                noticesError = "暂时没有读到通知";
            } else {
                schoolNotices = items;
                noticesFetchedAt = System.currentTimeMillis();
                prefs.edit()
                        .putString("native.notices", Models.SchoolNotice.encodeList(items))
                        .putLong("native.noticesFetchedAt", noticesFetchedAt)
                        .apply();
                doSyncNotifications();
            }
            noticesLoading = false;
            return true;
        } catch (Exception ex) {
            noticesError = ex.getMessage() == null ? "通知加载失败" : ex.getMessage();
            noticesLoading = false;
            return false;
        }
    }

    // MARK: - 教务登录与同步

    public void fetchCaptcha(final BytesCallback callback) {
        io.execute(new Runnable() {
            @Override
            public void run() {
                try {
                    CampusClient client = new CampusClient(new WebClient());
                    final byte[] data = client.loadCaptcha();
                    cookies = client.exportCookies();
                    prefs.edit().putString("native.cookies", cookies).apply();
                    post(new Runnable() {
                        @Override
                        public void run() {
                            callback.onBytes(data, null);
                        }
                    });
                } catch (final Exception ex) {
                    post(new Runnable() {
                        @Override
                        public void run() {
                            callback.onBytes(null, ex.getMessage() == null ? "验证码加载失败" : ex.getMessage());
                        }
                    });
                }
            }
        });
    }

    public void loginAndSync(final String username, final String password, final String captcha, final LoginCallback callback) {
        io.execute(new Runnable() {
            @Override
            public void run() {
                try {
                    CampusClient client = new CampusClient(new WebClient());
                    client.importCookies(cookies);
                    client.login(username, password, captcha);
                    sessionUsername = username == null ? "" : username.trim();
                    sessionPassword = password == null ? "" : password;
                    ipayToken = "";
                    ipayTokenAt = 0;
                    ipayTree = new ArrayList<ElectricityClient.Node>();
                    ipayMeters = new ArrayList<ElectricityClient.Meter>();
                    ipayMetersAt = 0;
                    cookies = client.exportCookies();
                    isAuthenticated = true;
                    prefs.edit().putString("native.cookies", cookies).putBoolean("native.isAuthenticated", true).apply();
                    syncError = "";
                    try {
                        fetchTimetableWith(client, selectedTerm, true);
                    } catch (ApiException timetableError) {
                        if (timetableError.isSessionExpired()) throw timetableError;
                        syncError = timetableError.getMessage();
                    }
                    try {
                        List<Models.GradeRecord> records = client.fetchGrades();
                        grades = records;
                        saveGrades();
                    } catch (Exception ignored) {
                    }
                    final String name = displayName();
                    post(new Runnable() {
                        @Override
                        public void run() {
                            callback.onLoginResult(true, "欢迎回来，" + name, false);
                        }
                    });
                    notifyChanged();
                } catch (final ApiException ex) {
                    if (ex.isSessionExpired()) {
                        isAuthenticated = false;
                        prefs.edit().putBoolean("native.isAuthenticated", false).apply();
                    }
                    post(new Runnable() {
                        @Override
                        public void run() {
                            callback.onLoginResult(false, ex.getMessage(), ex.isCaptcha());
                        }
                    });
                    notifyChanged();
                } catch (final Exception ex) {
                    post(new Runnable() {
                        @Override
                        public void run() {
                            callback.onLoginResult(false, ex.getMessage() == null ? "登录失败，请稍后重试" : ex.getMessage(), false);
                        }
                    });
                }
            }
        });
    }

    public void refreshTimetable(final boolean silent) {
        if (!isAuthenticated) return;
        if (isSyncing) return;
        io.execute(new Runnable() {
            @Override
            public void run() {
                doRefreshTimetable(silent);
                notifyChanged();
            }
        });
    }

    private void doRefreshTimetable(boolean silent) {
        if (isSyncing) return;
        isSyncing = true;
        syncError = "";
        notifyChanged();
        CampusClient client = new CampusClient(new WebClient());
        client.importCookies(cookies);
        try {
            fetchTimetableWith(client, selectedTerm, false);
        } catch (ApiException ex) {
            if (ex.isSessionExpired()) {
                isAuthenticated = false;
                cookies = "";
                clearElectricitySession();
                prefs.edit().putBoolean("native.isAuthenticated", false).putString("native.cookies", "").apply();
                syncError = "登录状态已过期，请重新登录";
            } else {
                syncError = ex.getMessage();
            }
        } catch (Exception ex) {
            syncError = ex.getMessage() == null ? "同步失败" : ex.getMessage();
        } finally {
            isSyncing = false;
        }
        doSyncNotifications();
    }

    /** 拉取指定学期的课表 + 考试；登录后的首次同步与下拉/按钮同步共用。 */
    private void fetchTimetableWith(CampusClient client, Models.TermKey targetTerm, boolean fromLogin) throws ApiException {
        Models.TimetableSnapshot timetable = client.fetchTimetable(targetTerm);
        List<Models.Exam> fetchedExams;
        boolean examFailed = false;
        try {
            fetchedExams = client.fetchExams(targetTerm);
        } catch (ApiException ex) {
            if (ex.isSessionExpired()) throw ex;
            fetchedExams = new ArrayList<Models.Exam>();
            examFailed = true;
            syncError = "课表已同步，考试信息暂未获取：" + ex.getMessage();
        }
        Models.TimetableSnapshot old = snapshots.get(targetTerm.id());
        timetable.exams = examFailed ? (old == null ? new ArrayList<Models.Exam>() : old.exams) : fetchedExams;
        if (timetable.profile == null && old != null) timetable.profile = old.profile;
        timetable.fetchedAt = System.currentTimeMillis();
        snapshots.put(targetTerm.id(), timetable);
        saveSnapshots();
        cookies = client.exportCookies();
        prefs.edit().putString("native.cookies", cookies).apply();
        if (fromLogin) isSyncing = false;
    }

    public void refreshGrades() {
        if (!isAuthenticated || gradeLoading) return;
        gradeLoading = true;
        gradeError = "";
        notifyChanged();
        io.execute(new Runnable() {
            @Override
            public void run() {
                CampusClient client = new CampusClient(new WebClient());
                client.importCookies(cookies);
                try {
                    grades = client.fetchGrades();
                    saveGrades();
                    gradeError = "";
                } catch (ApiException ex) {
                    if (ex.isSessionExpired()) {
                        isAuthenticated = false;
                        prefs.edit().putBoolean("native.isAuthenticated", false).apply();
                        gradeError = "教务登录已过期，请重新登录";
                    } else {
                        gradeError = ex.getMessage();
                    }
                } catch (Exception ex) {
                    gradeError = "成绩刷新失败";
                }
                gradeLoading = false;
                notifyChanged();
            }
        });
    }

    public void logout() {
        isAuthenticated = false;
        cookies = "";
        clearElectricitySession();
        snapshots.clear();
        grades.clear();
        syncError = "";
        gradeError = "";
        prefs.edit().putBoolean("native.isAuthenticated", false).putString("native.cookies", "")
                .remove("native.snapshots").remove("native.grades").apply();
        notifyChanged();
        syncNotifications();
    }

    // MARK: - 偏好与学期

    public void setPalette(String id) {
        Theme.Palette palette = Theme.byId(id);
        paletteId = palette.id;
        Theme.current = palette;
        Theme.applyTextTone();
        prefs.edit().putString("native.palette", paletteId).apply();
        notifyChanged();
    }

    public void setTextTone(String id) {
        Theme.TextTone tone = Theme.toneById(id);
        textToneId = tone.id;
        Theme.currentTone = tone;
        Theme.applyTextTone();
        prefs.edit().putString("native.textTone", textToneId).apply();
        notifyChanged();
    }

    public void setTransparency(float value) {
        transparency = Math.max(0.3f, Math.min(1f, value));
        Theme.transparency = transparency;
        Theme.applySurface();
        prefs.edit().putFloat("native.transparency", transparency).apply();
        notifyChanged();
    }

    public void setHapticsEnabled(boolean value) {
        hapticsEnabled = value;
        Haptics.enabled = value;
        prefs.edit().putBoolean("native.haptics", value).apply();
        if (value) Haptics.tick(context);
        notifyChanged();
    }

    public void selectTerm(Models.TermKey term) {
        if (term == null || term.id().equals(selectedTerm.id())) return;
        selectedTerm = term;
        prefs.edit().putString("native.selectedTerm", Json.stringify(term.toMap())).apply();
        syncError = "";
        notifyChanged();
        if (isAuthenticated && snapshots.get(term.id()) == null) {
            refreshTimetable(true);
        } else {
            syncNotifications();
        }
    }

    public void setTermStart(long dayMillis) {
        long normalized = Dates.weekStart(dayMillis);
        termStarts.put(selectedTerm.id(), normalized);
        saveTermStarts();
        notifyChanged();
        syncNotifications();
    }

    public void resetTermStart() {
        termStarts.remove(selectedTerm.id());
        saveTermStarts();
        notifyChanged();
        syncNotifications();
    }

    public void setWordBook(String id) {
        WordData.WordBook book = WordData.findBook(books, id);
        if (book == null) return;
        wordBookId = book.id;
        if (!book.units.isEmpty()) wordUnitId = book.units.get(0).id;
        prefs.edit().putString("native.wordBook", wordBookId).putString("native.wordUnit", wordUnitId).apply();
        notifyChanged();
    }

    public void setWordUnit(String id) {
        WordData.WordUnit unit = WordData.findUnitById(selectedWordBook(), id);
        if (unit == null) return;
        wordUnitId = unit.id;
        prefs.edit().putString("native.wordUnit", wordUnitId).apply();
        notifyChanged();
    }

    public void recordWord(boolean correct) {
        ensureWordStatsDay();
        wordTotal++;
        if (correct) wordCorrect++;
        prefs.edit().putInt("native.wordTotal", wordTotal).putInt("native.wordCorrect", wordCorrect).apply();
    }

    // MARK: - 通知设置

    public void setNotificationsEnabled(boolean enabled) {
        notificationsEnabled = enabled;
        prefs.edit().putBoolean("native.notifications", enabled).apply();
        notifyChanged();
        syncNotifications();
    }

    public void setMorningBriefEnabled(boolean enabled) {
        morningBriefEnabled = enabled;
        prefs.edit().putBoolean("native.morningBrief", enabled).apply();
        notifyChanged();
        syncNotifications();
    }

    public void setMorningBriefMinutes(int minutes) {
        morningBriefMinutes = Math.max(0, Math.min(23 * 60 + 59, minutes));
        prefs.edit().putInt("native.morningBriefMinutes", morningBriefMinutes).apply();
        notifyChanged();
        syncNotifications();
    }

    public void setFirstClassReminderEnabled(boolean enabled) {
        firstClassReminderEnabled = enabled;
        prefs.edit().putBoolean("native.firstClassReminder", enabled).apply();
        notifyChanged();
        syncNotifications();
    }

    // MARK: - 通知排程

    public void syncNotifications() {
        io.execute(new Runnable() {
            @Override
            public void run() {
                doSyncNotifications();
            }
        });
    }

    private void doSyncNotifications() {
        fillMissingQuotes();
        long now = Dates.now();
        List<Models.MorningBriefDay> days = Planner.notificationDays(
                courses(), slots(), selectedStartDate(), forecast, quoteCache, schoolNotices,
                new Planner.QuoteFallback() {
                    @Override
                    public Models.DailyQuote quoteFor(long dayMillis) {
                        return DailyQuotes.quoteFor(dayMillis);
                    }
                }, now, 7);
        Notifier.schedule(context, days, notificationsEnabled, morningBriefEnabled, morningBriefMinutes,
                firstClassReminderEnabled, now);
    }

    /** 给未来一周补抓「一言」鼓励语；只补缺失日期，网络不可用时回退内置文案。 */
    private void fillMissingQuotes() {
        if (!morningBriefEnabled || !notificationsEnabled || quoteFetchInFlight) return;
        List<String> keys = new ArrayList<String>();
        for (int i = 0; i < 7; i++) keys.add(Dates.dayKey(Dates.addDays(Dates.startOfDay(Dates.now()), i)));
        List<String> missing = new ArrayList<String>();
        for (String key : keys) {
            if (!quoteCache.containsKey(key)) missing.add(key);
        }
        if (missing.isEmpty()) return;
        quoteFetchInFlight = true;
        try {
            Set<String> used = new LinkedHashSet<String>();
            for (Models.DailyQuote quote : quoteCache.values()) used.add(quote.text);
            List<Models.DailyQuote> fetched = PublicApis.fetchQuoteBatch(new WebClient(), missing.size(), used);
            if (fetched.isEmpty()) return;
            for (int i = 0; i < fetched.size() && i < missing.size(); i++) {
                quoteCache.put(missing.get(i), fetched.get(i));
            }
            Set<String> keep = new LinkedHashSet<String>();
            long today = Dates.startOfDay(Dates.now());
            for (int i = 0; i < 10; i++) keep.add(Dates.dayKey(Dates.addDays(today, i)));
            List<String> remove = new ArrayList<String>();
            for (String key : quoteCache.keySet()) {
                if (!keep.contains(key)) remove.add(key);
            }
            for (String key : remove) quoteCache.remove(key);
            saveQuoteCache();
            notifyChanged();
        } finally {
            quoteFetchInFlight = false;
        }
    }

    /** 供开机广播等无界面场景调用：重新按当前设置排通知。 */
    public void rescheduleFromAlarm() {
        syncNotifications();
    }

    public boolean notificationsAllowed() {
        return Notifier.areNotificationsEnabled(context);
    }

    // MARK: - 宿舍电费（统一缴费中心）

    private void clearElectricitySession() {
        sessionUsername = "";
        sessionPassword = "";
        ipayToken = "";
        ipayTokenAt = 0;
        ipayTree = new ArrayList<ElectricityClient.Node>();
        ipayMeters = new ArrayList<ElectricityClient.Meter>();
        ipayMetersAt = 0;
        electricityMatches.clear();
        electricityBalance = null;
        electricityError = "";
        electricityLoading = false;
    }

    /** 电费查询用的是学校统一认证的学号与密码；退出登录或登录过期后需要重新登录。 */
    public boolean electricityNeedsLogin() {
        return sessionUsername.isEmpty() || sessionPassword.isEmpty();
    }

    /** 「选择电表」加载电表树的回调（主线程）。 */
    public interface ElectricityTreeCallback {
        void onTree(List<ElectricityClient.Node> tree, String message);
    }

    /** 「选择电表」逐级选择用：加载完整的电表树（10 分钟内复用缓存），回调在主线程执行。 */
    public void loadElectricityTree(final ElectricityTreeCallback callback) {
        if (callback == null) return;
        if (electricityNeedsLogin()) {
            callback.onTree(null, "请先登录教务账号，再查询电费");
            return;
        }
        io.execute(new Runnable() {
            @Override
            public void run() {
                try {
                    final List<ElectricityClient.Node> nodes = ensureIpayTree(false);
                    main.post(new Runnable() {
                        @Override
                        public void run() {
                            callback.onTree(nodes, "");
                        }
                    });
                } catch (ApiException ex) {
                    final String message = electricityMessage(ex);
                    main.post(new Runnable() {
                        @Override
                        public void run() {
                            callback.onTree(null, message);
                        }
                    });
                } catch (Exception ex) {
                    main.post(new Runnable() {
                        @Override
                        public void run() {
                            callback.onTree(null, "电费查询失败，请稍后重试");
                        }
                    });
                }
            }
        });
    }

    public void queryElectricity(final String keyword) {
        final String q = keyword == null ? "" : keyword.trim();
        electricityQuery = q;
        if (q.isEmpty()) {
            electricityError = "请输入宿舍房间号，例如：1号宿舍楼101";
            notifyChanged();
            return;
        }
        if (electricityNeedsLogin()) {
            electricityError = "请先登录教务账号，再查询电费";
            electricityMatches.clear();
            electricityBalance = null;
            notifyChanged();
            return;
        }
        if (electricityLoading) return;
        electricityLoading = true;
        electricityError = "";
        electricityMatches.clear();
        electricityBalance = null;
        notifyChanged();
        io.execute(new Runnable() {
            @Override
            public void run() {
                try {
                    List<ElectricityClient.Meter> meters = ensureIpayMeters(false);
                    List<ElectricityClient.Meter> matches = ElectricityClient.search(meters, q);
                    if (matches.isEmpty()) {
                        electricityError = "没有找到「" + q + "」对应的电表，检查一下房间号（例如 1号宿舍楼101）";
                    } else if (matches.size() == 1) {
                        electricityBalance = fetchElectricityBalance(matches.get(0));
                        saveElectricityRoom(matches.get(0).name);
                    } else {
                        for (int i = 0; i < matches.size() && i < 15; i++) electricityMatches.add(matches.get(i));
                    }
                } catch (ApiException ex) {
                    electricityError = electricityMessage(ex);
                } catch (Exception ex) {
                    electricityError = "电费查询失败，请稍后重试";
                }
                electricityLoading = false;
                notifyChanged();
            }
        });
    }

    public void selectElectricityMeter(final ElectricityClient.Meter meter) {
        if (meter == null || electricityLoading) return;
        electricityLoading = true;
        electricityError = "";
        notifyChanged();
        io.execute(new Runnable() {
            @Override
            public void run() {
                try {
                    electricityBalance = fetchElectricityBalance(meter);
                    electricityMatches.clear();
                    saveElectricityRoom(meter.name);
                } catch (ApiException ex) {
                    electricityError = electricityMessage(ex);
                } catch (Exception ex) {
                    electricityError = "电费查询失败，请稍后重试";
                }
                electricityLoading = false;
                notifyChanged();
            }
        });
    }

    public void refreshElectricityBalance() {
        if (electricityBalance != null && electricityBalance.meter != null) {
            selectElectricityMeter(electricityBalance.meter);
        } else {
            queryElectricity(electricityQuery.isEmpty() ? electricityRoom : electricityQuery);
        }
    }

    public void clearElectricityResult() {
        electricityBalance = null;
        electricityMatches.clear();
        electricityError = "";
        notifyChanged();
    }

    private void saveElectricityRoom(String room) {
        electricityRoom = room == null ? "" : room;
        electricityQuery = electricityRoom;
        prefs.edit().putString("native.electricityRoom", electricityRoom).apply();
    }

    private void ensureIpayToken(boolean force) throws ApiException {
        if (!force && !ipayToken.isEmpty()) return;
        if (electricityNeedsLogin()) throw new ApiException(ApiException.NEED_LOGIN, "请先登录教务账号，再查询电费");
        try {
            ipayToken = new ElectricityClient().login(sessionUsername, sessionPassword);
            ipayTokenAt = System.currentTimeMillis();
        } catch (ApiException ex) {
            if (ex.kind == ApiException.CREDENTIALS) {
                throw new ApiException(ApiException.NEED_LOGIN, "缴费中心登录失败，请重新登录教务账号");
            }
            throw ex;
        }
    }

    /** 电表树约 7400 个房间，拉一次缓存 10 分钟；摊平后的列表与树共用同一份缓存。 */
    private List<ElectricityClient.Node> ensureIpayTree(boolean force) throws ApiException {
        if (!force && !ipayTree.isEmpty() && System.currentTimeMillis() - ipayMetersAt < 10 * 60 * 1000L) {
            return ipayTree;
        }
        ensureIpayToken(false);
        try {
            setIpayTree(new ElectricityClient().fetchTree(ipayToken));
            return ipayTree;
        } catch (ApiException ex) {
            if (ex.needsLogin()) {
                ensureIpayToken(true);
                setIpayTree(new ElectricityClient().fetchTree(ipayToken));
                return ipayTree;
            }
            throw ex;
        }
    }

    private void setIpayTree(List<ElectricityClient.Node> tree) {
        ipayTree = tree;
        ipayMeters = ElectricityClient.flatten(tree);
        ipayMetersAt = System.currentTimeMillis();
    }

    private List<ElectricityClient.Meter> ensureIpayMeters(boolean force) throws ApiException {
        if (!force && !ipayMeters.isEmpty() && System.currentTimeMillis() - ipayMetersAt < 10 * 60 * 1000L) {
            return ipayMeters;
        }
        return ElectricityClient.flatten(ensureIpayTree(force));
    }

    private ElectricityClient.Balance fetchElectricityBalance(ElectricityClient.Meter meter) throws ApiException {
        ensureIpayToken(false);
        try {
            return new ElectricityClient().fetchBalance(ipayToken, meter);
        } catch (ApiException ex) {
            if (ex.needsLogin()) {
                ensureIpayToken(true);
                return new ElectricityClient().fetchBalance(ipayToken, meter);
            }
            throw ex;
        }
    }

    private String electricityMessage(ApiException ex) {
        if (ex.needsLogin()) return ex.getMessage();
        return ex.getMessage() == null ? "电费查询失败，请稍后重试" : ex.getMessage();
    }

    public Context getContext() {
        return context;
    }
}
