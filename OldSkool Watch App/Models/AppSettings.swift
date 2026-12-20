import Foundation

/// Helpers for user settings, which are stored in UserDefaults through @AppStorage.
enum AppSettings {
    static let defaultStockTicker = "AXQ.AX"
    
    /// Settings from before rows were configurable, read once to build the first layout
    enum Legacy {
        static let stockTickerKey = "stockTicker"
        static let hiddenWidgetsKey = "hiddenWidgets"
    }
    
    /// Uppercases a ticker and drops spaces, e.g. " axq.ax " becomes "AXQ.AX".
    static func normalizedTicker(_ ticker: String) -> String {
        ticker.uppercased().filter { !$0.isWhitespace }
    }
    
    /// Row label for a ticker: the symbol without its exchange suffix, at most 4 characters.
    static func stockLabel(for ticker: String) -> String {
        let symbol = ticker.split(separator: ".").first.map(String.init) ?? ticker
        return String(symbol.prefix(4))
    }
}
