import Foundation
import PhotoCore

/// Sprachauswahl in der App (Inhaber 14.12.2026): „Wie das iPhone“ oder eine der 8 Sprachen, sofort wirksam, lokal gespeichert.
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
        resolve(chosen: chosen, preferred: Locale.preferredLanguages)
    }

    /// Gewählte Sprache, sonst die erste Sprache des iPhones, die Margino kann, sonst Englisch.
    static func resolve(chosen: String, preferred: [String]) -> String {
        if supported.contains(chosen) { return chosen }
        for language in preferred {
            let short = String(language.prefix(2)).lowercased()
            if supported.contains(short) { return short }
        }
        return "en"
    }

    /// Ob die App einfach der ersten Sprache des iPhones folgt.
    private static var followsPhone: Bool {
        chosen.isEmpty && Locale.preferredLanguages.first.map { String($0.prefix(2)).lowercased() } == code
    }

    /// Für Datum und Zahlen: bei „Wie das iPhone“ die Einstellungen des iPhones, sonst die gewählte Sprache.
    static var locale: Locale {
        followsPhone ? Locale.autoupdatingCurrent : Locale(identifier: code)
    }

    /// Texte des Kerns (Bezahlseite, Zustimmung, Kamera, Einstellungen) und die Sprache der KI-Antworten folgen derselben Wahl.
    /// Vor dem Zeichnen aufrufen.
    static func syncCore() {
        CoreText.apply(language: followsPhone ? nil : code, overrides: ["error.notConfigured": T("error.unavailable")])
    }

    static var bundle: Bundle {
        guard let path = Bundle.main.path(forResource: code, ofType: "lproj"),
              let bundle = Bundle(path: path) else { return .main }
        return bundle
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    AppSprache.bundle.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: AppSprache.bundle.localizedString(forKey: key, value: nil, table: nil), locale: AppSprache.locale, arguments: args)
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0)).locale(AppSprache.locale)) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1)).locale(AppSprache.locale)) }
}

extension Date {
    /// Datum in der gewählten Sprache, z. B. `night.local(.dateTime.weekday(.wide))`.
    /// Immer im gregorianischen Kalender, auch wenn das iPhone (z. B. Region Saudi-Arabien) einen anderen führt.
    func local(_ style: Date.FormatStyle) -> String {
        var style = style
        style.calendar = TextLanguage.calendar
        return formatted(style.locale(AppSprache.locale))
    }

    /// Wie `formatted(date:time:)`, aber in der gewählten Sprache.
    func local(date: Date.FormatStyle.DateStyle, time: Date.FormatStyle.TimeStyle) -> String {
        local(Date.FormatStyle(date: date, time: time))
    }
}
