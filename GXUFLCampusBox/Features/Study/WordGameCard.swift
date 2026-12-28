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

    private var word: WordItem {
        WordItem.words[index % WordItem.words.count]
    }

    private var canSubmit: Bool {
        feedback != nil || !answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 8) {
                Label("单词练习", systemImage: "character.book.closed.fill")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
                Spacer(minLength: 6)
                let stats = model.todayWordStats
                InfoChip(
                    symbol: "checkmark.circle.fill",
                    text: "今日 \(stats.correct)/\(stats.total)",
                    tint: model.palette.secondary
                )
            }

            GlassSegmentedPicker(
                options: WordMode.allCases,
                selection: $mode,
                tint: model.palette.primary,
                title: { $0.title }
            )

            VStack(alignment: .leading, spacing: 7) {
                Text(mode == .enToZh ? "看英文，写中文" : "看中文，写英文")
                    .font(.system(size: 11, weight: .bold))
                    .tracking(0.4)
                    .foregroundStyle(.secondary)

                Text(mode == .enToZh ? word.english : word.chinese)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .minimumScaleFactor(0.72)
                    .fixedSize(horizontal: false, vertical: true)

                if mode == .enToZh {
                    Text("\(word.partOfSpeech) \(word.phonetic)")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.secondary)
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
                            .foregroundStyle(.primary)
                        Text(word.example)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                        if mode == .enToZh {
                            Text("\(word.partOfSpeech) \(word.phonetic)")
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
                Text("按自己的节奏，一天记住几个就很好。")
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 30)
        .onChange(of: mode) { _, _ in
            index = 0
            answer = ""
            feedback = nil
            answerFocused = false
        }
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
        guard !input.isEmpty else { return }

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
        withAnimation(.easeOut(duration: 0.16)) {
            feedback = nil
            answer = ""
            index = (index + 1) % WordItem.words.count
        }
        answerFocused = true
    }

    private func normalize(_ text: String) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let ignored = " .,;:!?，。；：！？、\"'“”‘’（）()"
        return String(trimmed.filter { !ignored.contains($0) })
    }
}
