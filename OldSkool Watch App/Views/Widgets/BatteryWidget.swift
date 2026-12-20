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
        let device = WKInterfaceDevice.current()
        device.isBatteryMonitoringEnabled = true
        
        guard device.batteryLevel >= 0 else {
            batteryLevel = "--"
            return
        }
        let level = Int((device.batteryLevel * 100).rounded())
        
        switch device.batteryState {
        case .charging: batteryLevel = "\(level)% (charging)"
        case .full: batteryLevel = "\(level)% (full)"
        case .unknown: batteryLevel = "\(level)% (?)"
        default: batteryLevel = "\(level)%"
        }
    }
}
