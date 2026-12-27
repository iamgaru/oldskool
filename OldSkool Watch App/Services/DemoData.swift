#if DEBUG
import Foundation

/// Debug builds only: launched with `--demo`, OldSkool starts from the default
/// rows and shows fixed sample values instead of asking for Health, location or
/// network access. Used to record the README walkthrough in the simulator.
enum DemoData {
    static let isEnabled = ProcessInfo.processInfo.arguments.contains("--demo")

    static let battery = "85%"

    @MainActor
    static func apply(to model: AppModel) {
        model.health.stepCount = 7377
        model.health.heartRate = 64
        model.health.activeEnergyBurned = 412
        model.health.exerciseMinutes = 32
        model.health.standHours = 9
        model.weather.temperature = "23°C"
        model.stocks.prices = ["AXQ.AX": "2.42", "ANT": "155.07", "SPCX": "154.00", "BHP.AX": "41.30"]
    }

    /// With `--demo-full`, all 10 rows, for the App Store screenshots
    static let isFull = ProcessInfo.processInfo.arguments.contains("--demo-full")

    /// Starts each recording from the same 8 rows, leaving room to add one,
    /// or from 10 rows with `--demo-full`
    static func resetLayout() {
        var layout = RowLayout(rows: [])
        var kinds: [WidgetKind] = [.time, .date, .battery, .weather, .steps, .heartRate]
        if isFull { kinds += [.activity, .system] }
        for kind in kinds {
            layout.add(kind)
        }
        layout.add(.stock, ticker: "AXQ.AX")
        layout.add(.stock, ticker: "ANT")
        UserDefaults.standard.set(layout.storedValue, forKey: RowLayout.storageKey)
    }
}
#endif
