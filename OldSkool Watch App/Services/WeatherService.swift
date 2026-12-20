import Foundation
import WeatherKit
import CoreLocation

/// Current temperature from WeatherKit for the watch's location.
@MainActor
final class OldSkoolWeatherService: NSObject, ObservableObject {
    /// "--" before the first load, "?" after a failure
    @Published var temperature = "--"
    @Published private(set) var isLoading = false
    
    var needsData: Bool { temperature == "--" || temperature == "?" }
    
    private let locationManager = CLLocationManager()
    private var lastAttempt: Date?
    
    /// Retries for a missing temperature happen on every wake; space them out
    private static let retryInterval: TimeInterval = 60
    /// A recent location fix is good enough for weather and avoids waiting on GPS
    private static let maxLocationAge: TimeInterval = 60 * 60
    
    private static let formatter: MeasurementFormatter = {
        let formatter = MeasurementFormatter()
        formatter.numberFormatter.maximumFractionDigits = 0
        return formatter
    }()
    
    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyKilometer
    }
    
    func refresh() async {
        if needsData, let lastAttempt, Date().timeIntervalSince(lastAttempt) < Self.retryInterval {
            return
        }
        lastAttempt = Date()
        // Keep showing the last temperature during a background refresh
        isLoading = needsData
        
        switch locationManager.authorizationStatus {
        case .notDetermined:
            // Continues in handleAuthorizationChange once the user answers
            locationManager.requestWhenInUseAuthorization()
        case .denied, .restricted:
            fail("Location access denied")
        default:
            if let recent = locationManager.location, -recent.timestamp.timeIntervalSinceNow < Self.maxLocationAge {
                await fetchWeather(for: recent)
            } else {
                locationManager.requestLocation()
            }
        }
    }
    
    private func handleAuthorizationChange(_ status: CLAuthorizationStatus) {
        // Only act when a refresh is waiting on the permission prompt
        guard isLoading else { return }
        switch status {
        case .authorizedWhenInUse, .authorizedAlways:
            locationManager.requestLocation()
        case .denied, .restricted:
            fail("Location access denied")
        default:
            break
        }
    }
    
    private func fetchWeather(for location: CLLocation) async {
        do {
            let current = try await WeatherKit.WeatherService.shared.weather(for: location, including: .current)
            temperature = Self.formatter.string(from: current.temperature)
            isLoading = false
        } catch {
            fail("WeatherKit request failed: \(error)")
        }
    }
    
    private func fail(_ message: String) {
        print("[Weather] \(message)")
        temperature = "?"
        isLoading = false
    }
}

extension OldSkoolWeatherService: CLLocationManagerDelegate {
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        Task { @MainActor in
            self.handleAuthorizationChange(status)
        }
    }
    
    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        Task { @MainActor in
            await self.fetchWeather(for: location)
        }
    }
    
    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        let description = String(describing: error)
        Task { @MainActor in
            self.fail("Location request failed: \(description)")
        }
    }
}
