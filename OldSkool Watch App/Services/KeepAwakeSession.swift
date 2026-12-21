#if PERSONAL_BUILD
import Foundation
import HealthKit

/// Personal builds only: keeps OldSkool on screen with no time limit by running
/// a workout session. Nothing is saved to Health, because no workout builder is
/// used. The heart-rate sensor runs the whole time, so battery use goes up.
///
/// Not in App Store builds: App Review rejects workout sessions in apps that
/// are not for workouts.
@MainActor
final class KeepAwakeSession: NSObject, ObservableObject {
    static let shared = KeepAwakeSession()
    static let storageKey = "keepAwake"

    @Published private(set) var isRunning = false
    @Published private(set) var problem: String?

    private let healthStore = HKHealthStore()
    private var session: HKWorkoutSession?

    private var isEnabled: Bool {
        UserDefaults.standard.bool(forKey: Self.storageKey)
    }

    /// Starts a session if the switch is on and none is running.
    /// Must be called while the app is on screen.
    func startIfEnabled() async {
        guard isEnabled, session == nil, HKHealthStore.isHealthDataAvailable() else { return }

        do {
            try await healthStore.requestAuthorization(toShare: [HKWorkoutType.workoutType()], read: [])
        } catch {
            problem = "Health access failed"
            print("[KeepAwake] Authorization failed: \(error)")
            return
        }
        guard healthStore.authorizationStatus(for: HKWorkoutType.workoutType()) == .sharingAuthorized else {
            problem = "Allow Workouts for OldSkool in Health settings"
            return
        }

        let configuration = HKWorkoutConfiguration()
        configuration.activityType = .other
        configuration.locationType = .indoor

        do {
            let session = try HKWorkoutSession(healthStore: healthStore, configuration: configuration)
            session.delegate = self
            self.session = session
            session.startActivity(with: Date())
            isRunning = true
            problem = nil
        } catch {
            problem = "Couldn't start"
            print("[KeepAwake] Couldn't start session: \(error)")
        }
    }

    func stop() {
        session?.end()
        session = nil
        isRunning = false
    }

    private func sessionFinished(_ finished: HKWorkoutSession) {
        guard finished === session else { return }
        session = nil
        isRunning = false
    }
}

extension KeepAwakeSession: HKWorkoutSessionDelegate {
    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didChangeTo toState: HKWorkoutSessionState, from fromState: HKWorkoutSessionState, date: Date) {
        guard toState == .ended || toState == .stopped else { return }
        Task { @MainActor in self.sessionFinished(workoutSession) }
    }

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {
        print("[KeepAwake] Session failed: \(error)")
        Task { @MainActor in self.sessionFinished(workoutSession) }
    }
}
#endif
