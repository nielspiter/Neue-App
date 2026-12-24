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

    /// Kennung des jetzigen Netzes, höchstens eine halbe Sekunde lang gesucht.
    static func jetzt() async -> String {
        let monitor = NWPathMonitor()
        let strom = AsyncStream<String> { fortsetzung in
            monitor.pathUpdateHandler = { fortsetzung.yield(aus($0)) }
            let schlange = DispatchQueue(label: "heimtunnel.kennung")
            monitor.start(queue: schlange)
            schlange.asyncAfter(deadline: .now() + 0.5) { fortsetzung.finish() }
        }
        var kennung = ""
        for await neu in strom {
            kennung = neu
            break
        }
        monitor.cancel()
        return kennung
    }
}
