import SwiftUI

struct StockWidget: TerminalWidget {
    let title = WidgetKind.stock.symbol
    @ObservedObject var service: StockService
    let ticker: String
    
    var label: String { AppSettings.stockLabel(for: ticker) }
    var value: String { service.prices[ticker].map { "$\($0)" } ?? "--" }
    var isLoading: Bool { service.loadingTickers.contains(ticker) }
}
