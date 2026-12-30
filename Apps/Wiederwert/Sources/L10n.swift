import Foundation
import PhotoCore

/// Sprachauswahl in der App (SOLL.md Nachtrag 14.12.2026 04:40): Profil → „Sprache“ mit „Wie das iPhone“ und acht Sprachen.
/// Die Wahl liegt nur lokal (UserDefaults). Leer = Sprache des iPhones. `T()` liest die Texte aus dem passenden `<sprache>.lproj`.
enum AppLanguage {
    static let key = "appLanguage"
    /// Reihenfolge wie in der Auswahl; jede Sprache in ihrem eigenen Namen.
    static let codes = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]
    static let names: [String: String] = [
        "de": "Deutsch", "en": "English", "fr": "Français", "es": "Español",
        "it": "Italiano", "pt": "Português", "nl": "Nederlands", "pl": "Polski",
    ]

    /// Gewählte Sprache oder `nil` (= wie das iPhone); unbekannte Werte zählen als `nil`.
    static func choice(_ defaults: UserDefaults = .standard) -> String? {
        guard let code = defaults.string(forKey: key), codes.contains(code) else { return nil }
        return code
    }

    /// Sprache, in der die App ihre Texte zeigt.
    static func current(_ defaults: UserDefaults = .standard) -> String {
        if let code = choice(defaults) { return code }
        // Unbekannte Sprache des iPhones: Englisch, wie es iOS mit `CFBundleDevelopmentRegion` und der Kern auch tun.
        let first = Bundle.main.preferredLocalizations.first.map { String($0.prefix(2)) } ?? "en"
        return codes.contains(first) ? first : "en"
    }

    /// Eigene Sprachliste der App (iOS). Danach richten sich ab dem nächsten Start der App die Sprache, in der die KI das Inserat
    /// schreibt (`AppLanguage.current` im Kern), und die Rückfragen von iOS (Kamera). Ohne Wahl entfällt der Eintrag wieder.
    static func applyToSystem(_ defaults: UserDefaults = .standard) {
        if let code = choice(defaults) {
            guard (defaults.array(forKey: systemList) as? [String])?.first != code else { return }
            defaults.set([code], forKey: systemList)
            defaults.set(true, forKey: ownListKey)
        } else {
            forgetSystem(defaults)
        }
    }

    /// Nimmt nur den eigenen Eintrag zurück, nie eine Sprache, die der Nutzer in den iPhone-Einstellungen für die App gewählt hat.
    static func forgetSystem(_ defaults: UserDefaults = .standard) {
        guard defaults.bool(forKey: ownListKey) else { return }
        defaults.removeObject(forKey: systemList)
        defaults.removeObject(forKey: ownListKey)
    }

    /// Eintrag von iOS mit den Sprachen der App.
    private static let systemList = "AppleLanguages"
    /// Merker: Die Sprachliste stammt aus unserer Auswahl, nicht aus den iPhone-Einstellungen (dort kann man je App eine Sprache wählen).
    static let ownListKey = "wiederwert.languageList"

    /// Alle Sprachpakete einmal geladen (T() läuft sehr oft).
    private static let bundles: [String: Bundle] = {
        var result: [String: Bundle] = [:]
        for code in codes {
            if let path = Bundle.main.path(forResource: code, ofType: "lproj"), let bundle = Bundle(path: path) {
                result[code] = bundle
            }
        }
        return result
    }()

    /// Text in einer bestimmten Sprache, unverändert; `nil`, wenn es ihn dort nicht gibt.
    static func text(_ key: String, in code: String) -> String? {
        guard let text = bundles[code]?.localizedString(forKey: key, value: "", table: nil), !text.isEmpty, text != key else { return nil }
        return text
    }

    /// Sprachpaket der gewählten Sprache; ohne Wahl das normale Paket (iOS wählt dann selbst).
    static var bundle: Bundle {
        guard let code = choice(), let bundle = bundles[code] else { return .main }
        return bundle
    }

    /// Für Zahlen, Beträge und Datum: gewählte Sprache mit der Region des iPhones (Währung bleibt die des Landes).
    static var locale: Locale {
        guard let code = choice() else { return .current }
        if let region = Locale.current.region?.identifier { return Locale(identifier: "\(code)_\(region)") }
        return Locale(identifier: code)
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings).
func T(_ key: String) -> String {
    // WW-0204: Name des Bereichs („Stapel“) aus `AreaName`.
    AreaName.apply(AppLanguage.bundle.localizedString(forKey: key, value: nil, table: nil))
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: AreaName.apply(AppLanguage.bundle.localizedString(forKey: key, value: nil, table: nil)),
           locale: AppLanguage.locale, arguments: args)
}

extension Calendar {
    /// Kalender der App: immer gregorianisch, auch wenn das iPhone (z. B. Region Saudi-Arabien) einen anderen führt.
    static var app: Calendar { TextLanguage.calendar }
}

extension Date {
    /// Datum in der gewählten Sprache, gregorianisch: Sonst hieße der 30. Dezember dort „10. Radschab“.
    func local(_ style: Date.FormatStyle) -> String {
        var style = style.locale(AppLanguage.locale)
        style.calendar = .app
        return formatted(style)
    }

    /// Nur der Tag, z. B. „30. Dezember 2026“.
    func local(date: Date.FormatStyle.DateStyle) -> String {
        local(Date.FormatStyle(date: date, time: .omitted))
    }
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0)).locale(AppLanguage.locale)) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1)).locale(AppLanguage.locale)) }
}
