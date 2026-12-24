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
}
