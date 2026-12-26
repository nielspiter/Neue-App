import Foundation
import NetworkExtension

/// Was die App an einer VPN-Konfiguration von iOS liest und schreibt. Echt ist es `NEVPNManager` (und seine Unterklasse für WireGuard); in Tests
/// steht hier eine Attrappe, die Einstellungen ablehnt oder sich Zeit lässt.
@MainActor
protocol VPNKonfiguration: AnyObject {
    var isEnabled: Bool { get set }
    var isOnDemandEnabled: Bool { get set }
    var onDemandRules: [NEOnDemandRule]? { get set }
    var protocolConfiguration: NEVPNProtocol? { get set }
    var localizedDescription: String? { get set }
    var connection: NEVPNConnection { get }
    func vonIOSLaden() async throws
    func anIOSGeben() async throws
    func ausIOSEntfernen() async throws
}

/// Rückruf-Fassungen von Apple, in async verpackt.
extension NEVPNManager: VPNKonfiguration {
    func vonIOSLaden() async throws {
        try await withCheckedThrowingContinuation { (fortsetzung: CheckedContinuation<Void, Error>) in
            loadFromPreferences { error in
                if let error { fortsetzung.resume(throwing: error) } else { fortsetzung.resume() }
            }
        }
    }

    func anIOSGeben() async throws {
        try await withCheckedThrowingContinuation { (fortsetzung: CheckedContinuation<Void, Error>) in
            saveToPreferences { error in
                if let error { fortsetzung.resume(throwing: error) } else { fortsetzung.resume() }
            }
        }
    }

    func ausIOSEntfernen() async throws {
        try await withCheckedThrowingContinuation { (fortsetzung: CheckedContinuation<Void, Error>) in
            removeFromPreferences { error in
                if let error { fortsetzung.resume(throwing: error) } else { fortsetzung.resume() }
            }
        }
    }
}

/// Auto-Schutz und Notbremse, wie sie bei iOS stehen oder nach den Einstellungen stehen sollen: zum Vergleichen beim Öffnen.
struct RegelStand: Equatable {
    let regeln: [String]
    let bremse: Bool

    init(_ regeln: [NEOnDemandRule]?, bremse: Bool) {
        self.regeln = (regeln ?? []).map { r in
            "\(r.action.rawValue) \(r.interfaceTypeMatch.rawValue) \((r.ssidMatch ?? []).sorted()) \(r.probeURL?.absoluteString ?? "")"
        }
        self.bremse = bremse
    }

    /// So soll es sein.
    init(_ e: AutoSchutzEinstellungen, nurHeimnetz: Bool) {
        self.init(AutoSchutzRegeln.regeln(e), bremse: TunnelVerkehr.aus(e, nurHeimnetz: nurHeimnetz).allesDurchTunnel)
    }
}
