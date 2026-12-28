import Foundation
import SwiftUI

struct HotWaterSheet: View {
    @Environment(AppModel.self) private var app
    let water: HotWaterModel

    @State private var loginMode: HotWaterLoginMode = .password
    @State private var phone = ""
    @State private var password = ""
    @State private var smsCode = ""
    @State private var deviceInput = ""
    @State private var showManualCode = false
    @State private var confirmOpen = false
    @State private var confirmClear = false
    @State private var clearConfirmTask: Task<Void, Never>?

    private let officialURL = URL(string: "https://apps.apple.com/cn/app/id1264484428")!

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                SheetHeader(eyebrow: "HOT WATER · 趣智蓝牙水表", title: "热水洗澡")

                Text("登录后点“扫描附近水表”，直接点选自己的水表即可配对，不需要再扫二维码。开阀会产生预扣，离开前务必点“关热水”。")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)

                messageArea

                if !water.loggedIn {
                    loginSection
                } else {
                    accountRow
                    if !water.hasDevice || water.isEditingDevice {
                        deviceSection
                    }
                    if water.hasDevice && !water.isEditingDevice {
                        dashboardSection
                        scanSection
                        controlSection
                    }
                }

                warningText
            }
            .padding(20)
            .padding(.top, 8)
            .padding(.bottom, 36)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .onAppear {
            phone = water.session?.telephone ?? phone
            if water.loggedIn, water.hasDevice, !water.busy {
                Task { await water.refresh(silent: true) }
            }
        }
        .onDisappear {
            password = ""
            smsCode = ""
            showManualCode = false
            confirmOpen = false
            confirmClear = false
            clearConfirmTask?.cancel()
        }
    }

    // MARK: - 消息

    @ViewBuilder
    private var messageArea: some View {
        if !water.errorMessage.isEmpty {
            messageBox(
                symbol: "exclamationmark.triangle.fill",
                text: water.errorMessage,
                tint: Color.red
            )
        }
        if !water.noticeMessage.isEmpty {
            messageBox(
                symbol: "checkmark.circle.fill",
                text: water.noticeMessage,
                tint: app.palette.secondary
            )
        }
        if !water.progressMessage.isEmpty {
            messageBox(
                symbol: "wave.3.right.circle.fill",
                text: water.progressMessage,
                tint: app.palette.primary
            )
        }
    }

    private func messageBox(symbol: String, text: String, tint: Color) -> some View {
        HStack(alignment: .top, spacing: 9) {
            Image(systemName: symbol)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(tint)
                .padding(.top, 1)
            Text(text)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.appInk)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 18, tint: tint.opacity(0.06))
    }

    // MARK: - 登录

    private var loginSection: some View {
        GlassCard(radius: 26, padding: 15) {
            VStack(alignment: .leading, spacing: 12) {
                stepHeader("1", "登录趣智校园")

                GlassSegmentedPicker(
                    options: HotWaterLoginMode.allCases,
                    selection: $loginMode,
                    tint: app.palette.primary,
                    title: { $0.title }
                )
                .onChange(of: loginMode) { _, _ in
                    if !water.busy { water.clearMessages() }
                }

                fieldLabel("趣智校园手机号")
                inputShell(symbol: "phone.fill") {
                    TextField("11 位手机号", text: $phone)
                        .keyboardType(.numberPad)
                        .textContentType(.telephoneNumber)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }

                if loginMode == .password {
                    fieldLabel("趣智校园密码")
                    inputShell(symbol: "lock.fill") {
                        SecureField("趣智校园密码", text: $password)
                            .textContentType(.password)
                        .submitLabel(.go)
                            .onSubmit { submitLogin() }
                    }
                } else {
                    fieldLabel("短信验证码")
                    HStack(spacing: 8) {
                        inputShell(symbol: "message.fill") {
                            TextField("6 位验证码", text: $smsCode)
                                .keyboardType(.numberPad)
                                .textContentType(.oneTimeCode)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                        }
                        Button {
                            Haptics.selection()
                            Task { await water.sendSMSCode(telephone: phone) }
                        } label: {
                            Text(smsButtonTitle)
                                .font(.system(size: 11.5, weight: .bold, design: .rounded))
                                .foregroundStyle(app.palette.primary)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                                .frame(width: 96, height: 44)
                        }
                        .buttonStyle(.glass)
                        .disabled(water.busy || water.cooldown > 0 || phone.count != 11)
                    }
                }

                Button(action: submitLogin) {
                    HStack(spacing: 7) {
                        if water.action == .login {
                            ProgressView()
                                .controlSize(.small)
                                .tint(app.palette.onPrimary)
                        }
                        Text(water.action == .login ? "正在登录…" : "登录趣智校园")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(FillButtonStyle(color: app.palette.primary, foreground: app.palette.onPrimary))
                .disabled(water.busy || !loginFormReady)
                .opacity(water.busy || !loginFormReady ? 0.55 : 1)

                Text("密码和验证码不会写入本地存储；只保存登录返回的会话凭据和设备码，方便下次直接刷新状态。")
                    .font(.system(size: 10.5, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)

                Link(destination: officialURL) {
                    HStack(spacing: 4) {
                        Text("不确定账号能否用时，先走官方入口")
                            .foregroundStyle(.secondary)
                        Text("打开官方 App 页 ›")
                            .foregroundStyle(app.palette.primary)
                    }
                    .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                }
            }
        }
    }

    private var smsButtonTitle: String {
        if water.action == .sms { return "发送中…" }
        if water.cooldown > 0 { return "\(water.cooldown)s 后重发" }
        return "获取验证码"
    }

    private var loginFormReady: Bool {
        let cleanedPhone = phone.trimmingCharacters(in: .whitespacesAndNewlines)
        guard cleanedPhone.count == 11 else { return false }
        if loginMode == .password { return !password.isEmpty }
        let code = smsCode.trimmingCharacters(in: .whitespacesAndNewlines)
        return code.count == 6 && code.allSatisfy(\.isNumber)
    }

    private func submitLogin() {
        guard !water.busy, loginFormReady else { return }
        Haptics.selection()
        let mode = loginMode
        let phoneValue = phone
        let passwordValue = password
        let codeValue = smsCode
        Task {
            let ok = await water.login(
                telephone: phoneValue,
                mode: mode,
                password: passwordValue,
                smsCode: codeValue
            )
            if ok {
                password = ""
                smsCode = ""
                confirmOpen = false
            }
        }
    }

    // MARK: - 账号与设备

    private var accountRow: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text("趣智账号")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.secondary)
                Text(water.maskedPhone)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(.appInk)
            }
            Spacer(minLength: 6)
            Button(confirmClear ? "再点一次确认清除" : "清除本机登录") {
                handleClearTap()
            }
            .font(.system(size: 10.5, weight: .semibold, design: .rounded))
            .foregroundStyle(confirmClear ? Color.red : Color.primary.opacity(0.58))
            .buttonStyle(.plain)
            .disabled(water.busy)
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 11)
        .glassSurface(radius: 20, tint: app.palette.primary.opacity(0.035))
    }

    private var deviceSection: some View {
        GlassCard(radius: 26, padding: 15) {
            VStack(alignment: .leading, spacing: 11) {
                stepHeader("2", water.hasDevice ? "更换热水器" : "配对热水器")
                Text("打开手机蓝牙并靠近水表，点下方“扫描附近水表”，在列表里直接点选你的水表就能配对；二维码设备码已改为可选的备用方式。")
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)

                Button {
                    Haptics.selection()
                    Task { await water.scanMeters() }
                } label: {
                    HStack(spacing: 6) {
                        if water.action == .scan {
                            ProgressView()
                                .controlSize(.small)
                                .tint(app.palette.onPrimary)
                        } else {
                            Image(systemName: "antenna.radiowaves.left.and.right")
                                .font(.system(size: 12, weight: .bold))
                        }
                        Text(pairScanTitle)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(FillButtonStyle(color: app.palette.primary, foreground: app.palette.onPrimary))
                .disabled(water.busy || water.ownActiveSession || water.pendingStart != nil)
                .opacity(water.busy || water.ownActiveSession || water.pendingStart != nil ? 0.55 : 1)

                if water.candidates.isEmpty {
                    Text("扫描只读取 KLCXKJ 广播，不会开阀或产生费用。列表会直接显示每台水表的蓝牙名称。")
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(.secondary)
                        .lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    VStack(spacing: 6) {
                        ForEach(Array(water.candidates.enumerated()), id: \.element.id) { _, candidate in
                            Button {
                                Haptics.selection()
                                Task { await water.pairCandidate(candidate) }
                            } label: {
                                pairRow(candidate)
                            }
                            .buttonStyle(PressableStyle())
                            .disabled(water.busy)
                        }
                    }
                    Text("点“配对”后会自动读取设备码并向趣智云端核对名称与位置，例如“某宿舍 328”。")
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(.secondary)
                        .lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)
                }

                if water.hasDevice {
                    Button {
                        water.cancelEditingDevice()
                    } label: {
                        Text("取消，保留原来的水表")
                            .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                            .foregroundStyle(.appInk)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 9)
                    }
                    .buttonStyle(.glass)
                    .disabled(water.busy)
                }

                Divider()
                    .overlay(Color.primary.opacity(0.07))

                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        showManualCode.toggle()
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "qrcode.viewfinder")
                            .font(.system(size: 12, weight: .semibold))
                        Text(showManualCode ? "收起手动输入设备码" : "没找到水表？手动输入设备码（可选）")
                            .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                        Spacer(minLength: 4)
                        Image(systemName: showManualCode ? "chevron.up" : "chevron.down")
                            .font(.system(size: 10, weight: .bold))
                    }
                    .foregroundStyle(app.palette.primary)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(water.busy)

                if showManualCode {
                    Text("输入水表二维码下方的 12 位设备码，也可以粘贴以 KLCXKJ-Water 开头的整段二维码内容。")
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(.secondary)
                        .lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)

                    inputShell(symbol: "qrcode.viewfinder") {
                        TextField("12 位设备码或二维码内容", text: $deviceInput)
                            .textInputAutocapitalization(.characters)
                            .autocorrectionDisabled()
                    }

                    HStack(spacing: 8) {
                        Button {
                            Haptics.selection()
                            let value = deviceInput
                            Task {
                                await water.bind(rawCode: value)
                                if !water.isEditingDevice { deviceInput = "" }
                            }
                        } label: {
                            HStack(spacing: 6) {
                                if water.action == .bind {
                                    ProgressView()
                                        .controlSize(.small)
                                        .tint(app.palette.onPrimary)
                                }
                                Text(water.action == .bind ? "绑定并查询中…" : "绑定并查询")
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(FillButtonStyle(color: app.palette.primary, foreground: app.palette.onPrimary))
                        .disabled(water.busy || deviceInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        .opacity(water.busy || deviceInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.55 : 1)
                    }

                    Text("设备码来自宿舍热水器上的二维码。第一次使用，建议先在官方 App 扫码确认一次设备。")
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(.secondary)
                        .lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private var pairScanTitle: String {
        if water.action == .scan { return "扫描中…" }
        if !water.candidates.isEmpty { return "重新扫描附近水表" }
        return "扫描附近水表"
    }

    private func pairRow(_ candidate: HotWaterCandidate) -> some View {
        let isPairing = water.pairingCandidateId == candidate.id
        let suffix = candidate.shortName
        let showsSuffix = suffix != candidate.displayTitle && !suffix.isEmpty

        return HStack(spacing: 10) {
            Image(systemName: isPairing ? "dot.radiowaves.left.and.right" : "drop.fill")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(app.palette.primary)
                .frame(width: 34, height: 34)
                .background(Circle().fill(app.palette.primary.opacity(0.09)))

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(candidate.displayTitle)
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(.appInk)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    if showsSuffix {
                        Text(suffix)
                            .font(.system(size: 9.5, weight: .bold, design: .rounded))
                            .foregroundStyle(app.palette.primary)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Capsule(style: .continuous).fill(app.palette.primary.opacity(0.10)))
                            .lineLimit(1)
                    }
                }
                Text("蓝牙水表 · \(candidate.signalLabel) · 标识尾号 \(candidate.shortId)")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 4)

            Text(isPairing ? "配对中…" : "配对")
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundStyle(app.palette.primary)
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(
                    Capsule(style: .continuous)
                        .fill(app.palette.primary.opacity(0.10))
                )
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 9)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 20, interactive: true)
    }

    private func handleClearTap() {
        guard !water.busy else { return }
        if !confirmClear {
            confirmClear = true
            clearConfirmTask?.cancel()
            clearConfirmTask = Task {
                try? await Task.sleep(nanoseconds: 3_200_000_000)
                guard !Task.isCancelled else { return }
                confirmClear = false
            }
            return
        }
        clearConfirmTask?.cancel()
        clearConfirmTask = nil
        confirmClear = false
        water.clearSavedLogin()
        if water.session == nil {
            phone = ""
            password = ""
            smsCode = ""
            deviceInput = ""
            confirmOpen = false
        }
    }

    // MARK: - 热水器仪表盘

    private var dashboardSection: some View {
        GlassCard(radius: 26, padding: 15, tint: app.palette.primary.opacity(0.035)) {
            VStack(alignment: .leading, spacing: 12) {
                stepHeader("3", "热水器状态")

                HStack(alignment: .top, spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(water.deviceLabel)
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundStyle(.appInk)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(water.deviceLocation)
                            .font(.system(size: 10.5, weight: .medium))
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 6)
                    Text("尾号 \(water.maskedSnTail)")
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Capsule(style: .continuous).fill(Color.primary.opacity(0.055)))
                }

                HStack(alignment: .top, spacing: 10) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text("账户余额")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(.secondary)
                        Text(water.balanceText)
                            .font(.system(size: 26, weight: .bold, design: .rounded))
                            .foregroundStyle(.appInk)
                            .monospacedDigit()
                    }
                    Spacer(minLength: 8)
                    Text(water.statusLabel)
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(statusTint)
                        .multilineTextAlignment(.trailing)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 6)
                        .background(
                            RoundedRectangle(cornerRadius: 11, style: .continuous)
                                .fill(statusTint.opacity(0.12))
                        )
                        .padding(.top, 9)
                }

                if !water.activeOrderNo.isEmpty {
                    HStack(spacing: 8) {
                        Text("当前订单")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(.secondary)
                        Spacer(minLength: 6)
                        Text(water.activeOrderNo)
                            .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                            .foregroundStyle(.appInk)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                }

                HStack(spacing: 8) {
                    Button {
                        Haptics.selection()
                        Task { await water.refresh() }
                    } label: {
                        Text(water.action == .refresh ? "连接中…" : "连接水表并刷新")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 9)
                    }
                    .buttonStyle(.glass)
                    .disabled(water.busy)

                    Button {
                        Haptics.selection()
                        water.changeDevice()
                    } label: {
                        Text("更换设备")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 9)
                    }
                    .buttonStyle(.glass)
                    .disabled(water.busy)
                }
            }
        }
    }

    private var statusTint: Color {
        if water.ownActiveSession { return Color.green }
        if water.busyByOther || water.meter?.state == 2 || water.meter?.state == 3 { return Color.orange }
        if water.meter?.state == 0 { return app.palette.primary }
        return Color.primary.opacity(0.58)
    }

    // MARK: - 扫描列表

    private var scanSection: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 8) {
                Text("附近蓝牙水表")
                    .font(.system(size: 14.5, weight: .bold, design: .rounded))
                    .foregroundStyle(.appInk)
                Spacer(minLength: 6)
                Button {
                    Haptics.selection()
                    Task { await water.scanMeters() }
                } label: {
                    Text(scanButtonTitle)
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .lineLimit(1)
                }
                .buttonStyle(.glass)
                .disabled(water.busy || water.ownActiveSession || water.pendingStart != nil)
            }

            if water.candidates.isEmpty {
                Text("点“扫描附近水表”只读查看 KLCXKJ 广播，不会创建订单。")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 2)
            } else {
                VStack(spacing: 6) {
                    ForEach(water.candidates, id: \.id) { candidate in
                        Button {
                            Haptics.selection()
                            Task { await water.selectCandidate(candidate) }
                        } label: {
                            scanRow(candidate)
                        }
                        .buttonStyle(PressableStyle())
                        .disabled(water.busy)
                    }
                }
                Text("连接后显示真实水表名称并自动核对；不是本机的水表会立即断开。")
                    .font(.system(size: 10.5, weight: .medium))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 2)
            }
        }
    }

    private var scanButtonTitle: String {
        if water.action == .scan { return "扫描中…" }
        return water.bleConnected ? "重新扫描" : "扫描附近水表"
    }

    private func scanRow(_ candidate: HotWaterCandidate) -> some View {
        let isConnected = water.bleConnected && water.selectedCandidateId == candidate.id
        let excluded = water.excludedCandidates[candidate.id] != nil
        let title = isConnected
            ? (water.device?.deviceName ?? candidate.displayTitle)
            : candidate.displayTitle
        let meta: String
        if isConnected, let place = water.device?.locationLabel, !place.isEmpty, place != "位置待刷新" {
            meta = "\(place) · \(candidate.signalLabel)"
        } else {
            meta = "\(candidate.signalLabel) · 标识尾号 \(candidate.shortId)"
        }
        let actionTitle: String = {
            if isConnected { return "已连接" }
            if excluded { return "非本机" }
            if water.action == .select { return "连接中…" }
            return "连接"
        }()

        return HStack(spacing: 10) {
            Image(systemName: isConnected ? "checkmark.circle.fill" : "drop.fill")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(isConnected ? Color.green : (excluded ? Color.primary.opacity(0.58) : app.palette.primary))
                .frame(width: 34, height: 34)
                .background(
                    Circle().fill(
                        (isConnected ? Color.green : app.palette.primary).opacity(isConnected ? 0.14 : 0.09)
                    )
                )

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(.appInk)
                    .lineLimit(1)
                Text(meta)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 4)

            Text(actionTitle)
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundStyle(isConnected ? Color.green : (excluded ? Color.primary.opacity(0.58) : app.palette.primary))
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(
                    Capsule(style: .continuous)
                        .fill((isConnected ? Color.green : app.palette.primary).opacity(0.10))
                )
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 9)
        .opacity(excluded ? 0.55 : 1)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 20, interactive: true)
    }

    // MARK: - 开关水

    @ViewBuilder
    private var controlSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            if water.ownActiveSession {
                Button {
                    Haptics.light()
                    Task { await water.closeHotWater() }
                } label: {
                    HStack(spacing: 7) {
                        if water.action == .close {
                            ProgressView()
                                .controlSize(.small)
                                .tint(.white)
                        }
                        Text(water.action == .close ? "正在关水…" : "关热水")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(FillButtonStyle(color: Color(hex: "#D93F4C"), foreground: .white))
                .disabled(!water.canClose)
                .opacity(water.canClose ? 1 : 0.55)
            } else if water.bleConnected, water.meter != nil {
                Button {
                    Haptics.selection()
                    confirmOpen = true
                } label: {
                    HStack(spacing: 7) {
                        if water.action == .open {
                            ProgressView()
                                .controlSize(.small)
                                .tint(app.palette.onPrimary)
                        }
                        Text(water.action == .open ? "正在开热水…" : "开热水")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(FillButtonStyle(color: app.palette.primary, foreground: app.palette.onPrimary))
                .disabled(!water.canOpen)
                .opacity(water.canOpen ? 1 : 0.55)
            } else {
                Text("请先连接并刷新水表状态")
                    .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 11)
                    .glassSurface(radius: 20)
            }

            if water.canRetrySettle {
                Button {
                    Haptics.light()
                    Task { await water.retrySettlement() }
                } label: {
                    HStack(spacing: 7) {
                        if water.action == .settle { ProgressView().controlSize(.small) }
                        Text(water.action == .settle ? "正在补结算…" : "补完成用水结算")
                    }
                    .font(.system(size: 12.5, weight: .bold, design: .rounded))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                }
                .buttonStyle(.glass)
                .disabled(water.busy)
            }

            if confirmOpen {
                VStack(alignment: .leading, spacing: 9) {
                    Text("确认现在开阀？")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundStyle(Color(hex: "#C93442"))
                    Text("开热水会预授权约 ¥5.00，并按实际用水计费。请确认人在宿舍、花洒准备使用后再开阀；离开前务必点“关热水”。")
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(.secondary)
                        .lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)
                    HStack(spacing: 8) {
                        Button("取消") {
                            confirmOpen = false
                        }
                        .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                        .foregroundStyle(.appInk)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .buttonStyle(.glass)
                        .disabled(water.busy)

                        Button {
                            Haptics.light()
                            confirmOpen = false
                            Task { await water.openHotWater() }
                        } label: {
                            HStack(spacing: 6) {
                                if water.action == .open {
                                    ProgressView()
                                        .controlSize(.small)
                                        .tint(.white)
                                }
                                Text(water.action == .open ? "正在开阀…" : "确认开阀")
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(FillButtonStyle(color: Color(hex: "#D93F4C"), foreground: .white))
                        .disabled(water.busy)
                    }
                }
                .padding(13)
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassSurface(radius: 20, tint: Color.red.opacity(0.06))
            }

            Text(water.controlHint)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.secondary)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 2)
        }
    }

    // MARK: - 小部件

    private func stepHeader(_ number: String, _ title: String) -> some View {
        HStack(spacing: 7) {
            Text(number)
                .font(.system(size: 10.5, weight: .bold, design: .rounded))
                .foregroundStyle(app.palette.primary)
                .frame(width: 21, height: 21)
                .background(Circle().fill(app.palette.primary.opacity(0.12)))
            Text(title)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(.appInk)
        }
    }

    private func fieldLabel(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(.secondary)
            .padding(.bottom, -5)
    }

    private func inputShell<Content: View>(
        symbol: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        HStack(spacing: 9) {
            Image(systemName: symbol)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.secondary)
                .frame(width: 17)
            content()
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.appInk)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 12)
        .frame(height: 44)
        .background(
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .fill(Color.primary.opacity(0.045))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.075), lineWidth: 1)
        )
    }

    private var warningText: some View {
        Text("真实设备控制：开热水会先创建预扣订单并产生水费，关热水直接走蓝牙关阀。请保持手机解锁、蓝牙开启并靠近水表；若开阀或结算结果异常，先不要再开阀，需要时用官方 App 或水表按钮关闭，并以官方账单为准。")
            .font(.system(size: 10.5, weight: .medium))
            .foregroundStyle(.tertiary)
            .lineSpacing(2.5)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 2)
    }
}
