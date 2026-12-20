import SwiftUI

struct StepsWidget: TerminalWidget {
    let label = "STEP"
    let title = "👣"
    @ObservedObject var service: HealthService
    
    var value: String { service.stepCount.map { "\($0)" } ?? "--" }
}
