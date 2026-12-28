import Foundation
import SwiftUI

struct WordGameCard: View {
    @Environment(AppModel.self) private var model

    @State private var mode: WordMode = .enToZh
    @State private var index = 0
    @State private var answer = ""
    @State private var feedback: Feedback?
    @FocusState private var answerFocused: Bool

    private enum WordMode: String, CaseIterable, Identifiable {
        case enToZh
        case zhToEn

        var id: String { rawValue }

        var title: String {
            switch self {
            case .enToZh: return "英译中"
            case .zhToEn: return "中译英"
            }
        }

        var placeholder: String {
            switch self {
            case .enToZh: return "输入中文释义"
            case .zhToEn: return "输入英文单词"
            }
        }
    }

    private struct Feedback: Equatable {
        let correct: Bool
        let expected: String
    }

    private var words: [WordItem] { model.practiceWords }

    private var word: WordItem {
        guard !words.isEmpty else {
            return WordItem(
                english: "",
                chinese: "",
                acceptedChinese: [],
                acceptedEnglish: [],
                phonetic: "",
                partOfSpeech: "",
                example: "",
                translation: ""
            )
        }
        return words[index % words.count]
    }

    private var canSubmit: Bool {
        feedback != nil || !answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Label("单词练习", systemImage: "character.book.closed.fill")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(.appInk)
                Spacer(minLength: 6)
                let stats = model.todayWordStats
                InfoChip(
                    symbol: "checkmark.circle.fill",
                    text: "今日 \(stats.correct)/\(stats.total)",
                    tint: model.palette.secondary
                )
            }

            sourcePicker

            GlassSegmentedPicker(
                options: WordMode.allCases,
                selection: $mode,
                tint: model.palette.primary,
                title: { $0.title }
            )

            if words.isEmpty {
                Text("这个单元暂时没有整理到单词，换一个单元试试。")
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 8)
            } else {
                VStack(alignment: .leading, spacing: 7) {
                    Text(mode == .enToZh ? "看英文，写中文" : "看中文，写英文")
                        .font(.system(size: 11, weight: .bold))
                        .tracking(0.4)
                        .foregroundStyle(.secondary)

                    Text(mode == .enToZh ? word.english : word.chinese)
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundStyle(.appInk)
                        .lineLimit(2)
                        .minimumScaleFactor(0.72)
                        .fixedSize(horizontal: false, vertical: true)

                    if mode == .enToZh {
                        if !word.displayPhonetic.isEmpty {
                            Text(word.displayPhonetic)
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(.secondary)
                        }
                    } else {
                        Text("写英文单词即可，不必输入词性")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.tertiary)
                    }
                }
                .padding(.top, 2)

                HStack(spacing: 10) {
                    TextField(mode.placeholder, text: $answer)
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .submitLabel(.done)
                        .focused($answerFocused)
                        .onSubmit { primaryAction() }
                        .disabled(feedback != nil)
                        .padding(.horizontal, 14)
                        .frame(height: 48)
                        .background(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(Color.primary.opacity(0.055))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
                        )

                    Button {
                        primaryAction()
                    } label: {
                        Image(systemName: feedback == nil ? "checkmark" : "arrow.right")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(model.palette.onPrimary)
                            .frame(width: 48, height: 48)
                            .background(Circle().fill(model.palette.primary))
                    }
                    .buttonStyle(PressableStyle())
                    .opacity(canSubmit ? 1 : 0.42)
                    .disabled(!canSubmit)
                    .accessibilityLabel(feedback == nil ? "检查答案" : "下一题")
                }

                if let feedback {
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: feedback.correct ? "checkmark.seal.fill" : "xmark.seal.fill")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(feedback.correct ? Color.green : Color.red)

                        VStack(alignment: .leading, spacing: 3) {
                            Text(feedback.correct ? "答对了" : "正确答案：\(feedback.expected)")
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                                .foregroundStyle(.appInk)
                            Text(word.example)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                            if !word.translation.isEmpty {
                                Text(word.translation)
                                    .font(.system(size: 11.5, weight: .medium))
                                    .foregroundStyle(.tertiary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            if mode == .enToZh, !word.displayPhonetic.isEmpty {
                                Text(word.displayPhonetic)
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundStyle(.tertiary)
                            }
                        }
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill((feedback.correct ? Color.green : Color.red).opacity(0.075))
                    )
                    .transition(.opacity.combined(with: .move(edge: .top)))
                } else {
                    HStack {
                        Text("\(model.selectedWordBook.title) · \(model.selectedWordUnit.title) · 共 \(words.count) 词")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.tertiary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                        Spacer(minLength: 4)
                        Button("换一个") {
                            next()
                        }
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundStyle(model.palette.primary)
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 30)
        .onChange(of: mode) { _, _ in
            resetProgress()
        }
        .onChange(of: model.selectedWordUnitId) { _, _ in
            resetProgress()
        }
    }

    // MARK: - 书本与单元选择

    private var sourcePicker: some View {
        VStack(alignment: .leading, spacing: 9) {
            Menu {
                ForEach(WordLibrary.books) { book in
                    Button {
                        Haptics.selection()
                        model.setWordBook(book.id)
                    } label: {
                        if book.id == model.selectedWordBookId {
                            Label("\(book.title)（\(book.subtitle)）", systemImage: "checkmark")
                        } else {
                            Text("\(book.title)（\(book.subtitle)）")
                        }
                    }
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "books.vertical.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(model.palette.primary)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(model.selectedWordBook.title)
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundStyle(.appInk)
                        Text(model.selectedWordBook.subtitle)
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 6)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.tertiary)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.primary.opacity(0.05))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(Color.primary.opacity(0.07), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("选择书本：\(model.selectedWordBook.title)")

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 7) {
                    ForEach(model.selectedWordBook.units) { unit in
                        let selected = unit.id == model.selectedWordUnitId
                        Button {
                            guard !selected else { return }
                            Haptics.selection()
                            withAnimation(.spring(response: 0.32, dampingFraction: 0.84)) {
                                model.setWordUnit(unit.id)
                            }
                        } label: {
                            Text(unit.title)
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundStyle(selected ? model.palette.onPrimary : Color.primary.opacity(0.72))
                                .padding(.horizontal, 13)
                                .padding(.vertical, 7)
                                .background {
                                    Capsule(style: .continuous)
                                        .fill(selected ? model.palette.primary : Color.primary.opacity(0.055))
                                }
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(selected ? .isSelected : [])
                    }
                }
                .padding(.vertical, 1)
            }
        }
    }

    private func resetProgress() {
        index = 0
        answer = ""
        feedback = nil
        answerFocused = false
    }

    private func primaryAction() {
        if feedback != nil {
            next()
        } else {
            check()
        }
    }

    private func check() {
        let input = normalize(answer)
        guard !input.isEmpty, !words.isEmpty else { return }

        var accepted = (mode == .enToZh ? word.acceptedChinese : word.acceptedEnglish).map(normalize)
        accepted.append(normalize(mode == .enToZh ? word.chinese : word.english))
        let correct = accepted.contains(input)

        withAnimation(.spring(response: 0.36, dampingFraction: 0.84)) {
            feedback = Feedback(
                correct: correct,
                expected: mode == .enToZh ? word.chinese : word.english
            )
        }
        model.recordWord(correct: correct)
        if correct {
            Haptics.success()
        } else {
            Haptics.error()
        }
        answerFocused = false
    }

    private func next() {
        guard !words.isEmpty else { return }
        withAnimation(.easeOut(duration: 0.16)) {
            feedback = nil
            answer = ""
            index = (index + 1) % words.count
        }
        answerFocused = true
    }

    private func normalize(_ text: String) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let ignored = " .,;:!?，。；：！？、\"'“”‘’（）()"
        return String(trimmed.filter { !ignored.contains($0) })
    }
}
