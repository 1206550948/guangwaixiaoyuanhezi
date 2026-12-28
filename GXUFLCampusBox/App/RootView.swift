import Foundation
import SwiftUI

extension AppSheet {
    var detents: Set<PresentationDetent> {
        switch self {
        case .login, .grades, .reminders, .map, .hotWater, .electricityPicker:
            return [.large]
        case .weather, .memo:
            return [.medium, .large]
        }
    }
}

struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        @Bindable var model = model
        ZStack {
            AuroraBackdrop(palette: model.palette, isDark: colorScheme == .dark)
                .ignoresSafeArea()

            TabView(selection: $model.selectedTab) {
                HomeView()
                    .tag(AppTab.home)
                ScheduleView()
                    .tag(AppTab.schedule)
                StudyView()
                    .tag(AppTab.study)
                CampusView()
                    .tag(AppTab.campus)
                SettingsView()
                    .tag(AppTab.settings)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .background(Color.clear)

            VStack(spacing: 0) {
                Spacer()
                GlassTabBar()
            }

            if let toast = model.toast {
                VStack {
                    ToastView(item: toast, tint: model.palette.primary)
                        .padding(.horizontal, 22)
                        .padding(.top, 6)
                        .transition(.move(edge: .top).combined(with: .opacity))
                    Spacer()
                }
                .allowsHitTesting(false)
                .zIndex(2)
            }
        }
        .animation(.easeOut(duration: 0.20), value: model.toast?.id)
        .environment(\.appInk, model.inkColor(isDark: colorScheme == .dark))
        .environment(\.surfaceTransparency, model.surfaceTransparency)
        .sheet(item: $model.sheet) { sheet in
            sheetContent(sheet)
                .environment(\.appInk, model.inkColor(isDark: colorScheme == .dark))
                .environment(\.surfaceTransparency, model.surfaceTransparency)
                .presentationDetents(sheet.detents)
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(38)
                .presentationBackground(.ultraThinMaterial)
        }
        .task {
            await model.bootstrap()
        }
    }

    @ViewBuilder
    private func sheetContent(_ sheet: AppSheet) -> some View {
        switch sheet {
        case .login:
            LoginSheet()
        case .reminders:
            RemindersSheet()
        case .grades:
            GradesSheet()
        case .weather:
            WeatherSheet()
        case .map:
            CampusMapSheet()
        case .hotWater:
            HotWaterSheet(water: model.hotWater)
        case .electricityPicker:
            ElectricityPickerSheet()
        case .memo(let memo):
            MemoPeekSheet(memo: memo)
        }
    }
}

struct GlassTabBar: View {
    @Environment(AppModel.self) private var model
    @Environment(\.colorScheme) private var colorScheme
    @Namespace private var pill

    /// 单个标签宽度与间距，用于把手指的横坐标换算成对应标签。
    private let tabWidth: CGFloat = 54
    private let tabSpacing: CGFloat = 2
    private let barInset: CGFloat = 6
    /// 按住多久进入「长按滑动」模式。
    private let holdNanos: UInt64 = 280_000_000

    @State private var isTouching = false
    @State private var isScrubbing = false
    @State private var touchStartX: CGFloat = 0
    @State private var holdTask: Task<Void, Never>?

    var body: some View {
        HStack(spacing: tabSpacing) {
            ForEach(AppTab.allCases) { tab in
                let selected = model.selectedTab == tab
                let lifted = isScrubbing && selected

                Button {
                    guard model.selectedTab != tab else { return }
                    Haptics.selection()
                    withAnimation(.spring(response: 0.34, dampingFraction: 0.86)) {
                        model.selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: tab.symbol)
                            .font(.system(size: 17, weight: .semibold))
                            .symbolRenderingMode(.hierarchical)
                            .scaleEffect(selected ? (isScrubbing ? 1.16 : 1.0) : (isScrubbing ? 0.9 : 1.0))
                        Text(tab.title)
                            .font(.system(size: 10, weight: .semibold, design: .rounded))
                            .scaleEffect(lifted ? 1.05 : 1.0)
                    }
                    .foregroundStyle(selected ? model.palette.onPrimary : Color.primary.opacity(isScrubbing ? 0.44 : 0.62))
                    .frame(width: tabWidth, height: 48)
                    .background {
                        if selected {
                            Capsule(style: .continuous)
                                .fill(model.palette.primary)
                                .matchedGeometryEffect(id: "selectedTabPill", in: pill)
                                .scaleEffect(x: lifted ? 1.07 : 1.0, y: lifted ? 1.05 : 1.0)
                                .shadow(
                                    color: model.palette.primary.opacity(lifted ? 0.5 : 0),
                                    radius: lifted ? 11 : 0,
                                    x: 0,
                                    y: lifted ? 5 : 0
                                )
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.title)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .padding(barInset)
        .contentShape(Capsule(style: .continuous))
        .coordinateSpace(name: "glassTabBar")
        .simultaneousGesture(scrubGesture)
        .scaleEffect(isScrubbing ? 1.06 : (isTouching ? 0.975 : 1.0), anchor: .bottom)
        .background(
            Capsule(style: .continuous)
                .fill(
                    (colorScheme == .dark ? Color.black : Color.white)
                        .opacity(surfaceVeilOpacity(transparency: model.surfaceTransparency, isDark: colorScheme == .dark))
                )
        )
        .glassEffect(.regular, in: .capsule)
        .shadow(color: Color.black.opacity(0.12), radius: 14, x: 0, y: 8)
        .shadow(color: model.palette.primary.opacity(isScrubbing ? 0.34 : 0), radius: isScrubbing ? 22 : 0, x: 0, y: isScrubbing ? 9 : 0)
        .animation(.spring(response: 0.30, dampingFraction: 0.70), value: isScrubbing)
        .animation(.spring(response: 0.22, dampingFraction: 0.80), value: isTouching)
        .padding(.horizontal, 10)
        .padding(.bottom, 4)
        .onDisappear {
            holdTask?.cancel()
            holdTask = nil
        }
    }

    // MARK: - 长按滑动切换

    private var scrubGesture: some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .named("glassTabBar"))
            .onChanged { value in
                if !isTouching {
                    isTouching = true
                    touchStartX = value.startLocation.x
                    startHoldTimer()
                }
                let dx = value.location.x - touchStartX
                let dy = value.location.y - value.startLocation.y
                if isScrubbing {
                    let tab = tab(atX: value.location.x)
                    if tab != model.selectedTab {
                        selectDuringScrub(tab)
                    }
                } else if hypot(dx, dy) > 10 {
                    // 还没按满长按时长就明显移动了：取消长按，避免误触
                    cancelHoldTimer()
                }
            }
            .onEnded { value in
                finishTouch(atX: value.location.x)
            }
    }

    private func startHoldTimer() {
        holdTask?.cancel()
        holdTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: holdNanos)
            guard !Task.isCancelled, isTouching, !isScrubbing else { return }
            beginScrub()
        }
    }

    private func cancelHoldTimer() {
        holdTask?.cancel()
        holdTask = nil
    }

    /// 按满时长：进入长按滑动模式，给出硬触感 + 放大抬起的反馈，并高亮手指下的标签。
    private func beginScrub() {
        isScrubbing = true
        Haptics.rigid(intensity: 0.85)
        let under = tab(atX: touchStartX)
        if under != model.selectedTab {
            selectDuringScrub(under)
        }
    }

    private func selectDuringScrub(_ tab: AppTab) {
        guard model.selectedTab != tab else { return }
        Haptics.selection()
        withAnimation(.spring(response: 0.30, dampingFraction: 0.82)) {
            model.selectedTab = tab
        }
    }

    private func finishTouch(atX x: CGFloat) {
        cancelHoldTimer()
        if isScrubbing {
            let tab = tab(atX: x)
            if tab != model.selectedTab {
                Haptics.selection()
                withAnimation(.spring(response: 0.30, dampingFraction: 0.82)) {
                    model.selectedTab = tab
                }
            }
            Haptics.soft(intensity: 0.5)
        }
        isTouching = false
        isScrubbing = false
    }

    /// 把标签栏内的横坐标换算成最近的标签（标签等宽排列）。
    private func tab(atX x: CGFloat) -> AppTab {
        let tabs = AppTab.allCases
        let step = tabWidth + tabSpacing
        let offset = x - barInset - tabWidth / 2
        let raw = Int((offset / step).rounded())
        let index = max(0, min(tabs.count - 1, raw))
        return tabs[index]
    }
}

struct ToastView: View {
    let item: ToastItem
    let tint: Color

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: item.symbol)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(tint)
            Text(item.text)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(.appInk)
                .multilineTextAlignment(.leading)
                .lineLimit(2)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .glassEffect(
            .regular.tint(tint.opacity(0.12)),
            in: RoundedRectangle(cornerRadius: 24, style: .continuous)
        )
        .shadow(color: Color.black.opacity(0.10), radius: 16, x: 0, y: 8)
    }
}
