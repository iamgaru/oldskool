import Combine
import Foundation
import WatchKit
import WidgetKit

/// Owns the data services, refreshes them, and publishes row values to the
/// complications. Shared by the main screen and background refresh.
@MainActor
final class AppModel {
    static let shared = AppModel()
    static let backgroundRefreshID = "io.gamu.OldSkool.refresh"
    
    /// Network data is refreshed at most this often
    private static let refreshInterval: TimeInterval = 5 * 60
    /// watchOS decides the actual time; complications on the face get more refreshes
    private static let backgroundInterval: TimeInterval = 15 * 60
    
    let health = HealthService()
    let weather = OldSkoolWeatherService()
    let stocks = StockService()
    
    private var lastRemoteRefresh: Date?
    private var lastPublished = WidgetSnapshot.load()
    private var changes: AnyCancellable?
    
    private init() {
        // Publish once values settle after any service changes
        changes = Publishers.Merge3(health.objectWillChange, weather.objectWillChange, stocks.objectWillChange)
            .debounce(for: .seconds(1), scheduler: RunLoop.main)
            .sink { [weak self] _ in
                Task { @MainActor in self?.publishSnapshot() }
            }
    }
    
    var layout: RowLayout {
        RowLayout(storedValue: UserDefaults.standard.string(forKey: RowLayout.storageKey) ?? "")
    }
    
    /// Refreshes only the rows that are shown.
    func refresh() async {
        #if DEBUG
        if DemoData.isEnabled {
            DemoData.apply(to: self)
            return
        }
        #endif
        let layout = layout
        
        if layout.rows.contains(where: { $0.kind.usesHealthData }) {
            await health.refresh()
        }
        guard !Task.isCancelled else { return }
        
        // Health data is local, but limit network requests across frequent wrist raises.
        // A row that has not loaded yet is always retried.
        let isStale = lastRemoteRefresh.map { Date().timeIntervalSince($0) >= Self.refreshInterval } ?? true
        if layout.contains(.weather), isStale || weather.needsData {
            await weather.refresh()
        }
        let tickers = layout.stockTickers
        if !tickers.isEmpty, isStale || tickers.contains(where: stocks.needsData) {
            await stocks.fetchPrices(for: tickers)
        }
        if isStale && !Task.isCancelled {
            lastRemoteRefresh = Date()
        }
    }
    
    func refreshInBackground() async {
        await refresh()
        publishSnapshot()
        scheduleBackgroundRefresh()
    }
    
    func scheduleBackgroundRefresh() {
        WKApplication.shared().scheduleBackgroundRefresh(
            withPreferredDate: Date(timeIntervalSinceNow: Self.backgroundInterval),
            userInfo: Self.backgroundRefreshID as NSString
        ) { error in
            if let error {
                print("[Background] Scheduling failed: \(error)")
            }
        }
    }
    
    /// Saves the current row values for the complications and reloads them if anything changed.
    func publishSnapshot() {
        let snapshot = makeSnapshot()
        guard snapshot.rows != lastPublished?.rows else { return }
        snapshot.save()
        lastPublished = snapshot
        WidgetCenter.shared.reloadAllTimelines()
    }
    
    func makeSnapshot() -> WidgetSnapshot {
        WidgetSnapshot(rows: layout.rows.map(snapshotRow), updated: Date())
    }
    
    private func snapshotRow(for config: RowConfig) -> WidgetSnapshot.Row {
        let widget: any TerminalWidget
        switch config.kind {
        case .time: widget = TimeWidget()
        case .date: widget = DateWidget()
        case .battery:
            return WidgetSnapshot.Row(kind: config.kind.rawValue, label: "BATT", symbol: config.kind.symbol,
                                      value: BatteryWidget.currentLevel())
        case .weather: widget = WeatherWidget(service: weather)
        case .steps: widget = StepsWidget(service: health)
        case .heartRate: widget = HeartRateWidget(service: health)
        case .activity: widget = ActivityWidget(service: health)
        case .stock: widget = StockWidget(service: stocks, ticker: config.ticker ?? "")
        case .system: widget = SystemWidget()
        }
        return WidgetSnapshot.Row(kind: config.kind.rawValue,
                                  label: widget.label.trimmingCharacters(in: .whitespaces),
                                  symbol: config.kind.symbol,
                                  value: widget.value)
    }
}
