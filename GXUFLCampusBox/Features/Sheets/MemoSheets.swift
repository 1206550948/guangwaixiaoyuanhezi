import Foundation
import SwiftUI

struct MemoPeekSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    let memo: Memo

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                SheetHeader(eyebrow: "MEMO · 备忘录", title: memo.title)

                HStack(spacing: 8) {
                    InfoChip(
                        symbol: "clock",
                        text: DateSupport.dueText(memo.dueAt),
                        tint: memo.dueAt < Date() && !memo.isDone ? Color.red : model.palette.primary
                    )
                    if memo.reminds {
                        InfoChip(symbol: "bell.fill", text: "提前 \(memo.reminderMinutes) 分钟")
                    }
                    if memo.isDone {
                        InfoChip(symbol: "checkmark.circle.fill", text: "已完成", tint: model.palette.secondary)
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("备注")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.secondary)
                    Text(memo.note.isEmpty ? "没有更多备注。" : memo.note)
                        .font(.system(size: 15, weight: .regular))
                        .lineSpacing(5)
                        .foregroundStyle(memo.note.isEmpty ? Color.secondary : Color.primary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassSurface(radius: 24)

                HStack(spacing: 10) {
                    Button {
                        Haptics.success()
                        model.toggleMemo(memo.id)
                        dismiss()
                    } label: {
                        Label(
                            memo.isDone ? "恢复为待办" : "标记完成",
                            systemImage: memo.isDone ? "arrow.uturn.backward.circle.fill" : "checkmark.circle.fill"
                        )
                    }
                    .buttonStyle(.glassProminent)
                    .tint(model.palette.primary)
                    .foregroundStyle(model.palette.onPrimary)

                    Button("关闭") {
                        dismiss()
                    }
                    .buttonStyle(.glass)
                }
            }
            .padding(20)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .scrollIndicators(.hidden)
    }
}

struct MemoEditorSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    let existing: Memo?

    @State private var title: String
    @State private var note: String
    @State private var dueAt: Date
    @State private var reminds: Bool
    @State private var reminderMinutes: Int
    @State private var confirmDelete = false
    @FocusState private var titleFocused: Bool

    init(existing: Memo? = nil) {
        self.existing = existing
        _title = State(initialValue: existing?.title ?? "")
        _note = State(initialValue: existing?.note ?? "")
        _dueAt = State(initialValue: existing?.dueAt ?? Date().addingTimeInterval(2 * 3600))
        _reminds = State(initialValue: existing?.reminds ?? true)
        _reminderMinutes = State(initialValue: existing?.reminderMinutes ?? 30)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SheetHeader(
                    eyebrow: existing == nil ? "NEW MEMO" : "EDIT MEMO",
                    title: existing == nil ? "新建备忘录" : "编辑备忘录"
                )

                fieldLabel("标题")
                TextField("例如：整理英语作文模板", text: $title)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .padding(.horizontal, 16)
                    .frame(height: 52)
                    .background(fieldBackground)
                    .focused($titleFocused)
                    .submitLabel(.done)

                fieldLabel("备注")
                TextEditor(text: $note)
                    .font(.system(size: 15, weight: .regular))
                    .scrollContentBackground(.hidden)
                    .frame(minHeight: 118)
                    .padding(10)
                    .background(fieldBackground)

                VStack(spacing: 0) {
                    DatePicker("截止时间", selection: $dueAt, displayedComponents: [.date, .hourAndMinute])
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .padding(.vertical, 8)

                    Divider()
                        .overlay(Color.primary.opacity(0.07))

                    Toggle("到期前提醒", isOn: $reminds)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .tint(model.palette.primary)
                        .padding(.vertical, 8)

                    if reminds {
                        Divider()
                            .overlay(Color.primary.opacity(0.07))

                        HStack {
                            Text("提前")
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .foregroundStyle(.appInk)
                            Spacer()
                            Picker("提前提醒", selection: $reminderMinutes) {
                                Text("10 分钟").tag(10)
                                Text("30 分钟").tag(30)
                                Text("1 小时").tag(60)
                                Text("2 小时").tag(120)
                            }
                            .pickerStyle(.menu)
                            .tint(model.palette.primary)
                        }
                        .padding(.vertical, 2)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
                .glassSurface(radius: 26)
            }
            .padding(20)
            .padding(.top, 8)
            .padding(.bottom, 110)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            saveBar
        }
        .onAppear {
            guard existing == nil else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                titleFocused = true
            }
        }
        .confirmationDialog("删除这条备忘录？", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("删除", role: .destructive) {
                if let existing {
                    model.deleteMemo(existing.id)
                }
                dismiss()
            }
            Button("取消", role: .cancel) {}
        }
    }

    private var fieldBackground: some View {
        RoundedRectangle(cornerRadius: 18, style: .continuous)
            .fill(Color.primary.opacity(0.055))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.07), lineWidth: 1)
            )
    }

    private var saveBar: some View {
        HStack(spacing: 10) {
            if existing != nil {
                Button {
                    confirmDelete = true
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 15, weight: .semibold))
                        .frame(width: 38, height: 38)
                }
                .buttonStyle(.glass)
                .accessibilityLabel("删除备忘录")
            }

            Button {
                save()
            } label: {
                Label("保存备忘录", systemImage: "checkmark.circle.fill")
            }
            .buttonStyle(.glassProminent)
            .tint(model.palette.primary)
            .foregroundStyle(model.palette.onPrimary)
            .controlSize(.large)
            .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 8)
    }

    private func fieldLabel(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 11, weight: .bold))
            .tracking(0.8)
            .foregroundStyle(.secondary)
    }

    private func save() {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let value = Memo(
            id: existing?.id ?? UUID(),
            title: trimmed,
            note: note.trimmingCharacters(in: .whitespacesAndNewlines),
            dueAt: dueAt,
            reminds: reminds,
            reminderMinutes: reminderMinutes,
            createdAt: existing?.createdAt ?? Date(),
            isDone: existing?.isDone ?? false
        )
        model.saveMemo(value)
        Haptics.success()
        dismiss()
    }
}
