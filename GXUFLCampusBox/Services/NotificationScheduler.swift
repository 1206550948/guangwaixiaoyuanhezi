import Foundation
import UserNotifications

enum NotificationScheduler {
    static func requestAuthorization() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    static func authorizationStatus() async -> UNAuthorizationStatus {
        await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
    }

    /// 统一重排本机通知：备忘录提醒 + 每日晨间简报 + 第一节课提前 30 分钟提醒。
    /// 每次课表、天气、备忘录或设置变化后调用，先清空旧的待发通知再按最新数据重建。
    /// 晨间简报无论当天有没有课都会附一句鼓励语（有课也加），文案来自 `day.quote`。
    static func sync(
        memos: [Memo],
        enabled: Bool,
        morningEnabled: Bool,
        morningMinutes: Int,
        firstClassEnabled: Bool,
        days: [MorningBriefDay],
        now: Date = Date()
    ) async {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        guard enabled else { return }

        let settings = await center.notificationSettings()
        let allowed = settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional
        guard allowed else { return }

        let calendar = DateSupport.calendar

        for memo in memos where !memo.isDone && memo.reminds {
            let fireDate = memo.dueAt.addingTimeInterval(-Double(max(0, memo.reminderMinutes)) * 60)
            guard fireDate > now else { continue }

            let content = UNMutableNotificationContent()
            content.title = "备忘录提醒"
            content.body = memo.note.isEmpty ? memo.title : "\(memo.title)\n\(String(memo.note.prefix(80)))"
            content.sound = .default
            content.userInfo = ["memoId": memo.id.uuidString, "kind": "memo"]

            await add(center, id: "native-memo-\(memo.id.uuidString)", content: content, fire: fireDate)
        }

        guard morningEnabled || firstClassEnabled else { return }
        let todayStart = calendar.startOfDay(for: now)
        let minutes = max(0, min(23 * 60 + 59, morningMinutes))

        for day in days {
            let dayStart = calendar.startOfDay(for: day.date)
            guard dayStart >= todayStart else { continue }

            let weatherLine = day.weather?.brief ?? "天气暂未获取"
            let hasClass = !day.courses.isEmpty

            if morningEnabled {
                let fire = calendar.date(byAdding: .minute, value: minutes, to: dayStart) ?? dayStart
                if fire > now {
                    let content = UNMutableNotificationContent()
                    content.sound = .default
                    content.userInfo = ["kind": "morning", "dayKey": day.dayKey]
                    let noticeLines = day.notices.map { "调课提醒：\($0)" }
                    if hasClass {
                        content.title = noticeLines.isEmpty
                            ? "早安 · 今天有 \(day.courses.count) 节课"
                            : "早安 · 今天有 \(day.courses.count) 节课 · 有调课"
                        var lines: [String] = [weatherLine]
                        lines.append(contentsOf: noticeLines)
                        for course in day.courses.prefix(3) {
                            lines.append(courseLine(course, day: day))
                        }
                        if day.courses.count > 3 {
                            lines.append("…等 \(day.courses.count) 节课")
                        }
                        lines.append("\(day.quote.text) —— \(day.quote.author)")
                        content.body = lines.joined(separator: "\n")
                    } else {
                        content.title = noticeLines.isEmpty ? "早安 · 今天没有课" : "早安 · 今天没有课 · 有调课"
                        var lines: [String] = [weatherLine]
                        lines.append(contentsOf: noticeLines)
                        lines.append("\(day.quote.text) —— \(day.quote.author)")
                        content.body = lines.joined(separator: "\n")
                    }
                    await add(center, id: "native-morning-\(day.dayKey)", content: content, fire: fire)
                }
            }

            if firstClassEnabled, let first = day.courses.first {
                let startText = slot(in: day, section: first.startSection).start
                guard let start = DateSupport.combine(day: dayStart, time: startText) else { continue }
                let fire = start.addingTimeInterval(-30 * 60)
                guard fire > now else { continue }

                let endText = slot(in: day, section: first.endSection).end
                let room = first.room.isEmpty ? "地点待定" : first.room
                var parts = ["\(startText)–\(endText) · \(room)"]
                if !first.teacher.isEmpty { parts.append(first.teacher) }
                if day.courses.count > 1 { parts.append("今天共 \(day.courses.count) 节课") }

                let content = UNMutableNotificationContent()
                content.title = "30 分钟后上课 · \(first.name)"
                content.body = parts.joined(separator: "\n")
                content.sound = .default
                content.userInfo = ["kind": "firstClass", "dayKey": day.dayKey]
                await add(center, id: "native-first-class-\(day.dayKey)", content: content, fire: fire)
            }
        }
    }

    private static func courseLine(_ course: Course, day: MorningBriefDay) -> String {
        let start = slot(in: day, section: course.startSection).start
        let end = slot(in: day, section: course.endSection).end
        let room = course.room.isEmpty ? "地点待定" : course.room
        return "\(start)–\(end) \(course.name) · \(room)"
    }

    private static func slot(in day: MorningBriefDay, section: Int) -> TimeSlot {
        if let found = day.slots.first(where: { $0.section == section }) {
            return found
        }
        return TimeSlot.fallback(section: section)
    }

    private static func add(
        _ center: UNUserNotificationCenter,
        id: String,
        content: UNMutableNotificationContent,
        fire: Date
    ) async {
        let comps = DateSupport.calendar.dateComponents([.year, .month, .day, .hour, .minute], from: fire)
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        try? await center.add(request)
    }
}
