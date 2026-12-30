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

    /// Sprache für die Texte des Kerns (Fragebogen, Bezahlseite, Kamera) mitziehen. Vor dem Zeichnen aufrufen.
    static func anwenden(_ code: String? = nil) {
        let wahl = code ?? chosen
        CoreText.apply(language: supported.contains(wahl) ? wahl : nil)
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

/// Einzahl und Mehrzahl: „1 Wort“, „5 Wörter“; Polnisch hat dazu eine eigene Form für 2 bis 4.
enum Mehrzahl {
    /// Anhang des Schlüssels (`scene.words.one`, `scene.words.few`, sonst `scene.words`).
    static func anhang(_ zahl: Int, sprache: String) -> String {
        if zahl == 1 || (sprache == "fr" && zahl == 0) { return ".one" }
        if sprache == "pl", (2...4).contains(zahl % 10), !(12...14).contains(zahl % 100) { return ".few" }
        return ""
    }
}

/// Text mit einer Zahl in der passenden Form.
func TN(_ key: String, _ zahl: Int) -> String {
    T(key + Mehrzahl.anhang(zahl, sprache: AppSprache.code), zahl)
}

/// Erklärsprache (Muttersprache): in ihr kommen Übersetzungen, Beispielsätze und Erklärungen der KI und des Startpakets.
/// Getrennt von der Sprache der Bedienung (Astra P0 Nr. 3); Standard für beide: die Sprache des iPhones.
enum Erklaersprache {
    /// Schlüssel in UserDefaults; leer = Sprache des iPhones.
    static let key = "native.language"

    /// Gewählte Sprache oder leer.
    static var chosen: String {
        let value = UserDefaults.standard.string(forKey: key) ?? ""
        return AppSprache.supported.contains(value) ? value : ""
    }

    /// Erklärsprache für die gewählte Lernsprache.
    static var code: String { code(fuer: Lernsprache.code) }

    /// Erklärsprache für eine Lernsprache: nie die Lernsprache selbst (sonst stünde „la tazza – la tazza“ im Buch).
    static func code(fuer lernsprache: String) -> String {
        aufloesen(gewaehlt: chosen, bevorzugt: Locale.preferredLanguages, lernsprache: lernsprache)
    }

    /// Gewählte Sprache, sonst die erste passende Sprache des iPhones, sonst Englisch (Deutsch, wer Englisch lernt).
    /// Hängt nicht von der App-Sprache ab.
    static func aufloesen(gewaehlt: String, bevorzugt: [String], lernsprache: String? = nil) -> String {
        let kandidaten = [gewaehlt] + bevorzugt.map { String($0.prefix(2)).lowercased() } + ["en", "de"]
        return kandidaten.first { AppSprache.supported.contains($0) && $0 != lernsprache } ?? "en"
    }
}

/// Lernsprache (Zielsprache): eine der 8 Sprachen, lokal gespeichert. Standard Italienisch (erstes vollständiges Startpaket).
enum Lernsprache {
    static let key = "learn.language"
    static let standard = "it"

    static var code: String {
        let value = UserDefaults.standard.string(forKey: key) ?? ""
        return AppSprache.supported.contains(value) ? value : standard
    }

    /// Name der Sprache in der Sprache der App (z. B. „Italienisch“).
    static func name(_ code: String) -> String {
        AppSprache.supported.contains(code) ? T("lang.\(code)") : code
    }

    /// Stimme der iOS-Aussprache für eine Sprache.
    static func voiceCode(_ code: String) -> String {
        switch code {
        case "de": return "de-DE"
        case "en": return "en-GB"
        case "fr": return "fr-FR"
        case "es": return "es-ES"
        case "it": return "it-IT"
        case "pt": return "pt-PT"
        case "nl": return "nl-NL"
        case "pl": return "pl-PL"
        default: return "en-GB"
        }
    }
}

extension Date {
    /// Datum in der gewählten Sprache, z. B. `date.local(.dateTime.weekday(.wide))`.
    func local(_ style: Date.FormatStyle, locale: Locale = AppSprache.locale) -> String {
        var fest = style.locale(locale)
        // Immer gregorianisch: Mit Region Saudi-Arabien stünden hier sonst islamische Daten.
        fest.calendar = TextLanguage.calendar
        return formatted(fest)
    }

    /// Wie `formatted(date:time:)`, aber in der gewählten Sprache.
    func local(date: Date.FormatStyle.DateStyle, time: Date.FormatStyle.TimeStyle) -> String {
        local(Date.FormatStyle(date: date, time: time))
    }
}
