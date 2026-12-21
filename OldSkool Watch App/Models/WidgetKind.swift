import Foundation

/// The rows OldSkool can show, in display order.
enum WidgetKind: String, Codable, CaseIterable, Identifiable {
    case time, date, battery, weather, steps, heartRate, activity, stock, system
    
    var id: String { rawValue }
    
    /// Name shown in Settings
    var displayName: String {
        switch self {
        case .time: return "Time"
        case .date: return "Date"
        case .battery: return "Battery"
        case .weather: return "Weather"
        case .steps: return "Steps"
        case .heartRate: return "Heart rate"
        case .activity: return "Activity"
        case .stock: return "Stock"
        case .system: return "System"
        }
    }
    
    /// Symbol shown after the label on the main screen
    var symbol: String {
        switch self {
        case .time: return "🕰️"
        case .date: return "📅"
        case .battery: return "🔋"
        case .weather: return "🌡️"
        case .steps: return "👣"
        case .heartRate: return "❤️"
        case .activity: return "🏃"
        case .stock: return "📈"
        case .system: return "💻"
        }
    }
    
    /// Only stock rows can appear more than once, each with its own ticker
    var allowsMultiple: Bool { self == .stock }
    
    var usesHealthData: Bool {
        self == .steps || self == .heartRate || self == .activity
    }
}
