import SwiftUI
import WatchKit

struct BatteryWidget: TerminalWidget {
    let id = "battery"
    let label = "BATT"
    let title = "🔋"
    @State private var batteryLevel = ""
    @State var isLoading = false
    
    var value: String { batteryLevel }
    
    var body: some View {
        TerminalWidgetRow(widget: self)
            .onAppear {
                updateBatteryLevel()
            }
            .onReceive(Timer.publish(every: 30.0, on: .main, in: .common).autoconnect()) { _ in
                updateBatteryLevel()
            }
    }
    
    private func updateBatteryLevel() {
        let device = WKInterfaceDevice.current()
        device.isBatteryMonitoringEnabled = true
        
        let batteryValue = device.batteryLevel
        guard batteryValue >= 0 else {
            batteryLevel = "--"
            return
        }
        let level = Int((batteryValue * 100).rounded())
        let state = device.batteryState
        
        var stateString = ""
        switch state {
        case .charging:
            stateString = " (charging)"
        case .full:
            stateString = " (full)"
        case .unplugged:
            stateString = ""
        case .unknown:
            stateString = " (?)"
        @unknown default:
            stateString = ""
        }
        
        batteryLevel = "\(level)%\(stateString)"
    }
    
    func refresh() async {
        updateBatteryLevel()
    }
}