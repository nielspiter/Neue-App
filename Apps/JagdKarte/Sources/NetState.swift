import Foundation
import Network
import Observation

/// Gibt es gerade Netz? Im Revier oft nicht: Die Karte sagt es dann in einer Zeile, und fehlende Kartenbilder kommen nach, sobald es wieder da ist.
/// Sendet selbst nichts; iOS meldet nur, ob eine Verbindung besteht.
@MainActor
@Observable
final class NetState {
    private(set) var isOnline = true
    @ObservationIgnored private let monitor = NWPathMonitor()

    init() {
        // Fotos zeigen immer denselben Zustand, egal wie der Rechner gerade verbunden ist.
        guard !ScreenshotSupport.isShot else {
            isOnline = !ScreenshotSupport.offline
            return
        }
        monitor.pathUpdateHandler = { [weak self] path in
            let online = path.status == .satisfied
            Task { @MainActor [weak self] in
                // Nur bei einem Wechsel, sonst zeichnet die Karte ohne Grund neu.
                if let self, self.isOnline != online { self.isOnline = online }
            }
        }
        monitor.start(queue: DispatchQueue(label: "net"))
    }
}

/// Die eine Zeile dazu: „Kein Netz, Wind von 9:41“, oder „Kein Netz, Vorhersage von 9:41“, wenn für jetzt schon die geladene Vorhersage gilt.
enum NetText {
    static func line(isOnline: Bool, fromForecast: Bool, updatedAt: Date?, forecastLoaded: Date? = nil) -> String? {
        guard !isOnline else { return nil }
        if let forecastLoaded { return T("net.off.forecast", SeatText.stamp(forecastLoaded)) }
        guard fromForecast, let updatedAt else { return T("net.off") }
        return T("net.off.wind", updatedAt.clock)
    }
}
