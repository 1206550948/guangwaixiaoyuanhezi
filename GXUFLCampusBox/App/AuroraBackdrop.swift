import SwiftUI

/// 静态极光背景：用径向渐变代替大半径实时模糊与常驻位移动画，
/// 避免每一帧都重新计算整屏模糊（这是之前滑动掉帧的主要原因）。
/// 新增的可爱系主题（蝴蝶结 / 小狗 / 蜜桃 / 星夜）再叠一层静态小图案。
struct AuroraBackdrop: View {
    let palette: AppPalette
    let isDark: Bool

    @Environment(\.surfaceTransparency) private var transparency

    var body: some View {
        let factor = surfaceBackdropFactor(transparency: transparency)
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
                    palette.primary.opacity((isDark ? 0.42 : 0.34) * factor),
                    palette.primary.opacity(0)
                ],
                center: UnitPoint(x: 0.94, y: 0.06),
                startRadius: 0,
                endRadius: 520
            )

            RadialGradient(
                colors: [
                    palette.secondary.opacity((isDark ? 0.30 : 0.40) * factor),
                    palette.secondary.opacity(0)
                ],
                center: UnitPoint(x: 0.02, y: 0.44),
                startRadius: 0,
                endRadius: 500
            )

            RadialGradient(
                colors: [
                    palette.highlight.opacity((isDark ? 0.26 : 0.42) * factor),
                    palette.highlight.opacity(0)
                ],
                center: UnitPoint(x: 0.90, y: 0.88),
                startRadius: 0,
                endRadius: 480
            )

            LinearGradient(
                colors: [
                    Color.white.opacity((isDark ? 0.06 : 0.24) * factor),
                    Color.clear,
                    Color.white.opacity((isDark ? 0.02 : 0.08) * factor)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            if palette.motif != .plain {
                BackdropMotifLayer(
                    motif: palette.motif,
                    tint: palette.primary,
                    accent: palette.highlight,
                    isDark: isDark
                )
                .opacity(factor)
            }
        }
        .ignoresSafeArea()
    }
}

/// 主题点缀图案：一次性静态绘制（Canvas 只在尺寸或状态变化时重绘），不参与动画，开销很低。
private struct BackdropMotifLayer: View {
    let motif: BackdropMotif
    let tint: Color
    let accent: Color
    let isDark: Bool

    /// 固定分布的图案（归一化坐标、尺寸、旋转角度），不用随机数，每次绘制完全一致。
    private static let spots: [(x: CGFloat, y: CGFloat, size: CGFloat, angle: Double)] = [
        (0.08, 0.10, 20, -14),
        (0.86, 0.06, 15, 12),
        (0.93, 0.27, 18, -8),
        (0.70, 0.19, 11, 20),
        (0.10, 0.34, 13, 16),
        (0.24, 0.55, 17, -18),
        (0.80, 0.50, 21, 10),
        (0.90, 0.70, 13, -12),
        (0.62, 0.78, 14, 22),
        (0.14, 0.83, 19, 8),
        (0.40, 0.92, 12, -20),
        (0.55, 0.64, 10, 14),
    ]

    var body: some View {
        Canvas { context, size in
            let strength: Double = isDark ? 0.17 : 0.20
            for (index, spot) in Self.spots.enumerated() {
                let point = CGPoint(x: spot.x * size.width, y: spot.y * size.height)
                let color = (index % 3 == 1 ? accent : tint).opacity(strength)
                var layer = context
                layer.translateBy(x: point.x, y: point.y)
                layer.rotate(by: .degrees(spot.angle))
                draw(motif: motif, radius: spot.size / 2, in: &layer, color: color)
            }
        }
        .allowsHitTesting(false)
    }

    private func draw(motif: BackdropMotif, radius: CGFloat, in context: inout GraphicsContext, color: Color) {
        switch motif {
        case .plain:
            break
        case .bow:
            drawBow(radius: radius, in: &context, color: color)
        case .paw:
            drawPaw(radius: radius, in: &context, color: color)
        case .hearts:
            drawHeart(radius: radius, in: &context, color: color)
        case .stars:
            drawStar(radius: radius, in: &context, color: color)
        }
    }

    /// 蝴蝶结：左右两个三角结 + 中间的结扣。
    private func drawBow(radius r: CGFloat, in context: inout GraphicsContext, color: Color) {
        var bow = Path()
        bow.move(to: CGPoint(x: 0, y: 0))
        bow.addLine(to: CGPoint(x: -1.15 * r, y: -0.62 * r))
        bow.addLine(to: CGPoint(x: -1.15 * r, y: 0.62 * r))
        bow.closeSubpath()
        bow.move(to: CGPoint(x: 0, y: 0))
        bow.addLine(to: CGPoint(x: 1.15 * r, y: -0.62 * r))
        bow.addLine(to: CGPoint(x: 1.15 * r, y: 0.62 * r))
        bow.closeSubpath()
        context.fill(bow, with: .color(color))
        context.fill(
            Path(ellipseIn: CGRect(x: -0.26 * r, y: -0.34 * r, width: 0.52 * r, height: 0.68 * r)),
            with: .color(color)
        )
    }

    /// 小狗爪印：一块掌垫 + 四个脚趾。
    private func drawPaw(radius r: CGFloat, in context: inout GraphicsContext, color: Color) {
        context.fill(
            Path(ellipseIn: CGRect(x: -0.78 * r, y: -0.05 * r, width: 1.56 * r, height: 1.3 * r)),
            with: .color(color)
        )
        let toes: [(CGFloat, CGFloat)] = [(-1.02, -0.42), (-0.38, -0.92), (0.38, -0.92), (1.02, -0.42)]
        let toeRadius = 0.36 * r
        for toe in toes {
            context.fill(
                Path(ellipseIn: CGRect(
                    x: toe.0 * r - toeRadius,
                    y: toe.1 * r - toeRadius,
                    width: toeRadius * 2,
                    height: toeRadius * 2
                )),
                with: .color(color)
            )
        }
    }

    /// 爱心：两个圆 + 一个朝下的三角。
    private func drawHeart(radius r: CGFloat, in context: inout GraphicsContext, color: Color) {
        context.fill(
            Path(ellipseIn: CGRect(x: -1.08 * r, y: -0.92 * r, width: 1.12 * r, height: 1.12 * r)),
            with: .color(color)
        )
        context.fill(
            Path(ellipseIn: CGRect(x: -0.04 * r, y: -0.92 * r, width: 1.12 * r, height: 1.12 * r)),
            with: .color(color)
        )
        var tip = Path()
        tip.move(to: CGPoint(x: -1.0 * r, y: -0.12 * r))
        tip.addLine(to: CGPoint(x: 1.0 * r, y: -0.12 * r))
        tip.addLine(to: CGPoint(x: 0, y: 1.18 * r))
        tip.closeSubpath()
        context.fill(tip, with: .color(color))
    }

    /// 五角星。
    private func drawStar(radius r: CGFloat, in context: inout GraphicsContext, color: Color) {
        var path = Path()
        for i in 0..<10 {
            let angle = Double(i) * .pi / 5 - .pi / 2
            let length = i % 2 == 0 ? r : r * 0.44
            let point = CGPoint(x: CGFloat(cos(angle)) * length, y: CGFloat(sin(angle)) * length)
            if i == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        path.closeSubpath()
        context.fill(path, with: .color(color))
    }
}
