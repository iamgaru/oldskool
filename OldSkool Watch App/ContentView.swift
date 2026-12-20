import SwiftUI

struct ContentView: View {
    private static let refreshInterval: TimeInterval = 5 * 60
    
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(RowLayout.storageKey) private var layoutValue = ""
    
    @StateObject private var healthService = HealthService()
    @StateObject private var weatherService = OldSkoolWeatherService()
    @StateObject private var stockService = StockService()
    @StateObject private var sessionManager = ExtendedSessionManager()
    
    @State private var lastRemoteRefresh: Date?
    @State private var isShowingSettings = false
    
    private var layout: RowLayout { RowLayout(storedValue: layoutValue) }
    
    var body: some View {
        VStack(alignment: .leading, spacing: TerminalTheme.lineSpacing) {
            ForEach(layout.rows) { config in
                row(for: config)
            }
        }
        .padding(.horizontal, 8)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(TerminalTheme.backgroundColor)
        // Lets a long press anywhere open Settings, even with no rows
        .contentShape(Rectangle())
        .ignoresSafeArea()
        .onLongPressGesture {
            isShowingSettings = true
        }
        .sheet(isPresented: $isShowingSettings) {
            SettingsView()
        }
        // Load data for rows added or changed in Settings
        .onChange(of: layoutValue) { _ in
            Task { await refreshAllWidgets() }
        }
        // Restarts on every wake. Keeps running while dimmed with the wrist down
        // (inactive), and is cancelled when the app goes to the background.
        .task(id: scenePhase) {
            guard scenePhase != .background else { return }
            if scenePhase == .active {
                // Sessions can only start while the app is active
                sessionManager.start()
            }
            while !Task.isCancelled {
                await refreshAllWidgets()
                try? await Task.sleep(nanoseconds: UInt64(Self.refreshInterval * 1_000_000_000))
            }
        }
    }
    
    @ViewBuilder
    private func row(for config: RowConfig) -> some View {
        switch config.kind {
        case .time: TimeWidget()
        case .date: DateWidget()
        case .battery: BatteryWidget()
        case .weather: WeatherWidget(service: weatherService)
        case .steps: StepsWidget(service: healthService)
        case .heartRate: HeartRateWidget(service: healthService)
        case .activity: ActivityWidget(service: healthService)
        case .stock: StockWidget(service: stockService, ticker: config.ticker ?? "")
        case .system: SystemWidget()
        }
    }
    
    /// Refreshes only the rows that are shown.
    private func refreshAllWidgets() async {
        let layout = layout
        
        if layout.rows.contains(where: { $0.kind.usesHealthData }) {
            await healthService.refresh()
        }
        guard !Task.isCancelled else { return }
        
        // Health data is local, but limit network requests across frequent wrist raises.
        // A row that has not loaded yet is always retried.
        let isStale = lastRemoteRefresh.map { Date().timeIntervalSince($0) >= Self.refreshInterval } ?? true
        if layout.contains(.weather), isStale || weatherService.needsData {
            await weatherService.refresh()
        }
        let tickers = layout.stockTickers
        if !tickers.isEmpty, isStale || tickers.contains(where: stockService.needsData) {
            await stockService.fetchPrices(for: tickers)
        }
        if isStale && !Task.isCancelled {
            lastRemoteRefresh = Date()
        }
    }
}
