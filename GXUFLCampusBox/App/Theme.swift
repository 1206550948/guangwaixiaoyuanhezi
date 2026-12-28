import SwiftUI
import UIKit

enum AppTab: String, CaseIterable, Identifiable {
    case home
    case schedule
    case study
    case campus
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: return "首页"
        case .schedule: return "课表"
        case .study: return "学习"
        case .campus: return "校园"
        case .settings: return "我的"
        }
    }

    var symbol: String {
        switch self {
        case .home: return "house.fill"
        case .schedule: return "calendar.day.timeline.left"
        case .study: return "books.vertical.fill"
        case .campus: return "square.grid.2x2.fill"
        case .settings: return "slider.horizontal.3"
        }
    }
}

/// 主题背景上的点缀图案：原有四套配色保持纯净，新增的可爱系主题带对应小图案。
enum BackdropMotif {
    case plain
    case bow
    case paw
    case hearts
    case stars
}

enum AppPalette: String, CaseIterable, Identifiable {
    case aurora
    case sunset
    case sea
    case mint
    case bow
    case puppy
    case peach
    case starry

    var id: String { rawValue }

    var name: String {
        switch self {
        case .aurora: return "极光"
        case .sunset: return "晚霞"
        case .sea: return "海盐"
        case .mint: return "青柠"
        case .bow: return "蝴蝶结"
        case .puppy: return "小狗"
        case .peach: return "蜜桃"
        case .starry: return "星夜"
        }
    }

    var subtitle: String {
        switch self {
        case .aurora: return "蓝紫与薄荷"
        case .sunset: return "珊瑚与杏橙"
        case .sea: return "清澈的湖蓝"
        case .mint: return "新叶与暖黄"
        case .bow: return "粉嫩蝴蝶结与奶油"
        case .puppy: return "奶油与焦糖"
        case .peach: return "蜜桃粉与奶盖"
        case .starry: return "靛紫与星光"
        }
    }

    /// 背景图案（AuroraBackdrop 按此绘制静态点缀）。
    var motif: BackdropMotif {
        switch self {
        case .aurora, .sunset, .sea, .mint: return .plain
        case .bow: return .bow
        case .puppy: return .paw
        case .peach: return .hearts
        case .starry: return .stars
        }
    }

    /// 设置页色板上给主题系配色加的小图标（普通配色不加）。
    var motifSymbol: String? {
        switch motif {
        case .plain: return nil
        case .bow: return "heart.fill"
        case .paw: return "pawprint.fill"
        case .hearts: return "heart.circle.fill"
        case .stars: return "sparkles"
        }
    }

    private static func adaptive(light: String, dark: String) -> Color {
        Color(uiColor: UIColor { traits in
            UIColor(hex: traits.userInterfaceStyle == .dark ? dark : light)
        })
    }

    var primary: Color {
        switch self {
        case .aurora: return Self.adaptive(light: "#3B62FF", dark: "#7D9BFF")
        case .sunset: return Self.adaptive(light: "#E85E36", dark: "#FF8D68")
        case .sea: return Self.adaptive(light: "#0B7ED4", dark: "#63BCFF")
        case .mint: return Self.adaptive(light: "#0C9B6B", dark: "#5CD8A6")
        case .bow: return Self.adaptive(light: "#E94F91", dark: "#FF8FB8")
        case .puppy: return Self.adaptive(light: "#B06A38", dark: "#E8A76E")
        case .peach: return Self.adaptive(light: "#F96B86", dark: "#FF96A8")
        case .starry: return Self.adaptive(light: "#5357D9", dark: "#8E92FF")
        }
    }

    /// 用于实心主色背景上的文字和图标；深色模式改用深墨色以保持对比度。
    var onPrimary: Color {
        Self.adaptive(light: "#FFFFFF", dark: "#07111F")
    }

    var secondary: Color {
        switch self {
        case .aurora: return Self.adaptive(light: "#39C7B6", dark: "#5BE0D2")
        case .sunset: return Self.adaptive(light: "#F3A13E", dark: "#FFD27A")
        case .sea: return Self.adaptive(light: "#34C6DA", dark: "#73E3F0")
        case .mint: return Self.adaptive(light: "#9FCE4D", dark: "#C6E777")
        case .bow: return Self.adaptive(light: "#FFA8CC", dark: "#FFB7D5")
        case .puppy: return Self.adaptive(light: "#F2C27C", dark: "#F7D49A")
        case .peach: return Self.adaptive(light: "#FFB4A2", dark: "#FFC2B3")
        case .starry: return Self.adaptive(light: "#8C7BFF", dark: "#B3A6FF")
        }
    }

    var highlight: Color {
        switch self {
        case .aurora: return Self.adaptive(light: "#F0A4D4", dark: "#F8B4DF")
        case .sunset: return Self.adaptive(light: "#F07CA8", dark: "#FFA0C6")
        case .sea: return Self.adaptive(light: "#82B2FF", dark: "#9CC8FF")
        case .mint: return Self.adaptive(light: "#EFD57C", dark: "#FFE695")
        case .bow: return Self.adaptive(light: "#FFD86E", dark: "#FFE38F")
        case .puppy: return Self.adaptive(light: "#FFE6BE", dark: "#FFE9CC")
        case .peach: return Self.adaptive(light: "#FFE59A", dark: "#FFE8A8")
        case .starry: return Self.adaptive(light: "#FFD36B", dark: "#FFE08A")
        }
    }

    var lightTop: Color {
        switch self {
        case .aurora: return Color(hex: "#F4F7FF")
        case .sunset: return Color(hex: "#FFF6EF")
        case .sea: return Color(hex: "#F1F9FF")
        case .mint: return Color(hex: "#F4FAEF")
        case .bow: return Color(hex: "#FFF5FA")
        case .puppy: return Color(hex: "#FFFBF4")
        case .peach: return Color(hex: "#FFF4F2")
        case .starry: return Color(hex: "#F5F4FF")
        }
    }

    var lightBottom: Color {
        switch self {
        case .aurora: return Color(hex: "#EAF1FF")
        case .sunset: return Color(hex: "#FFECE2")
        case .sea: return Color(hex: "#E7F4FF")
        case .mint: return Color(hex: "#ECF6E4")
        case .bow: return Color(hex: "#FFE3F0")
        case .puppy: return Color(hex: "#FFF0DC")
        case .peach: return Color(hex: "#FFE4E6")
        case .starry: return Color(hex: "#E9E7FF")
        }
    }

    var darkTop: Color {
        switch self {
        case .aurora: return Color(hex: "#07111F")
        case .sunset: return Color(hex: "#1A0C0B")
        case .sea: return Color(hex: "#041322")
        case .mint: return Color(hex: "#061611")
        case .bow: return Color(hex: "#241019")
        case .puppy: return Color(hex: "#22150D")
        case .peach: return Color(hex: "#261015")
        case .starry: return Color(hex: "#0B0B22")
        }
    }

    var darkBottom: Color {
        switch self {
        case .aurora: return Color(hex: "#0B1529")
        case .sunset: return Color(hex: "#29140E")
        case .sea: return Color(hex: "#071C2D")
        case .mint: return Color(hex: "#0A2119")
        case .bow: return Color(hex: "#3A1529")
        case .puppy: return Color(hex: "#35200F")
        case .peach: return Color(hex: "#3B1B22")
        case .starry: return Color(hex: "#18143C")
        }
    }
}

enum AppearanceMode: String, CaseIterable, Codable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: return "跟随系统"
        case .light: return "浅色"
        case .dark: return "深色"
        }
    }

    var symbol: String {
        switch self {
        case .system: return "circle.lefthalf.filled"
        case .light: return "sun.max.fill"
        case .dark: return "moon.stars.fill"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

/// 字体颜色：默认跟随系统墨色，其余为可选色调（浅色 / 深色模式各有一套保证对比度的取值）。
enum TextTone: String, CaseIterable, Identifiable {
    case standard
    case ink
    case slate
    case navy
    case cocoa
    case plum
    case accent

    var id: String { rawValue }

    var name: String {
        switch self {
        case .standard: return "默认"
        case .ink: return "墨黑"
        case .slate: return "深灰"
        case .navy: return "藏蓝"
        case .cocoa: return "咖啡"
        case .plum: return "莓紫"
        case .accent: return "主题色"
        }
    }

    /// 正文字色：设置页色块、选中态、实际文字颜色都以它为准。
    func color(palette: AppPalette, isDark: Bool) -> Color {
        switch self {
        case .standard:
            return isDark ? Color(hex: "#FFFFFF") : Color(hex: "#0D1730")
        case .ink:
            return isDark ? Color(hex: "#F4F6FA") : Color(hex: "#121318")
        case .slate:
            return isDark ? Color(hex: "#D7DCE8") : Color(hex: "#4B5262")
        case .navy:
            return isDark ? Color(hex: "#C2D6FF") : Color(hex: "#1D3B6F")
        case .cocoa:
            return isDark ? Color(hex: "#F1D5B8") : Color(hex: "#5B3A22")
        case .plum:
            return isDark ? Color(hex: "#F3C9F1") : Color(hex: "#5E2A5C")
        case .accent:
            return palette.primary
        }
    }

    /// 设置页色块上的圆点颜色（固定用浅色变体，主题色跟随当前配色主色）。
    func swatch(palette: AppPalette) -> Color {
        switch self {
        case .standard: return Color(hex: "#0D1730")
        case .ink: return Color(hex: "#121318")
        case .slate: return Color(hex: "#4B5262")
        case .navy: return Color(hex: "#1D3B6F")
        case .cocoa: return Color(hex: "#5B3A22")
        case .plum: return Color(hex: "#5E2A5C")
        case .accent: return palette.primary
        }
    }
}

/// 全局外观偏好（字体颜色、界面透明度）通过环境注入，卡片与文字统一下发。
private struct AppInkKey: EnvironmentKey {
    static let defaultValue: Color = Color(uiColor: .label)
}

private struct SurfaceTransparencyKey: EnvironmentKey {
    static let defaultValue: Double = 1
}

extension EnvironmentValues {
    var appInk: Color {
        get { self[AppInkKey.self] }
        set { self[AppInkKey.self] = newValue }
    }

    /// 1 = 最通透（默认液态玻璃）；数值越低，卡片越实、背景光斑与点缀图案越淡。
    var surfaceTransparency: Double {
        get { self[SurfaceTransparencyKey.self] }
        set { self[SurfaceTransparencyKey.self] = newValue }
    }
}

/// 用 ShapeStyle 读取环境里的字体颜色，这样各页面只需 `.foregroundStyle(.appInk)`。
struct AppInkStyle: ShapeStyle {
    func resolve(in environment: EnvironmentValues) -> Color {
        environment.appInk
    }
}

extension ShapeStyle where Self == AppInkStyle {
    static var appInk: AppInkStyle { AppInkStyle() }
}

/// 卡片“实色”程度换算：透明度越低，覆盖在玻璃上的柔光底越明显（0...1）。
func surfaceVeilOpacity(transparency: Double, isDark: Bool) -> Double {
    let t = min(1, max(0.3, transparency))
    return (1 - t) * (isDark ? 0.50 : 0.72)
}

/// 背景光斑与点缀图案随透明度整体衰减：100% 时保持原样，30% 时约为原来的 0.615。
func surfaceBackdropFactor(transparency: Double) -> Double {
    let t = min(1, max(0.3, transparency))
    return 0.45 + 0.55 * t
}

extension UIColor {
    convenience init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)
        var red: UInt64 = 0
        var green: UInt64 = 0
        var blue: UInt64 = 0
        var alpha: UInt64 = 255
        switch cleaned.count {
        case 8:
            red = (value >> 24) & 0xFF
            green = (value >> 16) & 0xFF
            blue = (value >> 8) & 0xFF
            alpha = value & 0xFF
        case 6:
            red = (value >> 16) & 0xFF
            green = (value >> 8) & 0xFF
            blue = value & 0xFF
        default:
            red = 0
            green = 0
            blue = 0
        }
        self.init(
            red: CGFloat(red) / 255.0,
            green: CGFloat(green) / 255.0,
            blue: CGFloat(blue) / 255.0,
            alpha: CGFloat(alpha) / 255.0
        )
    }
}

extension Color {
    init(hex: String) {
        self.init(uiColor: UIColor(hex: hex))
    }
}

/// 原生 Liquid Glass 卡片。所有玻璃表面都直接调用 iOS 26 的 glassEffect。
/// 只做视觉玻璃，不再叠加 `.interactive()`：交互反馈统一交给 PressableStyle，
/// 避免交互式玻璃接管手势导致按钮局部点不动，也减少滚动时的额外合成开销。
struct GlassSurfaceModifier: ViewModifier {
    var radius: CGFloat = 28
    var tint: Color?
    var interactive: Bool = false

    @Environment(\.surfaceTransparency) private var transparency
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        let dark = colorScheme == .dark
        // 透明度越低，卡片越多一层白色（深色模式为黑色）柔光底，看起来更“实”。
        let veil = (dark ? Color.black : Color.white)
            .opacity(surfaceVeilOpacity(transparency: transparency, isDark: dark))
        if let tint {
            content
                .background(shape.fill(veil))
                .glassEffect(.regular.tint(tint), in: shape)
        } else {
            content
                .background(shape.fill(veil))
                .glassEffect(.regular, in: shape)
        }
    }
}

extension View {
    func glassSurface(radius: CGFloat = 28, tint: Color? = nil, interactive: Bool = false) -> some View {
        modifier(GlassSurfaceModifier(radius: radius, tint: tint, interactive: interactive))
    }
}

struct PressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.975 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct FillButtonStyle: ButtonStyle {
    var color: Color
    var foreground: Color = .white

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13.5, weight: .semibold, design: .rounded))
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .foregroundStyle(foreground)
            .background(
                Capsule(style: .continuous)
                    .fill(color.opacity(configuration.isPressed ? 0.82 : 1))
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}
