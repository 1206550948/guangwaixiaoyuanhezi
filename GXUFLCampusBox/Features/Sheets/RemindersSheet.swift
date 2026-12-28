import Foundation
import SwiftUI

struct RemindersSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SheetHeader(eyebrow: "REMINDERS · 提醒", title: "接下来")

                Text("汇总本机的课程、考试与待办；不会额外上传到服务器。")
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineSpacing(2)

                if model.reminders.isEmpty {
                    EmptyStateCard(
                        symbol: "bell.slash.fill",
                        title: "暂时没有提醒",
                        message: "同步课表、添加备忘录或发布考试安排后，会显示在这里。"
                    )
                } else {
                    ForEach(model.reminders) { item in
                        Button {
                            open(item)
                        } label: {
                            row(item)
                        }
                        .buttonStyle(PressableStyle())
                    }
                }
            }
            .padding(20)
            .padding(.top, 8)
            .padding(.bottom, 36)
        }
        .scrollIndicators(.hidden)
    }

    private func row(_ item: ReminderItem) -> some View {
        let tint = tint(for: item.kind)
        return HStack(alignment: .top, spacing: 12) {
            Image(systemName: item.symbol)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 38, height: 38)
                .background(Circle().fill(tint.opacity(0.12)))

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(item.kind.label)
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundStyle(tint)
                    Text(DateSupport.reminderTime(item.date))
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .foregroundStyle(.secondary)
                }
                Text(item.title)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(.appInk)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                Text(item.subtitle)
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(.tertiary)
                .padding(.top, 4)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 24, interactive: true)
    }

    private func tint(for kind: ReminderKind) -> Color {
        switch kind {
        case .course: return model.palette.primary
        case .memo: return model.palette.secondary
        case .exam: return Color.orange
        }
    }

    private func open(_ item: ReminderItem) {
        Haptics.selection()
        switch item.destination {
        case .schedule:
            model.scheduleMode = item.kind == .exam ? .exams : .courses
            model.selectedTab = .schedule
        case .study:
            model.selectedTab = .study
        }
        dismiss()
    }
}
