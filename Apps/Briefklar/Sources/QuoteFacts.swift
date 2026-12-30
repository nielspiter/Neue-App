import Foundation
import PhotoCore

/// Zeitraum im zitierten Satz („innerhalb eines Monats“, „14 Tage“). Damit prüft das iPhone die Angabe der KI.
enum QuotePeriod {
    struct Period: Equatable {
        var amount: Int
        /// "days", "weeks" oder "months".
        var unit: String

        /// 7 Tage und 1 Woche sind dasselbe; ein Monat ist nicht vier Wochen.
        func matches(_ other: Period) -> Bool {
            func plain(_ period: Period) -> Period {
                period.unit == "weeks" ? Period(amount: period.amount * 7, unit: "days") : period
            }
            return plain(self) == plain(other)
        }
    }

    private static let numbers: [String: Int] = [
        "ein": 1, "eine": 1, "einem": 1, "einen": 1, "einer": 1, "eines": 1, "zwei": 2, "zweier": 2, "drei": 3, "dreier": 3, "vier": 4,
        "fünf": 5, "sechs": 6, "sieben": 7, "acht": 8, "neun": 9, "zehn": 10, "elf": 11, "zwölf": 12, "dreizehn": 13, "vierzehn": 14, "fünfzehn": 15,
        "sechzehn": 16, "siebzehn": 17, "achtzehn": 18, "neunzehn": 19, "zwanzig": 20, "einundzwanzig": 21, "achtundzwanzig": 28,
        "dreissig": 30, "vierzig": 40, "fünfundvierzig": 45, "sechzig": 60, "neunzig": 90,
        "a": 1, "one": 1, "two": 2, "three": 3, "four": 4, "five": 5, "six": 6, "seven": 7, "ten": 10, "fourteen": 14, "thirty": 30,
        "un": 1, "une": 1, "deux": 2, "trois": 3, "quatre": 4, "cinq": 5, "sept": 7, "dix": 10, "quinze": 15, "trente": 30,
        "uno": 1, "una": 1, "due": 2, "tre": 3, "quattro": 4, "cinque": 5, "dieci": 10, "quindici": 15, "trenta": 30
    ]

    private static let units: [(pattern: String, unit: String)] = [
        ("(?:kalender|werk|arbeits)?tag(?:e|en|es)?(?!\\p{L})|tägig\\p{L}*|days?(?!\\p{L})|jours?(?!\\p{L})|giorn[oi](?!\\p{L})", "days"),
        ("(?:kalender)?wochen?(?!\\p{L})|wöchig\\p{L}*|weeks?(?!\\p{L})|semaines?(?!\\p{L})|settiman[ae](?!\\p{L})", "weeks"),
        ("(?:kalender)?monat(?:e|en|s|es)?(?!\\p{L})|monatig\\p{L}*|months?(?!\\p{L})|mois(?!\\p{L})|mes[ei](?!\\p{L})", "months")
    ]

    static func periods(in quote: String) -> [Period] {
        let text = quote.lowercased().replacingOccurrences(of: "ß", with: "ss")
        let full = NSRange(text.startIndex..., in: text)
        // Längere Wörter zuerst, damit „eines“ nicht als „ein“ gelesen wird.
        let words = numbers.keys.sorted { $0.count > $1.count }.joined(separator: "|")
        var result: [Period] = []
        for (pattern, unit) in units {
            let filler = "(?:(?:vollen?|ganzen?|weiteren?|calendar|working|business)\\s+)?"
            let expression = "(?<![\\p{L}\\d.,/])(\\d{1,3}|\(words))[\\s\\-‐]*(?:\\(\\w+\\)\\s*)?\(filler)(?:\(pattern))"
            guard let regex = try? NSRegularExpression(pattern: expression) else { continue }
            for match in regex.matches(in: text, range: full) {
                guard let range = Range(match.range(at: 1), in: text) else { continue }
                let raw = String(text[range])
                if let amount = Int(raw) ?? numbers[raw], amount > 0 { result.append(Period(amount: amount, unit: unit)) }
            }
        }
        if text.contains("monatsfrist") { result.append(Period(amount: 1, unit: "months")) }
        if text.contains("wochenfrist") { result.append(Period(amount: 1, unit: "weeks")) }
        return result
    }

    /// Der Satz zählt Werktage. Briefklar zählt trotzdem alle Tage: Das Ende liegt dann eher zu früh als zu spät.
    static func countsWorkdays(_ quote: String) -> Bool {
        let text = quote.lowercased()
        return ["werktag", "arbeitstag", "working day", "business day", "jours ouvr", "giorni lavorativi"].contains { text.contains($0) }
    }

    /// „ab Rechnungsdatum“, „ab Datum dieses Schreibens“: Die Frist zählt ab dem Tag auf dem Brief, nicht ab der Ankunft.
    static func countsFromLetterDate(_ quote: String) -> Bool {
        let text = quote.lowercased()
        let arrival = ["zugang", "erhalt", "bekanntgabe", "zustellung", "zugestellt", "eröffnung", "empfang", "eingang"]
        guard !arrival.contains(where: { text.contains($0) }) else { return false }
        let pattern = #"(?:ab|nach|seit|vom)\s+(?:dem\s+|de[sr]\s+)?(?:rechnungsdatum|briefdatum|ausstellungsdatum|rechnungsstellung|datum\s+(?:de[rs]|dieses|dieser)\s+(?:rechnung|schreibens|briefe?s|bescheide?s|mahnung)|datum(?!\p{L}))"#
        return text.range(of: pattern, options: .regularExpression) != nil
    }

    /// Förmliche Zustellung: Es zählt der Tag auf dem Umschlag, nicht die Annahme „nach vier Tagen angekommen“.
    static func isFormalDelivery(_ quote: String) -> Bool {
        let text = quote.lowercased()
        return text.contains("zustellung") || text.contains("zugestellt")
    }
}

/// Uhrzeit eines Termins aus dem zitierten Satz. Steht dort keine oder mehr als eine, bleibt sie weg.
struct ClockTime: Equatable {
    var hour: Int
    var minute: Int

    static func find(in quote: String) -> ClockTime? {
        let text = quote.lowercased()
        let full = NSRange(text.startIndex..., in: text)
        // „8 bis 12 Uhr“ ist ein Zeitraum, kein Termin.
        let span = #"(?<![\d.])\d{1,2}(?:[:.]\d{2})?\s*(?:uhr)?\s*(?:bis|-|–|und|oder)\s*\d{1,2}(?:[:.]\d{2})?\s*uhr"#
        if text.range(of: span, options: .regularExpression) != nil { return nil }
        var found: [ClockTime] = []
        for pattern in [#"(?<![\d.:])(\d{1,2})(?:[:.](\d{2}))?\s*uhr"#, #"(?<![\d.:])(\d{1,2}):(\d{2})(?![\d:])"#, #"(?<![\d.:])(\d{1,2})\s?h\s?(\d{2})?(?![\p{L}\d])"#] {
            guard let regex = try? NSRegularExpression(pattern: pattern) else { continue }
            for match in regex.matches(in: text, range: full) {
                guard let hourRange = Range(match.range(at: 1), in: text), let hour = Int(text[hourRange]) else { continue }
                let minute = Range(match.range(at: 2), in: text).flatMap { Int(text[$0]) } ?? 0
                let time = ClockTime(hour: hour, minute: minute)
                if (0...23).contains(hour), (0...59).contains(minute), !found.contains(time) { found.append(time) }
            }
        }
        return found.count == 1 ? found[0] : nil
    }

    func on(_ day: Date, calendar: Calendar = TextLanguage.calendar) -> Date? {
        calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day)
    }

    /// „10:30 Uhr“
    var text: String {
        guard let date = on(.now) else { return "" }
        return T("time.clock", date.formatted(Date.FormatStyle(locale: AppLang.locale, calendar: TextLanguage.calendar).hour().minute()))
    }
}
