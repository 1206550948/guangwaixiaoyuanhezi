import Foundation
import SwiftUI

extension AppSheet {
    var detents: Set<PresentationDetent> {
        switch self {
        case .login, .grades, .reminders, .map, .hotWater:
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
        .sheet(item: $model.sheet) { sheet in
            sheetContent(sheet)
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
        case .memo(let memo):
            MemoPeekSheet(memo: memo)
        }
    }
}

struct GlassTabBar: View {
    @Environment(AppModel.self) private var model
    @Namespace private var pill

    var body: some View {
        HStack(spacing: 2) {
            ForEach(AppTab.allCases) { tab in
                let selected = model.selectedTab == tab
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
                        Text(tab.title)
                            .font(.system(size: 10, weight: .semibold, design: .rounded))
                    }
                    .foregroundStyle(selected ? model.palette.onPrimary : Color.primary.opacity(0.62))
                    .frame(width: 54, height: 48)
                    .background {
                        if selected {
                            Capsule(style: .continuous)
                                .fill(model.palette.primary)
                                .matchedGeometryEffect(id: "selectedTabPill", in: pill)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.title)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .padding(6)
        .glassEffect(.regular, in: .capsule)
        .shadow(color: Color.black.opacity(0.12), radius: 14, x: 0, y: 8)
        .padding(.horizontal, 10)
        .padding(.bottom, 4)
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
                .foregroundStyle(.primary)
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
