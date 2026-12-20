import Foundation
import WeatherKit
import CoreLocation

@MainActor
class OldSkoolWeatherService: NSObject, ObservableObject {
    @Published var temperature: String = "--"
    @Published var condition: String = ""
    @Published var isLoading = false
    
    /// True until a temperature has loaded, so callers know to retry
    var needsData: Bool { temperature == "--" || temperature == "?" }
    
    private let locationManager = CLLocationManager()
    private var currentLocation: CLLocation?
    private var lastAttempt: Date?
    
    /// Retries for a missing temperature happen on every wake; space them out
    private static let retryInterval: TimeInterval = 60
    
    override init() {
        super.init()
        locationManager.delegate = self
    }
    
    func requestLocation() async {
        if needsData, let lastAttempt, Date().timeIntervalSince(lastAttempt) < Self.retryInterval {
            return
        }
        lastAttempt = Date()
        
        // Keep showing the last temperature during a background refresh
        isLoading = needsData
        
        switch locationManager.authorizationStatus {
        case .notDetermined:
            // Weather loads once the user answers the prompt
            locationManager.requestWhenInUseAuthorization()
        case .denied, .restricted:
            print("[Weather] Location access denied")
            temperature = "?"
            condition = "no location access"
            isLoading = false
        default:
            // A recent fix is good enough for weather and avoids waiting on GPS
            if let recent = locationManager.location, recent.timestamp.timeIntervalSinceNow > -15 * 60 {
                currentLocation = recent
                await fetchWeather()
            } else {
                locationManager.requestLocation()
            }
        }
    }
    
    private func fetchWeather() async {
        guard let location = currentLocation else { return }
        
        do {
            let weather = try await WeatherKit.WeatherService.shared.weather(for: location)
            
            let formatter = MeasurementFormatter()
            formatter.numberFormatter.maximumFractionDigits = 0
            
            let tempString = formatter.string(from: weather.currentWeather.temperature)
            
            await MainActor.run {
                self.temperature = tempString
                self.condition = weather.currentWeather.condition.description
                self.isLoading = false
            }
        } catch {
            print("[Weather] WeatherKit request failed: \(error)")
            await MainActor.run {
                self.temperature = "?"
                self.condition = "unavailable"
                self.isLoading = false
            }
        }
    }
}

extension OldSkoolWeatherService: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.first else { return }
        currentLocation = location
        
        Task {
            await fetchWeather()
        }
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        case .denied, .restricted:
            Task { @MainActor in
                print("[Weather] Location access denied")
                self.temperature = "?"
                self.condition = "no location access"
                self.isLoading = false
            }
        default:
            break
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("[Weather] Location request failed: \(error)")
        Task { @MainActor in
            self.temperature = "?"
            self.condition = "location error"
            self.isLoading = false
        }
    }
}