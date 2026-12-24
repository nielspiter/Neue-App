import Foundation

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

    /// Ganzzahl ohne Nachkommastellen („836“).
    var whole: String {
        formatted(.number.precision(.fractionLength(0)).locale(MRLanguage.locale))
    }

    /// Betrag mit Währungszeichen („836,92 €“).
    func money(_ code: String) -> String {
        formatted(.currency(code: code).locale(MRLanguage.locale))
    }

    // Sichtschutz (`MRPrivacy.hidden`): Übersichten zeigen „•••“ statt Beträgen. Eingabe- und Bon-Blätter zeigen immer echte Zahlen.
    func shown(_ code: String) -> String { MRPrivacy.hidden ? MRPrivacy.mask : money(code) }
    func signedShown(_ code: String, income: Bool) -> String { MRPrivacy.hidden ? MRPrivacy.mask : signedMoney(code, income: income) }
    var plainShown: String { MRPrivacy.hidden ? MRPrivacy.mask : plain }
    var wholeShown: String { MRPrivacy.hidden ? MRPrivacy.mask : whole }

    /// Stand mit echtem Minus („−12,40 €“), im Sichtschutz verborgen.
    func balance(_ code: String) -> String { (self < 0 ? "−" : "") + abs(self).shown(code) }

    /// Posten eines Bons, Rabatte mit Minus (immer sichtbar, wie alles beim Bearbeiten).
    func balancePlain(_ code: String) -> String { (self < 0 ? "−" : "") + abs(self).money(code) }

    /// Betrag mit Vorzeichen für Buchungen („−4,60 €“ / „+2.340,00 €“).
    func signedMoney(_ code: String, income: Bool) -> String {
        (income ? "+" : "−") + abs(self).money(code)
    }
}

extension Date {
    /// Monatsname allein („Dezember“).
    var monthName: String { formatted(.dateTime.month(.wide).locale(MRLanguage.locale)) }
    /// Kurzer Monatsname („Nov“).
    var monthShort: String { formatted(.dateTime.month(.abbreviated).locale(MRLanguage.locale)) }
    /// Tag und Monat („14.12.“).
    var dayMonth: String { formatted(.dateTime.day(.twoDigits).month(.twoDigits).locale(MRLanguage.locale)) }
    /// Tag, Monat, Jahr („14.12.2026“).
    var dayMonthYear: String { formatted(.dateTime.day(.twoDigits).month(.twoDigits).year().locale(MRLanguage.locale)) }
    /// „12. Dezember“
    var dayAndMonthName: String { formatted(.dateTime.day().month(.wide).locale(MRLanguage.locale)).keepingDayWithMonth }

    /// „Heute“, „Gestern“, „Morgen“, in dieser Woche der Wochentag, sonst „Mo., 28.12.“.
    func near(_ now: Date, calendar: Calendar = .current) -> String {
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: self)).day ?? 99
        switch days {
        case 0: return T("day.today")
        case -1: return T("day.yesterday")
        case 1: return T("day.tomorrow")
        case 2...6: return formatted(.dateTime.weekday(.wide).locale(MRLanguage.locale)).capitalizedFirst
        default: return formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).locale(MRLanguage.locale))
        }
    }
    /// Kurzer Wochentag („Mo“).
    var weekdayShort: String { formatted(.dateTime.weekday(.abbreviated).locale(MRLanguage.locale)) }
    /// „Mo., 14.12. · 18:42“
    var dayAndTime: String {
        formatted(.dateTime.weekday(.abbreviated).day().month(.twoDigits).locale(MRLanguage.locale)) + " · "
            + formatted(.dateTime.hour().minute().locale(MRLanguage.locale))
    }
    /// Tag im Monat als Zahl.
    var dayNumber: Int { Calendar.current.component(.day, from: self) }
}

extension String {
    /// Nur der erste Buchstabe groß („décembre“ → „Décembre“).
    var capitalizedFirst: String { self.prefix(1).uppercased() + String(self.dropFirst()) }
    /// Kein Umbruch zwischen Tag und Monat („24. Dezember“).
    var keepingDayWithMonth: String { replacingOccurrences(of: "([0-9]\\.?) ", with: "$1\u{00A0}", options: .regularExpression) }
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}

extension Category {
    /// Angezeigter Name („Lebensmittel“).
    var title: String { T("cat.\(rawValue)") }
}

extension BudgetMonth {
    /// „25. Nov. – 24. Dez.“
    var rangeText: String {
        let last = Calendar.current.date(byAdding: .day, value: -1, to: end) ?? end
        let style = Date.FormatStyle.dateTime.day().month(.abbreviated).locale(MRLanguage.locale)
        return start.formatted(style) + " – " + last.formatted(style)
    }
}
