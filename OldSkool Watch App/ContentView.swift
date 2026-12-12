import SwiftUI
import WatchKit

struct ContentView: View {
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
        .onAppear {
            Task {
                await refreshAllWidgets()
            }
        }
    }
    
    private func refreshAllWidgets() async {
        await healthService.requestPermissions()
        await weatherService.requestLocation()
        await stockService.fetchStockPrice()
    }
}