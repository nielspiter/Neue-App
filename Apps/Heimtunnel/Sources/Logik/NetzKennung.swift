import Foundation
import Network

/// Woran App und Erweiterung erkennen, dass das iPhone in einem anderen Netz ist. Der eigene Tunnel (utun) zählt nicht.
enum NetzKennung {
    static func aus(_ pfad: NWPath) -> String {
        "\(pfad.status) \(namen(pfad).joined(separator: ",")) \(pfad.gateways.map { "\($0)" }.sorted().joined(separator: ","))"
    }

    /// WLAN, Mobilfunk oder Kabel, ohne Tunnel.
    static func namen(_ pfad: NWPath) -> [String] {
        pfad.availableInterfaces.filter { $0.type != .other && $0.type != .loopback }.map(\.name)
    }

    /// Router des jetzigen Netzes.
    static func router(_ pfad: NWPath) -> Set<String> { Set(pfad.gateways.map { "\($0)" }) }

    /// Ein anderer Ort: Keiner der bisherigen Router ist noch da. Fehlt die Angabe (die Notbremse hält an, das Netz ist kurz weg) oder kommt
    /// nur einer dazu (der Tunnel steht), ist es dasselbe Netz: Sonst verschwände der WLAN-Name bei jedem Versuch.
    static func andererOrt(vorher: Set<String>, jetzt: Set<String>) -> Bool {
        !vorher.isEmpty && !jetzt.isEmpty && vorher.isDisjoint(with: jetzt)
    }

    /// Kennung des jetzigen Netzes.
    static func jetzt() async -> String { await pfad().map(aus) ?? "" }

    /// Das jetzige Netz, höchstens eine halbe Sekunde lang gesucht.
    static func pfad() async -> NWPath? {
        let monitor = NWPathMonitor()
        let strom = AsyncStream<NWPath> { fortsetzung in
            monitor.pathUpdateHandler = { fortsetzung.yield($0) }
            let schlange = DispatchQueue(label: "heimtunnel.kennung")
            monitor.start(queue: schlange)
            schlange.asyncAfter(deadline: .now() + 0.5) { fortsetzung.finish() }
        }
        var pfad: NWPath?
        for await neu in strom {
            pfad = neu
            break
        }
        monitor.cancel()
        return pfad
    }
}
