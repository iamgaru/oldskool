import Foundation

/// User settings, stored in UserDefaults through @AppStorage.
enum AppSettings {
    static let stockTickerKey = "stockTicker"
    static let defaultStockTicker = "AXQ.AX"
    
    /// Comma-separated raw values of hidden rows
    static let hiddenWidgetsKey = "hiddenWidgets"
    
    static func hiddenWidgets(from storedValue: String) -> Set<WidgetKind> {
        Set(storedValue.split(separator: ",").compactMap { WidgetKind(rawValue: String($0)) })
    }
    
    static func storedValue(forHidden hidden: Set<WidgetKind>) -> String {
        WidgetKind.allCases.filter(hidden.contains).map(\.rawValue).joined(separator: ",")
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
