import Foundation
import SwiftUI

/// Sprache der App (Ich → „Sprache der App“): „Wie das iPhone“ oder eine der acht Sprachen, sofort wirksam.
/// Die Texte der App kommen aus dem gewählten `<sprache>.lproj`, die des Kerns über `CoreWording`. Nur Dialoge von iOS selbst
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
        let preferred = Bundle.main.preferredLocalizations.first.map { String($0.prefix(2)) } ?? "de"
        return codes.contains(preferred) ? preferred : "en"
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
    /// Datum kurz und tabellarisch, z. B. „03.05.1916“ (Deutsch) oder „05/03/1916“.
    var shortDay: String {
        formatted(Date.FormatStyle(date: .numeric, time: .omitted).locale(AppLang.locale))
    }
}

/// Wortlaut der Kern-Texte (Kamera, Bezahlseite, Einstellungen) für diese App: in der gewählten App-Sprache, auf Deutsch in der
/// Sie-Form wie der Rest der App, und mit den Angaben, die nur hier stimmen (Seiten statt Auswertungen, was gelöscht wird).
enum CoreWording {
    static func texts(for language: String) -> [String: String] {
        // Spricht die App eine andere Sprache als das iPhone, kommen alle Kern-Texte aus deren Übersetzung.
        var out = AppLang.chosen == AppLang.system ? [:] : bundled(language)
        if language == "de" { out.merge(formal) { _, own in own } }
        for key in ["settings.delete.message", "settings.privacy.body", "settings.freeLeft", "settings.freeLeft.card", "settings.getPremium.card",
                    "capture.freeLeft", "plan.pack", "paywall.restore", "paywall.terms", "paywall.calm.free"] {
            out[key] = T("core.\(key)")
        }
        return out
    }

    /// Übersetzung aus dem Paket des Kerns.
    static func bundled(_ language: String) -> [String: String] {
        guard let url = Bundle.main.url(forResource: "PhotoCore_PhotoCore", withExtension: "bundle"), let core = Bundle(url: url),
              let table = core.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: language),
              let texts = NSDictionary(contentsOf: table) as? [String: String] else { return [:] }
        return texts
    }

    /// Deutsche Kern-Texte in der Sie-Form (`Resources/core-sie.json`).
    static let formal: [String: String] = {
        guard let url = Bundle.main.url(forResource: "core-sie", withExtension: "json"), let data = try? Data(contentsOf: url) else { return [:] }
        return (try? JSONDecoder().decode([String: String].self, from: data)) ?? [:]
    }()
}
