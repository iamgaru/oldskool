import SwiftUI

struct HeartRateWidget: TerminalWidget {
    let label = "BEAT"
    let title = "❤️"
    @ObservedObject var service: HealthService
    
    var value: String { service.heartRate.map { "\($0)bpm" } ?? "--" }
}
