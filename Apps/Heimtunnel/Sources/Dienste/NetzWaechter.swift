import Foundation
import Network

/// Meldet, wenn das iPhone das Netz wechselt, damit WLAN-Name und Prüfung nie vom vorigen Ort stammen.
@MainActor
final class NetzWaechter: ObservableObject {
    @Published private(set) var wechsel = 0
    /// WLAN, Mobilfunk oder Kabel ist da (der Tunnel allein zählt nicht).
    @Published private(set) var netzDa = true
    private let monitor = NWPathMonitor()
    private var letztes: String?

    init() {
        monitor.pathUpdateHandler = { [weak self] pfad in
            let kennung = NetzKennung.aus(pfad), da = !NetzKennung.namen(pfad).isEmpty
            Task { @MainActor in self?.melden(kennung, netzDa: da) }
        }
        monitor.start(queue: DispatchQueue(label: "heimtunnel.netz"))
    }

    deinit { monitor.cancel() }

    private func melden(_ kennung: String, netzDa da: Bool) {
        if netzDa != da { netzDa = da }
        guard kennung != letztes else { return }
        if letztes != nil { wechsel += 1 }
        letztes = kennung
    }
}
