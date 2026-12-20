import SwiftUI
import WatchKit

struct ContentView: View {
    private static let refreshInterval: TimeInterval = 5 * 60
    
    @Environment(\.scenePhase) private var scenePhase
    @State private var lastRemoteRefresh: Date?
    @StateObject private var healthService = HealthService()
    @StateObject private var weatherService = OldSkoolWeatherService()
    @StateObject private var stockService = StockService()
    
    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea(.all)
            
            VStack {
                Spacer()
                VStack(alignment: .leading, spacing: TerminalTheme.lineSpacing) {
                    TimeWidget()
                    DateWidget()
                    BatteryWidget()
                    WeatherWidget(service: weatherService)
                    StepsWidget(service: healthService)
                    HeartRateWidget(service: healthService)
                    ActivityWidget(service: healthService)
                    StockWidget(service: stockService)
                    SystemWidget()
                }
                .padding(.horizontal, 8)
                Spacer()
            }
        }
        .ignoresSafeArea(.all)
        // Restarts on every wake; cancelled when the app leaves the foreground
        .task(id: scenePhase) {
            guard scenePhase == .active else { return }
            while !Task.isCancelled {
                await refreshAllWidgets()
                try? await Task.sleep(nanoseconds: UInt64(Self.refreshInterval * 1_000_000_000))
            }
        }
    }
    
    private func refreshAllWidgets() async {
        await healthService.requestPermissions()
        guard !Task.isCancelled else { return }
        
        // Health data is local, but limit network requests across frequent wrist raises.
        // A row that has not loaded yet is always retried.
        let isStale = lastRemoteRefresh.map { Date().timeIntervalSince($0) >= Self.refreshInterval } ?? true
        if isStale || weatherService.needsData {
            await weatherService.requestLocation()
        }
        if isStale || stockService.stockPrice == "--" {
            await stockService.fetchStockPrice()
        }
        if isStale && !Task.isCancelled {
            lastRemoteRefresh = Date()
        }
    }
}