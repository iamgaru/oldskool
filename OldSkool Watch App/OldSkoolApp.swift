import SwiftUI

@main
struct OldSkoolApp: App {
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