import Foundation

/// GP-0041 (D212, Inventar Nr. 104): „Funktion vorschlagen“ im Profil unter Hilfe. Öffnet die Mail-App mit vorausgefülltem
/// Betreff (nur App-Name und Version). Es werden keine Daten mitgeschickt.
enum FeatureSuggestion {
    /// Empfänger-Adresse für Funktionsvorschläge. Heute bewusst LEER: Niels legt die Feedback-Adresse noch fest.
    /// Solange sie leer ist, bleibt der Eintrag ausgeblendet. Nicht raten, nicht erfinden.
    static let address: String = ""

    /// Sichtbar nur mit eingetragener Adresse und nur in Stufe 2. Die Stufe kommt aus `SurfaceStyle.current(defaults:)`
    /// (berücksichtigt den Ab-Werk-Wert der TestFlight-Fassung, D202), nicht aus dem rohen Schalter.
    static func isVisible(address: String = FeatureSuggestion.address, defaults: UserDefaults = .standard) -> Bool {
        isValid(address) && SurfaceStyle.current(defaults: defaults) == .stage2
    }

    /// Eine brauchbare Adresse: nicht leer, mit „@“.
    static func isValid(_ address: String) -> Bool {
        let trimmed = address.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmed.isEmpty && trimmed.contains("@")
    }

    /// Betreff: nur App-Name und Version.
    static func subject(appName: String = AppName.display, version: String = HelpCenter.appVersion) -> String {
        T("gp41.mail.subject", appName, version)
    }

    /// mailto-Link mit Betreff, oder `nil` ohne gültige Adresse. Kein Text, keine Daten im Link.
    static func mailURL(address: String = FeatureSuggestion.address,
                        appName: String = AppName.display,
                        version: String = HelpCenter.appVersion) -> URL? {
        guard isValid(address) else { return nil }
        var parts = URLComponents()
        parts.scheme = "mailto"
        parts.path = address.trimmingCharacters(in: .whitespacesAndNewlines)
        parts.queryItems = [URLQueryItem(name: "subject", value: subject(appName: appName, version: version))]
        return parts.url
    }
}
