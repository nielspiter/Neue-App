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
        if !chosen.isEmpty { return chosen }
        return Bundle.preferredLocalizations(from: supported, forPreferences: Locale.preferredLanguages).first ?? "en"
    }

    /// Für Datum und Zahlen: bei „Wie das iPhone“ die Einstellungen des iPhones, sonst die gewählte Sprache.
    static var locale: Locale {
        chosen.isEmpty ? Locale.autoupdatingCurrent : Locale(identifier: chosen)
    }

    /// Datumsanzeigen in der gewählten Sprache, aber immer gregorianisch (Region Saudi-Arabien führt sonst islamische Daten).
    static func datumsStil(_ stil: Date.FormatStyle) -> Date.FormatStyle {
        var neu = stil.locale(locale)
        neu.calendar = TextLanguage.calendar
        return neu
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
    func local(_ style: Date.FormatStyle) -> String {
        formatted(AppSprache.datumsStil(style))
    }

    /// Wie `formatted(date:time:)`, aber in der gewählten Sprache.
    func local(date: Date.FormatStyle.DateStyle, time: Date.FormatStyle.TimeStyle) -> String {
        formatted(AppSprache.datumsStil(Date.FormatStyle(date: date, time: time)))
    }
}

/// Text mit Zahl in der richtigen Form: `<key>.eins`, `.wenige` (nur Polnisch: 2–4, 22–24 …) oder `.viele`. `%d` = die Zahl.
func TZahl(_ key: String, _ zahl: Int) -> String {
    T("\(key).\(Mehrzahl.form(zahl, AppSprache.code))", zahl)
}

enum Mehrzahl {
    static func form(_ n: Int, _ sprache: String) -> String {
        if n == 1 || (n == 0 && sprache == "fr") { return "eins" }
        if sprache == "pl", (2...4).contains(n % 10), !(12...14).contains(n % 100) { return "wenige" }
        return "viele"
    }
}
