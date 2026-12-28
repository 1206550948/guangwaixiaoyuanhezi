import UIKit

enum Haptics {
    private static var isEnabled: Bool {
        let defaults = UserDefaults.standard
        if defaults.object(forKey: "native.haptics.v1") == nil { return true }
        return defaults.bool(forKey: "native.haptics.v1")
    }

    static func soft(intensity: CGFloat = 0.58) {
        guard isEnabled, Thread.isMainThread else { return }
        let generator = UIImpactFeedbackGenerator(style: .soft)
        generator.prepare()
        generator.impactOccurred(intensity: intensity)
    }

    static func light() {
        guard isEnabled, Thread.isMainThread else { return }
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred(intensity: 0.6)
    }

    static func medium() {
        guard isEnabled, Thread.isMainThread else { return }
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.prepare()
        generator.impactOccurred(intensity: 0.7)
    }

    /// 偏「硬」的短促敲击感，用于长按进入拖动模式这类明确的模式切换。
    static func rigid(intensity: CGFloat = 0.8) {
        guard isEnabled, Thread.isMainThread else { return }
        let generator = UIImpactFeedbackGenerator(style: .rigid)
        generator.prepare()
        generator.impactOccurred(intensity: intensity)
    }

    static func selection() {
        guard isEnabled, Thread.isMainThread else { return }
        UISelectionFeedbackGenerator().selectionChanged()
    }

    static func success() {
        guard isEnabled, Thread.isMainThread else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func error() {
        guard isEnabled, Thread.isMainThread else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.error)
    }
}
