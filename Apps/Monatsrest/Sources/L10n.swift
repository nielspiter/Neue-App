import Foundation
import PhotoCore

/// Sprachen der ersten Fassung (DE, EN, FR, ES, IT, PT, NL, PL); Auswahl im Profil.
enum MRLanguage {
    static let key = "mr.language"
    /// Leer = wie das iPhone.
    static let codes = ["", "de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    static var current: String { UserDefaults.standard.string(forKey: key) ?? "" }

    /// Anzeigename einer Sprache in ihrer eigenen Schrift („Deutsch“, „Français“ …).
    static func name(_ code: String) -> String {
        guard !code.isEmpty else { return T("lang.system") }
        let locale = Locale(identifier: code)
        return (locale.localizedString(forLanguageCode: code) ?? code).capitalized(with: locale)
    }

    /// Kamera, Zustimmung und Fehlermeldungen kommen aus dem gemeinsamen Teil: Auch sie folgen der Sprache aus dem Profil.
    static func applyToCore() {
        let code = current
        CoreText.apply(language: code.isEmpty ? nil : code)
    }

    /// Bundle der gewählten Sprache (sofort wirksam, ohne Neustart).
    static var bundle: Bundle {
        let code = current
        guard !code.isEmpty, let path = Bundle.main.path(forResource: code, ofType: "lproj"),
              let bundle = Bundle(path: path) else { return .main }
        return bundle
    }

    /// Sprache für Zahlen und Daten. Mit gewählter Sprache bleibt die Region des iPhones (Tausenderpunkt usw.).
    static var locale: Locale {
        let code = current
        guard !code.isEmpty else { return .current }
        if let region = Locale.current.region?.identifier {
            return Locale(identifier: "\(code)_\(region)")
        }
        return Locale(identifier: code)
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings).
func T(_ key: String) -> String {
    MRLanguage.bundle.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: MRLanguage.locale, arguments: args)
}

/// Währungen zur Auswahl im Profil.
enum MRCurrency {
    static let codes = ["EUR", "CHF", "PLN", "GBP", "USD"]

    /// Zeichen der Währung („€“, „zł“ …) in der gewählten Sprache.
    static func symbol(_ code: String) -> String {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.locale = MRLanguage.locale
        f.currencyCode = code
        return f.currencySymbol ?? code
    }

    /// Steht das Zeichen vor der Zahl („€ 12,50“ auf Niederländisch, „€12.50“ auf Englisch)?
    static func leads(_ code: String) -> Bool {
        guard let digit = Decimal(1).money(code).firstIndex(where: \.isNumber), let sign = Decimal(1).money(code).range(of: symbol(code)) else { return false }
        return sign.lowerBound < digit
    }

    /// „Euro (€)“
    static func name(_ code: String) -> String {
        let name = MRLanguage.locale.localizedString(forCurrencyCode: code) ?? code
        return "\(name.prefix(1).uppercased() + name.dropFirst()) (\(symbol(code)))"
    }
}

extension Decimal {
    /// Betrag ohne Währungszeichen mit zwei Nachkommastellen („1.234,50“).
    var plain: String {
        formatted(.number.precision(.fractionLength(2)).locale(MRLanguage.locale))
    }

    /// So steht ein Betrag in einem Eingabefeld: ohne Tausenderzeichen und Währung („1234,50“, „780“).
    func typed(_ locale: Locale = MRLanguage.locale) -> String {
        let digits = cents == cents.rounded0 ? 0 : 2
        return formatted(.number.grouping(.never).precision(.fractionLength(digits)).locale(locale))
    }

    private var rounded0: Decimal {
        var value = self
        var result = Decimal()
        NSDecimalRound(&result, &value, 0, .plain)
        return result
    }

    /// Betrag mit Währungszeichen („836,92 €“).
    func money(_ code: String) -> String {
        formatted(.currency(code: code).locale(MRLanguage.locale))
    }

    /// Auf Cent gerundet wie in der Anzeige (genau die Hälfte zur geraden Ziffer): So passt eine Differenz zu den Zahlen daneben.
    var asShown: Decimal {
        var value = self
        var result = Decimal()
        NSDecimalRound(&result, &value, 2, .bankers)
        return result
    }

    // Sichtschutz (`MRPrivacy.hidden`): Übersichten zeigen „•••“ statt Beträgen. Eingabe- und Bon-Blätter zeigen immer echte Zahlen.
    func shown(_ code: String) -> String { MRPrivacy.hidden ? MRPrivacy.mask : money(code) }
    func signedShown(_ code: String, income: Bool) -> String { MRPrivacy.hidden ? MRPrivacy.mask : signedMoney(code, income: income) }

    /// Stand mit echtem Minus („−12,40 €“), im Sichtschutz verborgen.
    func balance(_ code: String) -> String { MRPrivacy.hidden ? MRPrivacy.mask : balancePlain(code) }

    /// Posten eines Bons, Rabatte mit Minus (immer sichtbar, wie alles beim Bearbeiten).
    func balancePlain(_ code: String) -> String { (self < 0 ? "−" : "") + abs(self).money(code) }

    /// Betrag mit Vorzeichen für Buchungen („−4,60 €“ / „+2.340,00 €“).
    func signedMoney(_ code: String, income: Bool) -> String {
        (income ? "+" : "−") + abs(self).money(code)
    }
}

/// Das „Jetzt“ der App. Bildschirmfotos halten es mit `-shotDate 2026-12-24` fest (nur im Debug-Bau), damit jedes Bild
/// denselben Tag zeigt.
enum MRClock {
    static var now: Date {
        #if DEBUG
        if let text = UserDefaults.standard.string(forKey: "shotDate"), let day = StatementReader.date(text),
           let fixed = Calendar.app.date(bySettingHour: 18, minute: 0, second: 0, of: day) { return fixed }
        #endif
        return CoreClock.now
    }
}

extension Calendar {
    /// Gerechnet und geschrieben wird immer gregorianisch, auch wenn das iPhone einen anderen Kalender führt (Thailand, Saudi-Arabien):
    /// Sonst begänne der Monat an einem anderen Tag, und im Export stünde ein anderes Jahr. Zeitzone und Wochenbeginn bleiben die des iPhones.
    static var app: Calendar { TextLanguage.calendar }
}

extension Date.FormatStyle {
    /// Sprache der App und ihr Kalender, für jedes Datum in Worten.
    static var mr: Date.FormatStyle {
        var style = Date.FormatStyle.dateTime.locale(MRLanguage.locale)
        style.calendar = .app
        return style
    }
}

/// Eine Schreibweise für Tage: „So. 27. Dez.“, auf Achsen und in Sätzen ohne Wochentag.
extension Date {
    /// Monatsname allein („Dezember“).
    var monthName: String { formatted(Date.FormatStyle.mr.month(.wide)) }
    /// „24. Dezember“, nur zum Vorlesen.
    var dayAndMonthName: String { formatted(Date.FormatStyle.mr.day().month(.wide)) }

    /// „31. Dez.“
    var dayShort: String { MRDay.text(self, year: false) }
    /// „31. Dez. 2026“
    var dayShortYear: String { MRDay.text(self, year: true) }

    /// „So. 27. Dez.“; mit Jahr, wenn der Tag nicht in den nächsten oder letzten elf Monaten liegt.
    func day(_ now: Date, calendar: Calendar = .app) -> String {
        let from = calendar.date(byAdding: .month, value: -11, to: now) ?? now
        let to = calendar.date(byAdding: .month, value: 11, to: now) ?? now
        return MRDay.weekday(self) + MRDay.text(self, year: self < from || self > to)
    }

    /// „Do. 1. Apr. 2027“: mit Jahr, sobald es nicht das laufende ist.
    func dayInYear(_ now: Date, calendar: Calendar = .app) -> String {
        let same = calendar.component(.year, from: self) == calendar.component(.year, from: now)
        return MRDay.weekday(self) + MRDay.text(self, year: !same)
    }

    /// „Heute“, „Gestern“, „Morgen“, sonst „So. 27. Dez.“.
    func near(_ now: Date, calendar: Calendar = .app) -> String {
        switch calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: self)).day ?? 99 {
        case 0: return T("day.today")
        case -1: return T("day.yesterday")
        case 1: return T("day.tomorrow")
        default: return day(now, calendar: calendar)
        }
    }

    /// Tag im Monat als Zahl.
    var dayNumber: Int { Calendar.app.component(.day, from: self) }
    /// „31.“, wo für „31. Dez.“ kein Platz ist.
    var dayOnly: String { "\(dayNumber)" + (MRLanguage.locale.language.languageCode?.identifier == "de" ? "." : "") }
}

/// Setzt Tage von Hand zusammen: Die Muster von iOS mischen je Sprache Kommas und reine Zahlen hinein. Nie ein Umbruch darin.
enum MRDay {
    static func text(_ date: Date, year: Bool) -> String {
        let language = MRLanguage.locale.language.languageCode?.identifier ?? "de"
        let text: String
        if language == "en" {
            let style = Date.FormatStyle.mr.day().month(.abbreviated)
            text = date.formatted(year ? style.year() : style)
        } else {
            text = format(date, language == "de" ? "d. MMM" : "d MMM") + (year ? " " + format(date, "y") : "")
        }
        return text.replacingOccurrences(of: " ", with: "\u{00A0}")
    }

    /// „1.–23. Dez.“ in der Schreibweise der Sprache.
    static func range(_ first: Date, _ last: Date) -> String {
        let f = DateIntervalFormatter()
        f.locale = MRLanguage.locale
        f.calendar = .app
        f.timeZone = Calendar.app.timeZone
        f.dateTemplate = "dMMM"
        return f.string(from: first, to: last)
    }

    /// „So. “
    static func weekday(_ date: Date) -> String {
        let language = MRLanguage.locale.language.languageCode?.identifier ?? "de"
        return format(date, "EEE") + (["de", "fr", "nl"].contains(language) ? "" : ",") + "\u{00A0}"
    }

    private static func format(_ date: Date, _ pattern: String) -> String {
        let f = DateFormatter()
        f.locale = MRLanguage.locale
        f.calendar = .app
        f.dateFormat = pattern
        return f.string(from: date)
    }
}

extension String {
    /// Nur der erste Buchstabe groß („décembre“ → „Décembre“).
    var capitalizedFirst: String { self.prefix(1).uppercased() + String(self.dropFirst()) }
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}

extension Category {
    /// Angezeigter Name („Lebensmittel“).
    var title: String {
        guard let own else { return T("cat.\(rawValue)") }
        return own.sign.isEmpty ? own.name : own.sign + " " + own.name
    }
}

extension BudgetMonth {
    /// Letzter Tag, der noch dazugehört.
    var lastDay: Date { Calendar.app.date(byAdding: .day, value: -1, to: end) ?? end }

    /// „25. Nov. – 24. Dez.“
    var rangeText: String { start.dayShort + " – " + lastDay.dayShort }
}
