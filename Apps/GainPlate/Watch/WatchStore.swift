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
    /// Paket P7: heute von der Uhr gesendete Gläser (bis das iPhone sie zählt, zeigt die Uhr sie schon mit).
    @Published private(set) var sentWater: [WatchEntry] = []

    private static let sentWaterKey = "gain.watch.p7.sentWater"

    private var defaults: UserDefaults? { UserDefaults(suiteName: WatchDaySnapshot.appGroup) }

    private override init() {
        super.init()
        snapshot = WatchDaySnapshot.decode(defaults?.data(forKey: WatchDaySnapshot.storageKey))
        if let data = defaults?.data(forKey: Self.sentWaterKey),
           let stored = try? JSONDecoder().decode([WatchEntry].self, from: data) {
            sentWater = Self.todayOnly(stored)
        }
    }

    /// Heute gezeigte Werte (nach Mitternacht beginnt Gegessenes bei null).
    var today: WatchDaySnapshot? { snapshot?.current() }

    func activate() {
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        if session.delegate == nil { session.delegate = self }
        if session.activationState != .activated { session.activate() }
    }

    /// Gibt `false` zurück, wenn nichts gesendet wurde (Verbindung noch nicht bereit oder unplausibel).
    @discardableResult
    func send(_ entry: WatchEntry) -> Bool {
        guard WCSession.isSupported(), entry.isPlausible else { return false }
        let session = WCSession.default
        guard session.activationState == .activated else { activate(); return false }
        session.transferUserInfo(entry.userInfo)
        refreshWaiting()
        return true
    }

    // MARK: Paket P7: Wasser

    /// Gläser heute, wie die Uhr sie zeigt (Stand des iPhones plus eigene, noch nicht gezählte).
    var shownGlasses: Int { snapshot?.shownGlasses(sent: sentWater) ?? 0 }

    /// „+1 Glas“. Nur, wenn das iPhone Wasser freigegeben hat und die Tagesgrenze nicht erreicht ist.
    @discardableResult
    func addGlass() -> Bool {
        guard today?.waterOn == true, shownGlasses < WatchDaySnapshot.maxGlasses else { return false }
        let entry = WatchEntry(kind: .water, value: 1)
        guard send(entry) else { return false }
        sentWater = Self.todayOnly(sentWater + [entry])
        defaults?.set(try? JSONEncoder().encode(sentWater), forKey: Self.sentWaterKey)
        return true
    }

    private static func todayOnly(_ entries: [WatchEntry], now: Date = Date()) -> [WatchEntry] {
        Array(entries.filter { WatchDays.calendar.isDate($0.date, inSameDayAs: now) }.suffix(WatchDaySnapshot.maxGlasses))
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
