import Foundation
import PhotoCore

/// Sprachauswahl in der App (SOLL.md Nachtrag 14.12.2026 04:40): Profil → „Sprache“ mit „Wie das iPhone“ und acht Sprachen.
/// Die Wahl liegt nur lokal (UserDefaults). Leer = Sprache des iPhones. `T()` liest die Texte aus dem passenden `<sprache>.lproj`,
/// die App zeichnet sich beim Wechsel sofort neu (`.id` an der Wurzel). Eigener Name statt `AppLanguage`, damit der gleichnamige
/// Typ des Kerns (Sprache für die Auswertung) nicht verdeckt wird.
enum AppLang {
    static let key = "kartenwert.language"
    /// Reihenfolge wie in der Auswahl; jede Sprache in ihrem eigenen Namen.
    static let codes = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]
    static let names: [String: String] = [
        "de": "Deutsch", "en": "English", "fr": "Français", "es": "Español",
        "it": "Italiano", "pt": "Português", "nl": "Nederlands", "pl": "Polski",
    ]

    /// Gewählte Sprache oder `nil` (= wie das iPhone); unbekannte Werte zählen als `nil`.
    static func choice(_ defaults: UserDefaults = .standard) -> String? {
        guard let code = defaults.string(forKey: key), codes.contains(code) else { return nil }
        return code
    }

    /// Sprache, in der die App ihre Texte zeigt.
    static func current(_ defaults: UserDefaults = .standard) -> String {
        if let code = choice(defaults) { return code }
        let first = Bundle.main.preferredLocalizations.first ?? "de"
        return codes.contains(first) ? first : "en"
    }

    /// Speichert die Wahl. Zusätzlich bekommt iOS die Sprache als bevorzugte Sprache dieser App (`AppleLanguages`):
    /// Texte des Kerns und die Sprache der Auswertung folgen damit ab dem nächsten Start; die eigenen Texte sofort.
    static func set(_ code: String?, _ defaults: UserDefaults = .standard) {
        if let code, codes.contains(code) {
            defaults.set(code, forKey: key)
            defaults.set([code], forKey: "AppleLanguages")
        } else {
            defaults.removeObject(forKey: key)
            defaults.removeObject(forKey: "AppleLanguages")
        }
    }

    /// Alle Sprachpakete einmal geladen (T() läuft sehr oft).
    private static let bundles: [String: Bundle] = {
        var result: [String: Bundle] = [:]
        for code in codes {
            if let path = Bundle.main.path(forResource: code, ofType: "lproj"), let bundle = Bundle(path: path) {
                result[code] = bundle
            }
        }
        return result
    }()

    /// Sprachpaket der gewählten Sprache; ohne Wahl das normale Paket (iOS wählt dann selbst).
    static var bundle: Bundle {
        guard let code = choice(), let bundle = bundles[code] else { return .main }
        return bundle
    }

    /// Für Zahlen, Beträge und Datum: gewählte Sprache mit der Region des iPhones (Währung bleibt die des Landes).
    static var locale: Locale {
        guard let code = choice() else { return .current }
        if let region = Locale.current.region?.identifier { return Locale(identifier: "\(code)_\(region)") }
        return Locale(identifier: code)
    }

    /// Tag, Monat und Jahr stehen immer im gregorianischen Kalender, auch wenn das iPhone (z. B. Region Saudi-Arabien) einen anderen führt.
    /// Zeitzone und erster Wochentag bleiben die des iPhones. Ein gregorianisches iPhone behält seinen Kalender unverändert.
    static func calendar(device: Calendar = .current) -> Calendar {
        guard device.identifier != .gregorian else { return device }
        var result = Calendar(identifier: .gregorian)
        result.locale = locale
        result.timeZone = device.timeZone
        result.firstWeekday = device.firstWeekday
        return result
    }
}

extension Date {
    /// Jedes Datum, das die App nennt, läuft hierüber: in der gewählten Sprache und im gregorianischen Kalender. Bricht nie in der Mitte um.
    func text(_ style: Date.FormatStyle, device: Calendar = .current) -> String {
        var own = style
        own.locale = AppLang.locale
        own.calendar = AppLang.calendar(device: device)
        return formatted(own).replacingOccurrences(of: " ", with: "\u{00A0}")
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings).
func T(_ key: String) -> String {
    AppLang.bundle.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: AppLang.bundle.localizedString(forKey: key, value: nil, table: nil), locale: AppLang.locale, arguments: args)
}

/// Text mit Anzahl in der richtigen Form („1 Karte“, „2 Karten“; Polnisch hat drei Formen). Schlüssel: `<key>.one`, `.few`, `.other`.
/// `count` bestimmt die Form; ohne weitere Angaben ist er auch der Platzhalter.
func TN(_ key: String, _ count: Int, _ args: CVarArg...) -> String {
    let format = AppLang.bundle.localizedString(forKey: "\(key).\(PluralForm.of(count, language: AppLang.current()))", value: nil, table: nil)
    return String(format: format, locale: AppLang.locale, arguments: args.isEmpty ? [count] : args)
}

/// Zahlform je Sprache der App.
enum PluralForm {
    static func of(_ count: Int, language: String) -> String {
        switch language {
        case "fr": return abs(count) < 2 ? "one" : "other"
        case "pl":
            if count == 1 { return "one" }
            let last = abs(count) % 10, lastTwo = abs(count) % 100
            return (2...4).contains(last) && !(12...14).contains(lastTwo) ? "few" : "other"
        default: return count == 1 ? "one" : "other"
        }
    }
}

/// Betrag in der Sprache der App.
func money(_ value: Double, currency: String = "EUR", cents: Bool = false) -> String {
    Money.format(value, currency: currency, cents: cents, locale: AppLang.locale)
}

/// Preis oder Summe: Cent nur, wenn es welche gibt und der Betrag klein ist („1,40 €“, „43 €“, „1.250 €“).
func valueText(_ value: Double, currency: String = "EUR") -> String {
    let hasCents = abs(value - value.rounded()) >= 0.005
    return money(value, currency: currency, cents: hasCents && abs(value) < 100)
}

/// Betrag, wie er in einer Rechnung steht: ab 10 auf ganze Euro gerundet, damit Anfang plus Zuwachs das Ende ergibt.
func shownAmount(_ value: Double) -> Double {
    abs(value) >= 10 ? value.rounded() : (value * 100).rounded() / 100
}

/// „91–102 €“: ganze Euro (kleine Beträge mit Cent), das Währungszeichen steht nur einmal. Bricht nicht um.
func rangeText(_ range: ClosedRange<Double>, currency: String = "EUR") -> String {
    let isWhole = range.upperBound >= 10
    var low = money(range.lowerBound, currency: currency, cents: !isWhole)
    var high = money(range.upperBound, currency: currency, cents: !isWhole)
    if low.first?.isNumber == true {
        while let last = low.last, !last.isNumber { low.removeLast() }
    } else {
        while let first = high.first, !first.isNumber { high.removeFirst() }
    }
    return (low + "\u{2060}–\u{2060}" + high).replacingOccurrences(of: " ", with: "\u{00A0}")
}

/// Die beiden Enden einer Spanne als Beträge, gerundet wie in `rangeText`: „55 €“ und „62 €“. Brechen nicht um.
func rangeEnds(_ range: ClosedRange<Double>, currency: String = "EUR") -> (low: String, high: String) {
    func amount(_ value: Double) -> String {
        money(value, currency: currency, cents: range.upperBound < 10).replacingOccurrences(of: " ", with: "\u{00A0}")
    }
    return (amount(range.lowerBound), amount(range.upperBound))
}

/// Datum in der Sprache der App, z. B. „24.12.2026“.
func dateText(_ date: Date, device: Calendar = .current) -> String {
    date.text(Date.FormatStyle().day(.twoDigits).month(.twoDigits).year(), device: device)
}

/// Ausgeschriebenes Datum, z. B. „8. Juli 2027“, für den Tag einer Abbuchung.
func longDateText(_ date: Date, device: Calendar = .current) -> String {
    date.text(Date.FormatStyle().day().month(.wide).year(), device: device)
}

/// Hält die letzten Wörter eines Satzes zusammen, damit in der letzten Zeile nie ein kurzes Wort allein steht. Wörter aus einem
/// Buchstaben (polnisch „w“, „z“, „i“) stehen nie am Ende einer Zeile.
func keepTogether(_ sentence: String, tail: Int = 14) -> String {
    let text = sentence.replacingOccurrences(of: "(^| )(\\p{L}) ", with: "$1$2\u{00A0}", options: .regularExpression)
    let words = text.split(separator: " ")
    guard words.count > 3, let last = words.last else { return text }
    var start = words.count - 1, length = last.count
    while length < tail, start > 2 {
        start -= 1
        length += words[start].count + 1
    }
    return words[..<start].joined(separator: " ") + " " + words[start...].joined(separator: "\u{00A0}")
}

/// Beträge in Eingabefeldern: Anzeigen und Lesen passen immer zusammen, ohne Tausenderpunkt. Früher wurde „1.250“
/// angezeigt und als 1,25 gelesen; das bloße Öffnen einer teuren Karte hat so ihren Preis überschrieben.
enum AmountText {
    static func string(_ value: Double, locale: Locale = AppLang.locale) -> String {
        guard value > 0, value.isFinite else { return "" }
        return value.formatted(.number.precision(.fractionLength(0...2)).grouping(.never).locale(locale))
    }

    /// Liest „1250“, „1.250“, „1.250,50“, „1,250.50“, „12,5“. Leer oder unlesbar: `nil`.
    static func parse(_ text: String, locale: Locale = AppLang.locale) -> Double? {
        let allowed = text.filter { $0.isNumber || $0 == "." || $0 == "," }
        guard allowed.contains(where: \.isNumber), !text.contains("-") else { return nil }
        let dots = allowed.filter { $0 == "." }.count, commas = allowed.filter { $0 == "," }.count
        let decimal: Character?
        if dots > 0, commas > 0 {
            decimal = allowed.last { $0 == "." || $0 == "," }
        } else if dots + commas == 1 {
            let mark: Character = dots == 1 ? "." : ","
            let digitsAfter = allowed.split(separator: mark, omittingEmptySubsequences: false).last?.count ?? 0
            let isLocalDecimal = String(mark) == (locale.decimalSeparator ?? ",")
            // „1.250“ auf einem deutschen iPhone ist eintausendzweihundertfünfzig.
            decimal = digitsAfter == 3 && !isLocalDecimal ? nil : mark
        } else {
            decimal = nil
        }
        let normalized = String(allowed.compactMap { character -> Character? in
            if character == decimal { return "." }
            return character == "." || character == "," ? nil : character
        })
        guard let value = Double(normalized), value.isFinite, value < 10_000_000 else { return nil }
        return value
    }
}

extension Double {
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1)).locale(AppLang.locale)) }
}
