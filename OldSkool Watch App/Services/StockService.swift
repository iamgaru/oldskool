import Foundation

/// Latest price for one ticker from Yahoo Finance.
@MainActor
final class StockService: ObservableObject {
    @Published private(set) var symbol: String
    /// Formatted price without currency, or "--" when there is none
    @Published var price = "--"
    @Published private(set) var isLoading = false
    
    var needsData: Bool { price == "--" }
    
    init(symbol: String = UserDefaults.standard.string(forKey: AppSettings.stockTickerKey) ?? AppSettings.defaultStockTicker) {
        self.symbol = symbol
    }
    
    /// Switches ticker, clearing the old price so it is never shown under the new label.
    func setSymbol(_ newSymbol: String) {
        guard newSymbol != symbol else { return }
        symbol = newSymbol
        price = "--"
    }
    
    func fetchPrice() async {
        let requested = symbol
        guard let path = requested.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
              let url = URL(string: "https://query1.finance.yahoo.com/v8/finance/chart/\(path)") else {
            price = "--"
            return
        }
        
        // Keep showing the last price during a background refresh
        isLoading = needsData
        defer { isLoading = false }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let response = try JSONDecoder().decode(StockResponse.self, from: data)
            // The ticker changed while this request was in flight
            guard requested == symbol else { return }
            if let value = response.chart.result?.first?.meta?.regularMarketPrice {
                price = String(format: "%.2f", value)
            } else {
                print("[Stock] No price for \(requested)")
                price = "--"
            }
        } catch {
            // Interrupted by the app leaving the foreground, or ticker changed: keep the last price
            guard !Task.isCancelled, requested == symbol else { return }
            print("[Stock] Request for \(requested) failed: \(error)")
            price = "--"
        }
    }
}

private struct StockResponse: Decodable {
    struct Chart: Decodable {
        let result: [Result]?
    }
    struct Result: Decodable {
        let meta: Meta?
    }
    struct Meta: Decodable {
        let regularMarketPrice: Double?
    }
    
    let chart: Chart
}
