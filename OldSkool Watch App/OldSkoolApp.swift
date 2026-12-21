import SwiftUI

@main
struct OldSkoolApp: App {
    init() {
        #if DEBUG
        if DemoData.isEnabled {
            DemoData.resetLayout()
        }
        #endif
        #if PERSONAL_BUILD
        // `--always-on=on` or `=off` sets the switch when launched with
        // devicectl, so battery tests can change it without touching the watch
        if let argument = ProcessInfo.processInfo.arguments.first(where: { $0.hasPrefix("--always-on=") }) {
            UserDefaults.standard.set(argument == "--always-on=on", forKey: KeepAwakeSession.storageKey)
        }
        BatteryLog.shared.start()
        #endif
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        // Keeps complications current while the app is closed
        .backgroundTask(.appRefresh(AppModel.backgroundRefreshID)) { _ in
            await AppModel.shared.refreshInBackground()
        }
    }
}