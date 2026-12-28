import SwiftUI
import UIKit

struct LoginSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss

    @State private var username = ""
    @State private var password = ""
    @State private var captcha = ""
    @State private var captchaData: Data?
    @State private var captchaError: String?
    @State private var errorText: String?
    @State private var isSubmitting = false
    @FocusState private var field: Field?

    private enum Field: Hashable {
        case username
        case password
        case captcha
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                SheetHeader(eyebrow: "GXUFL · 统一认证", title: "登录教务")

                if model.isAuthenticated {
                    InfoChip(
                        symbol: "checkmark.shield.fill",
                        text: "当前已登录，重新登录会刷新会话",
                        tint: model.palette.secondary
                    )
                }

                Text("登录后同步本学期课表、考试安排与成绩。密码只用于这一次登录，不会写入本机或上传到任何自建服务器。")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)

                fields

                if let errorText {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 12, weight: .semibold))
                        Text(errorText)
                            .font(.system(size: 12.5, weight: .medium))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .foregroundStyle(Color.red)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Color.red.opacity(0.08))
                    )
                }

                Button {
                    submit()
                } label: {
                    HStack(spacing: 8) {
                        if isSubmitting {
                            ProgressView()
                                .controlSize(.small)
                                .tint(.white)
                        } else {
                            Image(systemName: "arrow.right.circle.fill")
                        }
                        Text(isSubmitting ? "正在登录并同步…" : "登录并同步")
                    }
                }
                .buttonStyle(.glassProminent)
                .tint(model.palette.primary)
                .foregroundStyle(model.palette.onPrimary)
                .controlSize(.large)
                .disabled(isSubmitting || !formReady)
                .frame(maxWidth: .infinity)

                HStack(spacing: 8) {
                    Image(systemName: "lock.shield.fill")
                        .font(.system(size: 11, weight: .semibold))
                    Text("验证码由学校统一认证提供")
                        .font(.system(size: 11, weight: .medium))
                    Spacer(minLength: 6)
                    Button("换个验证码") {
                        Task { await loadCaptcha() }
                    }
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(model.palette.primary)
                    .buttonStyle(.plain)
                }
                .foregroundStyle(.secondary)
            }
            .padding(20)
            .padding(.top, 8)
            .padding(.bottom, 34)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .task {
            await loadCaptcha()
        }
    }

    private var formReady: Bool {
        !username.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !password.isEmpty
            && !captcha.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var fields: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Image(systemName: "person.fill")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.secondary)
                    .frame(width: 20)
                TextField("学号 / 工号 / 手机号", text: $username)
                    .textContentType(.username)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($field, equals: .username)
                    .submitLabel(.next)
                    .onSubmit { field = .password }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)

            Divider()
                .overlay(Color.primary.opacity(0.07))

            HStack(spacing: 12) {
                Image(systemName: "key.fill")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.secondary)
                    .frame(width: 20)
                SecureField("密码", text: $password)
                    .textContentType(.password)
                    .focused($field, equals: .password)
                    .submitLabel(.next)
                    .onSubmit { field = .captcha }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)

            Divider()
                .overlay(Color.primary.opacity(0.07))

            HStack(spacing: 12) {
                Image(systemName: "checkmark.shield.fill")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.secondary)
                    .frame(width: 20)
                TextField("验证码", text: $captcha)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .focused($field, equals: .captcha)
                    .submitLabel(.go)
                    .onSubmit { submit() }
                captchaImage
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 9)
        }
        .glassSurface(radius: 26, tint: model.palette.primary.opacity(0.03))
    }

    @ViewBuilder
    private var captchaImage: some View {
        if let captchaData, let image = UIImage(data: captchaData) {
            Image(uiImage: image)
                .resizable()
                .interpolation(.medium)
                .scaledToFit()
                .frame(width: 108, height: 44)
                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                .contentShape(Rectangle())
                .onTapGesture {
                    Haptics.selection()
                    Task { await loadCaptcha() }
                }
                .accessibilityLabel("验证码图片，轻点刷新")
        } else if captchaError != nil {
            Button("重试") {
                Task { await loadCaptcha() }
            }
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(model.palette.primary)
            .frame(width: 108, height: 44)
            .buttonStyle(.plain)
        } else {
            ProgressView()
                .frame(width: 108, height: 44)
        }
    }

    @MainActor
    private func loadCaptcha() async {
        captchaData = nil
        captchaError = nil
        do {
            captchaData = try await model.fetchCaptcha()
        } catch is CancellationError {
            return
        } catch {
            captchaError = error.localizedDescription
        }
    }

    private func submit() {
        guard !isSubmitting else { return }
        let account = username.trimmingCharacters(in: .whitespacesAndNewlines)
        let code = captcha.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !account.isEmpty, !password.isEmpty, !code.isEmpty else {
            errorText = "请填写学号、密码和验证码"
            return
        }

        field = nil
        errorText = nil
        isSubmitting = true
        Task { @MainActor in
            defer { isSubmitting = false }
            do {
                try await model.loginAndSync(username: account, password: password, captcha: code)
                password = ""
                captcha = ""
                Haptics.success()
                dismiss()
            } catch is CancellationError {
                return
            } catch let error as CampusError {
                errorText = error.localizedDescription
                Haptics.error()
                captcha = ""
                await loadCaptcha()
            } catch {
                errorText = error.localizedDescription
                Haptics.error()
            }
        }
    }
}
