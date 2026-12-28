import SwiftUI

/// 静态极光背景：用径向渐变代替大半径实时模糊与常驻位移动画，
/// 避免每一帧都重新计算整屏模糊（这是之前滑动掉帧的主要原因）。
struct AuroraBackdrop: View {
    let palette: AppPalette
    let isDark: Bool

    var body: some View {
        ZStack {
            LinearGradient(
                colors: isDark
                    ? [palette.darkTop, palette.darkBottom]
                    : [palette.lightTop, palette.lightBottom],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            RadialGradient(
                colors: [
                    palette.primary.opacity(isDark ? 0.42 : 0.34),
                    palette.primary.opacity(0)
                ],
                center: UnitPoint(x: 0.94, y: 0.06),
                startRadius: 0,
                endRadius: 520
            )

            RadialGradient(
                colors: [
                    palette.secondary.opacity(isDark ? 0.30 : 0.40),
                    palette.secondary.opacity(0)
                ],
                center: UnitPoint(x: 0.02, y: 0.44),
                startRadius: 0,
                endRadius: 500
            )

            RadialGradient(
                colors: [
                    palette.highlight.opacity(isDark ? 0.26 : 0.42),
                    palette.highlight.opacity(0)
                ],
                center: UnitPoint(x: 0.90, y: 0.88),
                startRadius: 0,
                endRadius: 480
            )

            LinearGradient(
                colors: [
                    Color.white.opacity(isDark ? 0.06 : 0.24),
                    Color.clear,
                    Color.white.opacity(isDark ? 0.02 : 0.08)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
        .ignoresSafeArea()
    }
}
