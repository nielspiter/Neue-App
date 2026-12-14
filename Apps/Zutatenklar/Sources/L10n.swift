import Foundation
import SwiftUI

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

    /// Wahl speichern. Zusätzlich `AppleLanguages` dieser App setzen, damit Kern-Bildschirme und die Sprache der KI-Antwort
    /// nach dem nächsten Start folgen (der Kern liest die Sprache des Systems). „Wie das iPhone“ entfernt beides.
    static func save(_ choice: AppLanguageChoice, defaults: UserDefaults = .standard) {
        if choice == .system {
            defaults.removeObject(forKey: defaultsKey)
            defaults.removeObject(forKey: "AppleLanguages")
        } else {
            defaults.set(choice.rawValue, forKey: defaultsKey)
            defaults.set([choice.rawValue], forKey: "AppleLanguages")
        }
    }

    /// Bündel mit den Texten der geltenden Sprache.
    static func bundle(for code: String = current) -> Bundle {
        if let path = Bundle.main.path(forResource: code, ofType: "lproj"), let bundle = Bundle(path: path) { return bundle }
        return .main
    }

    static var locale: Locale { Locale(identifier: current) }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    let text = AppLanguageChoice.bundle().localizedString(forKey: key, value: nil, table: nil)
    if text != key { return text }
    // Fehlt ein Schlüssel in einer Sprache, lieber Englisch als den Schlüssel zeigen.
    return AppLanguageChoice.bundle(for: "en").localizedString(forKey: key, value: key, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: AppLanguageChoice.locale, arguments: args)
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0)).locale(AppLanguageChoice.locale)) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1)).locale(AppLanguageChoice.locale)) }
}
