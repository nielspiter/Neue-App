import Foundation

/// GP-0041 (D212, Inventar Nr. 104): „Funktion vorschlagen“ im Profil unter Hilfe. Öffnet die Mail-App mit vorausgefülltem
/// Betreff (nur App-Name und Version). Es werden keine Daten mitgeschickt.
enum FeatureSuggestion {
    /// Empfänger: die eine in der App hinterlegte Support-Adresse (`HelpCenter.supportEmail`, D270). Keine zweite Adresse.
    /// Heute noch nicht eingetragen, also leer: dann bleibt der Eintrag ausgeblendet. Nicht raten, nicht erfinden.
    static var address: String { HelpCenter.supportEmail ?? "" }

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
