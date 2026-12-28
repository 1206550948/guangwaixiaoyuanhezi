import Foundation

// MARK: - 学期与课表

struct TermKey: Codable, Hashable, Identifiable {
    var year: Int
    var xqm: String

    var id: String { "\(year)-\(xqm)" }

    var shortName: String {
        switch xqm {
        case "3": return "秋季"
        case "12": return "春季"
        case "16": return "夏季"
        default: return "学期"
        }
    }

    var label: String {
        "\(year)–\(year + 1) 学年 · \(shortName)"
    }

    static func current(_ date: Date = .now) -> TermKey {
        let comps = DateSupport.calendar.dateComponents([.year, .month], from: date)
        let year = comps.year ?? 2026
        let month = comps.month ?? 1
        if month >= 8 {
            return TermKey(year: year, xqm: "3")
        }
        if month >= 2 {
            return TermKey(year: year - 1, xqm: "12")
        }
        return TermKey(year: year - 1, xqm: "3")
    }

    static func options(for term: TermKey) -> [TermKey] {
        [
            TermKey(year: term.year, xqm: "3"),
            TermKey(year: term.year, xqm: "12")
        ]
    }

    static func defaultStart(for term: TermKey) -> Date {
        let calendar = DateSupport.calendar
        var comps = DateComponents()
        if term.xqm == "3" {
            comps.year = term.year
            comps.month = 9
            comps.day = 1
            var date = calendar.date(from: comps) ?? Date()
            // 第 1 周取包含 9 月 1 日的教学周。2026 年秋季即 8 月 31 日（周一），
            // 因而 12 月 28 日是第 18 周周一；旧逻辑错误地顺延到了 9 月 7 日。
            while DateSupport.isoWeekday(date) != 1 {
                date = calendar.date(byAdding: .day, value: -1, to: date) ?? date
            }
            return calendar.startOfDay(for: date)
        } else if term.xqm == "12" {
            comps.year = term.year + 1
            comps.month = 2
            comps.day = 20
        } else {
            comps.year = term.year + 1
            comps.month = 7
            comps.day = 1
        }
        let date = calendar.date(from: comps) ?? Date()
        var start = DateSupport.weekStart(for: date)
        if DateSupport.isoWeekday(date) != 1,
           let nextMonday = calendar.date(byAdding: .day, value: 7, to: start) {
            start = nextMonday
        }
        return calendar.startOfDay(for: start)
    }
}

struct Course: Codable, Identifiable, Hashable {
    let id: String
    var name: String
    var teacher: String
    var room: String
    var campus: String
    var weekday: Int
    var startSection: Int
    var endSection: Int
    var weeks: [Int]
    var rawWeeks: String
    var credit: Double
    var code: String
    var type: String
    var teachingClass: String
}

struct TimeSlot: Codable, Identifiable, Hashable {
    let section: Int
    var start: String
    var end: String
    var label: String

    var id: Int { section }

    static let standard: [TimeSlot] = [
        TimeSlot(section: 1, start: "08:00", end: "08:40", label: "第 1 节"),
        TimeSlot(section: 2, start: "08:50", end: "09:30", label: "第 2 节"),
        TimeSlot(section: 3, start: "09:45", end: "10:25", label: "第 3 节"),
        TimeSlot(section: 4, start: "10:35", end: "11:15", label: "第 4 节"),
        TimeSlot(section: 5, start: "11:30", end: "12:10", label: "第 5 节"),
        TimeSlot(section: 6, start: "14:00", end: "14:40", label: "第 6 节"),
        TimeSlot(section: 7, start: "14:50", end: "15:30", label: "第 7 节"),
        TimeSlot(section: 8, start: "15:45", end: "16:25", label: "第 8 节"),
        TimeSlot(section: 9, start: "16:35", end: "17:15", label: "第 9 节"),
        TimeSlot(section: 10, start: "19:00", end: "19:40", label: "第 10 节"),
        TimeSlot(section: 11, start: "19:50", end: "20:30", label: "第 11 节"),
        TimeSlot(section: 12, start: "20:40", end: "21:20", label: "第 12 节")
    ]

    static func fallback(section: Int) -> TimeSlot {
        if let found = standard.first(where: { $0.section == section }) {
            return found
        }
        return TimeSlot(section: section, start: "", end: "", label: "第 \(section) 节")
    }
}

struct StudentProfile: Codable, Hashable {
    var name: String
    var id: String
    var className: String
    var major: String
}

struct Exam: Codable, Identifiable, Hashable {
    let id: String
    var name: String
    var examName: String
    var code: String
    var date: String
    var startTime: String
    var endTime: String
    var room: String
    var campus: String
    var seat: String
    var format: String
    var note: String
    var teacher: String
}

struct TimetableSnapshot: Codable, Hashable {
    var courses: [Course]
    var exams: [Exam]
    var slots: [TimeSlot]
    var profile: StudentProfile?
    var fetchedAt: Date
}

struct TimetableFetchResult {
    var courses: [Course]
    var slots: [TimeSlot]
    var profile: StudentProfile?
}

struct CourseNow: Identifiable {
    let course: Course
    let start: Date
    let end: Date
    let isNow: Bool

    var id: String { "\(course.id)-\(start.timeIntervalSince1970)" }
}

struct FreeGap {
    let start: Date
    let end: Date
}

struct ScheduleSyncResult {
    var courses: [Course]
    var exams: [Exam]
    var slots: [TimeSlot]
    var profile: StudentProfile?
}

// MARK: - 成绩

struct GradeRecord: Codable, Identifiable, Hashable {
    let id: String
    var course: String
    var code: String
    var score: String
    var gpa: String
    var credit: Double
    var category: String
    var year: String
    var termName: String
    var nature: String
    var teacher: String
    var examType: String
    var teachingClass: String

    var numericScore: Double? {
        Double(score.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    var isFailed: Bool {
        let lower = score.contains("不及格")
            || score.contains("不合格")
            || score.contains("未通过")
            || score.contains("缺考")
            || score.contains("作弊")
            || score.contains("无效")
        if lower { return true }
        if let numeric = numericScore { return numeric < 60 }
        return false
    }

    var termID: String { "\(year)|\(termName)" }

    var termLabel: String {
        if termName.isEmpty { return year }
        if Int(termName) != nil { return "\(year) 学年 · 第 \(termName) 学期" }
        return "\(year) · \(termName)"
    }
}

struct GradeStats {
    let average: Double?
    let credits: Double
    let count: Int
}

extension Array where Element == GradeRecord {
    var gradeStats: GradeStats {
        var weighted = 0.0
        var weight = 0.0
        var earned = 0.0
        for item in self {
            if let numeric = item.numericScore {
                let credit = item.credit > 0 ? item.credit : 1
                weighted += numeric * credit
                weight += credit
            }
            if !item.isFailed {
                earned += item.credit
            }
        }
        return GradeStats(
            average: weight > 0 ? weighted / weight : nil,
            credits: earned,
            count: count
        )
    }
}

struct GradeGroup: Identifiable {
    let id: String
    let title: String
    let items: [GradeRecord]
}

// MARK: - 备忘录与单词

struct Memo: Codable, Identifiable, Hashable {
    var id: UUID
    var title: String
    var note: String
    var dueAt: Date
    var reminds: Bool
    var reminderMinutes: Int
    var createdAt: Date
    var isDone: Bool
}

struct WordItem: Identifiable, Hashable {
    let english: String
    let chinese: String
    let acceptedChinese: [String]
    let acceptedEnglish: [String]
    let phonetic: String
    let partOfSpeech: String
    let example: String
    var translation: String = ""

    var id: String { "\(english.lowercased())|\(chinese)" }

    var displayPhonetic: String {
        let pos = partOfSpeech.trimmingCharacters(in: .whitespacesAndNewlines)
        let ipa = phonetic.trimmingCharacters(in: .whitespacesAndNewlines)
        return [pos, ipa].filter { !$0.isEmpty }.joined(separator: " ")
    }
}

struct WordStats: Codable, Hashable {
    var dayKey: String = DateSupport.dayKey(.now)
    var correct: Int = 0
    var total: Int = 0
}

// MARK: - 天气

struct WeatherSnapshot: Codable, Hashable {
    var temperature: Int
    var apparent: Int
    var label: String
    var symbol: String
    var high: Int
    var low: Int
    var humidity: Int
    var windSpeed: Double
    var windGust: Double
    var windDirection: Double
    var uvIndex: Double
    var sunrise: String
    var sunset: String
    var pressure: Double
    var cloudCover: Int
    var precipitation: Double
    var precipitationProbability: Int
    var updatedAt: Date

    var windDirectionLabel: String {
        let labels = ["北", "东北", "东", "东南", "南", "西南", "西", "西北"]
        let index = Int((windDirection + 22.5) / 45.0) % 8
        return labels[(index + 8) % 8]
    }
}

/// Open-Meteo 逐日预报，用于每日晨间通知里的天气一行。
struct DailyForecast: Codable, Hashable {
    var dayKey: String
    var label: String
    var symbol: String
    var high: Int
    var low: Int
    var precipitationProbability: Int

    var brief: String {
        var text = "\(label) \(low)°~\(high)°"
        if precipitationProbability >= 30 {
            text += "，降水概率 \(precipitationProbability)%"
        }
        return text
    }
}

/// 每天早晨推送所需的当天数据：课程、天气、当天调课提醒和一句鼓励语。
struct MorningBriefDay {
    let dayKey: String
    let date: Date
    let courses: [Course]
    let slots: [TimeSlot]
    let weather: DailyForecast?
    let quote: DailyQuote
    var notices: [String] = []
}

// MARK: - 学校通知

struct NoticeAdjustment: Codable, Hashable, Identifiable {
    var dayKey: String
    var month: Int
    var day: Int
    var text: String

    var id: String { "\(dayKey)|\(text)" }
}

struct SchoolNotice: Codable, Identifiable, Hashable {
    let id: String
    var title: String
    var date: String
    var url: String
    var summary: String
    var isAdjustment: Bool
    var adjustments: [NoticeAdjustment]

    /// 发布日期的简短显示，如「12-22」。
    var shortDate: String {
        let parts = date.split(separator: "-")
        guard parts.count == 3 else { return date }
        return "\(parts[1])-\(parts[2])"
    }
}

// MARK: - 提醒与状态

enum ReminderKind: String {
    case course
    case memo
    case exam

    var label: String {
        switch self {
        case .course: return "上课"
        case .memo: return "备忘录"
        case .exam: return "考试"
        }
    }
}

enum ReminderDestination {
    case schedule
    case study
}

struct ReminderItem: Identifiable {
    let id: String
    let kind: ReminderKind
    let title: String
    let subtitle: String
    let date: Date
    let symbol: String
    let destination: ReminderDestination
}

enum LoadState: Equatable {
    case idle
    case loading
    case loaded
    case needsLogin
    case failed(String)
}

enum ScheduleSegment: String, CaseIterable, Identifiable {
    case courses
    case exams

    var id: String { rawValue }

    var title: String {
        switch self {
        case .courses: return "课程表"
        case .exams: return "考试安排"
        }
    }
}

struct ToastItem: Identifiable, Equatable {
    let id = UUID()
    let text: String
    let symbol: String
}
