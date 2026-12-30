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

    /// Wirksame Sprache: Wahl des Nutzers, sonst die erste passende iPhone-Sprache, sonst Englisch.
    static var current: String {
        let chosen = choice
        if codes.contains(chosen) { return chosen }
        for pref in Locale.preferredLanguages {
            let code = String(pref.prefix(2)).lowercased()
            if codes.contains(code) { return code }
        }
        return "en"
    }

    /// Für Datum und Uhrzeit (z. B. „Montag“ / „lundi“), immer in der Sprache der Texte: Auf einem schwedischen iPhone ist die App
    /// englisch, dann steht auch „Monday“ da und nicht „måndag“.
    static var locale: Locale {
        choice.isEmpty ? TextLanguage.dates(language: current, device: .current) : Locale(identifier: current)
    }

    /// Für Beträge: Komma, Punkt und Platz des Eurozeichens wie in der Sprache der Texte.
    static var numbers: Locale { TextLanguage.numbers(language: current, device: .current) }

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
func T(_ key: String) -> String {
    AppLang.bundle.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: AppLang.locale, arguments: args)
}

/// Text mit einer Zahl davor, in der richtigen Beugung: `key.one`, sonst `key.many`; im Polnischen bei 2 bis 4 (22, 23 …) `key.few`.
func Mehrzahl(_ key: String, _ n: Int) -> String {
    if n == 1 { return T(key + ".one") }
    let wenige = AppLang.current == "pl" && (2...4).contains(n % 10) && !(12...14).contains(n % 100)
    return T(key + (wenige ? ".few" : ".many"), n)
}

extension Double {
    /// Betrag in Euro (oder der Währung des Falls), z. B. „84,90 €“.
    func money(_ currency: String = "EUR") -> String {
        formatted(.currency(code: currency).locale(AppLang.numbers))
    }
}

extension FormatStyle where Self == Date.FormatStyle {
    /// Wie `.dateTime`, aber immer nach unserem Kalender: Sonst hieße der 30. Dezember bei Region Saudi-Arabien „10. Radschab“.
    static var appDatum: Date.FormatStyle {
        var stil = Date.FormatStyle.dateTime
        stil.calendar = TextLanguage.calendar
        return stil
    }
}

extension Date {
    /// Kurzes Datum in der gewählten Sprache, z. B. „Mo. 14. Dez.“ (ohne das Komma, das iOS im Deutschen setzt).
    var shortDay: String {
        formatted(.appDatum.weekday(.abbreviated).day().month(.abbreviated).locale(AppLang.locale)).replacingOccurrences(of: ".,", with: ".")
            // Ein Datum bricht nie mitten durch („29. / Dez.“).
            .replacingOccurrences(of: " ", with: "\u{00A0}")
    }

    /// Ohne Wochentag, wenn die Spalte schmal ist: „29. Dez.“.
    var dayMonth: String {
        formatted(.appDatum.day().month(.abbreviated).locale(AppLang.locale)).replacingOccurrences(of: " ", with: "\u{00A0}")
    }

    /// Alles ausgeschrieben, für VoiceOver und den Kopf der Startseite: „Dienstag, 29. Dezember“.
    var fullDay: String { formatted(.appDatum.weekday(.wide).day().month(.wide).locale(AppLang.locale)) }

    /// Mit Jahr und ohne Abkürzung, also ohne Punkt am Ende: „30. Dezember 2026“.
    var ganzesDatum: String { formatted(Date.FormatStyle(date: .long, time: .omitted, locale: AppLang.locale, calendar: TextLanguage.calendar)) }

    /// Uhrzeit im Verlauf: „9:05“.
    var uhrzeit: String { formatted(.appDatum.hour().minute().locale(AppLang.locale)) }
}

extension Carrier {
    /// Name in der gewählten Sprache (nur „Weltweit“ wird übersetzt, Firmennamen bleiben).
    var displayName: String { id == Carriers.other.id ? T("carrier.other") : name }
}
