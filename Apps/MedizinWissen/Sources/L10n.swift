import Foundation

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
        if !chosen.isEmpty { return chosen }
        return Bundle.preferredLocalizations(from: supported, forPreferences: Locale.preferredLanguages).first ?? "en"
    }

    /// Für Datum und Zahlen: bei „Wie das iPhone“ die Einstellungen des iPhones, sonst die gewählte Sprache.
    static var locale: Locale {
        chosen.isEmpty ? Locale.autoupdatingCurrent : Locale(identifier: chosen)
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

/// Text mit Anzahl vorn: bei genau 1 gilt `<Schlüssel>.one` („1 Karte“ statt „1 Karten“).
func TN(_ key: String, _ count: Int, _ args: CVarArg...) -> String {
    let format = AppSprache.bundle.localizedString(forKey: count == 1 ? key + ".one" : key, value: nil, table: nil)
    return String(format: format, locale: AppSprache.locale, arguments: [count] + args)
}

extension String {
    /// Zahl und Einheit bleiben am Zeilenende zusammen („412 mg/dl“). Nur für die Anzeige; gespeichert wird der Text unverändert.
    var glued: String {
        replacingOccurrences(of: "(?<=[A-Za-zµ])/(?=(?:dl|dL|ml|mL|l|L|mol|kg|min|h|d)(?![A-Za-zÀ-ž]))", with: "\u{2060}/\u{2060}", options: .regularExpression)
            .replacingOccurrences(of: "(?<=[0-9]) (?=(?:%|mmHg|(?:[kmµn]?(?:g|l|L|m|mol|U)|dl|dL|cm|IE)(?![A-Za-zÀ-ž])))", with: "\u{00A0}", options: .regularExpression)
    }
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0)).locale(AppSprache.locale)) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1)).locale(AppSprache.locale)) }
}

extension Date {
    /// Datum in der gewählten Sprache, z. B. `night.local(.dateTime.weekday(.wide))`. Immer gregorianisch, auch wenn das iPhone
    /// einen anderen Kalender zeigt.
    func local(_ style: Date.FormatStyle) -> String {
        var own = style.locale(AppSprache.locale)
        own.calendar = Calendar(identifier: .gregorian)
        return formatted(own)
    }

    /// Wie `formatted(date:time:)`, aber in der gewählten Sprache.
    func local(date: Date.FormatStyle.DateStyle, time: Date.FormatStyle.TimeStyle) -> String {
        local(Date.FormatStyle(date: date, time: time))
    }
}
