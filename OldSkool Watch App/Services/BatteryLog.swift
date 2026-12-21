#if PERSONAL_BUILD
import Foundation
import WatchKit

/// Personal builds only: appends a battery reading to Documents/battery.csv
/// every minute while the app is running, to measure what Always on costs.
/// Copy it off the watch with `xcrun devicectl device copy from`.
@MainActor
final class BatteryLog {
    static let shared = BatteryLog()

    private var task: Task<Void, Never>?
    private let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("battery.csv")
    private let formatter = ISO8601DateFormatter()

    func start() {
        guard task == nil else { return }
        record("launch")
        task = Task {
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 60 * 1_000_000_000)
                record("tick")
            }
        }
    }

    /// One line: time, battery %, battery state, Always on running, event
    func record(_ event: String) {
        let device = WKInterfaceDevice.current()
        device.isBatteryMonitoringEnabled = true
        let level = device.batteryLevel >= 0 ? String(Int((device.batteryLevel * 100).rounded())) : ""
        let state: String
        switch device.batteryState {
        case .charging: state = "charging"
        case .full: state = "full"
        case .unplugged: state = "unplugged"
        default: state = "unknown"
        }
        let line = "\(formatter.string(from: Date())),\(level),\(state),\(KeepAwakeSession.shared.isRunning ? 1 : 0),\(event)\n"

        if !FileManager.default.fileExists(atPath: url.path) {
            try? "time,battery,state,alwaysOn,event\n".write(to: url, atomically: true, encoding: .utf8)
        }
        guard let handle = try? FileHandle(forWritingTo: url) else { return }
        defer { try? handle.close() }
        _ = try? handle.seekToEnd()
        try? handle.write(contentsOf: Data(line.utf8))
    }
}
#endif
