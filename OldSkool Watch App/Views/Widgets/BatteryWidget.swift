import SwiftUI
import WatchKit

struct BatteryWidget: TerminalWidget {
    let label = "BATT"
    let title = WidgetKind.battery.symbol
    @State private var batteryLevel = "--"
    
    var value: String { batteryLevel }
    
    var body: some View {
        TerminalWidgetRow(widget: self)
            .onAppear(perform: updateBatteryLevel)
            .onReceive(Timer.publish(every: 30, on: .main, in: .common).autoconnect()) { _ in
                updateBatteryLevel()
            }
    }
    
    private func updateBatteryLevel() {
        batteryLevel = Self.currentLevel()
    }
    
    /// e.g. "60%", "85% (charging)", or "--" when unknown
    static func currentLevel() -> String {
        #if DEBUG
        if DemoData.isEnabled { return DemoData.battery }
        #endif
        let device = WKInterfaceDevice.current()
        device.isBatteryMonitoringEnabled = true
        
        guard device.batteryLevel >= 0 else { return "--" }
        let level = Int((device.batteryLevel * 100).rounded())
        
        switch device.batteryState {
        case .charging: return "\(level)% (charging)"
        case .full: return "\(level)% (full)"
        case .unknown: return "\(level)% (?)"
        default: return "\(level)%"
        }
    }
}
