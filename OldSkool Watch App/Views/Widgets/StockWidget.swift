import SwiftUI

struct StockWidget: TerminalWidget {
    let title = "📈"
    @ObservedObject var service: StockService
    
    var label: String { AppSettings.stockLabel(for: service.symbol) }
    var value: String { service.needsData ? "--" : "$\(service.price)" }
    var isLoading: Bool { service.isLoading }
}
