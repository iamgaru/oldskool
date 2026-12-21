import SwiftUI

struct ContentView: View {
    private static let refreshInterval: TimeInterval = 5 * 60
    
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(RowLayout.storageKey) private var layoutValue = ""
    @State private var isShowingSettings = false
    
    private let model = AppModel.shared
    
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
        // Rows added, removed or reordered in Settings
        .onChange(of: layoutValue) {
            model.publishSnapshot()
            Task { await model.refresh() }
        }
        // Restarts on every wake. Keeps running while dimmed with the wrist down
        // (inactive), and is cancelled when the app goes to the background.
        .task(id: scenePhase) {
            #if PERSONAL_BUILD
            BatteryLog.shared.record("scene-\(scenePhase)")
            #endif
            if scenePhase == .background {
                model.publishSnapshot()
                model.scheduleBackgroundRefresh()
                return
            }
            #if PERSONAL_BUILD
            if scenePhase == .active {
                await KeepAwakeSession.shared.startIfEnabled()
            }
            #endif
            while !Task.isCancelled {
                await model.refresh()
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
        case .weather: WeatherWidget(service: model.weather)
        case .steps: StepsWidget(service: model.health)
        case .heartRate: HeartRateWidget(service: model.health)
        case .activity: ActivityWidget(service: model.health)
        case .stock: StockWidget(service: model.stocks, ticker: config.ticker ?? "")
        case .system: SystemWidget()
        }
    }
}
