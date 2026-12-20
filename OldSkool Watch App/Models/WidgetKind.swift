import Foundation

/// The rows OldSkool can show, in display order.
enum WidgetKind: String, CaseIterable, Identifiable {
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
    
    var usesHealthData: Bool {
        self == .steps || self == .heartRate || self == .activity
    }
}
