import Foundation
import Security

/// Beginn und Ende der WireGuard-Verbindungen, geschrieben von der Tunnel-Erweiterung (läuft auch, wenn die App beendet ist)
/// und beim Öffnen von der App ins Tagebuch übernommen. Liegt im gemeinsamen Schlüsselbund auf diesem iPhone:
/// So braucht es keine zusätzliche App-Gruppe. Diese Datei gehört zu App und Erweiterung.
struct ProtokollEintrag: Codable, Equatable {
    var beginn: Date
    /// nil = läuft noch oder ohne sauberes Ende (iPhone aus, Erweiterung von iOS beendet).
    var ende: Date?
    var zuhauseID: String?
    var vonHand: Bool
}

enum VerbindungsProtokoll {
    static let konto = "verbindungsprotokoll"
    static let maximum = 100

    // MARK: Reine Logik (getestet)

    static func gestartet(_ liste: [ProtokollEintrag], jetzt: Date, zuhauseID: String?, vonHand: Bool) -> [ProtokollEintrag] {
        Array((liste + [ProtokollEintrag(beginn: jetzt, ende: nil, zuhauseID: zuhauseID, vonHand: vonHand)]).suffix(maximum))
    }

    static func beendet(_ liste: [ProtokollEintrag], jetzt: Date) -> [ProtokollEintrag] {
        var neu = liste
        if let i = neu.indices.last, neu[i].ende == nil { neu[i].ende = jetzt }
        return neu
    }

    /// Trennt abgeschlossene Verbindungen von der gerade laufenden (nur die letzte offene kann laufen).
    static func aufteilen(_ liste: [ProtokollEintrag], laeuft: Bool) -> (fertig: [ProtokollEintrag], rest: [ProtokollEintrag]) {
        guard laeuft, let letzter = liste.last, letzter.ende == nil else { return (liste, []) }
        return (Array(liste.dropLast()), [letzter])
    }

    // MARK: Schlüsselbund

    private static func basis(_ konto: String) -> [String: Any] {
        [kSecClass as String: kSecClassGenericPassword,
         kSecAttrService as String: "com.nielspiter.heimtunnel",
         kSecAttrAccount as String: konto]
    }

    /// Nur in Tests gesetzt: statt des Schlüsselbunds (ein unsignierter Testlauf hat keinen).
    static var testAblage: [String: Data]?

    /// Kleine Ablage, die App und Erweiterung teilen.
    static func daten(_ konto: String) -> Data? {
        if let testAblage { return testAblage[konto] }
        var q = basis(konto)
        q[kSecReturnData as String] = true
        q[kSecMatchLimit as String] = kSecMatchLimitOne
        var ergebnis: AnyObject?
        guard SecItemCopyMatching(q as CFDictionary, &ergebnis) == errSecSuccess, let data = ergebnis as? Data else { return nil }
        return data
    }

    static func loeschen(_ konto: String) {
        guard testAblage == nil else {
            testAblage?[konto] = nil
            return
        }
        SecItemDelete(basis(konto) as CFDictionary)
    }

    static func ablegen(_ data: Data, konto: String) {
        guard testAblage == nil else {
            testAblage?[konto] = data
            return
        }
        let eintrag = basis(konto)
        let status = SecItemUpdate(eintrag as CFDictionary, [kSecValueData as String: data] as CFDictionary)
        guard status == errSecItemNotFound else { return }
        var neu = eintrag
        neu[kSecValueData as String] = data
        neu[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        SecItemAdd(neu as CFDictionary, nil)
    }

    static func laden() -> [ProtokollEintrag] {
        daten(konto).flatMap { try? JSONDecoder().decode([ProtokollEintrag].self, from: $0) } ?? []
    }

    static func sichern(_ liste: [ProtokollEintrag]) {
        guard let data = try? JSONEncoder().encode(liste) else { return }
        ablegen(data, konto: konto)
    }

    /// Alles vergessen, was der WireGuard-Tunnel sich gemerkt hat: Zeiten, letzter Fehler, Abstand der Versuche, gemeldeter Ausfall. Läuft gerade eine
    /// Verbindung, bleibt nur ihr Beginn stehen, sonst fehlte sie später im Tagebuch.
    static func leeren(laeuft: Bool) {
        let rest = aufteilen(laden(), laeuft: laeuft).rest
        if rest.isEmpty { loeschen(konto) } else { sichern(rest) }
        loeschen(TunnelStartFehler.konto)
        Versuchspause.loeschen()
        // Auch die Mitteilung über den letzten Ausfall und ihr Merker. Ob der Nutzer solche Mitteilungen will, ist eine Einstellung und bleibt.
        Ausfallmeldung.vergessen()
    }

    /// App: abgeschlossene Verbindungen abholen (und aus dem Protokoll entfernen).
    static func abholen(laeuft: Bool) -> [ProtokollEintrag] {
        let liste = laden()
        guard !liste.isEmpty else { return [] }
        let teile = aufteilen(liste, laeuft: laeuft)
        if !teile.fertig.isEmpty { sichern(teile.rest) }
        return teile.fertig
    }
}
