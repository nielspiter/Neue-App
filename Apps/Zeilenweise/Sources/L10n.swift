import Foundation
import SwiftUI
import PhotoCore

/// Sprache der App (Ich → „Sprache der App“): „Wie das iPhone“ oder eine der acht Sprachen, sofort wirksam.
/// Die Texte der App kommen aus dem gewählten `<sprache>.lproj`, die des Kerns über `CoreText.apply` und `CoreWording`. Nur Dialoge von iOS selbst
/// (z. B. die Frage nach der Kamera) folgen erst beim nächsten Start (über `AppleLanguages`).
enum AppLang {
    static let codes = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]
    static let key = "zeilenweise.appLanguage"
    static let system = "system"

    /// Gewählt: "system" oder ein Sprachcode.
    static var chosen: String {
        let value = UserDefaults.standard.string(forKey: key) ?? system
        return codes.contains(value) ? value : system
    }

    /// Sprache, in der die App gerade spricht.
    static var effective: String {
        if chosen != system { return chosen }
        return best(of: Locale.preferredLanguages)
    }

    /// Die erste Sprache des iPhones, die die App spricht; sonst Englisch (iOS selbst fiele auf Deutsch zurück).
    static func best(of preferred: [String]) -> String {
        preferred.lazy.compactMap { $0.split(separator: "-").first.map(String.init) }.first { codes.contains($0) } ?? "en"
    }

    static var locale: Locale { Locale(identifier: effective) }

    private static var cache: (code: String, bundle: Bundle)?

    static var bundle: Bundle {
        let code = effective
        if let cache, cache.code == code { return cache.bundle }
        let found = Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)) ?? .main
        cache = (code, found)
        return found
    }

    /// Wählt die Sprache. Dialoge von iOS folgen beim nächsten Start.
    static func choose(_ code: String) {
        let defaults = UserDefaults.standard
        if code == system || !codes.contains(code) {
            defaults.removeObject(forKey: key)
            defaults.removeObject(forKey: "AppleLanguages")
        } else {
            defaults.set(code, forKey: key)
            defaults.set([code], forKey: "AppleLanguages")
        }
        cache = nil
    }

    /// Name einer Sprache in ihr selbst (so findet jeder seine Sprache).
    static func ownName(_ code: String) -> String {
        switch code {
        case "de": return "Deutsch"
        case "en": return "English"
        case "fr": return "Français"
        case "es": return "Español"
        case "it": return "Italiano"
        case "pt": return "Português"
        case "nl": return "Nederlands"
        case "pl": return "Polski"
        default: return T("lang.system")
        }
    }

    /// Name einer Sprache in der Sprache der App (für „Übersetzen in“).
    static func name(_ code: String) -> String { T("lang.name.\(code)") }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    AppLang.bundle.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: AppLang.locale, arguments: args)
}

extension Date {
    /// Langes Datum, z. B. „6. März 1864“ oder „6 March 1864“.
    var longDay: String {
        formatted(Date.FormatStyle(locale: AppLang.locale, calendar: Calendar(identifier: .gregorian)).day().month(.wide).year())
    }

    /// Tag und Monat, z. B. „1. Januar“, auch wenn das iPhone einen anderen Kalender zeigt.
    var dayAndMonth: String {
        formatted(Date.FormatStyle(locale: AppLang.locale, calendar: Calendar(identifier: .gregorian)).day().month(.wide))
    }

    /// Nur Monat und Jahr, z. B. „März 1864“.
    var longMonth: String {
        formatted(Date.FormatStyle(locale: AppLang.locale, calendar: Calendar(identifier: .gregorian)).month(.wide).year())
    }
}

/// Text des Kerns in der Sprache und im Wortlaut der App.
func coreText(_ key: String) -> String { CoreText.current(key) }

func coreText(_ key: String, _ args: CVarArg...) -> String {
    String(format: CoreText.current(key), locale: AppLang.locale, arguments: args)
}

/// Wortlaut der Kern-Texte (Kamera, Bezahlseite, Einstellungen), die nur hier stimmen: Seiten statt Auswertungen, was gelöscht
/// wird, und auf Deutsch die Sie-Form. Alles Übrige übersetzt der Kern selbst in die gewählte Sprache (`apply`).
enum CoreWording {
    /// Vor dem Aufbau der Oberfläche und nach jedem Sprachwechsel aufrufen: Texte und Datumsangaben des Kerns folgen der App.
    static func apply() {
        let language = AppLang.effective
        CoreText.apply(language: language, overrides: texts(for: language))
    }

    static func texts(for language: String) -> [String: String] {
        var out = language == "de" ? formal : [:]
        for key in ["settings.delete.message", "settings.privacy.body", "settings.freeLeft", "settings.freeLeft.card", "settings.getPremium.card",
                    "capture.freeLeft", "plan.pack", "paywall.restore", "paywall.terms", "paywall.calm.free",
                    "error.notConfigured"] {
            out[key] = T("core.\(key)")
        }
        return out
    }

    /// Deutsche Kern-Texte in der Sie-Form (`Resources/core-sie.json`).
    static let formal: [String: String] = {
        guard let url = Bundle.main.url(forResource: "core-sie", withExtension: "json"), let data = try? Data(contentsOf: url) else { return [:] }
        return (try? JSONDecoder().decode([String: String].self, from: data)) ?? [:]
    }()
}
