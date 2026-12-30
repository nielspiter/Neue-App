import SwiftUI

/// GP-0357 (Inhaber 14.12.2026, SOLL.md 04:40): Sprache IN der App wählen. „Wie das iPhone“ (Standard) oder eine der
/// 8 Sprachen DE, EN, FR, ES, IT, PT, NL, PL, jeweils im eigenen Namen. Umschalten wirkt sofort, ohne Neustart; die Wahl
/// bleibt nur auf diesem Gerät (UserDefaults). Angeboten wird nur, was als `<sprache>.lproj` in der App liegt, damit nie
/// eine halbe Sprache erscheint. Texte des Kerns (Bezahlseite, Kamera, Fragebogen) wechseln mit (`CoreLanguage`).
enum AppLanguage {
    static let defaultsKey = "gp.appLanguage"
    /// Reihenfolge in der Auswahl (Länderplanung: DACH, GB/IE, Süden, übriges Europa).
    static let supported = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    /// Gewählte Sprache oder nil für „Wie das iPhone“. Unbekannte oder nicht vorhandene Sprachen zählen als nil.
    static func chosen(defaults: UserDefaults = .standard, available: [String] = available()) -> String? {
        guard let code = defaults.string(forKey: defaultsKey), available.contains(code) else { return nil }
        return code
    }

    static func set(_ code: String?, defaults: UserDefaults = .standard) {
        if let code { defaults.set(code, forKey: defaultsKey) } else { defaults.removeObject(forKey: defaultsKey) }
    }

    /// Sprachen, die die App wirklich mitbringt, in der Reihenfolge von `supported`.
    static func available(localizations: [String] = Bundle.main.localizations) -> [String] {
        let have = Set(localizations.map { Locale(identifier: $0).language.languageCode?.identifier ?? $0 })
        return supported.filter { have.contains($0) }
    }

    /// Sprache, in der die App gerade spricht: die gewählte, sonst die passende Übersetzung zum iPhone.
    static func effectiveCode(defaults: UserDefaults = .standard,
                              preferred: [String] = Bundle.main.preferredLocalizations) -> String? {
        if let chosen = chosen(defaults: defaults) { return chosen }
        guard let first = preferred.first, !first.isEmpty else { return nil }
        return Locale(identifier: first).language.languageCode?.identifier ?? first
    }

    /// Name einer Sprache in ihr selbst („Deutsch“, „English“, „Français“ …).
    static func ownName(_ code: String) -> String {
        let name = Locale(identifier: code).localizedString(forLanguageCode: code) ?? code
        return name.prefix(1).uppercased() + name.dropFirst()
    }

    // MARK: Texte

    private static var bundles: [String: Bundle] = [:]
    private static let lock = NSLock()

    /// Bundle mit den Texten der gewählten Sprache; ohne Wahl das Haupt-Bundle (iOS wählt dann selbst).
    static var bundle: Bundle {
        guard let code = chosen() else { return .main }
        lock.lock(); defer { lock.unlock() }
        if let cached = bundles[code] { return cached }
        guard let path = Bundle.main.path(forResource: code, ofType: "lproj"), let found = Bundle(path: path) else { return .main }
        bundles[code] = found
        return found
    }

    /// Text zu einem Schlüssel in der gewählten Sprache. Fehlt er dort, gilt die Sprache des iPhones.
    static func string(_ key: String) -> String {
        let value = bundle.localizedString(forKey: key, value: missing, table: nil)
        if value != missing { return value }
        return Bundle.main.localizedString(forKey: key, value: nil, table: nil)
    }

    private static let missing = "\u{1}gp.missing\u{1}"

    /// Locale für Zahlen in Sätzen: gewählte Sprache mit der Region des iPhones, sonst wie das iPhone.
    static var locale: Locale {
        guard let code = chosen() else { return .current }
        guard let region = Locale.current.region?.identifier else { return Locale(identifier: code) }
        return Locale(identifier: "\(code)_\(region)")
    }
}

/// Wurzel der App: zeichnet bei einem Sprachwechsel alles neu (`.id`) und gibt Datum/Zahlen in SwiftUI die Sprache mit.
private struct AppLanguageRoot: ViewModifier {
    @AppStorage(AppLanguage.defaultsKey) private var code: String = ""
    let onChange: @MainActor () -> Void

    func body(content: Content) -> some View {
        // Vor dem Neuzeichnen: der Kern spricht dann schon die neue Sprache.
        let _ = CoreLanguage.apply()
        content
            .id(code)
            .environment(\.locale, AppLanguage.locale)
            // GP-0388: auch Datumsräder und Diagramme zeigen den gregorianischen Kalender.
            .environment(\.calendar, Calendar.app(device: .autoupdatingCurrent))
            .onChange(of: code) { _, _ in onChange() }
    }
}

extension View {
    /// GP-0357: am Einstieg der App anbringen (`GainPlateApp`).
    /// `onChange`: was nach einem Wechsel neu gebildet werden muss (Texte der Bezahlseite).
    func appLanguageRoot(onChange: @escaping @MainActor () -> Void = {}) -> some View {
        modifier(AppLanguageRoot(onChange: onChange))
    }
}
