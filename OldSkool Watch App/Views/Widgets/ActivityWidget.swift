import SwiftUI

/// Active calories / exercise minutes / stand hours
struct ActivityWidget: TerminalWidget {
    let label = "ACTV"
    let title = WidgetKind.activity.symbol
    @ObservedObject var service: HealthService
    
    var value: String {
        [service.activeEnergyBurned, service.exerciseMinutes, service.standHours]
            .map { $0.map { "\($0)" } ?? "--" }
            .joined(separator: "/")
    }
}
