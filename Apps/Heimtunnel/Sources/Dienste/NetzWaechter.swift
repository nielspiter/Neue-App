import Foundation
import Network

/// Meldet, wenn das iPhone das Netz wechselt, damit WLAN-Name und Prüfung nie vom vorigen Ort stammen.
@MainActor
final class NetzWaechter: ObservableObject {
    @Published private(set) var wechsel = 0
    /// WLAN, Mobilfunk, Kabel oder nichts (der Tunnel allein zählt nicht). nil: noch nicht gemessen.
    @Published private(set) var art: NetzArt?
    /// Seit der letzten Nachfrage kam das iPhone in ein anderes Netz, nicht nur in einen anderen Zustand desselben.
    private var neuerOrt = false
    private var router: Set<String> = []
    var netzDa: Bool { art != .keines }
    private let monitor = NWPathMonitor()
    private var letztes: String?

    init() {
        monitor.pathUpdateHandler = { [weak self] pfad in
            let kennung = NetzKennung.aus(pfad), art = NetzArt.aus(pfad), router = NetzKennung.router(pfad)
            Task { @MainActor in self?.melden(kennung, art: art, router: router) }
        }
        monitor.start(queue: DispatchQueue(label: "heimtunnel.netz"))
    }

    deinit { monitor.cancel() }

    /// Fragt einmal nach: Folgen zwei Wechsel aufeinander, geht keiner verloren.
    func ortGewechselt() -> Bool {
        defer { neuerOrt = false }
        return neuerOrt
    }

    private func melden(_ kennung: String, art neu: NetzArt, router neue: Set<String>) {
        if art != neu { art = neu }
        guard kennung != letztes else { return }
        if NetzKennung.andererOrt(vorher: router, jetzt: neue) { neuerOrt = true }
        if !neue.isEmpty { router = neue }
        if letztes != nil { wechsel += 1 }
        letztes = kennung
    }
}
