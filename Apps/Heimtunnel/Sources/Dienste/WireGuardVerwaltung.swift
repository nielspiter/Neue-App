import Foundation
import NetworkExtension

/// WireGuard Schritt 2: legt das Zuhause als iOS-VPN mit der eigenen Packet-Tunnel-Erweiterung an (NETunnelProviderManager).
/// Der wg-quick-Text (mit privatem Schlüssel) kommt in den Schlüsselbund; das Protokoll trägt nur den Verweis darauf.
/// Verbinden, Trennen und Status laufen wie beim iOS-eigenen VPN über `connection` (NEVPNConnection).
enum WireGuardFehler: Error { case konfigFehlt }

@MainActor
final class WireGuardVerwaltung {
    /// Bundle-ID der Erweiterung (project.yml, Ziel HeimtunnelTunnel).
    nonisolated static let erweiterung = "com.nielspiter.heimtunnel.tunnel"

    private let keychain = KeychainStore()

    /// Schlüsselbund-Name für die WireGuard-Konfiguration eines Zuhauses.
    nonisolated static func konto(fuer id: UUID) -> String { "\(id.uuidString).wireguard" }

    /// Sucht die iOS-Konfiguration dieses Zuhauses (über den Namen „Homevia · …“ mit ID).
    func manager(fuer id: UUID) async throws -> NETunnelProviderManager? {
        let alle = try await NETunnelProviderManager.loadAllFromPreferences()
        return alle.first { KonfigName.id(aus: $0.localizedDescription) == id }
    }

    /// Die eingeschaltete WireGuard-Konfiguration von Homevia (falls es eine gibt).
    func eingeschaltet() async throws -> NETunnelProviderManager? {
        let alle = try await NETunnelProviderManager.loadAllFromPreferences()
        return alle.first { $0.isEnabled && KonfigName.id(aus: $0.localizedDescription) != nil }
    }

    /// Speichert Konfiguration + Regeln. Beim ersten Mal fragt iOS „VPN-Konfiguration hinzufügen?“.
    /// Der wg-quick-Text liegt schon im Schlüsselbund (`home.passwortRef`, angelegt von `AppDaten.anlegenWireGuard`).
    func einrichten(_ home: HomeTunnel, autoSchutz: AutoSchutzEinstellungen?, pausiert: Bool = false) async throws -> NETunnelProviderManager {
        let ref = home.passwortRef ?? KeychainRef(account: Self.konto(fuer: home.id))
        guard let persistent = keychain.persistentRef(ref) else { throw WireGuardFehler.konfigFehlt }
        let m = try await manager(fuer: home.id) ?? NETunnelProviderManager()
        let p = NETunnelProviderProtocol()
        p.providerBundleIdentifier = Self.erweiterung
        p.serverAddress = home.serverAdresse.isEmpty ? "WireGuard" : home.serverAdresse
        p.passwordReference = persistent
        TunnelVerkehr.aus(autoSchutz, nurHeimnetz: home.nurHeimnetz == true).anwenden(auf: p)
        m.localizedDescription = KonfigName.text(fuer: home)
        m.isEnabled = true
        let regeln = autoSchutz.map(AutoSchutzRegeln.regeln) ?? []
        // Für die Erweiterung: die Kennung fürs Protokoll und ob der Auto-Schutz startet. Keine Zugangsdaten.
        p.providerConfiguration = ["id": home.id.uuidString, Versuchspause.autoMerker: !regeln.isEmpty && !pausiert,
                                   TunnelController.heimnetzMerker: home.nurHeimnetz == true,
                                   Ausfallmeldung.mobilMerker: autoSchutz?.mobilfunkSchuetzen == true]
        m.protocolConfiguration = p
        m.onDemandRules = regeln
        m.isOnDemandEnabled = !regeln.isEmpty && !pausiert
        try await m.saveToPreferences()
        // Apple empfiehlt, nach dem Speichern neu zu laden, bevor verbunden wird.
        try await m.loadFromPreferences()
        return m
    }

    func verbinden(_ m: NETunnelProviderManager) throws {
        try m.connection.startVPNTunnel()
    }

    func trennen(_ m: NETunnelProviderManager) {
        m.connection.stopVPNTunnel()
    }

    /// Entfernt Konfiguration und Schlüsselbund-Eintrag.
    func entfernen(_ id: UUID) async throws {
        if let m = try await manager(fuer: id) {
            try await m.removeFromPreferences()
        }
        keychain.loeschen(konto: Self.konto(fuer: id))
    }

    /// Laufzeitwerte aus der Erweiterung (wg „get“-Format: rx_bytes, tx_bytes, last_handshake_time_sec …) für das Tagebuch.
    func laufzeitWerte(_ m: NETunnelProviderManager) async -> [String: String] {
        guard let sitzung = m.connection as? NETunnelProviderSession, m.connection.status == .connected else { return [:] }
        let text: String? = await withCheckedContinuation { (fortsetzung: CheckedContinuation<String?, Never>) in
            do {
                try sitzung.sendProviderMessage(Data("get".utf8)) { antwort in
                    fortsetzung.resume(returning: antwort.flatMap { String(data: $0, encoding: .utf8) })
                }
            } catch {
                fortsetzung.resume(returning: nil)
            }
        }
        return Self.laufzeitLesen(text ?? "")
    }

    /// Liest „schluessel=wert“-Zeilen; Byte-Zähler mehrerer Gegenstellen werden addiert.
    nonisolated static func laufzeitLesen(_ text: String) -> [String: String] {
        var werte: [String: String] = [:]
        var rx: UInt64 = 0, tx: UInt64 = 0
        for zeile in text.split(separator: "\n") {
            guard let gleich = zeile.firstIndex(of: "=") else { continue }
            let k = String(zeile[..<gleich]), v = String(zeile[zeile.index(after: gleich)...])
            switch k {
            case "rx_bytes": rx += UInt64(v) ?? 0
            case "tx_bytes": tx += UInt64(v) ?? 0
            default: werte[k] = v
            }
        }
        werte["rx_bytes"] = String(rx)
        werte["tx_bytes"] = String(tx)
        return werte
    }
}
