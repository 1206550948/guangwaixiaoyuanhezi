import SwiftUI

struct AuroraBackdrop: View {
    let palette: AppPalette
    let isDark: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drifting = false

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                LinearGradient(
                    colors: isDark
                        ? [palette.darkTop, palette.darkBottom]
                        : [palette.lightTop, palette.lightBottom],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                Circle()
                    .fill(palette.primary.opacity(isDark ? 0.40 : 0.36))
                    .frame(width: proxy.size.width * 0.98)
                    .blur(radius: 82)
                    .position(
                        x: proxy.size.width * 0.94 + (drifting ? -26 : 24),
                        y: proxy.size.height * 0.08 + (drifting ? 28 : -8)
                    )

                Circle()
                    .fill(palette.secondary.opacity(isDark ? 0.28 : 0.42))
                    .frame(width: proxy.size.width * 0.86)
                    .blur(radius: 88)
                    .position(
                        x: proxy.size.width * 0.02 + (drifting ? 22 : -12),
                        y: proxy.size.height * 0.42 + (drifting ? -24 : 12)
                    )

                Circle()
                    .fill(palette.highlight.opacity(isDark ? 0.24 : 0.44))
                    .frame(width: proxy.size.width * 0.78)
                    .blur(radius: 92)
                    .position(
                        x: proxy.size.width * 0.88 + (drifting ? 14 : -28),
                        y: proxy.size.height * 0.84 + (drifting ? -28 : 16)
                    )

                LinearGradient(
                    colors: [
                        Color.white.opacity(isDark ? 0.06 : 0.26),
                        Color.clear,
                        Color.white.opacity(isDark ? 0.02 : 0.08)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
        }
        .ignoresSafeArea()
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 11).repeatForever(autoreverses: true)) {
                drifting = true
            }
        }
    }
}
