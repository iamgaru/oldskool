import SwiftUI

struct ContentView: View {
    private static let refreshInterval: TimeInterval = 5 * 60
    
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(AppSettings.stockTickerKey) private var stockTicker = AppSettings.defaultStockTicker
    @AppStorage(AppSettings.hiddenWidgetsKey) private var hiddenWidgetsValue = ""
    
    @StateObject private var healthService = HealthService()
    @StateObject private var weatherService = OldSkoolWeatherService()
    @StateObject private var stockService = StockService()
    @StateObject private var sessionManager = ExtendedSessionManager()
    
    @State private var lastRemoteRefresh: Date?
    @State private var isShowingSettings = false
    
    private var hiddenWidgets: Set<WidgetKind> { AppSettings.hiddenWidgets(from: hiddenWidgetsValue) }
    
    var body: some View {
        VStack(alignment: .leading, spacing: TerminalTheme.lineSpacing) {
            ForEach(WidgetKind.allCases.filter { !hiddenWidgets.contains($0) }) { kind in
                row(for: kind)
            }
        }
        .padding(.horizontal, 8)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(TerminalTheme.backgroundColor)
        // Lets a long press anywhere open Settings, even with every row hidden
        .contentShape(Rectangle())
        .ignoresSafeArea()
        .onLongPressGesture {
            isShowingSettings = true
        }
        .sheet(isPresented: $isShowingSettings) {
            SettingsView()
        }
        .onChange(of: stockTicker) { ticker in
            stockService.setSymbol(ticker)
            if !hiddenWidgets.contains(.stock) {
                Task { await stockService.fetchPrice() }
            }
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
    private func row(for kind: WidgetKind) -> some View {
        switch kind {
        case .time: TimeWidget()
        case .date: DateWidget()
        case .battery: BatteryWidget()
        case .weather: WeatherWidget(service: weatherService)
        case .steps: StepsWidget(service: healthService)
        case .heartRate: HeartRateWidget(service: healthService)
        case .activity: ActivityWidget(service: healthService)
        case .stock: StockWidget(service: stockService)
        case .system: SystemWidget()
        }
    }
    
    /// Refreshes only the rows that are shown.
    private func refreshAllWidgets() async {
        let hidden = hiddenWidgets
        
        if WidgetKind.allCases.contains(where: { $0.usesHealthData && !hidden.contains($0) }) {
            await healthService.refresh()
        }
        guard !Task.isCancelled else { return }
        
        // Health data is local, but limit network requests across frequent wrist raises.
        // A row that has not loaded yet is always retried.
        let isStale = lastRemoteRefresh.map { Date().timeIntervalSince($0) >= Self.refreshInterval } ?? true
        if !hidden.contains(.weather), isStale || weatherService.needsData {
            await weatherService.refresh()
        }
        if !hidden.contains(.stock), isStale || stockService.needsData {
            await stockService.fetchPrice()
        }
        if isStale && !Task.isCancelled {
            lastRemoteRefresh = Date()
        }
    }
}
