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

    static func sync(memos: [Memo], enabled: Bool) async {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        guard enabled else { return }

        let settings = await center.notificationSettings()
        let allowed = settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional
        guard allowed else { return }

        let now = Date()
        for memo in memos where !memo.isDone && memo.reminds {
            let fireDate = memo.dueAt.addingTimeInterval(-Double(max(0, memo.reminderMinutes)) * 60)
            guard fireDate > now else { continue }

            let content = UNMutableNotificationContent()
            content.title = "备忘录提醒"
            content.body = memo.note.isEmpty ? memo.title : "\(memo.title)\n\(String(memo.note.prefix(80)))"
            content.sound = .default
            content.userInfo = ["memoId": memo.id.uuidString]

            let comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
            let request = UNNotificationRequest(
                identifier: "native-memo-\(memo.id.uuidString)",
                content: content,
                trigger: trigger
            )
            try? await center.add(request)
        }
    }
}
