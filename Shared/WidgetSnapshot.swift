import Foundation

/// The app's latest row values, saved where the complications can read them.
/// Shared by the app and the OldSkoolWidgets extension.
struct WidgetSnapshot: Codable, Equatable {
    static let appGroup = "group.io.gamu.OldSkool"
    private static let key = "widgetSnapshot"
    /// Rows per rectangular complication
    static let rowsPerPage = 3
    
    struct Row: Codable, Equatable, Hashable {
        /// WidgetKind raw value. "time" and "date" are drawn live by the complication.
        var kind: String
        var label: String
        var symbol: String
        var value: String
    }
    
    var rows: [Row]
    var updated: Date
    
    /// Rows for one complication page: page 0 is rows 1–3, page 1 rows 4–6, and so on.
    func rows(onPage page: Int) -> [Row] {
        let start = page * Self.rowsPerPage
        guard start < rows.count else { return [] }
        return Array(rows[start..<min(start + Self.rowsPerPage, rows.count)])
    }
    
    static func load(from defaults: UserDefaults? = UserDefaults(suiteName: appGroup)) -> WidgetSnapshot? {
        guard let data = defaults?.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(WidgetSnapshot.self, from: data)
    }
    
    func save(to defaults: UserDefaults? = UserDefaults(suiteName: appGroup)) {
        guard let data = try? JSONEncoder().encode(self) else { return }
        defaults?.set(data, forKey: Self.key)
    }
    
    /// Shown in the face editor before the app has run
    static let sample = WidgetSnapshot(rows: [
        Row(kind: "time", label: "TIME", symbol: "🕰️", value: ""),
        Row(kind: "steps", label: "STEP", symbol: "👣", value: "7377"),
        Row(kind: "stock", label: "AXQ", symbol: "📈", value: "$2.42"),
        Row(kind: "weather", label: "TEMP", symbol: "🌡️", value: "29°C"),
        Row(kind: "heartRate", label: "BEAT", symbol: "❤️", value: "72bpm"),
        Row(kind: "activity", label: "ACTV", symbol: "🏃", value: "475/30/9"),
        Row(kind: "date", label: "DATE", symbol: "📅", value: ""),
        Row(kind: "battery", label: "BATT", symbol: "🔋", value: "60%"),
        Row(kind: "system", label: "SYS", symbol: "💻", value: "wOS27.2"),
    ], updated: .distantPast)
}
