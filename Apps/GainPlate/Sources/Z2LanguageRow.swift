import Foundation
import PhotoCore

/// GP-0099 (D269, Inventar Nr. 2): Profil-Zeile „Sprache“ in Stufe 2. Sie zeigt die aktuelle App-Sprache und öffnet die
/// Auswahl der Sprache in der App (GP-0357, `AppLanguage`); früher öffnete sie die App-Einstellungen von iOS. Nur neue Oberfläche und Stufe 2; Stufe 2 kommt aus
/// `SurfaceStyle.current(defaults:)`, nie aus dem rohen Schlüssel. Die Sprache wird nur gelesen, nichts wird gespeichert.
enum Z2LanguageRow {
    static func isShown(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Sprachkennung, in der die App gerade angezeigt wird (z. B. „de“, „en“): die erste passende Übersetzung des Bundles.
    static func currentCode(preferred: [String] = Bundle.main.preferredLocalizations) -> String? {
        guard let first = preferred.first, !first.isEmpty else { return nil }
        return Locale(identifier: first).language.languageCode?.identifier ?? first
    }

    /// Name der Sprache in dieser Sprache selbst („Deutsch“, „English“); ohne bekannte Sprache nur der Strich.
    static func displayName(code: String?) -> String {
        guard let code, !code.isEmpty else { return "–" }
        let locale = Locale(identifier: code)
        guard let name = locale.localizedString(forLanguageCode: code), !name.isEmpty else { return code }
        return name.prefix(1).uppercased() + name.dropFirst()
    }

    /// Angezeigte Sprache der laufenden App (GP-0357: die in der App gewählte, sonst die des iPhones).
    static func currentName(preferred: [String] = [AppLanguage.effectiveCode() ?? ""]) -> String {
        displayName(code: currentCode(preferred: preferred))
    }
}
