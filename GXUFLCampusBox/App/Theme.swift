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

enum AppPalette: String, CaseIterable, Identifiable {
    case aurora
    case sunset
    case sea
    case mint

    var id: String { rawValue }

    var name: String {
        switch self {
        case .aurora: return "极光"
        case .sunset: return "晚霞"
        case .sea: return "海盐"
        case .mint: return "青柠"
        }
    }

    var subtitle: String {
        switch self {
        case .aurora: return "蓝紫与薄荷"
        case .sunset: return "珊瑚与杏橙"
        case .sea: return "清澈的湖蓝"
        case .mint: return "新叶与暖黄"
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
        }
    }

    var highlight: Color {
        switch self {
        case .aurora: return Self.adaptive(light: "#F0A4D4", dark: "#F8B4DF")
        case .sunset: return Self.adaptive(light: "#F07CA8", dark: "#FFA0C6")
        case .sea: return Self.adaptive(light: "#82B2FF", dark: "#9CC8FF")
        case .mint: return Self.adaptive(light: "#EFD57C", dark: "#FFE695")
        }
    }

    var lightTop: Color {
        switch self {
        case .aurora: return Color(hex: "#F4F7FF")
        case .sunset: return Color(hex: "#FFF6EF")
        case .sea: return Color(hex: "#F1F9FF")
        case .mint: return Color(hex: "#F4FAEF")
        }
    }

    var lightBottom: Color {
        switch self {
        case .aurora: return Color(hex: "#EAF1FF")
        case .sunset: return Color(hex: "#FFECE2")
        case .sea: return Color(hex: "#E7F4FF")
        case .mint: return Color(hex: "#ECF6E4")
        }
    }

    var darkTop: Color {
        switch self {
        case .aurora: return Color(hex: "#07111F")
        case .sunset: return Color(hex: "#1A0C0B")
        case .sea: return Color(hex: "#041322")
        case .mint: return Color(hex: "#061611")
        }
    }

    var darkBottom: Color {
        switch self {
        case .aurora: return Color(hex: "#0B1529")
        case .sunset: return Color(hex: "#29140E")
        case .sea: return Color(hex: "#071C2D")
        case .mint: return Color(hex: "#0A2119")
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
struct GlassSurfaceModifier: ViewModifier {
    var radius: CGFloat = 28
    var tint: Color?
    var interactive: Bool = false

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        if let tint {
            if interactive {
                content.glassEffect(.regular.tint(tint).interactive(), in: shape)
            } else {
                content.glassEffect(.regular.tint(tint), in: shape)
            }
        } else {
            if interactive {
                content.glassEffect(.regular.interactive(), in: shape)
            } else {
                content.glassEffect(.regular, in: shape)
            }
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
            .animation(.spring(response: 0.28, dampingFraction: 0.72), value: configuration.isPressed)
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
            .animation(.spring(response: 0.26, dampingFraction: 0.72), value: configuration.isPressed)
    }
}
