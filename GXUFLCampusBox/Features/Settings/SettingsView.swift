import Foundation
import SwiftUI

struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @State private var confirmLogout = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                ScreenHeading(
                    eyebrow: "SETTINGS · 我的",
                    title: "设置",
                    subtitle: "让这个盒子更像你。"
                )

                profileCard

                appearanceSection

                VStack(alignment: .leading, spacing: 12) {
                    sectionTitle("体验")
                    preferencesCard
                }

                academicSection
                aboutCard
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 132)
        }
        .scrollIndicators(.hidden)
        .confirmationDialog(
            "退出教务登录？",
            isPresented: $confirmLogout,
            titleVisibility: .visible
        ) {
            Button("退出并清除教务缓存", role: .destructive) {
                Haptics.success()
                model.logout()
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("会清除本机的课表、考试、成绩缓存与学校 Cookie；备忘录和外观不会受影响。")
        }
    }

    // MARK: - 资料

    private var profileCard: some View {
        Button {
            Haptics.selection()
            model.sheet = .login
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [model.palette.primary, model.palette.secondary],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    Text(String(model.displayName.prefix(1)))
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                }
                .frame(width: 58, height: 58)

                VStack(alignment: .leading, spacing: 3) {
                    Text(model.displayName)
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundStyle(.appInk)

                    if let profile = model.profile {
                        Text([profile.className, profile.major].filter { !$0.isEmpty }.joined(separator: " · "))
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    } else {
                        Text(model.isAuthenticated ? "已登录教务，等待同步资料" : "还没有登录教务")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.secondary)
                    }

                    Text(model.isAuthenticated ? "点击可重新登录教务系统" : "点击登录教务系统")
                        .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                        .foregroundStyle(model.palette.primary)
                        .padding(.top, 1)
                }

                Spacer(minLength: 6)

                VStack(alignment: .trailing, spacing: 6) {
                    if let profile = model.profile, !profile.id.isEmpty {
                        Text(maskStudentID(profile.id))
                            .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                            .background(Capsule(style: .continuous).fill(Color.primary.opacity(0.06)))
                    }
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.tertiary)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        }
        .buttonStyle(PressableStyle())
        .glassSurface(radius: 28, tint: model.palette.primary.opacity(0.06), interactive: true)
        .accessibilityLabel(model.isAuthenticated ? "重新登录教务系统" : "登录教务系统")
    }

    private var termBinding: Binding<TermKey> {
        Binding(
            get: { model.selectedTerm },
            set: { value in
                Task { await model.selectTerm(value) }
            }
        )
    }

    // MARK: - 外观

    private var appearanceSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("外观")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(.appInk)
                Spacer()
                Text(model.palette.subtitle)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
            }

            GlassCard(radius: 30, padding: 14) {
                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 4),
                    spacing: 4
                ) {
                    ForEach(AppPalette.allCases) { palette in
                        let isSelected = model.palette == palette
                        Button {
                            Haptics.selection()
                            withAnimation(.spring(response: 0.36, dampingFraction: 0.84)) {
                                model.setPalette(palette)
                            }
                        } label: {
                            VStack(spacing: 8) {
                                ZStack {
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                colors: [palette.primary, palette.secondary, palette.highlight],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .frame(width: 38, height: 38)

                                    if isSelected {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 11, weight: .bold))
                                            .foregroundStyle(.white)
                                            .frame(width: 20, height: 20)
                                            .background(Circle().fill(Color.black.opacity(0.24)))
                                    } else if let symbol = palette.motifSymbol {
                                        Image(systemName: symbol)
                                            .font(.system(size: 12, weight: .bold))
                                            .foregroundStyle(.white.opacity(0.92))
                                            .shadow(color: Color.black.opacity(0.18), radius: 1, y: 1)
                                    }
                                }

                                Text(palette.name)
                                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                                    .foregroundStyle(.appInk)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.8)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(isSelected ? model.palette.primary.opacity(0.10) : Color.clear)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .strokeBorder(
                                        isSelected ? model.palette.primary.opacity(0.35) : Color.clear,
                                        lineWidth: 1
                                    )
                            )
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(isSelected ? .isSelected : [])
                        .accessibilityLabel("\(palette.name)，\(palette.subtitle)")
                    }
                }
            }

            GlassSegmentedPicker(
                options: AppearanceMode.allCases,
                selection: Binding(
                    get: { model.appearance },
                    set: { model.setAppearance($0) }
                ),
                tint: model.palette.primary,
                title: { $0.title }
            )

            fontToneCard
            transparencyCard
        }
    }

    // MARK: - 字体颜色与界面透明度

    private var fontToneCard: some View {
        GlassCard(radius: 30, padding: 14) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("字体颜色")
                        .font(.system(size: 14.5, weight: .bold, design: .rounded))
                        .foregroundStyle(.appInk)
                    Spacer()
                    Text(model.textTone.name)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 4) {
                    ForEach(TextTone.allCases) { tone in
                        let selected = model.textTone == tone
                        Button {
                            Haptics.selection()
                            withAnimation(.spring(response: 0.32, dampingFraction: 0.84)) {
                                model.setTextTone(tone)
                            }
                        } label: {
                            VStack(spacing: 5) {
                                ZStack {
                                    Circle()
                                        .fill(tone.swatch(palette: model.palette))
                                        .frame(width: 32, height: 32)
                                    Text("文")
                                        .font(.system(size: 12, weight: .bold, design: .rounded))
                                        .foregroundStyle(Color.white)
                                    if selected {
                                        Circle()
                                            .strokeBorder(model.palette.primary, lineWidth: 2.4)
                                            .frame(width: 38, height: 38)
                                    }
                                }
                                .frame(width: 38, height: 38)

                                Text(tone.name)
                                    .font(.system(size: 10.5, weight: selected ? .bold : .semibold, design: .rounded))
                                    .foregroundStyle(selected ? model.palette.primary : Color.secondary)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.75)
                            }
                            .frame(maxWidth: .infinity)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("字体颜色：\(tone.name)")
                        .accessibilityAddTraits(selected ? .isSelected : [])
                    }
                }
            }
        }
    }

    private var transparencyCard: some View {
        GlassCard(radius: 30, padding: 16) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline) {
                    Text("界面透明度")
                        .font(.system(size: 14.5, weight: .bold, design: .rounded))
                        .foregroundStyle(.appInk)
                    Spacer()
                    Text("\(Int((model.surfaceTransparency * 100).rounded()))%")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(model.palette.primary)
                }

                Slider(
                    value: Binding(
                        get: { model.surfaceTransparency },
                        set: { model.setSurfaceTransparency($0) }
                    ),
                    in: 0.3...1
                )
                .tint(model.palette.primary)
                .accessibilityLabel("界面透明度")
                .accessibilityValue("\(Int((model.surfaceTransparency * 100).rounded()))%")

                HStack {
                    Text("更实")
                    Spacer()
                    Text("更通透")
                }
                .font(.system(size: 10.5, weight: .semibold))
                .foregroundStyle(.tertiary)

                Text("100% 保持现在的纯液态玻璃效果；调低后卡片更实、背景光斑与点缀图案变淡，文字更清楚。标签栏与弹层卡片会一起变化。")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: - 体验

    private var preferencesCard: some View {
        GlassCard(radius: 30, padding: 16) {
            VStack(spacing: 0) {
                toggleRow(
                    symbol: "iphone.radiowaves.left.and.right",
                    title: "长按与触感",
                    subtitle: "长按展开和关键操作时调用 Taptic Engine",
                    isOn: Binding(
                        get: { model.hapticsEnabled },
                        set: { model.setHapticsEnabled($0) }
                    ),
                    tint: model.palette.primary
                )

                Divider()
                    .overlay(Color.primary.opacity(0.07))
                    .padding(.vertical, 10)

                toggleRow(
                    symbol: "bell.badge.fill",
                    title: "系统通知",
                    subtitle: "为备忘录提醒与每日晨间简报发送本机通知",
                    isOn: Binding(
                        get: { model.notificationsEnabled },
                        set: { value in
                            Task { await model.setNotificationsEnabled(value) }
                        }
                    ),
                    tint: model.palette.primary
                )

                Divider()
                    .overlay(Color.primary.opacity(0.07))
                    .padding(.vertical, 10)

                toggleRow(
                    symbol: "sunrise.fill",
                    title: "每日晨间简报",
                    subtitle: "早晨推送天气和今日课程；没课的日子附一句不重复的鼓励语",
                    isOn: Binding(
                        get: { model.morningBriefEnabled },
                        set: { value in
                            Task { await model.setMorningBriefEnabled(value) }
                        }
                    ),
                    tint: model.palette.primary,
                    enabled: model.notificationsEnabled
                )

                if model.morningBriefEnabled {
                    morningTimeRow
                        .disabled(!model.notificationsEnabled)
                        .opacity(model.notificationsEnabled ? 1 : 0.45)
                }

                Divider()
                    .overlay(Color.primary.opacity(0.07))
                    .padding(.vertical, 10)

                toggleRow(
                    symbol: "alarm.fill",
                    title: "第一节课提醒",
                    subtitle: "每天第一节课前 30 分钟推送课程、时间与教室",
                    isOn: Binding(
                        get: { model.firstClassReminderEnabled },
                        set: { value in
                            Task { await model.setFirstClassReminderEnabled(value) }
                        }
                    ),
                    tint: model.palette.primary,
                    enabled: model.notificationsEnabled
                )
            }
        }
    }

    private var morningTimeRow: some View {
        HStack(spacing: 12) {
            Image(systemName: "clock.fill")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(model.palette.primary)
                .frame(width: 38, height: 38)
                .background(Circle().fill(model.palette.primary.opacity(0.11)))

            VStack(alignment: .leading, spacing: 2) {
                Text("简报时间")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(.appInk)
                Text("按未来 7 天预报和当前周课表提前排好本机通知")
                    .font(.system(size: 10.5, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 8)

            DatePicker(
                "简报时间",
                selection: morningTimeBinding,
                displayedComponents: .hourAndMinute
            )
            .labelsHidden()
            .datePickerStyle(.compact)
            .tint(model.palette.primary)
        }
        .padding(.top, 10)
    }

    private var morningTimeBinding: Binding<Date> {
        Binding(
            get: {
                let calendar = DateSupport.calendar
                let comps = DateComponents(
                    hour: model.morningBriefMinutes / 60,
                    minute: model.morningBriefMinutes % 60
                )
                return calendar.date(from: comps) ?? Date()
            },
            set: { newValue in
                let comps = DateSupport.calendar.dateComponents([.hour, .minute], from: newValue)
                let minutes = (comps.hour ?? 7) * 60 + (comps.minute ?? 0)
                Task { await model.setMorningBriefMinutes(minutes) }
            }
        )
    }

    private func toggleRow(
        symbol: String,
        title: String,
        subtitle: String,
        isOn: Binding<Bool>,
        tint: Color,
        enabled: Bool = true
    ) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 38, height: 38)
                .background(Circle().fill(tint.opacity(0.11)))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(.appInk)
                Text(subtitle)
                    .font(.system(size: 10.5, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 8)

            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(tint)
                .disabled(!enabled)
                .accessibilityLabel(title)
        }
        .opacity(enabled ? 1 : 0.45)
    }

    // MARK: - 教务

    private var academicSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("教务与学期")

            GlassCard(radius: 30, padding: 16) {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 12) {
                        Image(systemName: model.isAuthenticated ? "checkmark.shield.fill" : "person.badge.key.fill")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(model.isAuthenticated ? model.palette.secondary : model.palette.primary)
                            .frame(width: 42, height: 42)
                            .background(
                                Circle().fill(
                                    (model.isAuthenticated ? model.palette.secondary : model.palette.primary)
                                        .opacity(0.12)
                                )
                            )

                        VStack(alignment: .leading, spacing: 2) {
                            Text(model.isAuthenticated ? "已连接教务系统" : "尚未登录教务")
                                .font(.system(size: 14.5, weight: .bold, design: .rounded))
                                .foregroundStyle(.appInk)
                            Text(model.selectedTerm.label)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(.secondary)
                        }

                        Spacer(minLength: 6)

                        InfoChip(
                            symbol: model.isAuthenticated ? "checkmark.circle.fill" : "lock.fill",
                            text: model.isAuthenticated ? "已登录" : "未登录",
                            tint: model.isAuthenticated ? model.palette.secondary : nil
                        )
                    }

                    Divider()
                        .overlay(Color.primary.opacity(0.07))

                    VStack(alignment: .leading, spacing: 10) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("当前学期")
                                .font(.system(size: 13.5, weight: .semibold, design: .rounded))
                                .foregroundStyle(.appInk)
                            Text("切换秋季 / 春季学期，课表、考试与成绩同步切换")
                                .font(.system(size: 10.5, weight: .medium))
                                .foregroundStyle(.secondary)
                        }

                        GlassSegmentedPicker(
                            options: model.termOptions,
                            selection: termBinding,
                            tint: model.palette.primary,
                            title: { $0.shortName }
                        )
                    }

                    Divider()
                        .overlay(Color.primary.opacity(0.07))

                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("第 1 周周一")
                                .font(.system(size: 13.5, weight: .semibold, design: .rounded))
                                .foregroundStyle(.appInk)
                            Text("用于计算当前周次和今日空档")
                                .font(.system(size: 10.5, weight: .medium))
                                .foregroundStyle(.secondary)
                        }

                        Spacer(minLength: 8)

                        DatePicker(
                            "第 1 周周一",
                            selection: Binding(
                                get: { model.selectedStartDate },
                                set: { model.selectedStartDate = $0 }
                            ),
                            displayedComponents: .date
                        )
                        .labelsHidden()
                        .datePickerStyle(.compact)
                    }

                    Divider()
                        .overlay(Color.primary.opacity(0.07))

                    HStack(spacing: 12) {
                        if model.isAuthenticated {
                            Button {
                                Task { await model.refreshTimetable() }
                            } label: {
                                Label(
                                    model.isSyncing ? "同步中…" : "同步课表与考试",
                                    systemImage: "arrow.triangle.2.circlepath"
                                )
                            }
                            .buttonStyle(FillButtonStyle(color: model.palette.primary, foreground: model.palette.onPrimary))
                            .disabled(model.isSyncing)

                            Button("重新登录") {
                                Haptics.selection()
                                model.sheet = .login
                            }
                            .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                            .foregroundStyle(model.palette.primary)
                            .buttonStyle(.plain)
                        } else {
                            Button {
                                Haptics.selection()
                                model.sheet = .login
                            } label: {
                                Label("登录教务", systemImage: "person.badge.key.fill")
                            }
                            .buttonStyle(FillButtonStyle(color: model.palette.primary, foreground: model.palette.onPrimary))
                        }
                    }

                    if let error = model.syncError {
                        Text(error)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(Color.orange)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    if model.isAuthenticated {
                        Button(role: .destructive) {
                            confirmLogout = true
                        } label: {
                            Label("退出教务并清除本机教务缓存", systemImage: "rectangle.portrait.and.arrow.right")
                                .font(.system(size: 12, weight: .semibold, design: .rounded))
                                .foregroundStyle(Color.red)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var aboutCard: some View {
        GlassCard(radius: 26, padding: 16) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("广外校园盒子")
                        .font(.system(size: 14.5, weight: .bold, design: .rounded))
                        .foregroundStyle(.appInk)
                    Spacer()
                    Text(appVersion)
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(.secondary)
                }

                Text("原生液态玻璃版 · iOS 26+")
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(model.palette.primary)

                Text("非官方个人学习工具。课表、考试、成绩来自学校教务系统；备忘录、词库与外观只保存在本机。密码不会写入本地存储。")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.tertiary)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 18, weight: .bold, design: .rounded))
            .foregroundStyle(.appInk)
    }

    private var appVersion: String {
        let value = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
        return (value?.isEmpty == false) ? value! : "2.1.0"
    }

    private func maskStudentID(_ value: String) -> String {
        guard value.count > 6 else { return value }
        return "\(value.prefix(4))••••\(value.suffix(2))"
    }
}
