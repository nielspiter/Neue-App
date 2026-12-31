import Foundation
import PhotoCore

/// Sprache der App (Inhaber 14.12.2026: Auswahl im Profil, „Wie das iPhone“ + 8 Sprachen, sofort wirksam).
/// Gespeichert nur lokal (UserDefaults). Leer = Sprache des iPhones.
enum AppLang {
    static let key = "app.language"
    /// Reihenfolge wie in der Auswahl.
    static let codes = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    /// Gewählte Sprache ("" = wie das iPhone).
    static var choice: String { UserDefaults.standard.string(forKey: key) ?? "" }

    /// Sprache des Briefs, solange einer geschrieben wird (`LetterBuilder.parts`); sonst nil.
    @TaskLocal static var letter: String?

    /// Wirksame Sprache: Wahl des Nutzers, sonst die erste passende iPhone-Sprache, sonst Englisch.
    static var current: String {
        if let letter, codes.contains(letter) { return letter }
        let chosen = choice
        if codes.contains(chosen) { return chosen }
        for pref in Locale.preferredLanguages {
            let code = String(pref.prefix(2)).lowercased()
            if codes.contains(code) { return code }
        }
        return "en"
    }

    /// Für Zahlen und Datum (z. B. „Montag“ / „lundi“).
    static var locale: Locale {
        // Kann das iPhone eine Sprache, die die App nicht hat (z. B. Arabisch), gelten für Zahlen und Datum die der Texte:
        // Sonst stünden fremde Ziffern zwischen englischen Wörtern.
        choice.isEmpty && letter == nil ? TextLanguage.dates(language: current, device: .autoupdatingCurrent) : Locale(identifier: current)
    }

    /// Name der Sprache in ihrer eigenen Sprache, z. B. „Français“.
    static func nativeName(_ code: String) -> String {
        let name = Locale(identifier: code).localizedString(forLanguageCode: code) ?? code
        return name.prefix(1).uppercased() + name.dropFirst()
    }

    static var bundle: Bundle {
        if let path = Bundle.main.path(forResource: current, ofType: "lproj"), let b = Bundle(path: path) { return b }
        return .main
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
/// Ohne Argumente wird nichts formatiert: Ein Prozentzeichen wie in „25 % des Ticketpreises“ bleibt, wie es ist.
/// Texte mit Platzhaltern (%@, %d) laufen durch `String(format:)` und schreiben ein Prozentzeichen als „%%“
/// (Test `testPercentSignsAreSafe`).
func T(_ key: String) -> String {
    AppLang.bundle.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: AppLang.locale, arguments: args)
}

/// Text mit Ein- und Mehrzahl: Schlüssel `<key>.one` oder `<key>.other`, je nach `count` und Sprache
/// (Französisch: 0 und 1 = Einzahl). Polnische Mehrzahlformen werden in den Texten selbst so gebaut, dass `other` passt.
func TPlural(_ key: String, count: Int, _ args: CVarArg...) -> String {
    T(key + "." + PluralRule.category(count, language: AppLang.current), args)
}

/// Wie `T(_:_:)`, aber mit einer schon gesammelten Argumentliste.
func T(_ key: String, _ args: [CVarArg]) -> String {
    String(format: T(key), locale: AppLang.locale, arguments: args)
}

enum PluralRule {
    static func category(_ count: Int, language: String) -> String {
        if language == "fr" { return count <= 1 ? "one" : "other" }
        return count == 1 ? "one" : "other"
    }
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0)).locale(AppLang.locale)) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1)).locale(AppLang.locale)) }
}

extension Double {
    /// Betrag in Euro (oder der Währung des Falls), z. B. „84,90 €“.
    func money(_ currency: String = "EUR") -> String {
        formatted(.currency(code: currency).locale(AppLang.locale))
    }

    /// Glatte Beträge ohne Nachkommastellen, z. B. „400 €“, sonst „84,90 €“. Für Sätze; Briefe nennen immer Cent.
    var moneyInSentence: String {
        let cents = (self * 100).rounded()
        guard cents.truncatingRemainder(dividingBy: 100) == 0 else { return money() }
        return formatted(.currency(code: "EUR").precision(.fractionLength(0)).locale(AppLang.locale))
    }
}

private extension String {
    /// Tag und Monat bleiben in einer Zeile: „7.“ und „Januar 2027“ werden beim Umbruch nie getrennt.
    var dayTied: String {
        replacingOccurrences(of: "(\\d\\.?) (?=\\p{L})|(?<=\\p{L}) (?=\\d{1,2}(?!\\d))", with: "$1\u{00A0}", options: .regularExpression)
    }
}

extension String {
    /// Satz ohne Schlusspunkt, für Beschriftungen („Lufthansa ist am Zug“).
    var withoutPeriod: String { hasSuffix(".") ? String(dropLast()) : self }
}

extension Date {
    /// Datum in der Sprache der App, immer gregorianisch: Sonst stünde bei Region Saudi-Arabien „10. Radschab“ an der Frist.
    func text(_ style: Date.FormatStyle, device: Calendar = .current) -> String {
        var own = style
        own.locale = AppLang.locale
        own.calendar = TextLanguage.calendar(device: device)
        return formatted(own)
    }

    /// Datum mit Wochentag in der gewählten Sprache, z. B. „Mo., 14. Dezember“ (Monat ausgeschrieben: kein doppelter Punkt am Satzende).
    var shortDay: String {
        text(.dateTime.weekday(.abbreviated).day().month(.wide)).dayTied
    }

    /// Mittag desselben Tages: Ein gewählter Tag bleibt derselbe, auch wenn das iPhone die Zeitzone wechselt.
    var noon: Date { Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: self) ?? self }

    /// „14. November 2026“ in der gewählten Sprache.
    var longDay: String {
        text(.dateTime.day().month(.wide).year()).dayTied
    }

    /// „29. Dez.“ für Beschriftungen und Listen.
    var dayMonth: String { text(.dateTime.day().month(.abbreviated)).dayTied }

    /// „29. Dezember“.
    var dayMonthLong: String { text(.dateTime.day().month(.wide)).dayTied }

    /// „15. Nov. 2026“, bleibt als Ganzes in einer Zeile.
    var dayMonthYear: String {
        text(.dateTime.day().month(.abbreviated).year()).replacingOccurrences(of: " ", with: "\u{00A0}")
    }
}

