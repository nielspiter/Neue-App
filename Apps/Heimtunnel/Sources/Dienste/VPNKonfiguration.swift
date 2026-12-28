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
    /// Was iOS über den Tunnel dieser Konfiguration meldet, und seit wann er steht.
    var iosZustand: NEVPNStatus { get }
    var iosSeit: Date? { get }
    func starten() throws
    func beenden()
    func vonIOSLaden() async throws
    func anIOSGeben() async throws
    func ausIOSEntfernen() async throws
    /// Was WireGuard gerade zählt („get“-Antwort der Erweiterung). nil: iOS-eigenes VPN, dort nennt iOS nichts, oder keine Antwort.
    func laufzeitText() async -> String?
}

extension VPNKonfiguration {
    var iosZustand: NEVPNStatus { connection.status }
    var iosSeit: Date? { connection.connectedDate }

    /// Baut der Tunnel gerade auf oder steht er?
    var laeuft: Bool { [.connected, .connecting, .reasserting].contains(iosZustand) }

    func starten() throws {
        if self is NETunnelProviderManager {
            try connection.startVPNTunnel(options: ["vonHand": NSNumber(value: true)])
        } else {
            try connection.startVPNTunnel()
        }
    }

    func beenden() { connection.stopVPNTunnel() }

    func laufzeitText() async -> String? { nil }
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

    func laufzeitText() async -> String? {
        guard let sitzung = connection as? NETunnelProviderSession, sitzung.status == .connected else { return nil }
        return await withCheckedContinuation { (fortsetzung: CheckedContinuation<String?, Never>) in
            do {
                try sitzung.sendProviderMessage(Data("get".utf8)) { antwort in
                    fortsetzung.resume(returning: antwort.flatMap { String(data: $0, encoding: .utf8) })
                }
            } catch {
                fortsetzung.resume(returning: nil)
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
