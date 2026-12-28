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
    @State private var weekOffset = 0
    @State private var detailRoute: ScheduleDetailRoute?

    private let rowHeight: CGFloat = 58
    private let gutterWidth: CGFloat = 30
    private let weekdayNames = ["一", "二", "三", "四", "五", "六", "日"]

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
                subtitle: "每周一眼看完，考试也排进课表。"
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
                .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .glassEffect(.regular, in: .circle)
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
                weekGrid
                examSummaryRow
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

    // MARK: - 周次导航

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
                        withAnimation(.easeOut(duration: 0.2)) {
                            weekOffset = 0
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
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .glassEffect(.regular, in: .circle)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.36)
    }

    // MARK: - 整周课表（一页七天）

    private var sectionCount: Int {
        let slotMax = model.slots.map(\.section).max() ?? 12
        let courseMax = model.courses.map(\.endSection).max() ?? 12
        let examMax = examPlacements(forWeek: displayWeek).map(\.endSection).max() ?? 12
        return max(12, max(slotMax, max(courseMax, examMax)))
    }

    private var weekHasCourses: Bool {
        (1...7).contains { weekday in
            !model.courses(on: weekday, week: displayWeek).isEmpty
        }
    }

    private func isTodayColumn(_ weekday: Int) -> Bool {
        displayWeek == model.currentWeek && DateSupport.isoWeekday(Date()) == weekday
    }

    private var weekGrid: some View {
        let dates = weekDates
        let rows = sectionCount
        let placements = examPlacements(forWeek: displayWeek)
        let hasContent = weekHasCourses || !placements.isEmpty

        return ZStack {
            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    Text("节次")
                        .font(.system(size: 9, weight: .semibold, design: .rounded))
                        .foregroundStyle(.tertiary)
                        .frame(width: gutterWidth, height: 42)

                    ForEach(1...7, id: \.self) { weekday in
                        dayHeader(
                            date: dates.indices.contains(weekday - 1) ? dates[weekday - 1] : nil,
                            weekday: weekday,
                            isToday: isTodayColumn(weekday)
                        )
                    }
                }

                Rectangle()
                    .fill(Color.primary.opacity(0.07))
                    .frame(height: 0.5)

                HStack(alignment: .top, spacing: 0) {
                    VStack(spacing: 0) {
                        ForEach(1...rows, id: \.self) { section in
                            sectionLabel(section)
                        }
                    }
                    .frame(width: gutterWidth)

                    ForEach(1...7, id: \.self) { weekday in
                        dayColumn(
                            weekday: weekday,
                            rows: rows,
                            isToday: isTodayColumn(weekday),
                            exams: placements.filter { $0.weekday == weekday }
                        )
                    }
                }
            }

            if !hasContent {
                Text("这一周没有排课")
                    .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .glassEffect(.regular, in: .capsule)
                    .offset(y: 16)
            }
        }
        .padding(.horizontal, 6)
        .padding(.top, 4)
        .padding(.bottom, 8)
        .glassSurface(radius: 26)
    }

    private func dayHeader(date: Date?, weekday: Int, isToday: Bool) -> some View {
        VStack(spacing: 2) {
            Text(weekdayNames[weekday - 1])
                .font(.system(size: 9.5, weight: .semibold, design: .rounded))
                .foregroundStyle(isToday ? model.palette.primary : Color.secondary)
            if let date {
                Text(DateSupport.day(date))
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(isToday ? model.palette.onPrimary : Color.primary)
                    .frame(width: 24, height: 24)
                    .background {
                        if isToday {
                            Circle().fill(model.palette.primary)
                        }
                    }
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 42)
    }

    private func sectionLabel(_ section: Int) -> some View {
        let slot = model.slot(for: section)
        return VStack(spacing: 1) {
            Text("\(section)")
                .font(.system(size: 10.5, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(.secondary)
            if !slot.start.isEmpty {
                Text(slot.start)
                    .font(.system(size: 7.5, weight: .medium, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
        .frame(width: gutterWidth, height: rowHeight)
    }

    private func dayColumn(weekday: Int, rows: Int, isToday: Bool, exams: [ExamPlacement]) -> some View {
        ZStack(alignment: .top) {
            VStack(spacing: 0) {
                ForEach(1...rows, id: \.self) { section in
                    Rectangle()
                        .fill(section % 2 == 0 ? Color.primary.opacity(0.025) : Color.clear)
                        .frame(height: rowHeight)
                        .overlay(alignment: .bottom) {
                            Rectangle()
                                .fill(Color.primary.opacity(0.05))
                                .frame(height: 0.5)
                        }
                }
            }

            ForEach(model.courses(on: weekday, week: displayWeek)) { course in
                courseBlockButton(course, rows: rows)
            }

            ForEach(exams) { placement in
                examBlockButton(placement, rows: rows)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: CGFloat(rows) * rowHeight)
        .background(isToday ? model.palette.primary.opacity(0.035) : Color.clear)
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(Color.primary.opacity(0.045))
                .frame(width: 0.5)
        }
    }

    private func courseBlockButton(_ course: Course, rows: Int) -> some View {
        let start = max(1, min(course.startSection, rows))
        let end = max(start, min(course.endSection, rows))
        let top = CGFloat(start - 1) * rowHeight + 2
        let height = max(rowHeight - 4, CGFloat(end - start + 1) * rowHeight - 4)
        let compact = end == start

        return Button {
            Haptics.selection()
            detailRoute = .course(course)
        } label: {
            courseBlock(course, compact: compact)
                .frame(height: height)
                .contentShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 2)
        .offset(y: top)
    }

    private func courseBlock(_ course: Course, compact: Bool) -> some View {
        let tint = courseTint(course)
        return VStack(alignment: .leading, spacing: 1) {
            Text(course.name)
                .font(.system(size: 9.5, weight: .bold, design: .rounded))
                .foregroundStyle(.primary)
                .lineLimit(compact ? 2 : 3)
                .minimumScaleFactor(0.72)
                .multilineTextAlignment(.leading)

            if !compact, !course.room.isEmpty {
                Spacer(minLength: 0)
                Text(course.room)
                    .font(.system(size: 8, weight: .semibold, design: .rounded))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
            }
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 4)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(tint.opacity(0.22))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .strokeBorder(tint.opacity(0.42), lineWidth: 0.8)
        )
    }

    /// 同一门课固定同一种颜色，跨启动保持一致。
    private func courseTint(_ course: Course) -> Color {
        let colors: [Color] = [
            model.palette.primary,
            model.palette.secondary,
            model.palette.highlight,
            Color(hex: "#F58A2E")
        ]
        let seed = course.name.unicodeScalars.reduce(0) { partial, scalar in
            (partial &* 31 &+ Int(scalar.value)) & 0xFFFF
        }
        return colors[seed % colors.count]
    }

    // MARK: - 考试（直接排进周课表）

    private struct ExamPlacement: Identifiable {
        let exam: Exam
        let weekday: Int
        let startSection: Int
        let endSection: Int

        var id: String { "exam-block-\(exam.id)" }
    }

    private func clockMinutes(_ text: String) -> Int? {
        let normalized = DateSupport.normalizeTime(text)
        guard !normalized.isEmpty else { return nil }
        let parts = normalized.split(separator: ":").compactMap { Int($0) }
        guard parts.count == 2 else { return nil }
        return parts[0] * 60 + parts[1]
    }

    /// 把考试时间落到节次上：与考试时段有交集的节次都算，找不到就放到 10–11 节。
    private func examSectionRange(_ exam: Exam) -> (start: Int, end: Int) {
        guard let start = clockMinutes(exam.startTime) else { return (10, 11) }
        let end = max(start + 40, clockMinutes(exam.endTime) ?? start + 90)
        var hit: [Int] = []
        for slot in model.slots {
            guard let slotStart = clockMinutes(slot.start), let slotEnd = clockMinutes(slot.end) else { continue }
            if slotStart < end && slotEnd > start {
                hit.append(slot.section)
            }
        }
        if hit.isEmpty {
            if let nearest = model.slots.min(by: { lhs, rhs in
                abs((clockMinutes(lhs.start) ?? 0) - start) < abs((clockMinutes(rhs.start) ?? 0) - start)
            }) {
                hit = [nearest.section]
            }
        }
        guard let first = hit.min(), let last = hit.max() else { return (10, 11) }
        return (first, last)
    }

    private func examPlacements(forWeek week: Int) -> [ExamPlacement] {
        let calendar = DateSupport.calendar
        let start = model.selectedStartDate
        guard let weekStart = calendar.date(byAdding: .day, value: (week - 1) * 7, to: start) else { return [] }
        let keys = Set((0..<7).compactMap { offset -> String? in
            guard let day = calendar.date(byAdding: .day, value: offset, to: weekStart) else { return nil }
            return DateSupport.dayKey(day)
        })
        return model.exams.compactMap { exam -> ExamPlacement? in
            guard let date = DateSupport.examDay(exam), keys.contains(DateSupport.dayKey(date)) else { return nil }
            let range = examSectionRange(exam)
            return ExamPlacement(
                exam: exam,
                weekday: DateSupport.isoWeekday(date),
                startSection: range.start,
                endSection: range.end
            )
        }
        .sorted { $0.startSection < $1.startSection }
    }

    private var examTint: Color { Color(hex: "#E5533D") }

    private func examBlockButton(_ placement: ExamPlacement, rows: Int) -> some View {
        let start = max(1, min(placement.startSection, rows))
        let end = max(start, min(placement.endSection, rows))
        let top = CGFloat(start - 1) * rowHeight + 2
        let height = max(rowHeight - 4, CGFloat(end - start + 1) * rowHeight - 4)
        let compact = end == start

        return Button {
            Haptics.selection()
            detailRoute = .exam(placement.exam)
        } label: {
            VStack(alignment: .leading, spacing: 1) {
                Text("考试")
                    .font(.system(size: 7.5, weight: .heavy, design: .rounded))
                    .foregroundStyle(examTint)
                    .padding(.horizontal, 3)
                    .padding(.vertical, 1)
                    .background(Capsule(style: .continuous).fill(examTint.opacity(0.16)))

                Text(placement.exam.name)
                    .font(.system(size: 9.2, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
                    .lineLimit(compact ? 2 : 3)
                    .minimumScaleFactor(0.7)
                    .multilineTextAlignment(.leading)

                if !compact, height > 76, !placement.exam.room.isEmpty {
                    Spacer(minLength: 0)
                    Text(placement.exam.room)
                        .font(.system(size: 7.8, weight: .semibold, design: .rounded))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
            .padding(.horizontal, 4)
            .padding(.vertical, 4)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(examTint.opacity(0.16))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .strokeBorder(examTint.opacity(0.62), lineWidth: 1.1)
            )
            .frame(height: height)
            .contentShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 2)
        .offset(y: top)
        .accessibilityLabel("考试：\(placement.exam.name)")
    }

    // MARK: - 考试（课表内独立一栏）

    private var sortedExams: [Exam] {
        model.exams.sorted { lhs, rhs in
            let left = DateSupport.examDate(lhs) ?? .distantFuture
            let right = DateSupport.examDate(rhs) ?? .distantFuture
            return left < right
        }
    }

    private var examSummaryText: String {
        if model.exams.isEmpty { return "本学期暂无考试安排" }
        if let next = sortedExams.first, let date = DateSupport.examDate(next) {
            let time = next.startTime.isEmpty ? "" : " \(next.startTime)"
            return "\(model.exams.count) 场考试 · 最近一场 \(DateSupport.monthDay(date))\(time)"
        }
        return "\(model.exams.count) 场考试"
    }

    private var examSummaryRow: some View {
        Button {
            Haptics.selection()
            model.scheduleMode = .exams
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "doc.text.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(model.palette.primary)
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(model.palette.primary.opacity(0.12)))

                VStack(alignment: .leading, spacing: 2) {
                    Text("考试安排")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundStyle(.primary)
                    Text(examSummaryText)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 4)

                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(PressableStyle())
        .glassSurface(radius: 22, tint: model.palette.primary.opacity(0.04))
        .accessibilityLabel("查看考试安排")
    }

    @ViewBuilder
    private var examList: some View {
        if model.exams.isEmpty {
            compactEmpty(
                symbol: "doc.text.magnifyingglass",
                title: "本学期暂无考试安排",
                message: "学校发布后，同步一次课表就会自动带回来。"
            )
        } else {
            VStack(alignment: .leading, spacing: 7) {
                Text("本学期共 \(model.exams.count) 场考试")
                    .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 4)

                ForEach(sortedExams) { exam in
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
        .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .glassSurface(radius: 22)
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
