import SwiftUI

struct WeatherWidget: TerminalWidget {
    let label = "TEMP"
    let title = WidgetKind.weather.symbol
    @ObservedObject var service: OldSkoolWeatherService
    
    var value: String { service.temperature }
    var isLoading: Bool { service.isLoading }
}
