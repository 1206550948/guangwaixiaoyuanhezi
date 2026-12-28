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
