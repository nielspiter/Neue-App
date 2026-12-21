import Foundation
import Network

/// Meldet, wenn das iPhone das Netz wechselt, damit WLAN-Name und Prüfung nie vom vorigen Ort stammen.
@MainActor
final class NetzWaechter: ObservableObject {
    @Published private(set) var wechsel = 0
    private let monitor = NWPathMonitor()
    private var letztes: String?

    init() {
        monitor.pathUpdateHandler = { [weak self] pfad in
            let kennung = NetzWaechter.kennung(pfad)
            Task { @MainActor in self?.melden(kennung) }
        }
        monitor.start(queue: DispatchQueue(label: "heimtunnel.netz"))
    }

    deinit { monitor.cancel() }

    /// Der eigene Tunnel (utun) zählt nicht als Netzwechsel.
    nonisolated static func kennung(_ pfad: NWPath) -> String {
        let netze = pfad.availableInterfaces.filter { $0.type != .other && $0.type != .loopback }.map(\.name)
        return "\(pfad.status) \(netze.joined(separator: ",")) \(pfad.gateways.map { "\($0)" }.sorted().joined(separator: ","))"
    }

    private func melden(_ kennung: String) {
        guard kennung != letztes else { return }
        if letztes != nil { wechsel += 1 }
        letztes = kennung
    }
}
