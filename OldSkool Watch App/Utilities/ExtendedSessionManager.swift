import WatchKit

/// Keeps OldSkool on screen (dimmed) when the wrist is lowered, instead of
/// returning to the watch face. Uses a mindfulness session, which watchOS
/// limits to one hour; a new one starts the next time the app is active.
@MainActor
final class ExtendedSessionManager: NSObject, ObservableObject {
    private var session: WKExtendedRuntimeSession?
    
    func start() {
        // Only one session can run at a time
        if let session, session.state != .invalid {
            return
        }
        let session = WKExtendedRuntimeSession()
        session.delegate = self
        session.start()
        self.session = session
    }
}

extension ExtendedSessionManager: WKExtendedRuntimeSessionDelegate {
    nonisolated func extendedRuntimeSessionDidStart(_ extendedRuntimeSession: WKExtendedRuntimeSession) {
        print("[Session] Started, expires \(String(describing: extendedRuntimeSession.expirationDate))")
    }
    
    nonisolated func extendedRuntimeSessionWillExpire(_ extendedRuntimeSession: WKExtendedRuntimeSession) {
        print("[Session] About to expire")
    }
    
    nonisolated func extendedRuntimeSession(_ extendedRuntimeSession: WKExtendedRuntimeSession,
                                            didInvalidateWith reason: WKExtendedRuntimeSessionInvalidationReason,
                                            error: Error?) {
        print("[Session] Ended: reason \(reason.rawValue), error \(String(describing: error))")
    }
}
