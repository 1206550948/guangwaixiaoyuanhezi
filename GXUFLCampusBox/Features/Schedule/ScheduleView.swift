import Foundation
import SwiftUI

private enum ScheduleDetailRoute: Identifiable {
    case course(Course)
    case exam(Exam)

    var id: String {
        switch self {
        case .course(let course): return "course-\(course.id)"
        case .exam(let exam): return "exam-\(exam.id)"
        }
    }

    var detents: Set<PresentationDetent> {
        [.medium, .large]
    }
}

struct ScheduleView: View {
    @Environment(AppModel.self) private var model
    @State private var selectedDay = DateSupport.isoWeekday(Date())
    @State private var weekOffset = 0
    @State private var detailRoute: ScheduleDetailRoute?

    private var displayWeek: Int {
        max(1, model.currentWeek + weekOffset)
    }

    private var weekDates: [Date] {
        let calendar = DateSupport.calendar
        let start = model.selectedStartDate
        guard let weekStart = calendar.date(byAdding: .day, value: (displayWeek - 1) * 7, to: start) else {
            return []
        }
        return (0..<7).compactMap { offset in
            calendar.date(byAdding: .day, value: offset, to: weekStart)
        }
    }

    private var weekRangeText: String {
        guard let first = weekDates.first, let last = weekDates.last else { return "" }
        return "\(DateSupport.monthDay(first)) – \(DateSupport.monthDay(last))"
    }

    private var termBinding: Binding<TermKey> {
        Binding(
            get: { model.selectedTerm },
            set: { value in
                Task { await model.selectTerm(value) }
            }
        )
    }

    private var segmentBinding: Binding<ScheduleSegment> {
        Binding(
            get: { model.scheduleMode },
            set: { model.scheduleMode = $0 }
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                header
                termPicker

                GlassSegmentedPicker(
                    options: ScheduleSegment.allCases,
                    selection: segmentBinding,
                    tint: model.palette.primary,
                    title: { $0.title }
                )

                if let error = model.syncError {
                    errorBanner(error)
                }

                content
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 132)
        }
        .scrollIndicators(.hidden)
        .refreshable {
            await model.refreshTimetable(silent: true)
        }
        .onChange(of: model.selectedTerm.id) { _, _ in
            weekOffset = 0
            selectedDay = DateSupport.isoWeekday(Date())
        }
        .sheet(item: $detailRoute) { route in
            Group {
                switch route {
                case .course(let course):
                    CourseDetailSheet(course: course)
                case .exam(let exam):
                    ExamDetailSheet(exam: exam)
                }
            }
            .presentationDetents(route.detents)
            .presentationDragIndicator(.visible)
            .presentationCornerRadius(38)
            .presentationBackground(.ultraThinMaterial)
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 10) {
            ScreenHeading(
                eyebrow: "SCHEDULE · 课表",
                title: "课程表",
                subtitle: "每周一眼看完，考试单独成栏。"
            )

            Button {
                syncTapped()
            } label: {
                Group {
                    if model.isSyncing {
                        ProgressView()
                            .controlSize(.small)
                    } else {
                        Image(systemName: model.isAuthenticated ? "arrow.triangle.2.circlepath" : "person.badge.key.fill")
                            .font(.system(size: 14, weight: .semibold))
                    }
                }
                .frame(width: 36, height: 36)
            }
            .buttonStyle(.plain)
            .glassEffect(.regular.interactive(), in: .circle)
            .disabled(model.isSyncing)
            .accessibilityLabel(model.isAuthenticated ? "同步课表" : "登录教务")
        }
    }

    private var termPicker: some View {
        GlassSegmentedPicker(
            options: model.termOptions,
            selection: termBinding,
            tint: model.palette.primary,
            title: { $0.shortName }
        )
    }

    private func errorBanner(_ message: String) -> some View {
        HStack(spacing: 9) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Color.orange)
            Text(message)
                .font(.system(size: 11.5, weight: .medium))
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 6)
            Button("重试") {
                Task { await model.refreshTimetable(silent: true) }
            }
            .font(.system(size: 11.5, weight: .bold, design: .rounded))
            .foregroundStyle(model.palette.primary)
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 18, tint: Color.orange.opacity(0.05))
    }

    // MARK: - 内容

    @ViewBuilder
    private var content: some View {
        if model.currentSnapshot == nil {
            if model.isSyncing {
                loadingCard
            } else if model.isAuthenticated {
                noSnapshotCard
            } else {
                onboardingCard
            }
        } else {
            switch model.scheduleMode {
            case .courses:
                weekNavigator
                dayStrip
                courseList
            case .exams:
                examList
            }
        }
    }

    private var loadingCard: some View {
        VStack(spacing: 10) {
            ProgressView()
            Text("正在同步课表与考试…")
                .font(.system(size: 12.5, weight: .medium))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 34)
        .glassSurface(radius: 24)
    }

    private var onboardingCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: "calendar.badge.plus")
                .font(.system(size: 24, weight: .medium))
                .foregroundStyle(model.palette.primary)
            Text("接入你的真实课表")
                .font(.system(size: 21, weight: .bold, design: .rounded))
                .foregroundStyle(.primary)
            Text("登录学校统一认证后，原生 App 会直接拉取本学期课程、节次时间、考试与成绩，并保存在本机。")
                .font(.system(size: 12.5, weight: .medium))
                .foregroundStyle(.secondary)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                Haptics.selection()
                model.sheet = .login
            } label: {
                Label("登录教务并同步", systemImage: "person.badge.key.fill")
            }
            .buttonStyle(FillButtonStyle(color: model.palette.primary, foreground: model.palette.onPrimary))
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 26, tint: model.palette.primary.opacity(0.06))
    }

    private var noSnapshotCard: some View {
        VStack(spacing: 12) {
            compactEmpty(
                symbol: "arrow.triangle.2.circlepath",
                title: "还没有同步到课表",
                message: "登录状态可能刚刚刷新，点一下立即同步再试。"
            )
            Button {
                Task { await model.refreshTimetable() }
            } label: {
                Label("立即同步", systemImage: "arrow.clockwise")
            }
            .buttonStyle(FillButtonStyle(color: model.palette.primary, foreground: model.palette.onPrimary))
        }
    }

    // MARK: - 周次与日期

    private var weekNavigator: some View {
        HStack(spacing: 8) {
            weekButton(symbol: "chevron.left", enabled: displayWeek > 1) {
                weekOffset -= 1
                Haptics.selection()
            }

            Spacer(minLength: 4)

            VStack(spacing: 1) {
                Text("第 \(displayWeek) 周")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
                    .contentTransition(.numericText())

                if weekOffset == 0 {
                    Text(weekRangeText)
                        .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                        .foregroundStyle(.secondary)
                } else {
                    Button("回到本周") {
                        withAnimation(.spring(response: 0.34, dampingFraction: 0.84)) {
                            weekOffset = 0
                            selectedDay = DateSupport.isoWeekday(Date())
                        }
                        Haptics.selection()
                    }
                    .font(.system(size: 10.5, weight: .bold, design: .rounded))
                    .foregroundStyle(model.palette.primary)
                    .buttonStyle(.plain)
                }
            }

            Spacer(minLength: 4)

            weekButton(symbol: "chevron.right", enabled: true) {
                weekOffset += 1
                Haptics.selection()
            }
        }
    }

    private func weekButton(symbol: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 12, weight: .bold))
                .frame(width: 32, height: 32)
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: .circle)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.36)
    }

    private var dayStrip: some View {
        let dates = weekDates
        let todayWeek = model.currentWeek
        return HStack(spacing: 3) {
            ForEach(dates.indices, id: \.self) { index in
                let date = dates[index]
                let weekday = index + 1
                let isSelected = selectedDay == weekday
                let isToday = displayWeek == todayWeek && DateSupport.calendar.isDateInToday(date)
                Button {
                    Haptics.selection()
                    withAnimation(.spring(response: 0.30, dampingFraction: 0.84)) {
                        selectedDay = weekday
                    }
                } label: {
                    VStack(spacing: 3) {
                        Text(DateSupport.weekdayShort(date))
                            .font(.system(size: 9.5, weight: .semibold, design: .rounded))
                        Text(DateSupport.day(date))
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .monospacedDigit()
                        Circle()
                            .fill(isToday ? (isSelected ? model.palette.onPrimary.opacity(0.9) : model.palette.primary) : Color.clear)
                            .frame(width: 3, height: 3)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .foregroundStyle(isSelected ? model.palette.onPrimary : Color.primary)
                    .background {
                        if isSelected {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(model.palette.primary)
                        }
                    }
                    .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(DateSupport.monthDay(date)) \(DateSupport.weekday(date))")
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(4)
        .glassSurface(radius: 22)
    }

    // MARK: - 课程（紧凑单日列表）

    @ViewBuilder
    private var courseList: some View {
        let dayCourses = model.courses(on: selectedDay, week: displayWeek)
        if dayCourses.isEmpty {
            compactEmpty(
                symbol: "cup.and.saucer.fill",
                title: "这一天没有课",
                message: weekOffset == 0 ? "今天没有排课，可以翻到其他周看看。" : "这一周这一天没有排课。"
            )
        } else {
            VStack(spacing: 7) {
                ForEach(dayCourses) { course in
                    Button {
                        Haptics.selection()
                        detailRoute = .course(course)
                    } label: {
                        courseRow(course)
                    }
                    .buttonStyle(PressableStyle())
                }
            }
        }
    }

    private func courseRow(_ course: Course) -> some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 1) {
                Text(model.startTime(for: course))
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.primary)
                Text(model.endTime(for: course))
                    .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            .frame(width: 43, alignment: .leading)

            Capsule(style: .continuous)
                .fill(model.palette.primary.opacity(0.72))
                .frame(width: 3, height: 34)

            VStack(alignment: .leading, spacing: 3) {
                Text(course.name)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)

                Text(courseMeta(course))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 4)

            Image(systemName: "chevron.right")
                .font(.system(size: 9.5, weight: .bold))
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 22, interactive: true)
    }

    private func courseMeta(_ course: Course) -> String {
        let room = course.room.isEmpty ? "地点待定" : course.room
        let sections = course.startSection == course.endSection
            ? "第 \(course.startSection) 节"
            : "第 \(course.startSection)–\(course.endSection) 节"
        return "\(room) · \(sections)"
    }

    // MARK: - 考试（课表内独立一栏）

    @ViewBuilder
    private var examList: some View {
        if model.exams.isEmpty {
            compactEmpty(
                symbol: "doc.text.magnifyingglass",
                title: "本学期暂无考试安排",
                message: "学校发布后，同步一次课表就会自动带回来。"
            )
        } else {
            VStack(spacing: 7) {
                ForEach(model.exams) { exam in
                    Button {
                        Haptics.selection()
                        detailRoute = .exam(exam)
                    } label: {
                        examRow(exam)
                    }
                    .buttonStyle(PressableStyle())
                }
            }
        }
    }

    private func examRow(_ exam: Exam) -> some View {
        let date = DateSupport.examDate(exam)
        return HStack(spacing: 10) {
            VStack(spacing: 0) {
                if let date {
                    Text("\(DateSupport.month(date)) · \(DateSupport.weekdayShort(date))")
                        .font(.system(size: 8.5, weight: .bold, design: .rounded))
                        .foregroundStyle(model.palette.primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Text(DateSupport.day(date))
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundStyle(.primary)
                        .monospacedDigit()
                } else {
                    Text("待定")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(model.palette.primary)
                }
            }
            .frame(width: 49, height: 44)
            .background(
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .fill(model.palette.primary.opacity(0.10))
            )

            VStack(alignment: .leading, spacing: 3) {
                Text(exam.name)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                Text(examMeta(exam))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .multilineTextAlignment(.leading)
            }

            Spacer(minLength: 4)

            Image(systemName: "chevron.right")
                .font(.system(size: 9.5, weight: .bold))
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface(radius: 22, interactive: true)
    }

    private func examMeta(_ exam: Exam) -> String {
        let time = [exam.startTime, exam.endTime]
            .filter { !$0.isEmpty }
            .joined(separator: "–")
        let clock = time.isEmpty ? "时间待定" : time
        let room = exam.room.isEmpty ? "考场待定" : exam.room
        return "\(clock) · \(room)"
    }

    private func compactEmpty(symbol: String, title: String, message: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(.secondary)
            Text(title)
                .font(.system(size: 14.5, weight: .bold, design: .rounded))
                .foregroundStyle(.primary)
            Text(message)
                .font(.system(size: 11.5, weight: .medium))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 22)
        .padding(.horizontal, 16)
        .glassSurface(radius: 24)
    }

    private func syncTapped() {
        Haptics.selection()
        if !model.isAuthenticated {
            model.sheet = .login
        } else {
            Task { await model.refreshTimetable() }
        }
    }
}

struct CourseDetailSheet: View {
    @Environment(AppModel.self) private var model
    let course: Course

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SheetHeader(eyebrow: "COURSE · 课程详情", title: course.name)

                HStack(spacing: 8) {
                    InfoChip(symbol: "clock", text: model.timeRange(for: course), tint: model.palette.primary)
                    InfoChip(
                        symbol: "mappin.and.ellipse",
                        text: course.room.isEmpty ? "地点待定" : course.room
                    )
                }

                Text("上课周次：\(model.weeksText(for: course))")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                VStack(spacing: 13) {
                    InfoRow(label: "任课教师", value: course.teacher, symbol: "person.fill")
                    InfoRow(label: "上课时间", value: "周\(weekdayName(course.weekday)) \(model.timeRange(for: course))", symbol: "clock.fill")
                    InfoRow(label: "节次", value: "第 \(course.startSection)–\(course.endSection) 节", symbol: "list.number")
                    InfoRow(label: "上课地点", value: course.room, symbol: "mappin.and.ellipse")
                    InfoRow(label: "校区", value: course.campus, symbol: "building.2.fill")
                    InfoRow(label: "学分", value: course.credit > 0 ? String(format: "%.1f", course.credit) : "", symbol: "star.fill")
                    InfoRow(label: "课程性质", value: course.type, symbol: "tag.fill")
                    InfoRow(label: "课程代码", value: course.code, symbol: "number")
                    InfoRow(label: "教学班", value: course.teachingClass, symbol: "person.3.fill")
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassSurface(radius: 26)
            }
            .padding(20)
            .padding(.top, 8)
            .padding(.bottom, 34)
        }
        .scrollIndicators(.hidden)
    }

    private func weekdayName(_ day: Int) -> String {
        let names = ["一", "二", "三", "四", "五", "六", "日"]
        guard day >= 1, day <= 7 else { return "—" }
        return names[day - 1]
    }
}

struct ExamDetailSheet: View {
    @Environment(AppModel.self) private var model
    let exam: Exam

    private var date: Date? {
        DateSupport.examDate(exam)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SheetHeader(eyebrow: "EXAM · 考试详情", title: exam.name)

                HStack(spacing: 8) {
                    if let date {
                        InfoChip(symbol: "calendar", text: DateSupport.monthDay(date), tint: model.palette.primary)
                        InfoChip(symbol: "hourglass", text: DateSupport.examCountdown(to: date), tint: model.palette.primary)
                    }
                    InfoChip(symbol: "mappin.and.ellipse", text: exam.room.isEmpty ? "考场待定" : exam.room)
                }

                VStack(spacing: 13) {
                    InfoRow(label: "考试名称", value: exam.examName, symbol: "text.book.closed.fill")
                    InfoRow(label: "考试日期", value: exam.date, symbol: "calendar")
                    InfoRow(
                        label: "考试时间",
                        value: [exam.startTime, exam.endTime].filter { !$0.isEmpty }.joined(separator: "–"),
                        symbol: "clock.fill"
                    )
                    InfoRow(label: "考场", value: exam.room, symbol: "mappin.and.ellipse")
                    InfoRow(label: "校区", value: exam.campus, symbol: "building.2.fill")
                    InfoRow(label: "座位", value: exam.seat, symbol: "chair.lounge.fill")
                    InfoRow(label: "考核方式", value: exam.format, symbol: "pencil.line")
                    InfoRow(label: "任课教师", value: exam.teacher, symbol: "person.fill")
                    InfoRow(label: "备注", value: exam.note, symbol: "note.text")
                    InfoRow(label: "课程代码", value: exam.code, symbol: "number")
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassSurface(radius: 26)
            }
            .padding(20)
            .padding(.top, 8)
            .padding(.bottom, 34)
        }
        .scrollIndicators(.hidden)
    }
}
