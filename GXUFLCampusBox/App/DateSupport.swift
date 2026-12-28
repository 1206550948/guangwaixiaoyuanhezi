import Foundation

enum DateSupport {
    static var calendar: Calendar {
        var value = Calendar(identifier: .gregorian)
        value.timeZone = TimeZone(identifier: "Asia/Shanghai") ?? .current
        value.locale = Locale(identifier: "zh_CN")
        value.firstWeekday = 2
        return value
    }

    private static func formatter(_ format: String) -> DateFormatter {
        let value = DateFormatter()
        value.locale = Locale(identifier: "zh_CN")
        value.timeZone = TimeZone(identifier: "Asia/Shanghai") ?? .current
        value.calendar = calendar
        value.dateFormat = format
        return value
    }

    private static let weekdayFormatter = formatter("EEEE")
    private static let weekdayShortFormatter = formatter("EEE")
    private static let monthDayFormatter = formatter("M月d日")
    private static let monthFormatter = formatter("M月")
    private static let dayFormatter = formatter("d")
    private static let timeFormatter = formatter("HH:mm")
    private static let dateTimeFormatter = formatter("M月d日 HH:mm")
    private static let shortDateTimeFormatter = formatter("M月d日 EEE HH:mm")
    private static let dayKeyFormatter = formatter("yyyy-MM-dd")
    private static let examDateTimeFormatter = formatter("yyyy-MM-dd HH:mm")

    static func weekday(_ date: Date) -> String { weekdayFormatter.string(from: date) }
    static func weekdayShort(_ date: Date) -> String { weekdayShortFormatter.string(from: date) }
    static func monthDay(_ date: Date) -> String { monthDayFormatter.string(from: date) }
    static func month(_ date: Date) -> String { monthFormatter.string(from: date) }
    static func day(_ date: Date) -> String { dayFormatter.string(from: date) }
    static func time(_ date: Date) -> String { timeFormatter.string(from: date) }
    static func dateTime(_ date: Date) -> String { dateTimeFormatter.string(from: date) }
    static func shortDateTime(_ date: Date) -> String { shortDateTimeFormatter.string(from: date) }
    static func dayKey(_ date: Date) -> String { dayKeyFormatter.string(from: date) }

    static func isoWeekday(_ date: Date) -> Int {
        let value = calendar.component(.weekday, from: date)
        return ((value + 5) % 7) + 1
    }

    /// 某一天所在教学周的周一，避免把“第 1 周周一”存成周二后整周错位。
    static func weekStart(for date: Date) -> Date {
        var value = calendar.startOfDay(for: date)
        let weekday = isoWeekday(value)
        if weekday > 1, let monday = calendar.date(byAdding: .day, value: -(weekday - 1), to: value) {
            value = monday
        }
        return value
    }

    static func normalizeTime(_ raw: String) -> String {
        let numbers = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            .split(separator: ":")
            .compactMap { Int($0.filter { $0.isNumber }) }
        guard let hour = numbers.first else { return "" }
        let minute = numbers.count > 1 ? numbers[1] : 0
        guard (0..<24).contains(hour), (0..<60).contains(minute) else { return "" }
        return String(format: "%02d:%02d", hour, minute)
    }

    static func combine(day: Date, time: String) -> Date? {
        let normalized = normalizeTime(time)
        guard !normalized.isEmpty else { return nil }
        let parts = normalized.split(separator: ":").compactMap { Int($0) }
        guard parts.count == 2 else { return nil }
        var comps = calendar.dateComponents([.year, .month, .day], from: day)
        comps.hour = parts[0]
        comps.minute = parts[1]
        comps.second = 0
        return calendar.date(from: comps)
    }

    private static let dayOnlyFormatter = formatter("yyyy-MM-dd")

    static func examDay(_ exam: Exam) -> Date? {
        let raw = exam.date.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !raw.isEmpty else { return nil }
        if let date = dayOnlyFormatter.date(from: raw) { return date }
        if let date = examDateTimeFormatter.date(from: raw) { return calendar.startOfDay(for: date) }
        return examDate(exam).map { calendar.startOfDay(for: $0) }
    }

    static func examDate(_ exam: Exam) -> Date? {
        guard !exam.date.isEmpty else { return nil }
        let time = exam.startTime.isEmpty ? "00:00" : normalizeTime(exam.startTime)
        guard !time.isEmpty else { return nil }
        return examDateTimeFormatter.date(from: "\(exam.date) \(time)")
    }

    static func dayLabel(for date: Date, relativeTo now: Date = .now) -> String {
        if calendar.isDate(date, inSameDayAs: now) { return "今天" }
        if let tomorrow = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)),
           calendar.isDate(date, inSameDayAs: tomorrow) {
            return "明天"
        }
        return "\(monthDay(date)) \(weekdayShort(date))"
    }

    static func dueText(_ date: Date, now: Date = .now) -> String {
        if date < now {
            return "已到期 · \(dateTime(date))"
        }
        if calendar.isDate(date, inSameDayAs: now) {
            return "今天 \(time(date))"
        }
        if let tomorrow = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)),
           calendar.isDate(date, inSameDayAs: tomorrow) {
            return "明天 \(time(date))"
        }
        return dateTime(date)
    }

    static func reminderTime(_ date: Date, now: Date = .now) -> String {
        if date < now { return "已到期 · \(dateTime(date))" }
        if calendar.isDate(date, inSameDayAs: now) { return "今天 \(time(date))" }
        if let tomorrow = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)),
           calendar.isDate(date, inSameDayAs: tomorrow) {
            return "明天 \(time(date))"
        }
        return shortDateTime(date)
    }

    static func countdown(to date: Date, now: Date = .now) -> String {
        let seconds = Int(date.timeIntervalSince(now))
        if seconds <= 0 { return "就是现在" }
        let days = seconds / 86400
        let hours = (seconds % 86400) / 3600
        let minutes = (seconds % 3600) / 60
        if days > 0 { return "\(days) 天 \(hours) 小时" }
        if hours > 0 { return "\(hours) 小时 \(minutes) 分" }
        if minutes > 0 { return "\(minutes) 分钟" }
        return "\(seconds) 秒"
    }

    static func examCountdown(to date: Date, now: Date = .now) -> String {
        let days = calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: now),
            to: calendar.startOfDay(for: date)
        ).day ?? 0
        if days < 0 { return "已结束" }
        if days == 0 { return "今天" }
        if days == 1 { return "明天" }
        return "\(days) 天后"
    }

    static func durationText(_ seconds: TimeInterval) -> String {
        let totalMinutes = max(0, Int(seconds / 60))
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        if hours > 0 && minutes > 0 { return "\(hours) 小时 \(minutes) 分" }
        if hours > 0 { return "\(hours) 小时" }
        return "\(minutes) 分钟"
    }
}
