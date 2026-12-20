import Foundation

/// Latest prices from Yahoo Finance, one per ticker.
@MainActor
final class StockService: ObservableObject {
    /// Formatted prices without currency, by ticker. Missing means no data yet.
    @Published var prices: [String: String] = [:]
    @Published private(set) var loadingTickers: Set<String> = []
    
    func needsData(_ ticker: String) -> Bool {
        prices[ticker] == nil
    }
    
    /// Fetches all tickers in parallel and forgets prices for tickers no longer shown.
    func fetchPrices(for tickers: [String]) async {
        prices = prices.filter { tickers.contains($0.key) }
        await withTaskGroup(of: Void.self) { group in
            for ticker in Set(tickers) {
                group.addTask { await self.fetchPrice(for: ticker) }
            }
        }
    }
    
    private func fetchPrice(for ticker: String) async {
        guard let path = ticker.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
              let url = URL(string: "https://query1.finance.yahoo.com/v8/finance/chart/\(path)") else {
            prices[ticker] = nil
            return
        }
        
        // Keep showing the last price during a background refresh
        if needsData(ticker) {
            loadingTickers.insert(ticker)
        }
        defer { loadingTickers.remove(ticker) }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let response = try JSONDecoder().decode(StockResponse.self, from: data)
            if let value = response.chart.result?.first?.meta?.regularMarketPrice {
                prices[ticker] = String(format: "%.2f", value)
            } else {
                print("[Stock] No price for \(ticker)")
                prices[ticker] = nil
            }
        } catch {
            // Interrupted by the app leaving the foreground: keep the last price
            guard !Task.isCancelled else { return }
            print("[Stock] Request for \(ticker) failed: \(error)")
            prices[ticker] = nil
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
