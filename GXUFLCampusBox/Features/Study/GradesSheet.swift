import Foundation
import SwiftUI

private struct GradeTermOption: Identifiable {
    let id: String
    let label: String
}

struct GradesSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss

    @State private var selectedTermID = "all"

    private var filteredGrades: [GradeRecord] {
        if selectedTermID == "all" { return model.grades }
        return model.grades.filter { $0.termID == selectedTermID }
    }

    private var termOptions: [GradeTermOption] {
        var seen = Set<String>()
        var options: [GradeTermOption] = [GradeTermOption(id: "all", label: "全部")]
        for record in model.grades where seen.insert(record.termID).inserted {
            options.append(GradeTermOption(id: record.termID, label: shortTermLabel(record)))
        }
        return options
    }

    private var groups: [GradeGroup] {
        var order: [String] = []
        var buckets: [String: [GradeRecord]] = [:]
        for record in filteredGrades {
            if buckets[record.termID] == nil {
                order.append(record.termID)
                buckets[record.termID] = []
            }
            buckets[record.termID]?.append(record)
        }
        return order.map { id in
            let items = buckets[id] ?? []
            return GradeGroup(id: id, title: items.first?.termLabel ?? id, items: items)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SheetHeader(eyebrow: "GRADES · 教务系统", title: "成绩")
                statusRow

                if !model.isAuthenticated || model.gradeStatus == .needsLogin {
                    loginState
                } else if model.gradeStatus == .loading && model.grades.isEmpty {
                    loadingState
                } else if case .failed(let message) = model.gradeStatus, model.grades.isEmpty {
                    failureState(message)
                } else if model.grades.isEmpty {
                    emptyState
                } else {
                    gradesContent
                }
            }
            .padding(20)
            .padding(.top, 8)
            .padding(.bottom, 36)
        }
        .scrollIndicators(.hidden)
        .task {
            if model.isAuthenticated, model.gradeStatus == .idle {
                await model.refreshGrades(silent: true)
            }
        }
    }

    private var statusRow: some View {
        HStack(spacing: 10) {
            if let updated = model.gradeFetchedAt, !model.grades.isEmpty {
                Text("更新于 \(DateSupport.dateTime(updated))")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
            } else {
                Text("成绩由学校教务系统统一发布")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 8)

            if model.isAuthenticated && model.gradeStatus != .needsLogin {
                Button {
                    Task { await model.refreshGrades() }
                } label: {
                    Label(model.gradeStatus == .loading ? "查询中" : "刷新", systemImage: "arrow.clockwise")
                }
                .buttonStyle(.glass)
                .disabled(model.gradeStatus == .loading)
            } else {
                Button("去登录") {
                    goLogin()
                }
                .buttonStyle(.glass)
            }
        }
    }

    private var loginState: some View {
        VStack(spacing: 14) {
            EmptyStateCard(
                symbol: "lock.fill",
                title: "登录教务后查看成绩",
                message: "成绩由学校教务系统发布，登录过期时会在这里提醒。"
            )
            Button {
                goLogin()
            } label: {
                Label("去登录", systemImage: "person.badge.key.fill")
            }
            .buttonStyle(.glassProminent)
            .tint(model.palette.primary)
            .foregroundStyle(model.palette.onPrimary)
            .frame(maxWidth: .infinity)
        }
    }

    private var loadingState: some View {
        VStack(spacing: 12) {
            ProgressView()
            Text("正在从教务系统获取成绩…")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 46)
        .glassSurface(radius: 28)
    }

    private func failureState(_ message: String) -> some View {
        VStack(spacing: 14) {
            EmptyStateCard(
                symbol: "exclamationmark.triangle.fill",
                title: "成绩暂时没有加载出来",
                message: message
            )
            Button {
                Task { await model.refreshGrades() }
            } label: {
                Label("重新查询", systemImage: "arrow.clockwise")
            }
            .buttonStyle(.glassProminent)
            .tint(model.palette.primary)
            .foregroundStyle(model.palette.onPrimary)
            .frame(maxWidth: .infinity)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            EmptyStateCard(
                symbol: "tray.fill",
                title: "还没有已发布成绩",
                message: "成绩由教务系统统一发布。\n当前账号暂时没有可显示的记录。"
            )
            Button {
                Task { await model.refreshGrades() }
            } label: {
                Label("刷新成绩", systemImage: "arrow.clockwise")
            }
            .buttonStyle(.glassProminent)
            .tint(model.palette.primary)
            .foregroundStyle(model.palette.onPrimary)
            .frame(maxWidth: .infinity)
        }
    }

    private var gradesContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            hero

            ScrollView(.horizontal) {
                HStack(spacing: 8) {
                    ForEach(termOptions) { option in
                        let isSelected = selectedTermID == option.id
                        Button {
                            Haptics.selection()
                            withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                                selectedTermID = option.id
                            }
                        } label: {
                            Text(option.label)
                                .font(.system(size: 11, weight: .semibold, design: .rounded))
                                .foregroundStyle(isSelected ? model.palette.onPrimary : Color.primary.opacity(0.68))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(
                                    Capsule(style: .continuous)
                                        .fill(isSelected ? model.palette.primary : Color.primary.opacity(0.06))
                                )
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(isSelected ? .isSelected : [])
                    }
                }
                .padding(.vertical, 2)
            }
            .scrollIndicators(.hidden)

            if let error = model.gradeError {
                Text("刷新失败：\(error)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color.orange)
                    .padding(.horizontal, 4)
            }

            ForEach(groups) { group in
                VStack(alignment: .leading, spacing: 8) {
                    Text(group.title)
                        .font(.system(size: 11.5, weight: .bold, design: .rounded))
                        .tracking(0.4)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 4)

                    ForEach(group.items) { record in
                        gradeRow(record)
                    }
                }
            }

            Text("加权平均只统计百分制成绩；等级制成绩会显示，但不计入平均分。已获学分按未挂科课程累计。")
                .font(.system(size: 10.5, weight: .medium))
                .foregroundStyle(.tertiary)
                .lineSpacing(2)
                .padding(.horizontal, 4)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var hero: some View {
        let stats = filteredGrades.gradeStats
        return HStack(alignment: .bottom, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(selectedTermID == "all" ? "加权平均 · 全部课程" : "加权平均 · 当前学期")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(stats.average.map { String(format: "%.1f", $0) } ?? "—")
                        .font(.system(size: 54, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(.appInk)
                    Text("分")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.secondary)
                }
            }

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: 2) {
                Text("已获学分")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
                Text(String(format: "%.1f", stats.credits))
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(model.palette.primary)
                Text("\(stats.count) 门课程")
                    .font(.system(size: 10.5, weight: .medium))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 30, tint: model.palette.primary.opacity(0.08))
    }

    private func gradeRow(_ record: GradeRecord) -> some View {
        let metadata = [
            record.credit > 0 ? String(format: "%.1f", record.credit) + " 学分" : "",
            record.category,
            record.gpa.isEmpty ? "" : "绩点 " + record.gpa,
            record.nature
        ]
        .filter { !$0.isEmpty }
        .joined(separator: " · ")

        let detail = [record.teacher, record.examType]
            .filter { !$0.isEmpty }
            .joined(separator: " · ")

        return HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text(record.course)
                    .font(.system(size: 15.5, weight: .semibold, design: .rounded))
                    .foregroundStyle(.appInk)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)

                if !metadata.isEmpty {
                    Text(metadata)
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }

                if !detail.isEmpty {
                    Text(detail)
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(.tertiary)
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: 2) {
                Text(record.score)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(
                        record.isFailed
                            ? Color.red
                            : (record.numericScore != nil ? model.palette.primary : Color.primary)
                    )
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
                Text(record.isFailed ? "未通过" : (record.gpa.isEmpty ? "已发布" : "绩点 \(record.gpa)"))
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(.secondary)
            }
            .frame(minWidth: 60, alignment: .trailing)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 24)
    }

    private func shortTermLabel(_ record: GradeRecord) -> String {
        let parts = record.year.split(separator: "-").map(String.init)
        let yearText: String
        if parts.count >= 2 {
            yearText = "\(parts[0])–\(parts[1])"
        } else {
            yearText = record.year
        }
        if Int(record.termName) != nil {
            return "\(yearText) 第 \(record.termName) 学期"
        }
        return "\(yearText) \(record.termName)"
    }

    private func goLogin() {
        Haptics.selection()
        dismiss()
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 420_000_000)
            model.sheet = .login
        }
    }
}
