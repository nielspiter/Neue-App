import Foundation
import PhotoCore

/// Sprache der App-Oberfläche (Inhaber 14.12.2026: Sprachauswahl in jeder App, sofort wirksam).
/// Leer = „Wie das iPhone“ (Standard). Die Wahl bleibt nur auf diesem Gerät (UserDefaults).
/// Getrennt von der Sprache der Spracherkennung (`wortlaut.language`), weil man z. B. eine englische
/// Besprechung abschreiben und die App trotzdem auf Deutsch bedienen möchte.
enum AppLanguageChoice {
    static let storageKey = "wortlaut.appLanguage"
    /// Die 8 Sprachen der ersten Fassung (SOLL.md, Nachtrag 04:30).
    static let codes = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    /// Gewählte Sprache oder leer für „Wie das iPhone“.
    static var chosen: String {
        let value = UserDefaults.standard.string(forKey: storageKey) ?? ""
        return codes.contains(value) ? value : ""
    }

    /// Sprache, in der die App gerade spricht (gewählt oder vom iPhone).
    static var effective: String {
        if !chosen.isEmpty { return chosen }
        let preferred = Bundle.main.preferredLocalizations.first ?? "de"
        let short = String(preferred.prefix(2))
        return codes.contains(short) ? short : "en"
    }

    /// Für Zahlen und Datum. Wer eine andere Sprache als die des iPhones wählt, bekommt auch deren Schreibweise
    /// („Saturday 19 December“). Sprache mit fremder Region ergäbe sonst „Saturday, 19. December“.
    static var locale: Locale { resolve(chosen: chosen, device: .current) }

    static func resolve(chosen: String, device: Locale) -> Locale {
        guard !chosen.isEmpty, device.language.languageCode?.identifier != chosen else { return device }
        let regions = ["de": "DE", "en": "GB", "fr": "FR", "es": "ES", "it": "IT", "pt": "PT", "nl": "NL", "pl": "PL"]
        return Locale(identifier: regions[chosen].map { "\(chosen)_\($0)" } ?? chosen)
    }

    /// Name der Sprache in ihr selbst, z. B. „Français“, „Polski“.
    static func ownName(_ code: String) -> String {
        let own = Locale(identifier: code)
        return own.localizedString(forLanguageCode: code)?.capitalized(with: own) ?? code
    }

    /// Text in den Anführungszeichen der gewählten Sprache: „…“, “…”, « … ».
    static func quoted(_ text: String) -> String {
        let language = Locale(identifier: effective)
        let space = effective == "fr" ? "\u{00A0}" : ""
        return (language.quotationBeginDelimiter ?? "“") + space + text + space + (language.quotationEndDelimiter ?? "”")
    }

    private static var cache: (code: String, bundle: Bundle)?

    /// Bündel mit den Texten der gewählten Sprache; ohne Wahl das normale App-Bündel (Sprache des iPhones).
    static var bundle: Bundle {
        let code = chosen
        guard !code.isEmpty else { return .main }
        if let cache, cache.code == code { return cache.bundle }
        let found = Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)) ?? .main
        cache = (code, found)
        return found
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    NSLocalizedString(key, bundle: AppLanguageChoice.bundle, comment: "")
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: NSLocalizedString(key, bundle: AppLanguageChoice.bundle, comment: ""),
           locale: AppLanguageChoice.locale, arguments: args)
}

extension Date {
    /// Jeder Tag, den die App nennt: in der Schreibweise der App-Sprache und immer gregorianisch. Sonst hieße der 30. Dezember auf einem
    /// iPhone mit Region Saudi-Arabien „10. Radschab“, auch bei der Abbuchung.
    func text(_ style: Date.FormatStyle, device: Calendar = .current) -> String {
        let calendar = TextLanguage.calendar(device: device)
        var own = style
        own.locale = AppLanguageChoice.locale
        own.calendar = calendar
        own.timeZone = calendar.timeZone
        return formatted(own)
    }
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0))) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1))) }
}
