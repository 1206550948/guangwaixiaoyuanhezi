import Foundation
import SwiftUI

struct HomeView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.openURL) private var openURL
    @State private var lastLongPressAt = Date.distantPast

    private var badgeCount: Int { model.reminders.count }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header

                TimelineView(.periodic(from: .now, by: 30)) { context in
                    courseHero(now: context.date)
                }

                GlassEffectContainer(spacing: 14) {
                    HStack(alignment: .top, spacing: 14) {
                        weatherCard
                        memoCard
                    }
                }

                upcomingSection

                noticeSection
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 132)
        }
        .scrollIndicators(.hidden)
        .refreshable {
            await model.refreshWeather()
            await model.refreshNotices(force: true)
            if model.isAuthenticated {
                await model.refreshTimetable(silent: true)
                await model.refreshGrades(silent: true)
            }
        }
    }

    // MARK: - 顶部问候

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 10) {
                HStack(spacing: 8) {
                    Text("\(DateSupport.monthDay(Date())) · \(DateSupport.weekday(Date()))")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(.secondary)
                    Text("第 \(model.currentWeek) 周")
                        .font(.system(size: 10.5, weight: .bold, design: .rounded))
                        .foregroundStyle(model.palette.primary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Capsule(style: .continuous).fill(model.palette.primary.opacity(0.11)))
                }
                Spacer(minLength: 8)
                Button {
                    Haptics.selection()
                    model.sheet = .reminders
                } label: {
                    Image(systemName: "bell.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .frame(width: 40, height: 40)
                        .overlay(alignment: .topTrailing) {
                            if badgeCount > 0 {
                                Text(badgeCount > 9 ? "9+" : "\(badgeCount)")
                                    .font(.system(size: 9, weight: .bold, design: .rounded))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 4)
                                    .frame(minWidth: 17, minHeight: 17)
                                    .background(Capsule(style: .continuous).fill(Color.red))
                                    .offset(x: 2, y: -1)
                            }
                        }
                }
                .buttonStyle(.plain)
                .glassEffect(.regular.interactive(), in: .circle)
                .accessibilityLabel("提醒中心")
            }

            Text("\(model.greeting)，\(model.displayName)")
                .font(.system(size: 31, weight: .bold, design: .rounded))
                .tracking(-0.5)
                .lineLimit(1)
                .minimumScaleFactor(0.72)
                .foregroundStyle(.primary)

            Text("把今天的节奏，放轻一点。")
                .font(.system(size: 13.5, weight: .medium))
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - 主课程卡

    @ViewBuilder
    private func courseHero(now: Date) -> some View {
        if let occurrence = model.currentOrNextCourse(from: now) {
            let course = occurrence.course
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Label(
                        occurrence.isNow ? "正在上课" : "下一节课",
                        systemImage: occurrence.isNow ? "play.circle.fill" : "clock.fill"
                    )
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(model.palette.primary)

                    Spacer()

                    Text(DateSupport.dayLabel(for: occurrence.start, relativeTo: now))
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundStyle(.secondary)
                }

                Text(course.name)
                    .font(.system(size: 29, weight: .bold, design: .rounded))
                    .tracking(-0.4)
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .minimumScaleFactor(0.78)
                    .multilineTextAlignment(.leading)

                HStack(spacing: 14) {
                    Label(course.room.isEmpty ? "地点待定" : course.room, systemImage: "mappin.and.ellipse")
                    if !course.teacher.isEmpty {
                        Label(course.teacher, systemImage: "person.fill")
                    }
                }
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.secondary)
                .lineLimit(1)

                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(occurrence.isNow ? "距离下课" : "距离上课")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.secondary)
                        Text(DateSupport.countdown(to: occurrence.isNow ? occurrence.end : occurrence.start, now: now))
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(model.palette.primary)
                            .contentTransition(.numericText())
                    }
                    Spacer(minLength: 8)
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(model.timeRange(for: course))
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(.primary)
                        Text("第 \(course.startSection)–\(course.endSection) 节")
                            .font(.system(size: 10.5, weight: .semibold))
                            .foregroundStyle(.secondary)
                    }
                }

                Button {
                    Haptics.selection()
                    model.scheduleMode = .courses
                    model.selectedTab = .schedule
                } label: {
                    HStack(spacing: 6) {
                        Text("查看课表")
                        Image(systemName: "arrow.right")
                    }
                    .font(.system(size: 12.5, weight: .bold, design: .rounded))
                    .foregroundStyle(model.palette.primary)
                }
                .buttonStyle(.plain)
                .accessibilityHint("打开课表页")
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassSurface(radius: 34, tint: model.palette.primary.opacity(0.08), interactive: true)
        } else if model.courses.isEmpty {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Image(systemName: "calendar.badge.plus")
                        .font(.system(size: 25, weight: .medium))
                        .foregroundStyle(model.palette.primary)
                    Spacer()
                    Text("课表未同步")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(.secondary)
                }

                Text("把课表接进来")
                    .font(.system(size: 27, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)

                Text("登录教务后，首页会自动显示正在上的课、下一节课和考试安排。")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)

                Button {
                    Haptics.selection()
                    if model.isAuthenticated {
                        Task { await model.refreshTimetable() }
                    } else {
                        model.sheet = .login
                    }
                } label: {
                    Label(
                        model.isAuthenticated ? "同步本学期课表" : "登录教务并同步",
                        systemImage: model.isAuthenticated ? "arrow.clockwise" : "person.badge.key.fill"
                    )
                }
                .buttonStyle(FillButtonStyle(color: model.palette.primary, foreground: model.palette.onPrimary))
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassSurface(radius: 34, tint: model.palette.primary.opacity(0.06))
        } else {
            VStack(alignment: .leading, spacing: 12) {
                Image(systemName: "sparkles")
                    .font(.system(size: 25, weight: .medium))
                    .foregroundStyle(model.palette.primary)
                Text("接下来几天没有课")
                    .font(.system(size: 25, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
                Text("可以翻翻课表，看看后面的安排；也可以给自己留一段空白。")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                Button {
                    Haptics.selection()
                    model.scheduleMode = .courses
                    model.selectedTab = .schedule
                } label: {
                    Label("打开课表", systemImage: "calendar")
                }
                .buttonStyle(FillButtonStyle(color: model.palette.primary, foreground: model.palette.onPrimary))
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassSurface(radius: 34, tint: model.palette.primary.opacity(0.06))
        }
    }

    // MARK: - 天气与备忘录

    private var weatherCard: some View {
        Button {
            Haptics.selection()
            model.sheet = .weather
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Label("天气", systemImage: "cloud.sun.fill")
                        .font(.system(size: 11.5, weight: .bold, design: .rounded))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.tertiary)
                }

                Spacer(minLength: 6)

                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(model.weather.map { "\($0.temperature)°" } ?? "--°")
                            .font(.system(size: 38, weight: .bold, design: .rounded))
                            .foregroundStyle(.primary)
                            .contentTransition(.numericText())
                        Text(model.weather?.label ?? (model.weatherLoading ? "获取中…" : "天气未更新"))
                            .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                            .foregroundStyle(.primary)
                    }
                    Spacer(minLength: 4)
                    Image(systemName: model.weather?.symbol ?? "sun.max.fill")
                        .symbolRenderingMode(.hierarchical)
                        .font(.system(size: 30, weight: .medium))
                        .foregroundStyle(model.palette.primary)
                }

                Spacer(minLength: 4)

                Text(model.weather.map { "体感 \($0.apparent)° · \($0.high)°/\($0.low)°" } ?? "点开查看详情")
                    .font(.system(size: 10.5, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 166, maxHeight: 166, alignment: .topLeading)
        }
        .buttonStyle(PressableStyle())
        .glassSurface(radius: 28, tint: model.palette.primary.opacity(0.04), interactive: true)
        .accessibilityLabel("天气")
    }

    @ViewBuilder
    private var memoCard: some View {
        if let memo = model.nextMemo {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Label("备忘录", systemImage: "checklist")
                        .font(.system(size: 11.5, weight: .bold, design: .rounded))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("长按展开")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(.tertiary)
                }

                Spacer(minLength: 8)

                Text(memo.title)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .lineLimit(2)
                    .minimumScaleFactor(0.82)
                    .multilineTextAlignment(.leading)
                    .foregroundStyle(.primary)

                Spacer(minLength: 4)

                HStack(spacing: 6) {
                    Image(systemName: "clock")
                        .font(.system(size: 9.5, weight: .bold))
                    Text(DateSupport.dueText(memo.dueAt))
                        .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                }
                .foregroundStyle(memo.dueAt < Date() ? Color.red : Color.secondary)

                if model.pendingMemos.count > 1 {
                    Text("还有 \(model.pendingMemos.count - 1) 条待办")
                        .font(.system(size: 9.5, weight: .medium))
                        .foregroundStyle(.tertiary)
                        .padding(.top, 2)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 166, maxHeight: 166, alignment: .topLeading)
            .glassSurface(radius: 28, tint: model.palette.secondary.opacity(0.05), interactive: true)
            .contentShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .onTapGesture {
                guard Date().timeIntervalSince(lastLongPressAt) > 0.8 else { return }
                Haptics.selection()
                model.selectedTab = .study
            }
            .onLongPressGesture(minimumDuration: 0.48) {
                lastLongPressAt = Date()
                Haptics.soft(intensity: 0.62)
                model.sheet = .memo(memo)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("备忘录：\(memo.title)，\(DateSupport.dueText(memo.dueAt))")
            .accessibilityAddTraits(.isButton)
            .accessibilityHint("轻点进入学习页，长按查看详情")
        } else {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Label("备忘录", systemImage: "checklist")
                        .font(.system(size: 11.5, weight: .bold, design: .rounded))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.tertiary)
                }

                Spacer(minLength: 8)

                Text("今天留一点空白")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)

                Text("把想做的事记下来，首页会替你记住。")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineSpacing(2)
                    .padding(.top, 4)

                Spacer(minLength: 4)

                Text("轻点新建")
                    .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                    .foregroundStyle(model.palette.primary)
            }
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 166, maxHeight: 166, alignment: .topLeading)
            .glassSurface(radius: 28, tint: model.palette.secondary.opacity(0.05), interactive: true)
            .contentShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .onTapGesture {
                Haptics.selection()
                model.selectedTab = .study
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
            .accessibilityHint("进入学习页新建备忘录")
        }
    }

    // MARK: - 下一场考试

    private var upcomingSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("接下来")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
                Spacer()
                Button("全部提醒") {
                    Haptics.selection()
                    model.sheet = .reminders
                }
                .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                .foregroundStyle(model.palette.primary)
                .buttonStyle(.plain)
            }

            if let exam = model.nextExam, let date = model.nextExamDate {
                Button {
                    Haptics.selection()
                    model.scheduleMode = .exams
                    model.selectedTab = .schedule
                } label: {
                    HStack(spacing: 14) {
                        VStack(spacing: 2) {
                            Text(DateSupport.month(date))
                                .font(.system(size: 10.5, weight: .bold, design: .rounded))
                                .foregroundStyle(model.palette.primary)
                            Text(DateSupport.day(date))
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundStyle(.primary)
                            Text(DateSupport.weekdayShort(date))
                                .font(.system(size: 9, weight: .semibold))
                                .foregroundStyle(.secondary)
                        }
                        .frame(width: 52, height: 64)
                        .background(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(model.palette.primary.opacity(0.12))
                        )

                        VStack(alignment: .leading, spacing: 4) {
                            Text(exam.name)
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                                .foregroundStyle(.primary)
                                .lineLimit(1)
                                .multilineTextAlignment(.leading)
                            Text("\(exam.startTime.isEmpty ? "时间待定" : exam.startTime) · \(exam.room.isEmpty ? "考场待定" : exam.room)")
                                .font(.system(size: 11.5, weight: .medium))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }

                        Spacer(minLength: 0)

                        VStack(alignment: .trailing, spacing: 3) {
                            Text(DateSupport.examCountdown(to: date))
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundStyle(model.palette.primary)
                                .lineLimit(1)
                            Image(systemName: "chevron.right")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(.tertiary)
                        }
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(PressableStyle())
                .glassSurface(radius: 26, interactive: true)
            } else {
                HStack(spacing: 12) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(model.palette.secondary)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("近期没有考试")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundStyle(.primary)
                        Text(model.isAuthenticated ? "有新的考试安排时会出现在这里。" : "同步课表后，这里会显示下一场考试。")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassSurface(radius: 24)
            }
        }
    }

    // MARK: - 校园通知（学校教育教学事务部）

    private var noticeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Text("校园通知")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
                Text("调课重点")
                    .font(.system(size: 9.5, weight: .bold, design: .rounded))
                    .foregroundStyle(Color(hex: "#E5533D"))
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(Capsule(style: .continuous).fill(Color(hex: "#E5533D").opacity(0.11)))
                Spacer()
                if model.noticesLoading {
                    ProgressView()
                        .controlSize(.small)
                } else {
                    Button {
                        Haptics.selection()
                        Task { await model.refreshNotices(force: true) }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(model.palette.primary)
                            .frame(width: 28, height: 28)
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("刷新校园通知")
                }
            }

            if model.schoolNotices.isEmpty {
                HStack(spacing: 12) {
                    if model.noticesLoading {
                        ProgressView()
                    } else {
                        Image(systemName: "newspaper.fill")
                            .font(.system(size: 17, weight: .medium))
                            .foregroundStyle(model.palette.primary)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(model.noticesLoading ? "正在读取学校通知…" : "暂时没有读到学校通知")
                            .font(.system(size: 13.5, weight: .semibold, design: .rounded))
                            .foregroundStyle(.primary)
                        Text(model.noticesError ?? "来源：广西外国语学院教育教学事务部")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                    Spacer(minLength: 4)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassSurface(radius: 22)
            } else {
                ForEach(Array(model.schoolNotices.prefix(5))) { notice in
                    Button {
                        Haptics.selection()
                        if let url = URL(string: notice.url) {
                            openURL(url)
                        }
                    } label: {
                        noticeRow(notice)
                    }
                    .buttonStyle(PressableStyle())
                }

                Text("来源：广西外国语学院教育教学事务部 · 下拉刷新")
                    .font(.system(size: 10.5, weight: .medium))
                    .foregroundStyle(.tertiary)
                    .padding(.horizontal, 4)
            }
        }
    }

    private func noticeRow(_ notice: SchoolNotice) -> some View {
        let accent = Color(hex: "#E5533D")
        return HStack(alignment: .top, spacing: 11) {
            if notice.isAdjustment {
                Text("重点")
                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Capsule(style: .continuous).fill(accent))
                    .padding(.top, 1)
            } else {
                Image(systemName: "doc.text")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(model.palette.primary)
                    .frame(width: 26, height: 26)
                    .background(Circle().fill(model.palette.primary.opacity(0.10)))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(notice.title)
                    .font(.system(size: 14, weight: notice.isAdjustment ? .bold : .semibold, design: .rounded))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 6) {
                    Text(notice.date)
                        .font(.system(size: 10.5, weight: .medium, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                    if notice.isAdjustment, let first = notice.adjustments.first {
                        Text("· 涉及 \(first.month)月\(first.day)日")
                            .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                            .foregroundStyle(accent)
                    }
                }
            }

            Spacer(minLength: 4)

            Image(systemName: "chevron.right")
                .font(.system(size: 9.5, weight: .bold))
                .foregroundStyle(.tertiary)
                .padding(.top, 4)
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 11)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .glassSurface(
            radius: 22,
            tint: notice.isAdjustment ? accent.opacity(0.08) : Color.clear
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(notice.isAdjustment ? accent.opacity(0.32) : Color.clear, lineWidth: 1)
        )
    }
}
