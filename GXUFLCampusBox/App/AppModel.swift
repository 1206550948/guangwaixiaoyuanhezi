import Foundation
import Observation
import SwiftUI
import UserNotifications

enum AppSheet: Identifiable {
    case login
    case reminders
    case grades
    case weather
    case map
    case hotWater
    case electricityPicker
    case memo(Memo)

    var id: String {
        switch self {
        case .login: return "login"
        case .reminders: return "reminders"
        case .grades: return "grades"
        case .weather: return "weather"
        case .map: return "map"
        case .hotWater: return "hotWater"
        case .electricityPicker: return "electricityPicker"
        case .memo(let memo): return "memo-\(memo.id.uuidString)"
        }
    }
}

@MainActor
@Observable
final class AppModel {
    var selectedTab: AppTab = .home
    var sheet: AppSheet?
    var palette: AppPalette = .aurora
    var appearance: AppearanceMode = .system
    /// 字体颜色（默认 / 墨黑 / 深灰 / 藏蓝 / 咖啡 / 莓紫 / 主题色）。
    var textTone: TextTone = .standard
    /// 界面透明度：1 = 最通透（默认液态玻璃），0.3 = 最实。
    var surfaceTransparency: Double = 1
    var hapticsEnabled = true
    var notificationsEnabled = true
    var morningBriefEnabled = true
    var morningBriefMinutes = 7 * 60
    var firstClassReminderEnabled = true
    var selectedTerm: TermKey = .current()
    var snapshots: [String: TimetableSnapshot] = [:]
    var grades: [GradeRecord] = []
    var gradeFetchedAt: Date?
    var gradeStatus: LoadState = .idle
    var gradeError: String?
    var weather: WeatherSnapshot?
    var forecast: [DailyForecast] = []
    /// 一言在线鼓励语缓存：dayKey → 文案。进入未来 7 天窗口时自动补抓，离线回退内置文案。
    var quoteCache: [String: DailyQuote] = [:]
    /// 学校教育教学事务部通知公告（含调课重点与摘抄出的调课日期）。
    var schoolNotices: [SchoolNotice] = []
    var noticesFetchedAt: Date?
    var noticesLoading = false
    var noticesError: String?
    var weatherLoading = false
    var weatherError: String?
    var memos: [Memo] = []
    var wordStats = WordStats()
    var selectedWordBookId = "base1"
    var selectedWordUnitId = "base1-unit-1"
    var termStarts: [String: Date] = [:]
    var isAuthenticated = false
    var isSyncing = false
    var syncError: String?
    var toast: ToastItem?
    var scheduleMode: ScheduleSegment = .courses
    @ObservationIgnored let hotWater = HotWaterModel()
    /// 宿舍电费（统一缴费中心）：学号与密码只在内存中保留到退出登录，不写入磁盘。
    var electricityRoom = ""
    var electricityQuery = ""
    var electricityMatches: [ElectricityMeter] = []
    var electricityBalance: ElectricityBalance?
    var electricityLoading = false
    var electricityError: String?
    /// 电表树（校区 → 楼栋 / 园区 → 房间 → 电表），「选择电表」逐级点选用；只保存在内存。
    var electricityTree: [ElectricityNode] = []
    var electricityTreeLoading = false
    var electricityTreeError: String?
    @ObservationIgnored private var sessionUsername: String?
    @ObservationIgnored private var sessionPassword: String?
    @ObservationIgnored private var ipayToken: String?
    @ObservationIgnored private var ipayTreeAt: Date?

    @ObservationIgnored private let defaults = UserDefaults.standard
    @ObservationIgnored private let service = CampusService()
    @ObservationIgnored private var didBootstrap = false
    @ObservationIgnored private var toastTask: Task<Void, Never>?
    @ObservationIgnored private var quoteFetchInFlight = false

    enum Keys {
        static let palette = "native.palette.v1"
        static let appearance = "native.appearance.v1"
        static let textTone = "native.textTone.v1"
        static let transparency = "native.transparency.v1"
        static let haptics = "native.haptics.v1"
        static let notifications = "native.notifications.v1"
        static let morningBrief = "native.morningBrief.v1"
        static let morningBriefMinutes = "native.morningBriefMinutes.v1"
        static let firstClassReminder = "native.firstClassReminder.v1"
        static let selectedTerm = "native.selectedTerm.v1"
        static let snapshots = "native.snapshots.v1"
        static let grades = "native.grades.v1"
        static let gradeFetchedAt = "native.gradeFetchedAt.v1"
        static let weather = "native.weather.v1"
        static let forecast = "native.forecast.v1"
        static let quoteCache = "native.quoteCache.v1"
        static let notices = "native.schoolNotices.v1"
        static let noticesFetchedAt = "native.noticesFetchedAt.v1"
        static let memos = "native.memos.v1"
        static let wordStats = "native.wordStats.v1"
        static let wordBook = "native.wordBook.v1"
        static let wordUnit = "native.wordUnit.v1"
        static let termStarts = "native.termStarts.v1"
        static let termStartsVersion = "native.termStarts.version.v1"
        static let isAuthenticated = "native.isAuthenticated.v1"
        static let electricityRoom = "native.electricityRoom.v1"
    }

    init() {
        if let raw = defaults.string(forKey: Keys.palette), let value = AppPalette(rawValue: raw) {
            palette = value
        }
        if let raw = defaults.string(forKey: Keys.appearance), let value = AppearanceMode(rawValue: raw) {
            appearance = value
        }
        if let raw = defaults.string(forKey: Keys.textTone), let value = TextTone(rawValue: raw) {
            textTone = value
        }
        if defaults.object(forKey: Keys.transparency) != nil {
            surfaceTransparency = min(1, max(0.3, defaults.double(forKey: Keys.transparency)))
        }
        if defaults.object(forKey: Keys.haptics) != nil {
            hapticsEnabled = defaults.bool(forKey: Keys.haptics)
        }
        if defaults.object(forKey: Keys.notifications) != nil {
            notificationsEnabled = defaults.bool(forKey: Keys.notifications)
        }
        if defaults.object(forKey: Keys.morningBrief) != nil {
            morningBriefEnabled = defaults.bool(forKey: Keys.morningBrief)
        }
        if defaults.object(forKey: Keys.morningBriefMinutes) != nil {
            morningBriefMinutes = defaults.integer(forKey: Keys.morningBriefMinutes)
        }
        if defaults.object(forKey: Keys.firstClassReminder) != nil {
            firstClassReminderEnabled = defaults.bool(forKey: Keys.firstClassReminder)
        }
        if let value = Self.decode(TermKey.self, data: defaults.data(forKey: Keys.selectedTerm)) {
            selectedTerm = value
        }
        snapshots = Self.decode([String: TimetableSnapshot].self, data: defaults.data(forKey: Keys.snapshots)) ?? [:]
        grades = Self.decode([GradeRecord].self, data: defaults.data(forKey: Keys.grades)) ?? []
        gradeFetchedAt = defaults.object(forKey: Keys.gradeFetchedAt) as? Date
        weather = Self.decode(WeatherSnapshot.self, data: defaults.data(forKey: Keys.weather))
        forecast = Self.decode([DailyForecast].self, data: defaults.data(forKey: Keys.forecast)) ?? []
        quoteCache = Self.decode([String: DailyQuote].self, data: defaults.data(forKey: Keys.quoteCache)) ?? [:]
        schoolNotices = Self.decode([SchoolNotice].self, data: defaults.data(forKey: Keys.notices)) ?? []
        noticesFetchedAt = defaults.object(forKey: Keys.noticesFetchedAt) as? Date
        memos = Self.decode([Memo].self, data: defaults.data(forKey: Keys.memos)) ?? []
        wordStats = Self.decode(WordStats.self, data: defaults.data(forKey: Keys.wordStats)) ?? WordStats()
        if let book = defaults.string(forKey: Keys.wordBook), WordLibrary.book(id: book) != nil {
            selectedWordBookId = book
        }
        if let unit = defaults.string(forKey: Keys.wordUnit),
           WordLibrary.unit(bookId: selectedWordBookId, unitId: unit) != nil {
            selectedWordUnitId = unit
        } else if let first = WordLibrary.book(id: selectedWordBookId)?.units.first {
            selectedWordUnitId = first.id
        }
        termStarts = Self.decode([String: Date].self, data: defaults.data(forKey: Keys.termStarts)) ?? [:]
        // v1 在安装时可能把 2026 秋的错误默认值 9 月 7 日写进了 termStarts。
        // 只迁移这一个旧默认值；用户主动选择的其他日期一律保留。
        if defaults.integer(forKey: Keys.termStartsVersion) < 2 {
            if let legacy = termStarts["2026-3"], DateSupport.dayKey(legacy) == "2026-09-07" {
                termStarts.removeValue(forKey: "2026-3")
                save(termStarts, key: Keys.termStarts)
            }
            defaults.set(2, forKey: Keys.termStartsVersion)
        }
        isAuthenticated = defaults.bool(forKey: Keys.isAuthenticated)
        electricityRoom = defaults.string(forKey: Keys.electricityRoom) ?? ""
        gradeStatus = grades.isEmpty ? .idle : .loaded
    }

    // MARK: - 派生状态

    var currentSnapshot: TimetableSnapshot? { snapshots[selectedTerm.id] }
    var courses: [Course] { currentSnapshot?.courses ?? [] }
    var exams: [Exam] { currentSnapshot?.exams ?? [] }
    var profile: StudentProfile? { currentSnapshot?.profile }

    var slots: [TimeSlot] {
        if let values = currentSnapshot?.slots, !values.isEmpty { return values }
        return TimeSlot.standard
    }

    var termOptions: [TermKey] { TermKey.options(for: selectedTerm) }

    var selectedStartDate: Date {
        get {
            DateSupport.weekStart(
                for: termStarts[selectedTerm.id] ?? TermKey.defaultStart(for: selectedTerm)
            )
        }
        set {
            let normalized = DateSupport.weekStart(for: newValue)
            termStarts[selectedTerm.id] = normalized
            save(termStarts, key: Keys.termStarts)
            Task { await syncNotifications() }
        }
    }

    var greeting: String {
        let hour = DateSupport.calendar.component(.hour, from: Date())
        switch hour {
        case 5..<11: return "早上好"
        case 11..<13: return "中午好"
        case 13..<18: return "下午好"
        default: return "晚上好"
        }
    }

    var displayName: String {
        if let name = profile?.name, !name.isEmpty { return name }
        return "广外同学"
    }

    var currentWeek: Int {
        weekNumber(on: Date())
    }

    var pendingMemos: [Memo] {
        memos.filter { !$0.isDone }.sorted { $0.dueAt < $1.dueAt }
    }

    var completedMemos: [Memo] {
        memos.filter { $0.isDone }.sorted { $0.dueAt > $1.dueAt }
    }

    var nextMemo: Memo? { pendingMemos.first }

    var todayWordStats: WordStats {
        wordStats.dayKey == DateSupport.dayKey(Date()) ? wordStats : WordStats()
    }

    var reminders: [ReminderItem] {
        let now = Date()
        var items: [ReminderItem] = []

        for occurrence in upcomingCourseOccurrences(limit: 4, from: now) {
            let room = occurrence.course.room.isEmpty ? "地点待定" : occurrence.course.room
            items.append(ReminderItem(
                id: "course-\(occurrence.id)",
                kind: .course,
                title: occurrence.course.name,
                subtitle: "\(room) · 第 \(occurrence.course.startSection)–\(occurrence.course.endSection) 节",
                date: occurrence.start,
                symbol: "book.closed.fill",
                destination: .schedule
            ))
        }

        for memo in pendingMemos {
            items.append(ReminderItem(
                id: "memo-\(memo.id.uuidString)",
                kind: .memo,
                title: memo.title,
                subtitle: memo.note.isEmpty ? "备忘录" : memo.note,
                date: memo.dueAt,
                symbol: "checklist",
                destination: .study
            ))
        }

        for pair in upcomingExamPairs(limit: 3) {
            let room = pair.exam.room.isEmpty ? "考场待定" : pair.exam.room
            items.append(ReminderItem(
                id: "exam-\(pair.exam.id)",
                kind: .exam,
                title: pair.exam.name,
                subtitle: "\(pair.exam.startTime.isEmpty ? "时间待定" : pair.exam.startTime) · \(room)",
                date: pair.start,
                symbol: "graduationcap.fill",
                destination: .schedule
            ))
        }

        return items.sorted { $0.date < $1.date }
    }

    // MARK: - 课表计算

    func weekNumber(on date: Date) -> Int {
        let calendar = DateSupport.calendar
        let start = DateSupport.weekStart(for: selectedStartDate)
        let target = calendar.startOfDay(for: date)
        let days = calendar.dateComponents([.day], from: start, to: target).day ?? 0
        if days < 0 { return 1 }
        return days / 7 + 1
    }

    func courses(on weekday: Int, week: Int? = nil) -> [Course] {
        let targetWeek = week ?? currentWeek
        return courses
            .filter { course in
                course.weekday == weekday && (course.weeks.isEmpty || course.weeks.contains(targetWeek))
            }
            .sorted { lhs, rhs in
                if lhs.startSection != rhs.startSection { return lhs.startSection < rhs.startSection }
                return lhs.name.localizedCompare(rhs.name) == .orderedAscending
            }
    }

    func slot(for section: Int) -> TimeSlot {
        slots.first(where: { $0.section == section }) ?? TimeSlot.fallback(section: section)
    }

    func startTime(for course: Course) -> String {
        let value = slot(for: course.startSection).start
        return value.isEmpty ? "待定" : value
    }

    func endTime(for course: Course) -> String {
        let value = slot(for: course.endSection).end
        return value.isEmpty ? "待定" : value
    }

    func timeRange(for course: Course) -> String {
        "\(startTime(for: course))–\(endTime(for: course))"
    }

    func weeksText(for course: Course) -> String {
        if !course.rawWeeks.isEmpty { return course.rawWeeks }
        guard let first = course.weeks.first, let last = course.weeks.last else { return "全学期" }
        return first == last ? "第 \(first) 周" : "第 \(first)–\(last) 周"
    }

    func upcomingCourseOccurrences(limit: Int = 4, from now: Date = .now) -> [CourseNow] {
        guard limit > 0 else { return [] }
        let calendar = DateSupport.calendar
        let today = calendar.startOfDay(for: now)
        var results: [CourseNow] = []
        for offset in 0..<8 {
            guard results.count < limit else { break }
            guard let day = calendar.date(byAdding: .day, value: offset, to: today) else { continue }
            let week = weekNumber(on: day)
            let weekday = DateSupport.isoWeekday(day)
            for course in courses(on: weekday, week: week) {
                guard
                    let start = DateSupport.combine(day: day, time: slot(for: course.startSection).start),
                    let end = DateSupport.combine(day: day, time: slot(for: course.endSection).end),
                    end > now
                else {
                    continue
                }
                results.append(CourseNow(
                    course: course,
                    start: start,
                    end: end,
                    isNow: now >= start && now < end
                ))
                if results.count >= limit { break }
            }
        }
        return results
    }

    func currentOrNextCourse(from now: Date = .now) -> CourseNow? {
        upcomingCourseOccurrences(limit: 1, from: now).first
    }

    func todayCourseCount(from now: Date = .now) -> Int {
        courses(on: DateSupport.isoWeekday(now), week: weekNumber(on: now)).count
    }

    func nextFreeGap(from now: Date = .now) -> FreeGap? {
        let calendar = DateSupport.calendar
        let dayStart = calendar.startOfDay(for: now)
        guard let dayEnd = calendar.date(bySettingHour: 22, minute: 0, second: 0, of: now),
              dayEnd > now else {
            return nil
        }
        let todayCourses = courses(on: DateSupport.isoWeekday(now), week: weekNumber(on: now))
        var intervals: [(Date, Date)] = []
        for course in todayCourses {
            guard
                let start = DateSupport.combine(day: dayStart, time: slot(for: course.startSection).start),
                let end = DateSupport.combine(day: dayStart, time: slot(for: course.endSection).end),
                end > now
            else {
                continue
            }
            intervals.append((start, end))
        }
        intervals.sort { $0.0 < $1.0 }

        var cursor = now
        for (start, end) in intervals {
            if start > dayEnd { break }
            if start.timeIntervalSince(cursor) >= 45 * 60 {
                return FreeGap(start: cursor, end: start)
            }
            cursor = max(cursor, end)
            if cursor >= dayEnd { return nil }
        }
        if dayEnd.timeIntervalSince(cursor) >= 45 * 60 {
            return FreeGap(start: cursor, end: dayEnd)
        }
        return nil
    }

    func examDate(for exam: Exam) -> Date? {
        DateSupport.examDate(exam)
    }

    private func upcomingExamPairs(limit: Int = 3) -> [(exam: Exam, start: Date)] {
        let now = Date()
        let pairs = exams.compactMap { exam -> (exam: Exam, start: Date)? in
            guard let start = DateSupport.examDate(exam), start > now else { return nil }
            return (exam, start)
        }
        .sorted { $0.start < $1.start }
        return Array(pairs.prefix(limit))
    }

    var nextExam: Exam? {
        upcomingExamPairs(limit: 1).first?.exam
    }

    var nextExamDate: Date? {
        upcomingExamPairs(limit: 1).first?.start
    }

    // MARK: - 启动、天气与成绩

    func bootstrap() async {
        guard !didBootstrap else { return }
        didBootstrap = true
        await refreshWeather()
        await refreshNotices()
        if isAuthenticated {
            if currentSnapshot == nil {
                await refreshTimetable(silent: true)
            }
            await refreshGrades(silent: true)
        }
        if notificationsEnabled {
            _ = await ensureNotificationAuthorization()
        }
        await syncNotifications()
    }

    func refreshWeather() async {
        guard !weatherLoading else { return }
        weatherLoading = true
        weatherError = nil
        defer { weatherLoading = false }
        do {
            let value = try await WeatherService.fetch()
            weather = value
            save(value, key: Keys.weather)
        } catch is CancellationError {
            return
        } catch {
            weatherError = error.localizedDescription
        }
        if let daily = try? await WeatherService.fetchForecast() {
            forecast = daily
            save(daily, key: Keys.forecast)
            await syncNotifications()
        }
    }

    // MARK: - 学校通知

    /// 抓取学校通知公告（默认 6 小时内复用缓存），并重排晨间简报，把调课信息带进对应日期的晨报。
    func refreshNotices(force: Bool = false) async {
        guard !noticesLoading else { return }
        if !force, !schoolNotices.isEmpty, let fetched = noticesFetchedAt,
           Date().timeIntervalSince(fetched) < 6 * 3600 {
            return
        }
        noticesLoading = true
        noticesError = nil
        defer { noticesLoading = false }
        do {
            let items = try await NoticeService.fetchNotices(limit: 12)
            guard !items.isEmpty else {
                noticesError = "暂时没有读到通知"
                return
            }
            schoolNotices = items
            noticesFetchedAt = Date()
            save(items, key: Keys.notices)
            if let noticesFetchedAt {
                defaults.set(noticesFetchedAt, forKey: Keys.noticesFetchedAt)
            }
            await syncNotifications()
        } catch is CancellationError {
            return
        } catch {
            noticesError = error.localizedDescription
        }
    }

    /// 某一天需要出现在晨报里的调课摘抄（最多 2 条，来自不同通知）。
    func adjustmentLines(on day: Date) -> [String] {
        let key = DateSupport.dayKey(day)
        var lines: [String] = []
        for notice in schoolNotices {
            let texts = notice.adjustments
                .filter { $0.dayKey == key }
                .map(\.text)
                .filter { !$0.isEmpty }
            guard let text = texts.first else { continue }
            let merged = texts.count > 1 ? texts.prefix(2).joined(separator: "；") : text
            if !lines.contains(merged) {
                lines.append(merged)
            }
            if lines.count >= 2 { break }
        }
        return lines
    }

    func fetchCaptcha() async throws -> Data {
        try await service.loadCaptcha()
    }

    func loginAndSync(username: String, password: String, captcha: String) async throws {
        try await service.login(username: username, password: password, captcha: captcha)
        sessionUsername = username.trimmingCharacters(in: .whitespacesAndNewlines)
        sessionPassword = password
        ipayToken = nil
        ipayTreeAt = nil
        electricityTree = []
        electricityTreeError = nil
        isAuthenticated = true
        defaults.set(true, forKey: Keys.isAuthenticated)
        syncError = nil
        await refreshTimetable(silent: true)
        await refreshGrades(silent: true)
        if let message = syncError, currentSnapshot == nil {
            showToast(message, symbol: "exclamationmark.triangle.fill")
        } else if let message = gradeError, grades.isEmpty, gradeStatus == .needsLogin {
            showToast(message, symbol: "exclamationmark.triangle.fill")
        } else {
            showToast("欢迎回来，\(displayName)", symbol: "sparkles")
        }
    }

    func selectTerm(_ term: TermKey) async {
        guard term != selectedTerm else { return }
        selectedTerm = term
        save(term, key: Keys.selectedTerm)
        syncError = nil
        if snapshots[term.id] == nil && isAuthenticated {
            await refreshTimetable(silent: true)
        }
        await syncNotifications()
    }

    func refreshTimetable(silent: Bool = false) async {
        guard isAuthenticated else {
            if !silent {
                sheet = .login
            }
            return
        }
        guard !isSyncing else { return }
        isSyncing = true
        syncError = nil
        defer { isSyncing = false }

        let targetTerm = selectedTerm
        do {
            let timetable = try await service.fetchTimetable(term: targetTerm)
            var fetchedExams: [Exam] = []
            var examFetchFailed = false
            do {
                fetchedExams = try await service.fetchExams(term: targetTerm)
            } catch is CancellationError {
                throw CancellationError()
            } catch CampusError.sessionExpired {
                throw CampusError.sessionExpired
            } catch {
                examFetchFailed = true
                syncError = "课表已同步，考试信息暂未获取：\(error.localizedDescription)"
            }
            guard targetTerm == selectedTerm else { return }
            let oldProfile = snapshots[targetTerm.id]?.profile
            let existingExams = snapshots[targetTerm.id]?.exams ?? []
            let snapshot = TimetableSnapshot(
                courses: timetable.courses,
                exams: examFetchFailed ? existingExams : fetchedExams,
                slots: timetable.slots,
                profile: timetable.profile ?? oldProfile,
                fetchedAt: Date()
            )
            snapshots[targetTerm.id] = snapshot
            save(snapshots, key: Keys.snapshots)
            if !silent && syncError == nil {
                showToast("已同步 \(timetable.courses.count) 门课程", symbol: "calendar.badge.checkmark")
            }
            await syncNotifications()
        } catch is CancellationError {
            return
        } catch CampusError.sessionExpired {
            isAuthenticated = false
            clearElectricitySession()
            defaults.set(false, forKey: Keys.isAuthenticated)
            if gradeStatus != .loading { gradeStatus = .needsLogin }
            syncError = "登录状态已过期，请重新登录"
            if !silent {
                showToast("登录已过期，请重新登录", symbol: "lock.fill")
            }
        } catch {
            syncError = error.localizedDescription
            if !silent {
                showToast("同步失败：\(error.localizedDescription)", symbol: "exclamationmark.triangle.fill")
            }
        }
    }

    func refreshGrades(silent: Bool = false) async {
        guard isAuthenticated else {
            gradeStatus = .needsLogin
            gradeError = "登录教务后即可查询成绩"
            if !silent { sheet = .login }
            return
        }
        if gradeStatus == .loading { return }
        gradeStatus = .loading
        gradeError = nil
        do {
            let records = try await service.fetchGrades()
            grades = records
            gradeFetchedAt = Date()
            defaults.set(gradeFetchedAt, forKey: Keys.gradeFetchedAt)
            save(grades, key: Keys.grades)
            gradeStatus = .loaded
        } catch is CancellationError {
            gradeStatus = grades.isEmpty ? .idle : .loaded
        } catch CampusError.sessionExpired {
            isAuthenticated = false
            clearElectricitySession()
            defaults.set(false, forKey: Keys.isAuthenticated)
            gradeStatus = .needsLogin
            gradeError = "教务登录已过期"
            if !silent {
                showToast("登录已过期，请重新登录", symbol: "lock.fill")
            }
        } catch {
            gradeError = error.localizedDescription
            if grades.isEmpty {
                gradeStatus = .failed(error.localizedDescription)
            } else {
                gradeStatus = .loaded
            }
            if !silent {
                showToast("成绩刷新失败：\(error.localizedDescription)", symbol: "exclamationmark.triangle.fill")
            }
        }
    }

    func logout() {
        service.logout()
        isAuthenticated = false
        clearElectricitySession()
        defaults.set(false, forKey: Keys.isAuthenticated)
        snapshots = [:]
        grades = []
        gradeFetchedAt = nil
        gradeStatus = .idle
        gradeError = nil
        syncError = nil
        defaults.removeObject(forKey: Keys.snapshots)
        defaults.removeObject(forKey: Keys.grades)
        defaults.removeObject(forKey: Keys.gradeFetchedAt)
        showToast("已退出教务登录", symbol: "rectangle.portrait.and.arrow.right")
        Task { await syncNotifications() }
    }

    // MARK: - 本地偏好

    func setPalette(_ value: AppPalette) {
        palette = value
        defaults.set(value.rawValue, forKey: Keys.palette)
    }

    func setAppearance(_ value: AppearanceMode) {
        appearance = value
        defaults.set(value.rawValue, forKey: Keys.appearance)
    }

    func setTextTone(_ value: TextTone) {
        textTone = value
        defaults.set(value.rawValue, forKey: Keys.textTone)
    }

    func setSurfaceTransparency(_ value: Double) {
        surfaceTransparency = min(1, max(0.3, value))
        defaults.set(surfaceTransparency, forKey: Keys.transparency)
    }

    /// 当前正文字色：RootView 把它写进环境，所有 `.foregroundStyle(.appInk)` 随之变化。
    func inkColor(isDark: Bool) -> Color {
        textTone.color(palette: palette, isDark: isDark)
    }

    func setHapticsEnabled(_ value: Bool) {
        hapticsEnabled = value
        defaults.set(value, forKey: Keys.haptics)
        if value { Haptics.light() }
    }

    func setNotificationsEnabled(_ value: Bool) async {
        if value {
            let granted = await NotificationScheduler.requestAuthorization()
            notificationsEnabled = granted
            defaults.set(granted, forKey: Keys.notifications)
            if granted {
                await syncNotifications()
                showToast("系统通知已开启", symbol: "bell.badge.fill")
            } else {
                showToast("系统未授予通知权限", symbol: "bell.slash.fill")
            }
        } else {
            notificationsEnabled = false
            defaults.set(false, forKey: Keys.notifications)
            await syncNotifications()
        }
    }

    // MARK: - 每日晨间通知

    @discardableResult
    func ensureNotificationAuthorization() async -> Bool {
        let status = await NotificationScheduler.authorizationStatus()
        switch status {
        case .authorized, .provisional, .ephemeral:
            if !notificationsEnabled {
                notificationsEnabled = true
                defaults.set(true, forKey: Keys.notifications)
            }
            return true
        case .denied:
            if notificationsEnabled {
                notificationsEnabled = false
                defaults.set(false, forKey: Keys.notifications)
            }
            return false
        default:
            let granted = await NotificationScheduler.requestAuthorization()
            notificationsEnabled = granted
            defaults.set(granted, forKey: Keys.notifications)
            return granted
        }
    }

    func setMorningBriefEnabled(_ value: Bool) async {
        morningBriefEnabled = value
        defaults.set(value, forKey: Keys.morningBrief)
        if value { _ = await ensureNotificationAuthorization() }
        await syncNotifications()
    }

    func setMorningBriefMinutes(_ value: Int) async {
        morningBriefMinutes = max(0, min(23 * 60 + 59, value))
        defaults.set(morningBriefMinutes, forKey: Keys.morningBriefMinutes)
        await syncNotifications()
    }

    func setFirstClassReminderEnabled(_ value: Bool) async {
        firstClassReminderEnabled = value
        defaults.set(value, forKey: Keys.firstClassReminder)
        if value { _ = await ensureNotificationAuthorization() }
        await syncNotifications()
    }

    /// 按当前课表、周次和 7 天预报，生成未来一周每天晨间通知所需的数据。
    func notificationDays(from now: Date = Date(), count: Int = 7) -> [MorningBriefDay] {
        let calendar = DateSupport.calendar
        let today = calendar.startOfDay(for: now)
        var days: [MorningBriefDay] = []
        for offset in 0..<count {
            guard let day = calendar.date(byAdding: .day, value: offset, to: today) else { continue }
            let key = DateSupport.dayKey(day)
            days.append(MorningBriefDay(
                dayKey: key,
                date: day,
                courses: courses(on: DateSupport.isoWeekday(day), week: weekNumber(on: day)),
                slots: slots,
                weather: forecast.first(where: { $0.dayKey == key }),
                quote: quoteCache[key] ?? DailyQuotes.quote(for: day),
                notices: adjustmentLines(on: day)
            ))
        }
        return days
    }

    /// 给未来一周补抓一言鼓励语；已有缓存的日期不重复请求。
    /// 只补缺失日期（通常每天启动时只抓 1 条），网络不可用时直接返回，通知使用内置文案。
    private func fillMissingQuotes() async {
        guard morningBriefEnabled, notificationsEnabled, !quoteFetchInFlight else { return }
        let keys = notificationDays().map(\.dayKey)
        let missing = keys.filter { quoteCache[$0] == nil }
        guard !missing.isEmpty else { return }

        quoteFetchInFlight = true
        defer { quoteFetchInFlight = false }

        let used = Set(quoteCache.values.map(\.text))
        let fetched = await QuoteService.fetchBatch(count: missing.count, excluding: used)
        guard !fetched.isEmpty else { return }

        var updated = quoteCache
        for (key, quote) in zip(missing, fetched) {
            updated[key] = quote
        }
        let keep = Set(notificationDays(count: 10).map(\.dayKey))
        updated = updated.filter { keep.contains($0.key) }
        quoteCache = updated
        save(updated, key: Keys.quoteCache)
    }

    func syncNotifications() async {
        await fillMissingQuotes()
        let snapshot = memos
        let days = notificationDays()
        await NotificationScheduler.sync(
            memos: snapshot,
            enabled: notificationsEnabled,
            morningEnabled: morningBriefEnabled,
            morningMinutes: morningBriefMinutes,
            firstClassEnabled: firstClassReminderEnabled,
            days: days
        )
    }

    // MARK: - 宿舍电费（统一缴费中心）

    private func clearElectricitySession() {
        sessionUsername = nil
        sessionPassword = nil
        ipayToken = nil
        ipayTreeAt = nil
        electricityTree = []
        electricityTreeLoading = false
        electricityTreeError = nil
        electricityMatches = []
        electricityBalance = nil
        electricityError = nil
        electricityLoading = false
    }

    /// 电费查询使用学校统一认证的学号与密码；退出登录或登录过期后需要重新登录。
    var electricityNeedsLogin: Bool {
        (sessionUsername ?? "").isEmpty || (sessionPassword ?? "").isEmpty
    }

    func queryElectricity(_ keyword: String) async {
        let query = keyword.trimmingCharacters(in: .whitespacesAndNewlines)
        electricityQuery = query
        guard !query.isEmpty else {
            electricityError = "请输入宿舍房间号，例如：1号宿舍楼101"
            return
        }
        guard !electricityNeedsLogin else {
            electricityError = "请先登录教务账号，再查询电费"
            electricityMatches = []
            electricityBalance = nil
            return
        }
        guard !electricityLoading else { return }
        electricityLoading = true
        electricityError = nil
        electricityMatches = []
        electricityBalance = nil
        defer { electricityLoading = false }
        do {
            let meters = try await electricityMeters()
            let matches = ElectricityService.search(meters, query: query)
            if matches.isEmpty {
                electricityError = "没有找到「\(query)」对应的电表，检查一下房间号（例如 1号宿舍楼101）"
            } else if matches.count == 1 {
                electricityBalance = try await fetchElectricityBalance(for: matches[0])
                saveElectricityRoom(matches[0].name)
            } else {
                electricityMatches = Array(matches.prefix(15))
            }
        } catch is CancellationError {
            return
        } catch let error as ElectricityError {
            electricityError = error.errorDescription
        } catch {
            electricityError = "电费查询失败，请稍后重试"
        }
    }

    func selectElectricityMeter(_ meter: ElectricityMeter) async {
        guard !electricityLoading else { return }
        electricityLoading = true
        electricityError = nil
        defer { electricityLoading = false }
        do {
            electricityBalance = try await fetchElectricityBalance(for: meter)
            electricityMatches = []
            saveElectricityRoom(meter.name)
        } catch is CancellationError {
            return
        } catch let error as ElectricityError {
            electricityError = error.errorDescription
        } catch {
            electricityError = "电费查询失败，请稍后重试"
        }
    }

    func refreshElectricityBalance() async {
        if let balance = electricityBalance {
            await selectElectricityMeter(balance.meter)
        } else {
            await queryElectricity(electricityQuery.isEmpty ? electricityRoom : electricityQuery)
        }
    }

    func clearElectricityResult() {
        electricityBalance = nil
        electricityMatches = []
        electricityError = nil
    }

    private func saveElectricityRoom(_ room: String) {
        electricityRoom = room
        electricityQuery = room
        defaults.set(room, forKey: Keys.electricityRoom)
    }

    private func ensureIPayToken(force: Bool = false) async throws -> String {
        if !force, let token = ipayToken, !token.isEmpty { return token }
        guard let user = sessionUsername, let password = sessionPassword, !user.isEmpty, !password.isEmpty else {
            throw ElectricityError.needLogin("请先登录教务账号，再查询电费")
        }
        do {
            let token = try await ElectricityService.login(username: user, password: password)
            ipayToken = token
            return token
        } catch let error as ElectricityError {
            if error.needsLogin {
                throw ElectricityError.needLogin("缴费中心登录失败，请重新登录教务账号")
            }
            let message = error.errorDescription ?? ""
            if message.contains("密码") || message.contains("账号") || message.contains("用户") {
                throw ElectricityError.needLogin("缴费中心登录失败，请重新登录教务账号")
            }
            throw error
        }
    }

    /// 电表树约 7400 个房间，拉一次缓存 10 分钟；按房间号搜索与「选择电表」共用这一份缓存。
    private func electricityMeters(force: Bool = false) async throws -> [ElectricityMeter] {
        let tree = try await electricityTreeData(force: force)
        let meters = ElectricityService.flatten(tree)
        guard !meters.isEmpty else {
            throw ElectricityError.badResponse("电费系统没有返回电表数据")
        }
        return meters
    }

    private func electricityTreeData(force: Bool = false) async throws -> [ElectricityNode] {
        if !force, !electricityTree.isEmpty, let fetched = ipayTreeAt, Date().timeIntervalSince(fetched) < 600 {
            return electricityTree
        }
        let token = try await ensureIPayToken()
        do {
            let tree = try await ElectricityService.fetchTree(token: token)
            electricityTree = tree
            ipayTreeAt = Date()
            return tree
        } catch let error as ElectricityError where error.needsLogin {
            let fresh = try await ensureIPayToken(force: true)
            let tree = try await ElectricityService.fetchTree(token: fresh)
            electricityTree = tree
            ipayTreeAt = Date()
            return tree
        }
    }

    /// 「选择电表」弹窗打开时调用：加载电表树（10 分钟内复用缓存）。
    func loadElectricityTree(force: Bool = false) async {
        guard !electricityNeedsLogin else {
            electricityTreeError = "请先登录教务账号，再查询电费"
            return
        }
        if electricityTreeLoading { return }
        if !force, !electricityTree.isEmpty, let fetched = ipayTreeAt, Date().timeIntervalSince(fetched) < 600 {
            electricityTreeError = nil
            return
        }
        electricityTreeLoading = true
        electricityTreeError = nil
        defer { electricityTreeLoading = false }
        do {
            _ = try await electricityTreeData(force: force)
        } catch is CancellationError {
            return
        } catch let error as ElectricityError {
            electricityTreeError = error.errorDescription
        } catch {
            electricityTreeError = "电表列表加载失败，请稍后重试"
        }
    }

    private func fetchElectricityBalance(for meter: ElectricityMeter) async throws -> ElectricityBalance {
        let token = try await ensureIPayToken()
        do {
            return try await ElectricityService.fetchBalance(token: token, meter: meter)
        } catch let error as ElectricityError where error.needsLogin {
            let fresh = try await ensureIPayToken(force: true)
            return try await ElectricityService.fetchBalance(token: fresh, meter: meter)
        }
    }

    // MARK: - 备忘录与单词

    func saveMemo(_ memo: Memo) {
        let isNew = !memos.contains(where: { $0.id == memo.id })
        if let index = memos.firstIndex(where: { $0.id == memo.id }) {
            memos[index] = memo
        } else {
            memos.append(memo)
        }
        memos.sort { $0.dueAt < $1.dueAt }
        persistMemos()
        showToast(isNew ? "已添加备忘录" : "备忘录已保存", symbol: "checkmark.circle.fill")
    }

    func toggleMemo(_ id: UUID) {
        guard let index = memos.firstIndex(where: { $0.id == id }) else { return }
        memos[index].isDone.toggle()
        persistMemos()
    }

    func deleteMemo(_ id: UUID) {
        memos.removeAll { $0.id == id }
        persistMemos()
        showToast("已删除备忘录", symbol: "trash.fill")
    }

    private func persistMemos() {
        save(memos, key: Keys.memos)
        Task {
            await syncNotifications()
        }
    }

    var selectedWordBook: WordBook {
        WordLibrary.book(id: selectedWordBookId) ?? WordLibrary.books[0]
    }

    var selectedWordUnit: WordUnit {
        WordLibrary.unit(bookId: selectedWordBookId, unitId: selectedWordUnitId)
            ?? selectedWordBook.units[0]
    }

    var practiceWords: [WordItem] { selectedWordUnit.words }

    func setWordBook(_ bookId: String) {
        guard let book = WordLibrary.book(id: bookId) else { return }
        selectedWordBookId = book.id
        if let unit = book.units.first { selectedWordUnitId = unit.id }
        defaults.set(selectedWordBookId, forKey: Keys.wordBook)
        defaults.set(selectedWordUnitId, forKey: Keys.wordUnit)
    }

    func setWordUnit(_ unitId: String) {
        guard WordLibrary.unit(bookId: selectedWordBookId, unitId: unitId) != nil else { return }
        selectedWordUnitId = unitId
        defaults.set(unitId, forKey: Keys.wordUnit)
    }

    func recordWord(correct: Bool) {
        let today = DateSupport.dayKey(Date())
        if wordStats.dayKey != today {
            wordStats = WordStats(dayKey: today, correct: 0, total: 0)
        }
        wordStats.total += 1
        if correct { wordStats.correct += 1 }
        save(wordStats, key: Keys.wordStats)
    }

    // MARK: - 提示条

    func showToast(_ text: String, symbol: String = "checkmark.circle.fill") {
        let item = ToastItem(text: text, symbol: symbol)
        toast = item
        toastTask?.cancel()
        toastTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 2_400_000_000)
            guard !Task.isCancelled else { return }
            if self?.toast?.id == item.id {
                self?.toast = nil
            }
        }
    }

    // MARK: - 持久化辅助

    private func save<T: Encodable>(_ value: T, key: String) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        if let data = try? encoder.encode(value) {
            defaults.set(data, forKey: key)
        }
    }

    private static func decode<T: Decodable>(_ type: T.Type, data: Data?) -> T? {
        guard let data else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try? decoder.decode(type, from: data)
    }
}
