import Foundation
import SwiftUI
import PhotoCore

/// Sprachwahl in der App (Inhaber 14.12.2026, SOLL.md Abschnitt 15): „Wie das iPhone“ oder eine der acht Sprachen.
/// Die Wahl liegt nur auf diesem iPhone (UserDefaults). `T()` liest sie bei jedem Aufruf, darum wirkt ein Wechsel sofort,
/// sobald die Ansichten neu gezeichnet werden (`.id(AppLanguageChoice.current)` an der Wurzel).
enum AppLanguageChoice: String, CaseIterable, Identifiable {
    case system, de, en, fr, es, it, pt, nl, pl

    var id: String { rawValue }
    static let defaultsKey = "appLanguage"
    /// Sprachen, für die es `Resources/<code>.lproj` gibt.
    static let supported: [String] = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    /// Name der Sprache in ihr selbst (wie Apple es zeigt); „Wie das iPhone“ in der aktuellen Sprache.
    var title: String {
        switch self {
        case .system: return T("language.system")
        case .de: return "Deutsch"
        case .en: return "English"
        case .fr: return "Français"
        case .es: return "Español"
        case .it: return "Italiano"
        case .pt: return "Português"
        case .nl: return "Nederlands"
        case .pl: return "Polski"
        }
    }

    static func stored(_ defaults: UserDefaults = .standard) -> AppLanguageChoice {
        defaults.string(forKey: defaultsKey).flatMap(AppLanguageChoice.init(rawValue:)) ?? .system
    }

    /// Sprachcode, der gerade gilt: die Wahl oder, bei „Wie das iPhone“, die erste unterstützte Sprache des iPhones (sonst Englisch).
    static func code(_ defaults: UserDefaults = .standard, preferred: [String] = Locale.preferredLanguages) -> String {
        let choice = stored(defaults)
        if choice != .system { return choice.rawValue }
        for language in preferred {
            let code = String(language.prefix(2)).lowercased()
            if supported.contains(code) { return code }
        }
        return "en"
    }

    static var current: String { code() }

    /// Wahl speichern. Zusätzlich `AppleLanguages` dieser App setzen, damit Systemfenster (z. B. die Fotoauswahl) nach dem
    /// nächsten Start folgen. „Wie das iPhone“ entfernt beides.
    static func save(_ choice: AppLanguageChoice, defaults: UserDefaults = .standard) {
        if choice == .system {
            defaults.removeObject(forKey: defaultsKey)
            defaults.removeObject(forKey: "AppleLanguages")
        } else {
            defaults.set(choice.rawValue, forKey: defaultsKey)
            defaults.set([choice.rawValue], forKey: "AppleLanguages")
        }
    }

    /// Sprache auch für die gemeinsamen Bildschirme (Kamera, Zustimmung, Abo) sofort setzen. Vor dem Zeichnen aufrufen.
    static func syncCore() {
        let choice = stored()
        CoreText.apply(language: choice == .system ? nil : choice.rawValue)
    }

    /// Bündel mit den Texten der geltenden Sprache.
    static func bundle(for code: String = current) -> Bundle {
        if let path = Bundle.main.path(forResource: code, ofType: "lproj"), let bundle = Bundle(path: path) { return bundle }
        return .main
    }

    /// Datum und Zahlen in der Sprache der Texte, auch wenn die App die Sprache des iPhones nicht kennt; die Region des iPhones bleibt.
    static var locale: Locale { locale(code: current, region: Locale.current.region?.identifier) }

    static func locale(code: String, region: String?) -> Locale { Locale(identifier: region.map { "\(code)_\($0)" } ?? code) }

    /// Komma, Punkt und Währungszeichen folgen der Sprache der Texte, wie im Kern.
    static var numbers: Locale { TextLanguage.numbers(language: current, device: .current) }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    let text = AppLanguageChoice.bundle().localizedString(forKey: key, value: nil, table: nil)
    if text != key { return text }
    // Fehlt ein Schlüssel in einer Sprache, lieber Englisch als den Schlüssel zeigen.
    return AppLanguageChoice.bundle(for: "en").localizedString(forKey: key, value: key, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: AppLanguageChoice.numbers, arguments: args)
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0)).locale(AppLanguageChoice.numbers)) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1)).locale(AppLanguageChoice.numbers)) }
}

extension Date {
    /// Sprache der App, immer gregorianisch: Sonst stünde bei Region Saudi-Arabien ein islamisches Datum am Probeende.
    static func appStyle(device: Calendar = .current) -> Date.FormatStyle {
        Date.FormatStyle(locale: AppLanguageChoice.locale, calendar: TextLanguage.calendar(device: device))
    }

    /// „3. Dez.“ in der Sprache der App (nicht des iPhones).
    var dayMonth: String { formatted(Date.appStyle().day().month(.abbreviated)) }
    /// „3. Dezember 2026“ in der Sprache der App.
    var fullDay: String { formatted(Date.appStyle().day().month(.wide).year()) }
}
