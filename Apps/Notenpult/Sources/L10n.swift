import Foundation
import PhotoCore

/// Sprachauswahl in der App (Inhaber 14.12.2026): „Wie das iPhone“ oder eine der 8 Sprachen, sofort wirksam, lokal gespeichert.
/// Gleicher Aufbau wie in Nachtbuch (`Apps/SchlafTagebuch/Sources/L10n.swift`, Zweig claude/schlaf-leitbild).
enum AppSprache {
    /// Schlüssel in UserDefaults; leer = Sprache des iPhones.
    static let key = "app.language"
    static let supported = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    /// Name jeder Sprache in ihrer eigenen Sprache (wird nicht übersetzt).
    static func nativeName(_ code: String) -> String {
        switch code {
        case "de": return "Deutsch"
        case "en": return "English"
        case "fr": return "Français"
        case "es": return "Español"
        case "it": return "Italiano"
        case "pt": return "Português"
        case "nl": return "Nederlands"
        case "pl": return "Polski"
        default: return code
        }
    }

    /// Gewählte Sprache oder leer.
    static var chosen: String {
        let value = UserDefaults.standard.string(forKey: key) ?? ""
        return supported.contains(value) ? value : ""
    }

    /// Tatsächlich angezeigte Sprache.
    static var code: String {
        if !chosen.isEmpty { return chosen }
        return Bundle.preferredLocalizations(from: supported, forPreferences: Locale.preferredLanguages).first ?? "en"
    }

    /// Für Datum und Zahlen: immer die Sprache der Texte, dazu die Region des iPhones. Kennt die App die Sprache des iPhones nicht, sind
    /// ihre Texte englisch, und das Datum ist es dann auch.
    static var locale: Locale { locale(code: code, isSystem: chosen.isEmpty, device: .autoupdatingCurrent) }

    static func locale(code: String, isSystem: Bool, device: Locale) -> Locale {
        if isSystem, device.language.languageCode?.identifier == code { return device }
        return Locale(identifier: device.region.map { "\(code)_\($0.identifier)" } ?? code)
    }

    /// Komma, Punkt und Währungszeichen folgen der Sprache der Texte, nicht der Region des iPhones.
    static var numbers: Locale { TextLanguage.numbers(language: code, device: .current) }

    /// Texte, Preise und Datum des Kerns (Kamera, Zustimmung) in der gewählten Sprache; beim Start und bei jedem Wechsel.
    static func applyToCore() { CoreText.apply(language: chosen.isEmpty ? nil : chosen) }

    static var bundle: Bundle {
        guard let path = Bundle.main.path(forResource: code, ofType: "lproj"),
              let bundle = Bundle(path: path) else { return .main }
        return bundle
    }

    /// Die Sprache der KI-Auswertung richtet sich nach der Sprachliste des iPhones (`AppLanguage.current` im Kern). Damit sie der
    /// Wahl im Profil folgt, trägt die App die gewählte Sprache als eigene Sprachliste ein; das wirkt ab dem nächsten Start der App.
    /// „Wie das iPhone“ entfernt den Eintrag wieder.
    static func applyToSystem(_ code: String, defaults: UserDefaults = .standard) {
        if supported.contains(code) {
            defaults.set([code], forKey: "AppleLanguages")
        } else {
            defaults.removeObject(forKey: "AppleLanguages")
        }
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    AppSprache.bundle.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: AppSprache.bundle.localizedString(forKey: key, value: nil, table: nil), locale: AppSprache.numbers, arguments: args)
}

extension Date {
    /// Datum in der gewählten Sprache, z. B. `date.local(.dateTime.weekday(.wide))`. Immer gregorianisch: Sonst hieße der 30. Dezember auf
    /// einem iPhone mit Region Saudi-Arabien „10. Radschab“.
    func local(_ style: Date.FormatStyle) -> String {
        var style = style.locale(AppSprache.locale)
        style.calendar = TextLanguage.calendar
        return formatted(style)
    }

    /// Wie `formatted(date:time:)`, aber in der gewählten Sprache.
    func local(date: Date.FormatStyle.DateStyle, time: Date.FormatStyle.TimeStyle) -> String {
        local(Date.FormatStyle(date: date, time: time))
    }
}
