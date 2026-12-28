import Foundation
import SwiftUI

private enum MemoEditorRoute: Identifiable {
    case new
    case edit(Memo)

    var id: String {
        switch self {
        case .new: return "memo-new"
        case .edit(let memo): return "memo-\(memo.id.uuidString)"
        }
    }

    var memo: Memo? {
        switch self {
        case .new: return nil
        case .edit(let memo): return memo
        }
    }
}

struct StudyView: View {
    @Environment(AppModel.self) private var model
    @State private var showCompleted = false
    @State private var memoEditor: MemoEditorRoute?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                gradeSummary
                memoSection
                WordGameCard()
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 132)
        }
        .scrollIndicators(.hidden)
        .sheet(item: $memoEditor) { route in
            MemoEditorSheet(existing: route.memo)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(38)
                .presentationBackground(.ultraThinMaterial)
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 10) {
            ScreenHeading(
                eyebrow: "STUDY · 学习",
                title: "学习",
                subtitle: "记一点，做一点，慢慢来。"
            )

            VStack(spacing: 2) {
                Text("\(model.pendingMemos.count)")
                    .font(.system(size: 25, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.appInk)
                Text("待完成")
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .foregroundStyle(.secondary)
            }
            .frame(width: 62, height: 62)
            .glassSurface(radius: 22)
            .accessibilityElement(children: .combine)
        }
    }

    // MARK: - 成绩摘要

    @ViewBuilder
    private var gradeSummary: some View {
        if model.grades.isEmpty {
            gradeCardContent(opensSheet: false)
        } else {
            Button {
                Haptics.selection()
                model.sheet = .grades
            } label: {
                gradeCardContent(opensSheet: true)
            }
            .buttonStyle(PressableStyle())
            .accessibilityLabel("查看全部成绩")
        }
    }

    private func gradeCardContent(opensSheet: Bool) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Label("成绩", systemImage: "graduationcap.fill")
                    .font(.system(size: 15.5, weight: .bold, design: .rounded))
                    .foregroundStyle(.appInk)
                Spacer(minLength: 6)
                if opensSheet {
                    HStack(spacing: 4) {
                        Text("查看全部")
                        Image(systemName: "chevron.right")
                    }
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(model.palette.primary)
                } else if model.gradeStatus == .loading {
                    ProgressView()
                        .controlSize(.small)
                } else {
                    Text(model.isAuthenticated ? "教务系统" : "需要登录")
                        .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                        .foregroundStyle(.secondary)
                }
            }

            if model.grades.isEmpty {
                gradeEmptyContent
            } else {
                gradeReadyContent
            }

            if let error = model.gradeError, !model.grades.isEmpty {
                Text("刷新失败：\(error)")
                    .font(.system(size: 10.5, weight: .medium))
                    .foregroundStyle(Color.orange)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 30, tint: model.palette.primary.opacity(0.06), interactive: opensSheet)
    }

    @ViewBuilder
    private var gradeEmptyContent: some View {
        if !model.isAuthenticated || model.gradeStatus == .needsLogin {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundStyle(model.palette.primary)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(model.palette.primary.opacity(0.11)))

                    VStack(alignment: .leading, spacing: 3) {
                        Text("登录教务后查看成绩")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundStyle(.appInk)
                        Text("成绩由学校教务系统发布，登录过期时会在这里提醒。")
                            .font(.system(size: 11.5, weight: .medium))
                            .foregroundStyle(.secondary)
                            .lineSpacing(2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                Button {
                    Haptics.selection()
                    model.sheet = .login
                } label: {
                    Label("去登录", systemImage: "person.badge.key.fill")
                }
                .buttonStyle(FillButtonStyle(color: model.palette.primary, foreground: model.palette.onPrimary))
            }
        } else {
            switch model.gradeStatus {
            case .loading:
                HStack(spacing: 12) {
                    ProgressView()
                    VStack(alignment: .leading, spacing: 2) {
                        Text("正在获取成绩…")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundStyle(.appInk)
                        Text("从学校教务系统读取，不会使用示例数据。")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                }
            case .failed(let message):
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 11) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 17, weight: .medium))
                            .foregroundStyle(Color.orange)
                            .frame(width: 42, height: 42)
                            .background(Circle().fill(Color.orange.opacity(0.11)))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("成绩暂时没有加载出来")
                                .font(.system(size: 14.5, weight: .bold, design: .rounded))
                                .foregroundStyle(.appInk)
                            Text(message)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                        }
                    }
                    Button {
                        Task { await model.refreshGrades() }
                    } label: {
                        Label("重新查询", systemImage: "arrow.clockwise")
                    }
                    .buttonStyle(FillButtonStyle(color: model.palette.primary, foreground: model.palette.onPrimary))
                }
            default:
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 11) {
                        Image(systemName: "tray.fill")
                            .font(.system(size: 17, weight: .medium))
                            .foregroundStyle(model.palette.primary)
                            .frame(width: 42, height: 42)
                            .background(Circle().fill(model.palette.primary.opacity(0.11)))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("还没有已发布成绩")
                                .font(.system(size: 14.5, weight: .bold, design: .rounded))
                                .foregroundStyle(.appInk)
                            Text("当前账号暂时没有可显示的记录。")
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(.secondary)
                        }
                    }
                    Button {
                        Task { await model.refreshGrades() }
                    } label: {
                        Label("刷新成绩", systemImage: "arrow.clockwise")
                    }
                    .buttonStyle(FillButtonStyle(color: model.palette.primary, foreground: model.palette.onPrimary))
                }
            }
        }
    }

    private var gradeReadyContent: some View {
        let stats = model.grades.gradeStats
        let updated = model.gradeFetchedAt.map { DateSupport.dateTime($0) } ?? "尚未同步"
        return HStack(alignment: .bottom, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text("加权平均")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text(stats.average.map { String(format: "%.1f", $0) } ?? "—")
                        .font(.system(size: 46, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(.appInk)
                    Text("分")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.secondary)
                }
                Text("共 \(stats.count) 门 · 更新于 \(updated)")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }

            Spacer(minLength: 6)

            VStack(alignment: .trailing, spacing: 3) {
                Text("已获学分")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
                Text(String(format: "%.1f", stats.credits))
                    .font(.system(size: 27, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(model.palette.primary)
                Text("最新：\(model.grades.first?.course ?? "—")")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .frame(maxWidth: 112, alignment: .trailing)
            }
        }
    }

    // MARK: - 备忘录

    private var memoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("备忘录")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(.appInk)
                Spacer()
                Button {
                    Haptics.selection()
                    memoEditor = .new
                } label: {
                    Label("新建", systemImage: "plus")
                        .font(.system(size: 11.5, weight: .bold, design: .rounded))
                        .foregroundStyle(model.palette.primary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Capsule(style: .continuous).fill(model.palette.primary.opacity(0.10)))
                }
                .buttonStyle(.plain)
            }

            if model.pendingMemos.isEmpty && model.completedMemos.isEmpty {
                EmptyStateCard(
                    symbol: "checklist",
                    title: "还没有备忘录",
                    message: "把接下来要做的事记下来，首页会显示最近的一条。"
                )
            } else {
                if model.pendingMemos.isEmpty {
                    Text("待办都完成了，休息一下。")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 4)
                }

                ForEach(model.pendingMemos) { memo in
                    memoRow(memo)
                }

                if !model.completedMemos.isEmpty {
                    Button {
                        Haptics.selection()
                        withAnimation(.spring(response: 0.36, dampingFraction: 0.84)) {
                            showCompleted.toggle()
                        }
                    } label: {
                        HStack {
                            Text(showCompleted ? "收起已完成" : "查看已完成 \(model.completedMemos.count) 条")
                                .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                            Spacer()
                            Image(systemName: showCompleted ? "chevron.up" : "chevron.down")
                                .font(.system(size: 10, weight: .bold))
                        }
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 6)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)

                    if showCompleted {
                        ForEach(model.completedMemos) { memo in
                            memoRow(memo)
                                .opacity(0.68)
                        }
                    }
                }
            }
        }
    }

    private func memoRow(_ memo: Memo) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Button {
                if memo.isDone {
                    Haptics.selection()
                } else {
                    Haptics.success()
                }
                model.toggleMemo(memo.id)
            } label: {
                Image(systemName: memo.isDone ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(memo.isDone ? model.palette.secondary : Color.secondary)
                    .frame(width: 28, height: 28)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(memo.isDone ? "恢复为待办" : "标记完成")

            VStack(alignment: .leading, spacing: 4) {
                Text(memo.title)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(.appInk)
                    .strikethrough(memo.isDone, color: Color.secondary)
                    .multilineTextAlignment(.leading)

                HStack(spacing: 8) {
                    Text(DateSupport.dueText(memo.dueAt))
                        .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                        .foregroundStyle(memo.dueAt < Date() && !memo.isDone ? Color.red : Color.secondary)
                    if memo.reminds {
                        Label("提醒", systemImage: "bell.fill")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(.secondary)
                    }
                }

                if !memo.note.isEmpty {
                    Text(memo.note)
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture {
                Haptics.selection()
                memoEditor = .edit(memo)
            }

            Spacer(minLength: 0)

            Menu {
                Button("编辑") {
                    memoEditor = .edit(memo)
                }
                Button("删除", role: .destructive) {
                    model.deleteMemo(memo.id)
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.secondary)
                    .frame(width: 30, height: 30)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("更多操作")
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 24)
    }
}
