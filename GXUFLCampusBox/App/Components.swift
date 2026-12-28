import Foundation
import SwiftUI

struct ScreenHeading: View {
    let eyebrow: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(eyebrow)
                .font(.system(size: 10.5, weight: .bold))
                .tracking(1.6)
                .foregroundStyle(.secondary)
            Text(title)
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .tracking(-0.4)
                .foregroundStyle(.appInk)
            Text(subtitle)
                .font(.system(size: 13.5, weight: .medium))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct SheetHeader: View {
    let eyebrow: String
    let title: String

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text(eyebrow.uppercased())
                    .font(.system(size: 10, weight: .bold))
                    .tracking(1.5)
                    .foregroundStyle(.secondary)
                Text(title)
                    .font(.system(size: 27, weight: .bold, design: .rounded))
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                    .foregroundStyle(.appInk)
            }
            Spacer(minLength: 8)
            Button {
                Haptics.selection()
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 13, weight: .bold))
                    .frame(width: 38, height: 38)
            }
            .buttonStyle(.glass)
            .accessibilityLabel("关闭")
        }
    }
}

struct InfoChip: View {
    let symbol: String
    let text: String
    var tint: Color? = nil

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: symbol)
                .font(.system(size: 10, weight: .bold))
            Text(text)
                .font(.system(size: 11, weight: .semibold))
                .lineLimit(1)
        }
        .foregroundStyle(tint ?? Color.secondary)
        .padding(.horizontal, 9)
        .padding(.vertical, 5)
        .background(
            Capsule(style: .continuous)
                .fill((tint ?? Color.primary).opacity(0.09))
        )
    }
}

struct MetricTile: View {
    let symbol: String
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: symbol)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Text(value)
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .lineLimit(1)
                .minimumScaleFactor(0.72)
                .foregroundStyle(.appInk)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .glassSurface(radius: 22)
    }
}

struct InfoRow: View {
    let label: String
    let value: String
    var symbol: String? = nil

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            if let symbol {
                Image(systemName: symbol)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .frame(width: 18)
            }
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.secondary)
            Spacer(minLength: 12)
            Text(value.isEmpty ? "—" : value)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .multilineTextAlignment(.trailing)
                .foregroundStyle(.appInk)
        }
    }
}

struct EmptyStateCard: View {
    let symbol: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.system(size: 25, weight: .medium))
                .foregroundStyle(.secondary)
                .frame(width: 54, height: 54)
                .background(Circle().fill(Color.primary.opacity(0.06)))
            Text(title)
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundStyle(.appInk)
            Text(message)
                .font(.system(size: 12.5, weight: .medium))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .padding(.horizontal, 18)
        .glassSurface(radius: 28)
    }
}

struct GlassSegmentedPicker<Value: Hashable>: View {
    @Environment(\.colorScheme) private var colorScheme

    let options: [Value]
    @Binding var selection: Value
    let tint: Color
    let title: (Value) -> String

    @Namespace private var namespace

    init(
        options: [Value],
        selection: Binding<Value>,
        tint: Color,
        title: @escaping (Value) -> String
    ) {
        self.options = options
        self._selection = selection
        self.tint = tint
        self.title = title
    }

    var body: some View {
        HStack(spacing: 4) {
            ForEach(options, id: \.self) { option in
                let isSelected = option == selection
                Button {
                    Haptics.selection()
                    withAnimation(.spring(response: 0.36, dampingFraction: 0.82)) {
                        selection = option
                    }
                } label: {
                    Text(title(option))
                        .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                        .foregroundStyle(
                            isSelected
                                ? (colorScheme == .dark ? Color.black.opacity(0.82) : Color.white)
                                : Color.primary.opacity(0.62)
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background {
                            if isSelected {
                                Capsule(style: .continuous)
                                    .fill(tint)
                                    .matchedGeometryEffect(id: "glassSegment", in: namespace)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .glassSurface(radius: 24)
        .animation(.spring(response: 0.36, dampingFraction: 0.82), value: selection)
    }
}

struct GlassCard<Content: View>: View {
    var radius: CGFloat = 28
    var padding: CGFloat = 18
    var tint: Color? = nil
    let content: Content

    init(
        radius: CGFloat = 28,
        padding: CGFloat = 18,
        tint: Color? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.radius = radius
        self.padding = padding
        self.tint = tint
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassSurface(radius: radius, tint: tint)
    }
}
