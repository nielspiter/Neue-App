import Foundation
import PhotoCore

/// Sprachwahl in der App (Profil → Sprache). Leer = wie das iPhone. Die Wahl liegt nur lokal in UserDefaults.
enum AppLanguage {
    static let key = "wandklar.language"
    /// Die Sprachen der ersten Fassung (koordination/SOLL.md, Nachtrag 04:30/04:40).
    static let codes = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    /// Sprache nur für einen Abschnitt, z. B. die Mängelanzeige in der Sprache der Vermietung.
    @TaskLocal static var scoped: String?

    static func with<R>(_ code: String?, _ body: () throws -> R) rethrows -> R { try $scoped.withValue(code, operation: body) }

    /// Sprache der Texte gerade jetzt (gewählt, für einen Abschnitt gesetzt oder die des iPhones).
    static var currentCode: String {
        if let code = scoped ?? selected() { return code }
        let code = String((Bundle.main.preferredLocalizations.first ?? "en").prefix(2))
        return codes.contains(code) ? code : "en"
    }

    /// Gewählte Sprache oder nil für „Wie das iPhone“.
    static func selected(defaults: UserDefaults = .standard) -> String? {
        guard let code = defaults.string(forKey: key), codes.contains(code) else { return nil }
        return code
    }

    /// Wahl beim Start der App (einmal gelesen in `WandklarApp.init`).
    static let atLaunch: String? = selected()
    /// Nur beim Weg zurück zu „Wie das iPhone“: iOS nennt der App deren Sprache erst nach einem Neustart wieder.
    static var needsRestart: Bool { selected() == nil && atLaunch != nil }

    /// Gemeinsame Seiten (Kamera, Bezahlseite, Zustimmung) und Antworten der KI auf die gewählte Sprache stellen.
    static func applyToCore() { CoreText.apply(language: selected(), overrides: AppRecipe.coreTexts) }

    /// Wahl anwenden: Texte der App, gemeinsame Seiten und KI sofort; Systemfragen des iPhones folgen `AppleLanguages`
    /// ab dem nächsten Start.
    static func choose(_ code: String, defaults: UserDefaults = .standard) {
        if code.isEmpty {
            defaults.removeObject(forKey: key)
            defaults.removeObject(forKey: "AppleLanguages")
        } else {
            defaults.set(code, forKey: key)
            defaults.set([code], forKey: "AppleLanguages")
        }
        if defaults === UserDefaults.standard { applyToCore() }
    }

    /// Bundle mit den Texten der gewählten Sprache; ohne Wahl das normale Bundle (Sprache des iPhones).
    static var bundle: Bundle {
        guard let code = scoped ?? selected(),
              let path = Bundle.main.path(forResource: code, ofType: "lproj"),
              let bundle = Bundle(path: path) else { return .main }
        return bundle
    }

    /// Locale für Zahlen und Datum: gewählte Sprache mit der Region des iPhones, sonst die Locale des iPhones.
    static var locale: Locale {
        guard let code = scoped ?? selected() else { return .current }
        if let region = Locale.current.region?.identifier { return Locale(identifier: "\(code)_\(region)") }
        return Locale(identifier: code)
    }

    /// Name der Sprache in ihr selbst („Deutsch“, „Français“).
    static func nativeName(_ code: String) -> String {
        let name = Locale(identifier: code).localizedString(forLanguageCode: code) ?? code
        return name.prefix(1).uppercased() + name.dropFirst()
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings), in der gewählten Sprache.
func T(_ key: String) -> String {
    AppLanguage.bundle.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: AppLanguage.locale, arguments: args)
}

extension Date {
    /// Datum in der gewählten Sprache, z. B. „14. Dez. 2026“.
    var mediumDay: String { formatted(.appDateTime.day().month(.abbreviated).year().locale(AppLanguage.locale)) }
    /// Ausgeschrieben, z. B. „14. Dezember 2026“.
    var longDay: String { formatted(.appDateTime.day().month(.wide).year().locale(AppLanguage.locale)) }
    /// Ohne Jahr, z. B. „14. Dezember“.
    var dayAndMonth: String { formatted(.appDateTime.day().month(.wide).locale(AppLanguage.locale)) }
    /// Kurz ohne Jahr, z. B. „14. Dez.“.
    var shortDay: String { formatted(.appDateTime.day().month(.abbreviated).locale(AppLanguage.locale)) }
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0)).locale(AppLanguage.locale)) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1)).locale(AppLanguage.locale)) }
}
