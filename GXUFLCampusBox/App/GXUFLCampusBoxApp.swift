import SwiftUI

@main
struct GXUFLCampusBoxApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var model = AppModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .environment(\.locale, Locale(identifier: "zh_CN"))
                .preferredColorScheme(model.appearance.colorScheme)
                .onOpenURL { url in
                    CampusLinks.handle(url)
                }
        }
    }
}
