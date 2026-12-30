import Foundation
import PhotoCore

/// Sprachen der ersten Fassung (Inhaber 14.12.2026: DE, EN, FR, ES, IT, PT, NL, PL).
enum WegLanguage {
    static let key = "wb.language"
    /// Leer = wie das iPhone.
    static let codes = ["", "de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    /// Gespeicherte Wahl ohne Startschalter (nur für Bildschirmfotos).
    static var stored: String? {
        UserDefaults.standard.persistentDomain(forName: Bundle.main.bundleIdentifier ?? "")?[key] as? String
    }

    static func restore(_ code: String?) {
        if let code { UserDefaults.standard.set(code, forKey: key) }
    }

    static var current: String { UserDefaults.standard.string(forKey: key) ?? "" }

    /// Anzeigename einer Sprache in ihrer eigenen Schrift („Deutsch“, „Français“ …).
    static func name(_ code: String) -> String {
        guard !code.isEmpty else { return T("lang.system") }
        let locale = Locale(identifier: code)
        return (locale.localizedString(forLanguageCode: code) ?? code).capitalized(with: locale)
    }

    /// Bundle der gewählten Sprache (sofort wirksam, ohne Neustart).
    static var bundle: Bundle {
        let code = current
        guard !code.isEmpty, let path = Bundle.main.path(forResource: code, ofType: "lproj"),
              let bundle = Bundle(path: path) else { return .main }
        return bundle
    }

    /// Sprache, in der die App gerade ihre Texte zeigt (nicht nur die des iPhones).
    static var shown: String { current.isEmpty ? (Bundle.main.preferredLocalizations.first ?? "en") : current }

    /// Datum und Uhrzeit. „Wie das iPhone“ bei einer Sprache, die die App nicht kennt: in der Sprache der Texte, Region bleibt.
    static var locale: Locale {
        current.isEmpty ? TextLanguage.dates(language: shown, device: .current) : Locale(identifier: current)
    }

    /// Komma, Punkt und Währungszeichen folgen der Sprache der Texte, wie im Kern.
    static var numbers: Locale { TextLanguage.numbers(language: shown, device: .current) }
}

/// Texte, die von einer Anzahl abhängen: „1 Fahrt“, „3 Fahrten“. Schlüssel mit Endung `.one` für genau 1.
func TN(_ key: String, _ count: Int, _ args: CVarArg...) -> String {
    let template = count == 1 ? T(key + ".one") : T(key)
    let values: [CVarArg] = [count] + args
    return String(format: template, locale: WegLanguage.numbers, arguments: values)
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings).
func T(_ key: String) -> String {
    WegLanguage.bundle.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: WegLanguage.numbers, arguments: args)
}

extension Double {
    /// Kilometer mit einer Nachkommastelle, z. B. "23,4".
    var km: String { formatted(.number.precision(.fractionLength(1)).locale(WegLanguage.numbers)) }
    /// Ganzer Tachostand mit Tausenderpunkt, z. B. "84.512".
    var odo: String { formatted(.number.precision(.fractionLength(0)).locale(WegLanguage.numbers)) }
    /// Kilometer knapp: ganze Zahl, Nachkommastelle nur wenn nötig, z. B. "62" oder "23,4".
    var kmShort: String { formatted(.number.precision(.fractionLength(0...1)).locale(WegLanguage.numbers)) }
}

extension String {
    /// Leerzeichen durch geschützte ersetzt, damit Datum oder Betrag nicht auseinanderbricht.
    var keptTogether: String { replacingOccurrences(of: " ", with: "\u{00A0}") }
}

extension String {
    /// Erster Buchstabe groß, der Rest bleibt („décembre 2026“ als Überschrift).
    var capitalizedFirst: String { self.prefix(1).uppercased(with: WegLanguage.locale) + self.dropFirst() }
}

extension Date.FormatStyle {
    /// Sprache der App und immer gregorianisch: Ohne Kalenderangabe zeigt z. B. ein iPhone mit Region Saudi-Arabien
    /// islamische Daten, auch im PDF-Bericht.
    func weg(device: Calendar = .current) -> Date.FormatStyle {
        var style = locale(WegLanguage.locale)
        style.calendar = TextLanguage.calendar(device: device)
        return style
    }
}

extension Date {
    private func shown(_ style: Date.FormatStyle) -> String { formatted(style.weg()) }

    /// „Mi., 16. Dez.“, bricht nicht um.
    var dayMid: String { shown(.dateTime.weekday(.abbreviated).day().month(.abbreviated)).keptTogether }
    /// „Heute“, sonst „Mi., 16. Dez.“.
    var dayWord: String { WegClock.isToday(self) ? T("day.today") : dayMid }
    /// Dasselbe mitten in einer Zeile: „heute“.
    var dayWordInside: String { WegClock.isToday(self) ? T("day.today.inside") : dayMid }
    /// „16. Dez.“, bricht nicht um.
    var dayMonthShort: String { shown(.dateTime.day().month(.abbreviated)).keptTogether }
    /// „27. Dezember“, bricht nicht um.
    var dayMonthName: String { shown(.dateTime.day().month(.wide)).keptTogether }
    /// Tag und Monat ohne Wochentag („12.12.“).
    var dayMonth: String { shown(.dateTime.day().month(.twoDigits)).keptTogether }
    /// Tag, Monat und Jahr („12.12.2026“).
    var dayYear: String { shown(.dateTime.day(.twoDigits).month(.twoDigits).year()) }
    var timeShort: String { shown(.dateTime.hour().minute()).keptTogether }
    var monthYear: String { shown(.dateTime.month(.wide).year()) }
    /// Monatsname allein („Dezember“).
    var monthName: String { shown(.dateTime.month(.wide)) }
    /// Monat als Titel, immer groß geschrieben; in einem anderen Jahr mit Jahreszahl („Dezember 2025“).
    var monthTitle: String {
        let sameYear: Bool = TextLanguage.calendar.isDate(self, equalTo: WegClock.now, toGranularity: .year)
        return (sameYear ? monthName : monthYear).capitalizedFirst
    }
    /// Kurzer Monatsname für Reiter („Dez“).
    var monthShort: String { shown(.dateTime.month(.abbreviated)).capitalizedFirst }
}
