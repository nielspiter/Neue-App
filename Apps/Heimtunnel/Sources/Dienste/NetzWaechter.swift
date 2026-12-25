import Foundation
import Network

/// Meldet, wenn das iPhone das Netz wechselt, damit WLAN-Name und Prüfung nie vom vorigen Ort stammen.
@MainActor
final class NetzWaechter: ObservableObject {
    @Published private(set) var wechsel = 0
    /// WLAN, Mobilfunk, Kabel oder nichts (der Tunnel allein zählt nicht). nil: noch nicht gemessen.
    @Published private(set) var art: NetzArt?
    var netzDa: Bool { art != .keines }
    private let monitor = NWPathMonitor()
    private var letztes: String?

    init() {
        monitor.pathUpdateHandler = { [weak self] pfad in
            let kennung = NetzKennung.aus(pfad), art = NetzArt.aus(pfad)
            Task { @MainActor in self?.melden(kennung, art: art) }
        }
        monitor.start(queue: DispatchQueue(label: "heimtunnel.netz"))
    }

    deinit { monitor.cancel() }

    private func melden(_ kennung: String, art neu: NetzArt) {
        if art != neu { art = neu }
        guard kennung != letztes else { return }
        if letztes != nil { wechsel += 1 }
        letztes = kennung
    }
}
