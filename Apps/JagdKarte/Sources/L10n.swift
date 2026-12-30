import Foundation
import SwiftUI
import PhotoCore

/// Sprachauswahl in der App (Inhaber 14.12.2026, SOLL-Nachtrag 04:40): „Wie das iPhone“ oder eine der 8 Sprachen.
/// Die Wahl liegt nur lokal (UserDefaults) und wirkt sofort: `T()` liest aus dem passenden `<sprache>.lproj`,
/// die Wurzel der App wird über `.id(code)` neu gezeichnet.
enum LanguageChoice {
    static let storageKey = "jk.language"
    /// Leer = wie das iPhone.
    static let codes = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    /// Name jeder Sprache in ihr selbst (Deutsch, English, Français …).
    static func ownName(_ code: String) -> String {
        Locale(identifier: code).localizedString(forLanguageCode: code)?.capitalized(with: Locale(identifier: code)) ?? code
    }

    /// Gewählter Code oder leer.
    static var stored: String { UserDefaults.standard.string(forKey: storageKey) ?? "" }

    /// Tatsächlich verwendete Sprache: Wahl, sonst die erste unterstützte Sprache des iPhones, sonst Englisch.
    static var effective: String {
        let s = stored
        if codes.contains(s) { return s }
        for pref in Locale.preferredLanguages {
            let c = String(pref.prefix(2))
            if codes.contains(c) { return c }
        }
        return "en"
    }

    /// Datum, Uhrzeit und Zahlen in der Sprache der Texte, aber nach den Gewohnheiten des Landes (24 Stunden, Komma …).
    static var locale: Locale {
        let current = Locale.autoupdatingCurrent
        if current.language.languageCode?.identifier == effective { return current }
        return Locale(identifier: "\(effective)_\(current.region?.identifier ?? "DE")")
    }

    /// Tag, Monat und Jahr stehen und zählen immer im gregorianischen Kalender, auch wenn das iPhone (z. B. Region Saudi-Arabien) einen anderen führt:
    /// Sonst hieße das Jagdjahr „1448/49“. Zeitzone und erster Wochentag bleiben die des iPhones. Ein gregorianisches iPhone behält seinen Kalender.
    static func calendar(device: Calendar = .current) -> Calendar {
        guard device.identifier != .gregorian else { return device }
        var result = Calendar(identifier: .gregorian)
        result.locale = locale
        result.timeZone = device.timeZone
        result.firstWeekday = device.firstWeekday
        return result
    }

    /// Texte des Kerns (Bezahlseite, Begrüßung) folgen derselben Sprache. Vor dem Zeichnen aufrufen.
    static func syncCore() { CoreText.apply(language: effective, overrides: AppRecipe.coreTexts) }

    private static var cache: (code: String, bundle: Bundle)?
    static var bundle: Bundle {
        let code = effective
        if let c = cache, c.code == code { return c.bundle }
        let b = Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)) ?? .main
        cache = (code, b)
        return b
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    let text = LanguageChoice.bundle.localizedString(forKey: key, value: nil, table: nil)
    if text != key { return text }
    return Bundle.main.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: LanguageChoice.locale, arguments: args)
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0)).locale(LanguageChoice.locale)) }
}

