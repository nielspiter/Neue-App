import Foundation
import WatchConnectivity
import WidgetKit

/// Uhr-Seite der Verbindung: empfängt die Tageswerte vom iPhone, legt sie für die Komplikationen in der App-Gruppe der
/// Uhr ab und schickt Einträge (Schnellwert, Gewicht, Favorit, Nochmal) ans iPhone. Kein Server, kein Netz:
/// WatchConnectivity spricht nur mit dem gekoppelten iPhone. `transferUserInfo` wartet, bis das iPhone erreichbar ist.
final class WatchStore: NSObject, ObservableObject {
    static let shared = WatchStore()

    @Published private(set) var snapshot: WatchDaySnapshot?
    /// Einträge, die noch aufs iPhone warten.
    @Published private(set) var waiting = 0

    private var defaults: UserDefaults? { UserDefaults(suiteName: WatchDaySnapshot.appGroup) }

    private override init() {
        super.init()
        snapshot = WatchDaySnapshot.decode(defaults?.data(forKey: WatchDaySnapshot.storageKey))
    }

    /// Heute gezeigte Werte (nach Mitternacht beginnt Gegessenes bei null).
    var today: WatchDaySnapshot? { snapshot?.current() }

    func activate() {
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        if session.delegate == nil { session.delegate = self }
        if session.activationState != .activated { session.activate() }
    }

    func send(_ entry: WatchEntry) {
        guard WCSession.isSupported(), entry.isPlausible else { return }
        let session = WCSession.default
        guard session.activationState == .activated else { activate(); return }
        session.transferUserInfo(entry.userInfo)
        refreshWaiting()
    }

    func refreshWaiting() {
        guard WCSession.isSupported() else { return }
        let count = WCSession.default.outstandingUserInfoTransfers.count
        DispatchQueue.main.async { self.waiting = count }
    }

    fileprivate func apply(_ context: [String: Any]) {
        guard let new = WatchDaySnapshot.from(context: context) else { return }
        DispatchQueue.main.async {
            self.snapshot = new
            self.defaults?.set(new.encoded(), forKey: WatchDaySnapshot.storageKey)
            WidgetCenter.shared.reloadAllTimelines()
        }
        refreshWaiting()
    }
}

extension WatchStore: WCSessionDelegate {
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        guard activationState == .activated else { return }
        apply(session.receivedApplicationContext)
    }

    func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        apply(applicationContext)
    }

    func session(_ session: WCSession, didFinish userInfoTransfer: WCSessionUserInfoTransfer, error: Error?) {
        refreshWaiting()
    }
}
