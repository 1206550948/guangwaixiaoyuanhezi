import Foundation
import SwiftUI

struct CampusView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.openURL) private var openURL
    @State private var electricityRoomDraft = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                ScreenHeading(
                    eyebrow: "CAMPUS · 校园",
                    title: "校园",
                    subtitle: "今天在学校，顺手一点。"
                )

                mapCard
                identitySection
                hotWaterCard
                electricityCard

                TimelineView(.periodic(from: .now, by: 60)) { context in
                    freeGapCard(now: context.date)
                }

                quickTools
                linksSection
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 132)
        }
        .scrollIndicators(.hidden)
    }

    // MARK: - 地图（置顶）

    private var mapCard: some View {
        Button {
            Haptics.selection()
            model.sheet = .map
        } label: {
            ZStack(alignment: .bottomLeading) {
                Image("CampusMap")
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 152)
                    .clipped()

                LinearGradient(
                    colors: [Color.black.opacity(0.02), Color.black.opacity(0.68)],
                    startPoint: .center,
                    endPoint: .bottom
                )

                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("空港校区")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        Text("离线地图 · 随时查看")
                            .font(.system(size: 11.5, weight: .medium))
                            .foregroundStyle(.white.opacity(0.86))
                    }
                    Spacer()
                    Image(systemName: "map.fill")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 38, height: 38)
                        .background(Circle().fill(Color.white.opacity(0.16)))
                }
                .padding(16)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 152)
            .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.28), lineWidth: 1)
            )
        }
        .buttonStyle(PressableStyle())
        .shadow(color: Color.black.opacity(0.14), radius: 16, x: 0, y: 8)
        .accessibilityLabel("打开空港校区离线地图")
    }

    // MARK: - 取件身份码（拼多多 / 淘宝）

    private var identitySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("取件身份码")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(.appInk)

            HStack(spacing: 14) {
                identityButton(
                    title: "拼多多",
                    subtitle: "取件身份码",
                    symbol: "shippingbox.fill",
                    tint: Color(hex: "#EF5A45")
                ) {
                    Haptics.selection()
                    CampusLinks.openPdd()
                }

                identityButton(
                    title: "淘宝",
                    subtitle: "取件身份码",
                    symbol: "bag.fill",
                    tint: Color(hex: "#F58A2E")
                ) {
                    Haptics.selection()
                    CampusLinks.openTaobao()
                }
            }
        }
    }

    private func identityButton(
        title: String,
        subtitle: String,
        symbol: String,
        tint: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Image(systemName: symbol)
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundStyle(tint)
                        .frame(width: 42, height: 42)
                        .background(Circle().fill(tint.opacity(0.12)))
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.tertiary)
                }

                Spacer(minLength: 10)

                Text(title)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(.appInk)
                Text(subtitle)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
                    .padding(.top, 2)
            }
            .padding(15)
            .frame(maxWidth: .infinity, minHeight: 128, alignment: .topLeading)
            .contentShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        }
        .buttonStyle(PressableStyle())
        .glassSurface(radius: 26, tint: tint.opacity(0.05))
        .accessibilityLabel("打开\(title)\(subtitle)")
    }

    // MARK: - 热水洗澡

    private var hotWaterCard: some View {
        Button {
            Haptics.selection()
            model.sheet = .hotWater
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "shower.fill")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(Color(hex: "#1AA6B7"))
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(Color(hex: "#1AA6B7").opacity(0.13)))

                VStack(alignment: .leading, spacing: 2) {
                    Text("热水洗澡")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundStyle(.appInk)
                    Text("连接趣智蓝牙水表 · 开关水与余额")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 4)

                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(RoundedRectangle(cornerRadius: 25, style: .continuous))
        }
        .buttonStyle(PressableStyle())
        .glassSurface(radius: 25, tint: Color(hex: "#1AA6B7").opacity(0.055))
        .accessibilityLabel("打开热水洗澡，连接趣智蓝牙水表")
    }

    // MARK: - 宿舍电费（统一缴费中心）

    private var electricityCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: "bolt.fill")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Color(hex: "#F5A623"))
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(Color(hex: "#F5A623").opacity(0.14)))

                VStack(alignment: .leading, spacing: 2) {
                    Text("宿舍电费")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundStyle(.appInk)
                    Text("实时余额 · 来自学校统一缴费中心，以官方账单为准")
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 4)
            }

            if model.electricityNeedsLogin {
                Text("登录教务后即可查询：用同一学号和密码向缴费中心换取查询凭据，密码只保留在本次运行的内存里，不写入手机。")
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)

                Button {
                    Haptics.selection()
                    model.sheet = .login
                } label: {
                    Text(model.isAuthenticated ? "重新登录教务账号" : "登录教务系统")
                        .font(.system(size: 13.5, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 10)
                        .background(Capsule(style: .continuous).fill(model.palette.primary))
                }
                .buttonStyle(PressableStyle())
            } else {
                electricitySearchRow
                electricityPickerRow

                if model.electricityLoading {
                    HStack(spacing: 8) {
                        ProgressView()
                            .controlSize(.small)
                        Text("正在查找电表并读取余额…")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                }

                if let error = model.electricityError, !error.isEmpty {
                    Text(error)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Color(hex: "#E5533D"))
                        .fixedSize(horizontal: false, vertical: true)
                }

                if !model.electricityMatches.isEmpty {
                    Text("找到 \(model.electricityMatches.count) 个可能的电表，点选你的房间：")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)

                    VStack(spacing: 0) {
                        ForEach(Array(model.electricityMatches.enumerated()), id: \.element) { index, meter in
                            Button {
                                Haptics.selection()
                                Task { await model.selectElectricityMeter(meter) }
                            } label: {
                                HStack(spacing: 10) {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(meter.name)
                                            .font(.system(size: 13.5, weight: .semibold, design: .rounded))
                                            .foregroundStyle(.appInk)
                                        Text(meter.path)
                                            .font(.system(size: 10.5, weight: .medium))
                                            .foregroundStyle(.secondary)
                                            .lineLimit(1)
                                    }
                                    Spacer(minLength: 6)
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundStyle(.tertiary)
                                }
                                .padding(.vertical, 9)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)

                            if index < model.electricityMatches.count - 1 {
                                Divider().overlay(Color.primary.opacity(0.07))
                            }
                        }
                    }
                }

                if let balance = model.electricityBalance {
                    electricityBalanceBox(balance)
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 30, tint: Color(hex: "#F5A623").opacity(0.05))
        .onAppear {
            if electricityRoomDraft.isEmpty {
                electricityRoomDraft = model.electricityQuery.isEmpty ? model.electricityRoom : model.electricityQuery
            }
        }
    }

    private var electricityPickerSubtitle: String {
        if let meter = model.electricityBalance?.meter {
            return meter.path
        }
        if !model.electricityRoom.isEmpty {
            return "上次查询：\(model.electricityRoom)"
        }
        return "按校区 / 楼栋 / 房间逐级挑选，不用记房间号"
    }

    private var electricityPickerRow: some View {
        Button {
            Haptics.selection()
            model.sheet = .electricityPicker
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "list.bullet.indent")
                    .font(.system(size: 12.5, weight: .bold))
                    .foregroundStyle(model.palette.primary)
                    .frame(width: 30, height: 30)
                    .background(Circle().fill(model.palette.primary.opacity(0.11)))

                VStack(alignment: .leading, spacing: 2) {
                    Text("选择电表")
                        .font(.system(size: 13.5, weight: .bold, design: .rounded))
                        .foregroundStyle(.appInk)
                    Text(electricityPickerSubtitle)
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }

                Spacer(minLength: 4)

                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 11)
            .padding(.vertical, 9)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(model.palette.primary.opacity(0.055))
            )
            .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel("选择电表")
    }

    private var electricitySearchRow: some View {
        HStack(spacing: 8) {
            TextField("宿舍房间号，如 1号宿舍楼101", text: $electricityRoomDraft)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(.appInk)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .onSubmit {
                    Task { await model.queryElectricity(electricityRoomDraft) }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 11)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color.primary.opacity(0.055))
                )

            Button {
                Haptics.selection()
                Task { await model.queryElectricity(electricityRoomDraft) }
            } label: {
                Text(model.electricityLoading ? "查询中…" : "查询")
                    .font(.system(size: 13.5, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 11)
                    .background(Capsule(style: .continuous).fill(model.palette.primary.opacity(model.electricityLoading ? 0.55 : 1)))
            }
            .buttonStyle(PressableStyle())
            .disabled(model.electricityLoading)
        }
    }

    private func electricityBalanceBox(_ balance: ElectricityBalance) -> some View {
        let negative = balance.balance < 0
        let accent: Color = negative ? Color(hex: "#E5533D") : model.palette.primary
        return VStack(alignment: .leading, spacing: 7) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("¥ \(String(format: "%.2f", balance.balance))")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(accent)
                Text("元 · 当前余额")
                    .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                    .foregroundStyle(.secondary)
                Spacer(minLength: 4)
            }

            Text("\(balance.meter.name) · \(balance.meter.path)")
                .font(.system(size: 11.5, weight: .medium))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            if !balance.time.isEmpty {
                Text("读表时间 \(balance.time)")
                    .font(.system(size: 10.5, weight: .medium))
                    .monospacedDigit()
                    .foregroundStyle(.tertiary)
            }

            if negative {
                Text("余额已为负，请尽快通过官方渠道充值。")
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(Color(hex: "#E5533D"))
            }

            HStack(spacing: 8) {
                Button {
                    Haptics.selection()
                    Task { await model.refreshElectricityBalance() }
                } label: {
                    Text("刷新余额")
                        .font(.system(size: 12.5, weight: .bold, design: .rounded))
                        .foregroundStyle(model.palette.primary)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Capsule(style: .continuous).fill(model.palette.primary.opacity(0.13)))
                }
                .buttonStyle(PressableStyle())

                Button {
                    Haptics.selection()
                    model.clearElectricityResult()
                } label: {
                    Text("换个房间")
                        .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Capsule(style: .continuous).fill(Color.primary.opacity(0.06)))
                }
                .buttonStyle(PressableStyle())
            }
            .padding(.top, 4)

            Text("查询只读，不会充值或下单；房间号会保存在本机方便下次直接查询。")
                .font(.system(size: 10.5, weight: .medium))
                .foregroundStyle(.tertiary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(accent.opacity(0.075))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(accent.opacity(0.28), lineWidth: 1)
        )
    }

    // MARK: - 今日空档

    private func freeGapCard(now: Date) -> some View {
        let gap = model.nextFreeGap(from: now)
        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("今日空档", systemImage: "hourglass")
                    .font(.system(size: 15.5, weight: .bold, design: .rounded))
                    .foregroundStyle(.appInk)
                Spacer()
                Text("按课表估算")
                    .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                    .foregroundStyle(.secondary)
            }

            if model.currentSnapshot == nil {
                Text("同步课表后显示")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(.appInk)
                Text("没有课表数据时，不会凭空猜测你的空档。")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
            } else if let gap {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("\(DateSupport.time(gap.start))–\(DateSupport.time(gap.end))")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(.appInk)
                    Spacer(minLength: 6)
                    Text(DateSupport.durationText(gap.end.timeIntervalSince(gap.start)))
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(model.palette.primary)
                        .lineLimit(1)
                }
                Text("按课表估算，至少 45 分钟的空档；临时安排、吃饭和通勤没有计入。")
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text("今天没有更长的空档")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(.appInk)
                Text("课程之间的零碎时间不足 45 分钟。")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 30, tint: model.palette.secondary.opacity(0.05))
    }

    // MARK: - 小工具

    private var quickTools: some View {
        GlassEffectContainer(spacing: 14) {
            HStack(spacing: 14) {
                quickTool(
                    title: "提醒中心",
                    value: "\(model.reminders.count) 条",
                    symbol: "bell.badge.fill",
                    tint: model.palette.primary
                ) {
                    Haptics.selection()
                    model.sheet = .reminders
                }

                quickTool(
                    title: "今日单词",
                    value: "\(model.todayWordStats.correct)/\(model.todayWordStats.total)",
                    symbol: "character.book.closed.fill",
                    tint: model.palette.secondary
                ) {
                    Haptics.selection()
                    model.selectedTab = .study
                }
            }
        }
    }

    private func quickTool(
        title: String,
        value: String,
        symbol: String,
        tint: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 9) {
                Image(systemName: symbol)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(tint)
                    .frame(width: 38, height: 38)
                    .background(Circle().fill(tint.opacity(0.12)))

                Text(title)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(.secondary)

                Text(value)
                    .font(.system(size: 21, weight: .bold, design: .rounded))
                    .foregroundStyle(.appInk)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .padding(15)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        }
        .buttonStyle(PressableStyle())
        .glassSurface(radius: 26, tint: tint.opacity(0.04))
    }

    // MARK: - 常用入口

    private var linksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("常用入口")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(.appInk)

            GlassCard(radius: 26, padding: 6) {
                VStack(spacing: 0) {
                    linkRow(
                        title: "教务系统",
                        subtitle: "jwxt.gxufl.com",
                        symbol: "graduationcap.fill",
                        tint: model.palette.primary
                    ) {
                        openURL(CampusLinks.jwxtWeb)
                    }

                    Divider()
                        .overlay(Color.primary.opacity(0.07))
                        .padding(.leading, 52)

                    linkRow(
                        title: "学校官网",
                        subtitle: "www.gxufl.edu.cn",
                        symbol: "globe.asia.australia.fill",
                        tint: model.palette.secondary
                    ) {
                        openURL(CampusLinks.schoolWeb)
                    }
                }
            }
        }
    }

    private func linkRow(
        title: String,
        subtitle: String,
        symbol: String,
        tint: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: symbol)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(tint)
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(tint.opacity(0.11)))

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(.appInk)
                    Text(subtitle)
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: "arrow.up.right")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}


// MARK: - 选择电表（校区 → 楼栋 / 园区 → 房间 → 电表）

/// 电费「选择电表」弹窗：与统一缴费中心同级的电表树，可逐级点选，也可在当前层按关键词筛选。
struct ElectricityPickerSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var stack: [ElectricityNode] = []
    @State private var keyword = ""

    private var currentNodes: [ElectricityNode] {
        stack.last?.children ?? model.electricityTree
    }

    private var filteredNodes: [ElectricityNode] {
        ElectricityService.filter(currentNodes, keyword: keyword)
    }

    private var breadcrumb: String {
        stack.map(\.name).filter { !$0.isEmpty }.joined(separator: " / ")
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(eyebrow: "ELECTRICITY · 电费", title: "请选择电表")
                .padding(.horizontal, 20)
                .padding(.top, 18)
                .padding(.bottom, 10)

            searchField
                .padding(.horizontal, 20)
                .padding(.bottom, 8)

            if !stack.isEmpty {
                breadcrumbRow
                    .padding(.horizontal, 20)
                    .padding(.bottom, 8)
            }

            Divider().overlay(Color.primary.opacity(0.07))

            content
        }
        .task {
            await model.loadElectricityTree()
        }
    }

    // MARK: - 搜索与路径

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(.secondary)

            TextField("输入房间号或楼栋筛选，如 328", text: $keyword)
                .font(.system(size: 13.5, weight: .semibold, design: .rounded))
                .foregroundStyle(.appInk)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)

            if !keyword.isEmpty {
                Button {
                    keyword = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(.tertiary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("清除筛选")
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.primary.opacity(0.055))
        )
    }

    private var breadcrumbRow: some View {
        HStack(spacing: 8) {
            Button {
                Haptics.selection()
                keyword = ""
                withAnimation(.spring(response: 0.30, dampingFraction: 0.88)) {
                    if !stack.isEmpty { stack.removeLast() }
                }
            } label: {
                HStack(spacing: 3) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 10.5, weight: .bold))
                    Text("上一级")
                        .font(.system(size: 12.5, weight: .bold, design: .rounded))
                }
                .foregroundStyle(model.palette.primary)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Capsule(style: .continuous).fill(model.palette.primary.opacity(0.12)))
                .contentShape(Capsule(style: .continuous))
            }
            .buttonStyle(PressableStyle())

            Text(breadcrumb)
                .font(.system(size: 11.5, weight: .semibold))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .truncationMode(.head)

            Spacer(minLength: 0)
        }
    }

    // MARK: - 列表

    @ViewBuilder
    private var content: some View {
        if model.electricityTreeLoading && model.electricityTree.isEmpty {
            VStack(spacing: 10) {
                ProgressView()
                    .controlSize(.regular)
                Text("正在加载校区与楼栋…")
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if model.electricityTree.isEmpty {
            VStack(spacing: 12) {
                Image(systemName: "bolt.slash")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(.tertiary)
                Text(model.electricityTreeError ?? "暂时没有读到电表列表")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)
                Button {
                    Haptics.selection()
                    Task { await model.loadElectricityTree(force: true) }
                } label: {
                    Text("重新加载")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 9)
                        .background(Capsule(style: .continuous).fill(model.palette.primary))
                }
                .buttonStyle(PressableStyle())
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ScrollView {
                LazyVStack(spacing: 7) {
                    if filteredNodes.isEmpty {
                        VStack(spacing: 6) {
                            Text("「\(keyword.trimmingCharacters(in: .whitespacesAndNewlines))」在当前目录没有找到")
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundStyle(.appInk)
                            Text("点左上角「上一级」返回，或换个关键词试试")
                                .font(.system(size: 11.5, weight: .medium))
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 34)
                    } else {
                        ForEach(filteredNodes) { node in
                            nodeRow(node)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 34)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
        }
    }

    private func nodeRow(_ node: ElectricityNode) -> some View {
        let isMeter = node.meter != nil
        let tint: Color = isMeter ? Color(hex: "#F5A623") : model.palette.primary

        return Button {
            Haptics.selection()
            if let meter = node.meter {
                dismiss()
                Task { await model.selectElectricityMeter(meter) }
            } else {
                let term = keyword
                let keepKeyword = !ElectricityService.filter(node.children, keyword: term).isEmpty
                if !keepKeyword { keyword = "" }
                withAnimation(.spring(response: 0.32, dampingFraction: 0.88)) {
                    stack.append(node)
                }
            }
        } label: {
            HStack(spacing: 10) {
                Image(systemName: isMeter ? "bolt.fill" : "folder.fill")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(tint)
                    .frame(width: 30, height: 30)
                    .background(Circle().fill(tint.opacity(0.13)))

                VStack(alignment: .leading, spacing: 2) {
                    Text(node.title)
                        .font(.system(size: 14.5, weight: .semibold, design: .rounded))
                        .foregroundStyle(.appInk)
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)

                    if let meter = node.meter {
                        Text(meter.path)
                            .font(.system(size: 10.5, weight: .medium))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .truncationMode(.middle)
                    } else {
                        Text("\(ElectricityService.countMeters(node)) 个电表")
                            .font(.system(size: 10.5, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer(minLength: 6)

                if isMeter {
                    Text("查询")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(tint)
                } else {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.tertiary)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(tint.opacity(isMeter ? 0.075 : 0.05))
            )
            .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(PressableStyle())
    }
}
