import SwiftUI

/// One row on the main screen.
struct RowConfig: Codable, Identifiable, Hashable {
    var id = UUID()
    var kind: WidgetKind
    /// Set for stock rows only
    var ticker: String?
    
    /// Short name for lists in Settings
    var displayName: String {
        kind == .stock ? (ticker ?? kind.displayName) : kind.displayName
    }
}

/// The rows the user has chosen, in order, and the rules for changing them.
struct RowLayout: Equatable {
    static let storageKey = "rowLayout"
    /// Fits the main screen; complications show them three at a time, the fourth only row 10
    static let maxRows = 10
    /// Each stock is a separate network request
    static let maxStocks = 4
    
    private(set) var rows: [RowConfig]
    
    init(rows: [RowConfig]) {
        self.rows = rows
    }
    
    /// Every row type once, in the standard order.
    static func standard(ticker: String = AppSettings.defaultStockTicker,
                         hidden: Set<WidgetKind> = []) -> RowLayout {
        RowLayout(rows: WidgetKind.allCases
            .filter { !hidden.contains($0) }
            .map { RowConfig(kind: $0, ticker: $0 == .stock ? ticker : nil) })
    }
    
    // MARK: Storage
    
    /// Decodes a stored layout. With nothing stored yet, builds one from the
    /// older ticker and hidden-row settings so existing choices carry over.
    init(storedValue: String, defaults: UserDefaults = .standard) {
        if let data = storedValue.data(using: .utf8),
           let rows = try? JSONDecoder().decode([RowConfig].self, from: data) {
            self.rows = rows
            return
        }
        let ticker = defaults.string(forKey: AppSettings.Legacy.stockTickerKey) ?? AppSettings.defaultStockTicker
        let hidden = Set((defaults.string(forKey: AppSettings.Legacy.hiddenWidgetsKey) ?? "")
            .split(separator: ",")
            .compactMap { WidgetKind(rawValue: String($0)) })
        self = .standard(ticker: ticker, hidden: hidden)
    }
    
    var storedValue: String {
        guard let data = try? JSONEncoder().encode(rows) else { return "" }
        return String(decoding: data, as: UTF8.self)
    }
    
    // MARK: Queries
    
    /// True when the rows match `standard()`, ignoring row IDs
    var isStandard: Bool {
        rows.map { [$0.kind.rawValue, $0.ticker ?? ""] } == Self.standard().rows.map { [$0.kind.rawValue, $0.ticker ?? ""] }
    }
    
    var isFull: Bool { rows.count >= Self.maxRows }
    
    var stockTickers: [String] {
        rows.compactMap { $0.kind == .stock ? $0.ticker : nil }
    }
    
    func contains(_ kind: WidgetKind) -> Bool {
        rows.contains { $0.kind == kind }
    }
    
    func canAdd(_ kind: WidgetKind) -> Bool {
        guard !isFull else { return false }
        if kind == .stock {
            return stockTickers.count < Self.maxStocks
        }
        return !contains(kind)
    }
    
    var addableKinds: [WidgetKind] {
        WidgetKind.allCases.filter(canAdd)
    }
    
    func row(withID id: RowConfig.ID) -> RowConfig? {
        rows.first { $0.id == id }
    }
    
    /// Why a ticker cannot be used, or nil if it can.
    func tickerProblem(_ ticker: String, excluding id: RowConfig.ID? = nil) -> String? {
        let ticker = AppSettings.normalizedTicker(ticker)
        if ticker.isEmpty {
            return "Enter a ticker"
        }
        if rows.contains(where: { $0.id != id && $0.kind == .stock && $0.ticker == ticker }) {
            return "\(ticker) is already shown"
        }
        return nil
    }
    
    // MARK: Changes
    
    /// Adds a row at the bottom. Returns false if the rules do not allow it.
    @discardableResult
    mutating func add(_ kind: WidgetKind, ticker: String? = nil) -> Bool {
        guard canAdd(kind) else { return false }
        if kind == .stock {
            guard let ticker, tickerProblem(ticker) == nil else { return false }
            rows.append(RowConfig(kind: .stock, ticker: AppSettings.normalizedTicker(ticker)))
        } else {
            rows.append(RowConfig(kind: kind))
        }
        return true
    }
    
    @discardableResult
    mutating func setTicker(_ ticker: String, forRow id: RowConfig.ID) -> Bool {
        guard let index = rows.firstIndex(where: { $0.id == id }),
              rows[index].kind == .stock,
              tickerProblem(ticker, excluding: id) == nil else { return false }
        rows[index].ticker = AppSettings.normalizedTicker(ticker)
        return true
    }
    
    mutating func move(fromOffsets source: IndexSet, toOffset destination: Int) {
        rows.move(fromOffsets: source, toOffset: destination)
    }
    
    /// Moves a row one place up (-1) or down (+1).
    mutating func move(rowWithID id: RowConfig.ID, by offset: Int) {
        guard let index = rows.firstIndex(where: { $0.id == id }) else { return }
        let target = index + offset
        guard rows.indices.contains(target) else { return }
        rows.swapAt(index, target)
    }
    
    mutating func remove(atOffsets offsets: IndexSet) {
        rows.remove(atOffsets: offsets)
    }
    
    mutating func remove(rowWithID id: RowConfig.ID) {
        rows.removeAll { $0.id == id }
    }
}
