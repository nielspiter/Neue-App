import Foundation

/// Fristen-Erkennung auf dem Gerät (SOLL.md P6, Freigabetest „Fristen nie geraten“): Eine Frist entsteht nur, wenn in
/// derselben oder der nächsten Zeile ein Schlüsselwort („gültig bis“, „Kündigungsfrist“ …, 8 Sprachen) und ein Datum
/// stehen. Jede Frist trägt die Zeile als Textstelle. Findet sich nichts, gibt es keine Frist („bitte eintragen“).
enum DeadlineFinder {
    struct Hit: Equatable {
        var kind: Deadline.Kind
        var date: Date
        var quote: String
        var page: Int
        var line: Int
        var certainty: Certainty

        var deadline: Deadline {
            Deadline(kind: kind, date: date, quote: quote, page: page, line: line, certainty: certainty)
        }
    }

    /// Schlüsselwörter je Art der Frist, klein und ohne Akzente (wie `TextFold`). Reihenfolge = Vorrang in einer Zeile.
    static let keywords: [(Deadline.Kind, [String])] = [
        (.cancelBy, ["kundigungsfrist", "kundbar bis", "kundbar zum", "kundigung bis", "kundigung zum", "spatestens",
                     "gekundigt", "notice period", "cancel by", "cancellation", "terminate", "preavis", "resiliation",
                     "resilier", "plazo de preaviso", "preaviso", "rescindir", "disdetta", "preavviso", "recesso",
                     "rescisao", "aviso previo", "denuncia", "opzegtermijn", "opzeggen", "opzegging", "okres wypowiedzenia",
                     "wypowiedzenie", "wypowiedziec"]),
        (.inspection, ["nachste hu", "hauptuntersuchung", "tuv", "hu/au", "nachste prufung", "next inspection", "mot due",
                       "mot expiry", "controle technique", "prochain controle", "itv", "proxima inspeccion", "revisione",
                       "prossima revisione", "inspecao", "proxima inspecao", "apk", "przeglad", "nastepny przeglad",
                       "badanie techniczne"]),
        (.expires, ["gultig bis", "ablaufdatum", "lauft ab", "gultigkeit", "date of expiry", "expiry date", "expiry",
                    "expires", "valid until", "valid thru", "valable jusqu'au", "valable jusqu", "date d'expiration",
                    "expire le", "fecha de caducidad", "caducidad", "valido hasta", "valido fino al", "valido fino",
                    "data di scadenza", "scadenza", "valido ate", "data de validade", "validade", "geldig tot",
                    "vervaldatum", "geldigheid", "wazny do", "data waznosci", "termin waznosci"]),
        (.contractEnd, ["vertragsende", "vertragsablauf", "laufzeit bis", "endet am", "befristet bis", "contract end",
                        "end of contract", "term ends", "ends on", "fin du contrat", "fin de contrat", "echeance",
                        "fin del contrato", "vencimiento", "fine del contratto", "termine del contratto", "fim do contrato",
                        "termo do contrato", "einde contract", "einddatum", "loopt af", "koniec umowy", "umowa do",
                        "obowiazuje do"]),
        (.warrantyEnd, ["garantie bis", "garantie endet", "garantiezeit", "gewahrleistung", "garantie", "warranty until",
                        "warranty expires", "warranty", "guarantee", "garantia hasta", "garantia", "garanzia fino",
                        "garanzia", "garantia ate", "garantie tot", "gwarancja do", "gwarancja"])
    ]

    private static let kindPatterns: [(Deadline.Kind, NSRegularExpression)] = keywords.compactMap { entry in
        let alternation = entry.1.sorted { $0.count > $1.count }.map { NSRegularExpression.escapedPattern(for: $0) }
            .joined(separator: "|")
        guard let regex = try? NSRegularExpression(pattern: "(?<![\\p{L}\\p{N}])(?:" + alternation + ")(?![\\p{L}\\p{N}])")
        else { return nil }
        return (entry.0, regex)
    }

    /// Beste Frist in den Seiten (sichere vor wahrscheinlichen, dann nach Vorrang der Art, dann frühere Stelle).
    static func find(pages: [String], now: Date = .now, calendar: Calendar = DateScan.calendar) -> Hit? {
        let hits = findAll(pages: pages, now: now, calendar: calendar)
        let order = keywords.map { $0.0 }
        return hits.min { a, b in
            if a.certainty != b.certainty { return a.certainty == .sure }
            let ia = order.firstIndex(of: a.kind) ?? 0, ib = order.firstIndex(of: b.kind) ?? 0
            if ia != ib { return ia < ib }
            return (a.page, a.line) < (b.page, b.line)
        }
    }

    /// Alle Fristen, je Zeile höchstens eine.
    static func findAll(pages: [String], now: Date = .now, calendar: Calendar = DateScan.calendar) -> [Hit] {
        var hits: [Hit] = []
        for (p, page) in pages.enumerated() {
            let lines = page.components(separatedBy: .newlines)
            for (i, raw) in lines.enumerated() {
                let line = TextFold.fold(raw)
                guard let keyword = firstKeyword(in: line) else { continue }
                let kind = keyword.0, keyEnd = keyword.1
                let next = i + 1 < lines.count ? TextFold.fold(lines[i + 1]) : ""
                guard let found = pickDate(line: line, after: keyEnd, next: next, kind: kind, now: now, calendar: calendar)
                else { continue }
                var date = found.date
                let certainty: Certainty = found.sameLine && found.hasYear ? .sure : .likely
                // „… drei Monate vor Ablauf (31.12.)“ → Kündigung bis 30.09.; „Garantie 24 Monate ab 18.03.2025“ → bis 18.03.2027.
                if let months = monthOffset(in: line) {
                    if kind == .cancelBy {
                        date = calendar.date(byAdding: .month, value: -months, to: date) ?? date
                        // Ohne Jahr im Papier: Ist die Kündigungsfrist dieses Jahr schon vorbei, gilt die nächste.
                        if !found.hasYear, date < calendar.startOfDay(for: now) {
                            let end = calendar.date(byAdding: .year, value: 1, to: found.date) ?? found.date
                            date = calendar.date(byAdding: .month, value: -months, to: end) ?? date
                        }
                    } else if kind == .warrantyEnd {
                        date = calendar.date(byAdding: .month, value: months, to: date) ?? date
                    }
                } else if kind == .warrantyEnd && found.isPast(now: now, calendar: calendar) {
                    // Ein vergangenes Kaufdatum ist kein Garantie-Ende: lieber nichts als geraten.
                    continue
                }
                var quote = raw.trimmingCharacters(in: .whitespaces)
                if !found.sameLine, i + 1 < lines.count {
                    quote += " " + lines[i + 1].trimmingCharacters(in: .whitespaces)
                }
                hits.append(Hit(kind: kind, date: date, quote: quote, page: p + 1, line: i + 1, certainty: certainty))
            }
        }
        return hits
    }

    /// Erstes Schlüsselwort der Zeile nach Vorrang der Art; liefert die Stelle hinter dem Wort.
    static func firstKeyword(in folded: String) -> (Deadline.Kind, Int)? {
        let ns = folded as NSString
        for (kind, regex) in kindPatterns {
            if let m = regex.firstMatch(in: folded, range: NSRange(location: 0, length: ns.length)) {
                return (kind, m.range.location + m.range.length)
            }
        }
        return nil
    }

    private static func pickDate(line: String, after keyEnd: Int, next: String, kind: Deadline.Kind, now: Date,
                                 calendar: Calendar) -> DateScan.Found? {
        let allowShort = kind == .inspection || kind == .expires
        let inLine = DateScan.scan(line, allowMonthYearShort: allowShort, now: now, calendar: calendar)
        if let after = inLine.first(where: { $0.location >= keyEnd }) { return after }
        if let nextFirst = DateScan.scan(next, allowMonthYearShort: allowShort, now: now, calendar: calendar).first {
            var f = nextFirst
            f.sameLine = false
            return f
        }
        if var before = inLine.last {
            before.sameLine = true
            return before
        }
        return nil
    }

    /// Zahl der Monate in Sätzen wie „3 Monate“, „drei Monate“, „24 months“, „trois mois“.
    static func monthOffset(in folded: String) -> Int? {
        let numberWords: [String: Int] = [
            "ein": 1, "einen": 1, "einem": 1, "one": 1, "un": 1, "une": 1, "uno": 1, "um": 1, "een": 1, "jeden": 1,
            "zwei": 2, "two": 2, "deux": 2, "dos": 2, "due": 2, "dois": 2, "twee": 2, "dwa": 2,
            "drei": 3, "three": 3, "trois": 3, "tres": 3, "tre": 3, "drie": 3, "trzy": 3,
            "sechs": 6, "six": 6, "seis": 6, "sei": 6, "zes": 6, "szesc": 6,
            "zwolf": 12, "twelve": 12, "douze": 12, "doce": 12, "dodici": 12, "doze": 12, "twaalf": 12, "dwanascie": 12
        ]
        let unit = "(?:monat|monate|monaten|month|months|mois|mes|meses|mese|mesi|maand|maanden|miesiac|miesiace|miesiecy)"
        let pattern = "(?<![\\p{L}\\p{N}])(\\d{1,2}|[a-z]+)\\s+" + unit + "(?![\\p{L}])"
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return nil }
        let ns = folded as NSString
        for m in regex.matches(in: folded, range: NSRange(location: 0, length: ns.length)) {
            let token = ns.substring(with: m.range(at: 1))
            if let n = Int(token), (1...60).contains(n) { return n }
            if let n = numberWords[token] { return n }
        }
        return nil
    }
}

/// Daten in einer Zeile finden (Ziffern und ausgeschriebene Monate in den 8 Sprachen), ohne Netz.
enum DateScan {
    static var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = .current
        return c
    }

    struct Found: Equatable {
        var date: Date
        /// Stelle in der Zeile (UTF-16).
        var location: Int
        var hasYear: Bool
        var sameLine: Bool = true

        func isPast(now: Date, calendar: Calendar) -> Bool { date < calendar.startOfDay(for: now) }
    }

    /// Monatsnamen (klein, ohne Akzente) → Monat.
    static let months: [String: Int] = {
        var m: [String: Int] = [:]
        let lists: [[String]] = [
            ["januar", "janner", "january", "janvier", "enero", "gennaio", "janeiro", "januari", "stycznia", "styczen", "jan"],
            ["februar", "feber", "february", "fevrier", "febrero", "febbraio", "fevereiro", "februari", "lutego", "luty", "feb", "fev"],
            ["marz", "march", "mars", "marzo", "marco", "maart", "marca", "marzec", "mar", "mrt"],
            ["april", "avril", "abril", "aprile", "kwietnia", "kwiecien", "apr", "abr", "avr"],
            ["mai", "may", "mayo", "maggio", "maio", "mei", "maja", "maj"],
            ["juni", "june", "juin", "junio", "giugno", "junho", "czerwca", "czerwiec", "jun"],
            ["juli", "july", "juillet", "julio", "luglio", "julho", "lipca", "lipiec", "jul"],
            ["august", "aout", "agosto", "augustus", "sierpnia", "sierpien", "aug", "ago"],
            ["september", "septembre", "septiembre", "setiembre", "settembre", "setembro", "wrzesnia", "wrzesien", "sep", "sept", "set"],
            ["oktober", "october", "octobre", "octubre", "ottobre", "outubro", "pazdziernika", "pazdziernik", "okt", "oct", "out"],
            ["november", "novembre", "noviembre", "novembro", "listopada", "listopad", "nov"],
            ["dezember", "december", "decembre", "diciembre", "dicembre", "dezembro", "grudnia", "grudzien", "dez", "dec", "dic"]
        ]
        for (i, names) in lists.enumerated() { for n in names { m[n] = i + 1 } }
        return m
    }()

    private static let monthAlternation: String = months.keys.sorted { $0.count > $1.count }.joined(separator: "|")

    private static func regex(_ p: String) -> NSRegularExpression? { try? NSRegularExpression(pattern: p) }

    private static let numericDMY = regex("(?<!\\d)(\\d{1,2})[./-](\\d{1,2})[./-](\\d{4}|\\d{2})(?!\\d)")
    private static let iso = regex("(?<!\\d)(\\d{4})-(\\d{2})-(\\d{2})(?!\\d)")
    private static let writtenDMY = regex("(?<!\\d)(\\d{1,2})\\.?\\s+(?:de\\s+)?(" + monthAlternation + ")\\.?\\s+(?:de\\s+)?(\\d{4})(?!\\d)")
    private static let writtenMDY = regex("(?<![\\p{L}])(" + monthAlternation + ")\\.?\\s+(\\d{1,2}),?\\s+(\\d{4})(?!\\d)")
    private static let writtenMY = regex("(?<![\\p{L}])(" + monthAlternation + ")\\.?\\s+(?:de\\s+)?(\\d{4})(?!\\d)")
    private static let numericMY = regex("(?<![\\d./])(\\d{1,2})[./](\\d{4})(?!\\d)")
    private static let shortMY = regex("(?<![\\d./])(\\d{1,2})/(\\d{2})(?![\\d/])")
    private static let dayMonth = regex("(?<![\\d./])(\\d{1,2})\\.(\\d{1,2})\\.(?![\\d])")

    /// Alle Daten der Zeile, nach Stelle sortiert. Überlappende Treffer zählen einmal (genaueres Muster gewinnt).
    static func scan(_ folded: String, allowMonthYearShort: Bool = false, now: Date = .now,
                     calendar: Calendar = DateScan.calendar) -> [Found] {
        let ns = folded as NSString
        let full = NSRange(location: 0, length: ns.length)
        var taken: [NSRange] = []
        var out: [Found] = []

        func free(_ r: NSRange) -> Bool { !taken.contains { NSIntersectionRange($0, r).length > 0 } }
        func int(_ m: NSTextCheckingResult, _ i: Int) -> Int? { Int(ns.substring(with: m.range(at: i))) }
        func str(_ m: NSTextCheckingResult, _ i: Int) -> String { ns.substring(with: m.range(at: i)) }
        func add(_ m: NSTextCheckingResult, _ date: Date?, hasYear: Bool = true) {
            guard let date, free(m.range) else { return }
            taken.append(m.range)
            out.append(Found(date: date, location: m.range.location, hasYear: hasYear))
        }
        func each(_ r: NSRegularExpression?, _ body: (NSTextCheckingResult) -> Void) {
            r?.matches(in: folded, range: full).forEach(body)
        }

        each(iso) { m in add(m, make(int(m, 3), int(m, 2), int(m, 1), calendar)) }
        each(numericDMY) { m in
            guard var d = int(m, 1), var mo = int(m, 2), var y = int(m, 3) else { return }
            if y < 100 { y += 2000 }
            if mo > 12 && d <= 12 { swap(&d, &mo) }  // amerikanische Schreibweise 12/31/2027
            add(m, make(d, mo, y, calendar))
        }
        each(writtenDMY) { m in add(m, make(int(m, 1), months[str(m, 2)], int(m, 3), calendar)) }
        each(writtenMDY) { m in add(m, make(int(m, 2), months[str(m, 1)], int(m, 3), calendar)) }
        each(writtenMY) { m in add(m, endOfMonth(months[str(m, 1)], int(m, 2), calendar)) }
        each(numericMY) { m in add(m, endOfMonth(int(m, 1), int(m, 2), calendar)) }
        if allowMonthYearShort {
            each(shortMY) { m in
                guard let mo = int(m, 1), let y = int(m, 2) else { return }
                add(m, endOfMonth(mo, 2000 + y, calendar))
            }
        }
        each(dayMonth) { m in
            guard let d = int(m, 1), let mo = int(m, 2) else { return }
            add(m, nextOccurrence(day: d, month: mo, now: now, calendar: calendar), hasYear: false)
        }
        return out.sorted { $0.location < $1.location }
    }

    static func make(_ day: Int?, _ month: Int?, _ year: Int?, _ calendar: Calendar) -> Date? {
        guard let day, let month, let year, (1...31).contains(day), (1...12).contains(month), (1990...2100).contains(year)
        else { return nil }
        let comps = DateComponents(year: year, month: month, day: day)
        guard let date = calendar.date(from: comps), calendar.component(.day, from: date) == day else { return nil }
        return date
    }

    static func endOfMonth(_ month: Int?, _ year: Int?, _ calendar: Calendar) -> Date? {
        guard let month, let year, (1...12).contains(month), (1990...2100).contains(year),
              let first = calendar.date(from: DateComponents(year: year, month: month, day: 1)),
              let range = calendar.range(of: .day, in: .month, for: first) else { return nil }
        return make(range.count, month, year, calendar)
    }

    /// Tag und Monat ohne Jahr: der nächste solche Tag ab heute.
    static func nextOccurrence(day: Int, month: Int, now: Date, calendar: Calendar) -> Date? {
        let year = calendar.component(.year, from: now)
        let today = calendar.startOfDay(for: now)
        if let d = make(day, month, year, calendar), d >= today { return d }
        return make(day, month, year + 1, calendar)
    }
}
