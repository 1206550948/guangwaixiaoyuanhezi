import Foundation
import SwiftUI

struct CampusView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.openURL) private var openURL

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
                .foregroundStyle(.primary)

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
                    .foregroundStyle(.primary)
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
                        .foregroundStyle(.primary)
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

    // MARK: - 今日空档

    private func freeGapCard(now: Date) -> some View {
        let gap = model.nextFreeGap(from: now)
        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("今日空档", systemImage: "hourglass")
                    .font(.system(size: 15.5, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
                Spacer()
                Text("按课表估算")
                    .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                    .foregroundStyle(.secondary)
            }

            if model.currentSnapshot == nil {
                Text("同步课表后显示")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
                Text("没有课表数据时，不会凭空猜测你的空档。")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
            } else if let gap {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("\(DateSupport.time(gap.start))–\(DateSupport.time(gap.end))")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(.primary)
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
                    .foregroundStyle(.primary)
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
                    .foregroundStyle(.primary)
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
                .foregroundStyle(.primary)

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
                        .foregroundStyle(.primary)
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
