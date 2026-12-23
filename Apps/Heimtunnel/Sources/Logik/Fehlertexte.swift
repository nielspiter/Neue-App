import Foundation

/// Übersetzt Fehler von iOS in einfache Sätze (Text-Schlüssel). Codes als Zahlen, damit die Zuordnung ohne
/// NetworkExtension-Objekte testbar ist (NEVPNError und NEVPNConnectionError, Apple-Dokumentation).
enum Fehlertexte {
    static let vpnDomain = "NEVPNErrorDomain"
    static let verbindungDomain = "NEVPNConnectionErrorDomain"

    static func schluessel(domain: String, code: Int, nachricht: String = "") -> String {
        if domain == vpnDomain {
            switch code {
            case 1: return "error.config.invalid"
            case 2: return "error.config.disabled"
            case 3: return "error.connection.failed"
            case 4: return "error.config.stale"
            case 5:
                // Lese-/Schreibfehler – meist hat der Nutzer „VPN hinzufügen“ abgelehnt.
                return nachricht.lowercased().contains("permission") ? "error.config.denied" : "error.config.readwrite"
            default: return "error.unknown"
            }
        }
        // Die eigene WireGuard-Erweiterung.
        if domain == TunnelStartFehler.errorDomain, let key = TunnelStartFehler(rawValue: code)?.textKey { return key }
        if domain == verbindungDomain {
            switch code {
            case 2, 3: return "error.net.none"
            case 5: return "error.server.notfound"
            case 6, 7, 16: return "error.server.noanswer"
            case 8: return "error.auth"
            case 15: return "error.negotiation"
            default: return "error.connection.failed"
            }
        }
        return "error.unknown"
    }

    static func schluessel(fuer error: Error) -> String {
        if error is WireGuardFehler { return "error.config.invalid" }
        let ns = error as NSError
        if let innen = ns.userInfo[NSUnderlyingErrorKey] as? NSError, innen.domain == TunnelStartFehler.errorDomain { return schluessel(fuer: innen) }
        return schluessel(domain: ns.domain, code: ns.code, nachricht: ns.localizedDescription)
    }
}
