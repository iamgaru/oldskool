import SwiftUI
import WeatherKit

/// Credits for the data OldSkool shows. WeatherKit requires the Apple Weather
/// mark and a link to its legal attribution page wherever its data is used.
struct DataSourcesSection: View {
    /// Used until WeatherKit's attribution loads, or if it cannot load
    private static let fallbackLegalURL = URL(string: "https://weatherkit.apple.com/legal-attribution.html")!

    @State private var markURL: URL?
    @State private var legalURL = Self.fallbackLegalURL

    var body: some View {
        Section {
            VStack(alignment: .leading, spacing: 4) {
                if let markURL {
                    AsyncImage(url: markURL) { image in
                        image.resizable().scaledToFit()
                    } placeholder: {
                        Text("\u{F8FF} Weather")
                    }
                    .frame(height: 16)
                    .accessibilityLabel("Apple Weather")
                } else {
                    Text("\u{F8FF} Weather")
                }
                Link("Weather data sources", destination: legalURL)
                    .font(.footnote)
            }
            Text("Stock prices: Yahoo Finance")
                .font(.footnote)
        } header: {
            Text("Data")
        }
        .task {
            guard let attribution = try? await WeatherService.shared.attribution else { return }
            markURL = attribution.combinedMarkDarkURL
            legalURL = attribution.legalPageURL
        }
    }
}
