import Foundation

/// Fristen-Erkennung auf dem Gerät (SOLL.md P6, Freigabetest „Fristen nie geraten“): Eine Frist entsteht nur, wenn ein
/// Schlüsselwort („gültig bis“, „Kündigungsfrist“ …, 8 Sprachen) und ein Datum zusammengehören. Zeitspannen (Tage,
/// Wochen, Monate, Jahre) werden nur gerechnet, wenn der Bezug klar ist („6 Wochen zum …“, „2 Jahre ab …“). Vergangenes
/// und Unklares ergibt keine Frist („bitte eintragen“). Jede Frist trägt die Zeile als Textstelle.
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
    /// „Spätestens“ allein steht nicht darin: „Zahlbar spätestens 15.01.“ ist keine Kündigungsfrist.
    static let keywords: [(Deadline.Kind, [String])] = [
        (.cancelBy, ["kundigungsfrist", "kundbar bis", "kundbar zum", "kundigung bis", "kundigung zum",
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

    /// Kündigungs-Wörter, die eine Zeitspanne meinen („Kündigungsfrist“, „notice period“): ein einzelnes Datum mit „zum“
    /// ist dann ohne die Spanne wertlos.
    private static let noticeWords: Set<String> = ["kundigungsfrist", "notice period", "preavis", "plazo de preaviso",
                                                   "preaviso", "preavviso", "aviso previo", "opzegtermijn",
                                                   "okres wypowiedzenia"]
    /// Wörter, die auch den Beginn meinen können („Vertrag läuft ab 01.01.“) oder die Prüfung selbst.
    private static let weakWords: Set<String> = ["lauft ab"]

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

    /// Alle Fristen, je Zeile höchstens eine (die erste Art in der Reihenfolge, die ein klares Datum hat).
    static func findAll(pages: [String], now: Date = .now, calendar: Calendar = DateScan.calendar) -> [Hit] {
        var hits: [Hit] = []
        for (p, page) in pages.enumerated() {
            let lines = page.components(separatedBy: .newlines)
            let folded = lines.map(TextFold.fold)
            for i in lines.indices {
                let context = Context(prev: i > 0 ? folded[i - 1] : "", line: folded[i],
                                      next: i + 1 < lines.count ? folded[i + 1] : "", now: now, calendar: calendar)
                for (kind, regex) in kindPatterns {
                    guard let r = context.evaluate(kind, regex) else { continue }
                    var quote = lines[i].trimmingCharacters(in: .whitespaces)
                    var first = i
                    if r.usesPrev {
                        quote = lines[i - 1].trimmingCharacters(in: .whitespaces) + " " + quote
                        first = i - 1
                    }
                    if r.usesNext { quote += " " + lines[i + 1].trimmingCharacters(in: .whitespaces) }
                    hits.append(Hit(kind: kind, date: r.date, quote: quote, page: p + 1, line: first + 1,
                                    certainty: r.sure ? .sure : .likely))
                    break
                }
            }
        }
        return hits
    }

    /// Steht in der Zeile irgendein Schlüsselwort?
    static func hasKeyword(_ folded: String) -> Bool {
        let range = NSRange(location: 0, length: (folded as NSString).length)
        return kindPatterns.contains { $0.1.firstMatch(in: folded, range: range) != nil }
    }

    // MARK: Bezugswörter

    /// Was das Wort vor einem Datum über das Datum sagt.
    enum Cue { case start, until, end }

    private static let startWords = [
        "\\p{L}*beginn", "ab", "vom", "seit", "kauf", "kaufdatum", "gekauft", "rechnungsdatum", "ausgestellt",
        "ausstellungsdatum", "geboren", "geburtsdatum", "gedruckt",
        "start", "starts", "starting", "from", "since", "begin", "begins", "beginning", "commences", "commencing", "purchase",
        "purchased", "bought", "issued", "issue", "born", "birth",
        "debut", "partir", "depuis", "achat", "achete", "delivre", "delivree", "delivrance", "naissance",
        "desde", "inicio", "compra", "comprado", "expedicion", "nacimiento",
        "dal", "inizio", "partire", "acquisto", "acquistato", "rilasciato", "rilascio", "nascita",
        "emissao", "emitido", "nascimento",
        "vanaf", "sinds", "aanvang", "ingangsdatum", "begindatum", "aankoop", "aankoopdatum", "afgegeven", "afgifte", "geboorte",
        "od", "poczatek", "zakup", "zakupu", "wydano", "wydania", "urodzenia"]
    private static let untilWords = [
        "bis", "spatestens", "until", "by", "no later than", "latest", "jusqu", "au plus tard", "hasta", "entro", "fino", "ate",
        "uiterlijk", "tot", "najpozniej"]
    private static let endWords = [
        "vor", "zum", "ablauf", "ende", "vertragsende", "laufzeitende", "before", "prior", "end", "expiry", "avant", "echeance", "fin",
        "terme", "antes", "vencimiento", "prima", "scadenza", "fine", "termine", "fim", "termo", "voor", "tegen", "einde",
        "przed", "koniec", "koncem", "uplywem"]
    /// Kurze, mehrdeutige Wörter zählen nur direkt vor dem Datum („umowa do 31.12.“, „fim do contrato“ nicht).
    private static let directUntil = ["do", "au", "al", "to"]

    private static func words(_ list: [String]) -> NSRegularExpression? {
        try? NSRegularExpression(pattern: "(?<![\\p{L}\\p{N}])(?:" + list.joined(separator: "|") + ")(?![\\p{L}\\p{N}])")
    }

    private static let cuePatterns: [(Cue, NSRegularExpression?)] = [
        (.start, words(startWords)), (.until, words(untilWords)), (.end, words(endWords)),
        (.until, try? NSRegularExpression(pattern: "(?<![\\p{L}\\p{N}])(?:" + directUntil.joined(separator: "|") + ")[\\s(:]*$"))
    ]
    private static let prevContinues = try? NSRegularExpression(
        pattern: "^[\\s,]*(?:vor|zum|before|prior|avant|antes|prima|voor|przed)(?![\\p{L}])")

    /// Das letzte Bezugswort im Text (es steht dem Datum am nächsten).
    static func lastCue(in text: String) -> Cue? {
        let range = NSRange(location: 0, length: (text as NSString).length)
        var best: (cue: Cue, end: Int)?
        for (cue, regex) in cuePatterns {
            guard let m = regex?.matches(in: text, range: range).last else { continue }
            let end = m.range.location + m.range.length
            if end > (best?.end ?? -1) { best = (cue, end) }
        }
        return best?.cue
    }

    private static func hasLetters(_ s: String) -> Bool { s.rangeOfCharacter(from: .letters) != nil }

    // MARK: Zeitspannen

    /// Eine Zeitspanne im Text („6 Wochen“, „drei Monate“, „2 Jahre“).
    struct Span: Equatable {
        var value: Int
        var unit: Calendar.Component
        var location: Int
        var end: Int
        /// „verlängert sich um ein Jahr“: Verlängerung, keine Kündigungsfrist.
        var isRenewal: Bool

        func apply(to date: Date, sign: Int, _ calendar: Calendar) -> Date? {
            unit == .weekOfYear ? calendar.date(byAdding: .day, value: sign * 7 * value, to: date)
                : calendar.date(byAdding: unit, value: sign * value, to: date)
        }
    }

    private static let numberWords: [String: Int] = [
        "ein": 1, "eine": 1, "einen": 1, "einem": 1, "einer": 1, "eines": 1, "one": 1, "un": 1, "une": 1, "una": 1, "uno": 1, "um": 1,
        "uma": 1, "een": 1, "jeden": 1,
        "zwei": 2, "two": 2, "deux": 2, "dos": 2, "due": 2, "dois": 2, "duas": 2, "twee": 2, "dwa": 2, "dwie": 2,
        "drei": 3, "three": 3, "trois": 3, "tres": 3, "tre": 3, "drie": 3, "trzy": 3,
        "vier": 4, "four": 4, "quatre": 4, "cuatro": 4, "quattro": 4, "quatro": 4, "cztery": 4,
        "funf": 5, "five": 5, "cinq": 5, "cinco": 5, "cinque": 5, "vijf": 5, "piec": 5,
        "sechs": 6, "six": 6, "seis": 6, "sei": 6, "zes": 6, "szesc": 6,
        "zwolf": 12, "twelve": 12, "douze": 12, "doce": 12, "dodici": 12, "doze": 12, "twaalf": 12, "dwanascie": 12,
        "vierzehn": 14, "fourteen": 14, "dreissig": 30, "thirty": 30, "trente": 30, "treinta": 30, "trenta": 30, "trinta": 30,
        "dertig": 30, "trzydziesci": 30
    ]

    private static let units: [(Calendar.Component, [String])] = [
        (.day, ["tag", "tage", "tagen", "day", "days", "jour", "jours", "dia", "dias", "giorno", "giorni", "dag", "dagen", "dzien", "dni"]),
        (.weekOfYear, ["woche", "wochen", "week", "weeks", "weken", "semaine", "semaines", "semana", "semanas", "settimana",
                       "settimane", "tydzien", "tygodnie", "tygodni"]),
        (.month, ["monat", "monate", "monaten", "month", "months", "mois", "mes", "meses", "mese", "mesi", "maand", "maanden",
                  "miesiac", "miesiace", "miesiecy", "miesiaca"]),
        (.year, ["jahr", "jahre", "jahren", "year", "years", "an", "ans", "annee", "annees", "ano", "anos", "anno", "anni", "jaar",
                 "jaren", "rok", "roku", "lat", "lata"])
    ]

    private static let spanPattern: NSRegularExpression? = {
        let unit = units.flatMap { $0.1 }.sorted { $0.count > $1.count }.joined(separator: "|")
        return try? NSRegularExpression(
            pattern: "(?<![\\p{L}\\p{N}.,/])(\\d{1,3}|\\p{L}+)[\\s-]+(?:\\(\\p{L}+\\)\\s+)?(" + unit + ")(?![\\p{L}])")
    }()
    private static let renewalBefore = try? NSRegularExpression(
        pattern: "(?<![\\p{L}])(?:um|jeweils|weitere|weiteres|another|further|by|for|pour|por|per|met|telkens|o|na|kolejny)\\s+$")

    static func spans(in folded: String) -> [Span] {
        guard let spanPattern else { return [] }
        let ns = folded as NSString
        return spanPattern.matches(in: folded, range: NSRange(location: 0, length: ns.length)).compactMap { m in
            let token = ns.substring(with: m.range(at: 1)), word = ns.substring(with: m.range(at: 2))
            guard let n = Int(token) ?? numberWords[token], (1...366).contains(n),
                  let unit = units.first(where: { $0.1.contains(word) })?.0 else { return nil }
            let before = ns.substring(to: m.range.location)
            let renewal = renewalBefore?.firstMatch(in: before, range: NSRange(location: 0, length: (before as NSString).length)) != nil
            return Span(value: n, unit: unit, location: m.range.location, end: m.range.location + m.range.length, isRenewal: renewal)
        }
    }

    // MARK: Auswertung einer Zeile

    struct Result: Equatable {
        var date: Date
        var sure: Bool
        var usesPrev = false
        var usesNext = false
    }

    /// Eine Zeile mit Nachbarzeilen; Stellen zählen im zusammengesetzten Text „vorige ⏎ Zeile ⏎ nächste“.
    struct Context {
        let now: Date
        let calendar: Calendar
        private let full: NSString
        private let lineRange: NSRange
        private let line: String
        private let next: String

        init(prev: String, line: String, next: String, now: Date, calendar: Calendar) {
            self.now = now
            self.calendar = calendar
            self.line = line
            self.next = next
            full = (prev + "\n" + line + "\n" + next) as NSString
            lineRange = NSRange(location: (prev as NSString).length + 1, length: (line as NSString).length)
        }

        private var today: Date { calendar.startOfDay(for: now) }
        private var lineEnd: Int { lineRange.location + lineRange.length }

        private func text(_ from: Int, _ to: Int) -> String {
            from < to ? full.substring(with: NSRange(location: from, length: to - from)) : ""
        }

        /// Ein Datum, das zum Schlüsselwort gehören könnte, mit dem Text davor.
        private struct Candidate {
            var found: DateScan.Found
            var gapStart: Int
            var keyBefore: Bool
            /// Nächstgelegenes Schlüsselwort derselben Art.
            var key: String
        }

        func evaluate(_ kind: Deadline.Kind, _ regex: NSRegularExpression) -> Result? {
            let keys = regex.matches(in: line, range: NSRange(location: 0, length: lineRange.length))
                .map { NSRange(location: $0.range.location + lineRange.location, length: $0.range.length) }
            guard let firstKey = keys.first else { return nil }
            for candidate in candidates(kind, keys: keys, firstKey: firstKey) {
                if let result = accept(kind, candidate) { return result }
            }
            return nil
        }

        private func candidates(_ kind: Deadline.Kind, keys: [NSRange], firstKey: NSRange) -> [Candidate] {
            let short = kind == .inspection || kind == .expires
            func scan(_ s: String, offset: Int, sameLine: Bool) -> [DateScan.Found] {
                DateScan.scan(s, allowMonthYearShort: short, now: now, calendar: calendar).map {
                    var f = $0
                    f.location += offset
                    f.sameLine = sameLine
                    return f
                }
            }
            let inLine = scan(line, offset: lineRange.location, sameLine: true)
            // Die nächste Zeile zählt nur, wenn sie nicht selbst eine Frist beschreibt.
            let below = DeadlineFinder.hasKeyword(next) ? [] : scan(next, offset: lineEnd + 1, sameLine: false)

            func make(_ list: [DateScan.Found], from start: Int, keyBefore: Bool) -> [Candidate] {
                var out: [Candidate] = []
                for (i, f) in list.enumerated() {
                    // Zeitraum „01.01.2027 – 01.01.2030“: Es zählt das Ende.
                    if i + 1 < list.count {
                        let between = text(f.end, list[i + 1].location)
                        if between.trimmingCharacters(in: .whitespaces).allSatisfy({ "-–—".contains($0) })
                            || DeadlineFinder.lastCue(in: between) == .until { continue }
                    }
                    let nearest = keys.last { $0.location + $0.length <= f.location } ?? firstKey
                    var gap = start
                    if keyBefore { gap = nearest.location + nearest.length }
                    if i > 0 { gap = max(gap, list[i - 1].end) }
                    out.append(Candidate(found: f, gapStart: gap, keyBefore: keyBefore, key: full.substring(with: nearest)))
                }
                return out
            }
            let after = inLine.filter { $0.location >= firstKey.location + firstKey.length }
            let before = inLine.filter { $0.location < firstKey.location }
            return make(after, from: firstKey.location, keyBefore: true)
                + make(below, from: firstKey.location, keyBefore: true)
                + Array(make(before, from: lineRange.location, keyBefore: false).reversed())
        }

        private func accept(_ kind: Deadline.Kind, _ c: Candidate) -> Result? {
            let gap = text(c.gapStart, c.found.location)
            let cue = DeadlineFinder.lastCue(in: gap)
            let letters = DeadlineFinder.hasLetters(gap)
            let clean = c.keyBefore && c.found.sameLine && c.found.hasYear && !c.found.isAmbiguous
            var result: Result?
            switch kind {
            case .cancelBy: result = cancel(c, cue: cue, letters: letters, clean: clean)
            case .warrantyEnd: result = warranty(c, cue: cue, letters: letters, clean: clean)
            default:
                if cue == .start { return nil }
                if !c.found.sameLine && letters && cue == nil { return nil }
                if kind == .inspection && c.found.date <= today { return nil }
                result = Result(date: c.found.date, sure: clean && (!letters || cue != nil) && !DeadlineFinder.weakWords.contains(c.key))
            }
            // Vergangenes ist keine Frist mehr, an die man erinnern könnte.
            guard var r = result, r.date >= today else { return nil }
            r.usesNext = !c.found.sameLine
            return r
        }

        /// Kündigung: nur mit klarem Bezug („3 Monate vor Ablauf …“, „6 Wochen zum …“, „kündbar bis …“).
        private func cancel(_ c: Candidate, cue: Cue?, letters: Bool, clean: Bool) -> Result? {
            let spans = DeadlineFinder.spans(in: full as String).filter { !$0.isRenewal }
            let bound = spans.last { span in
                guard span.end <= c.found.location else { return false }
                let between = text(span.end, c.found.location)
                guard DeadlineFinder.lastCue(in: between) == .end else { return false }
                if span.location >= lineRange.location { return true }
                // Spanne in der Zeile darüber: nur, wenn der Satz direkt weitergeht („drei Monate ⏎ vor Ablauf …“).
                let range = NSRange(location: 0, length: (between as NSString).length)
                return DeadlineFinder.prevContinues?.firstMatch(in: between, range: range) != nil
            }
            if let bound {
                guard var date = bound.apply(to: c.found.date, sign: -1, calendar) else { return nil }
                // Ohne Jahr im Papier: Ist die Kündigungsfrist dieses Jahr schon vorbei, gilt die nächste.
                if !c.found.hasYear, date < today,
                   let end = calendar.date(byAdding: .year, value: 1, to: c.found.date),
                   let later = bound.apply(to: end, sign: -1, calendar) { date = later }
                let usesPrev = bound.location < lineRange.location
                return Result(date: date, sure: clean && !usesPrev, usesPrev: usesPrev)
            }
            // Eine Spanne ohne klaren Bezug zum Datum: nicht raten.
            if spans.contains(where: { $0.location >= lineRange.location && $0.location < lineEnd }) { return nil }
            if DeadlineFinder.noticeWords.contains(c.key) {
                guard c.keyBefore, cue == .until || !letters else { return nil }
                return Result(date: c.found.date, sure: clean)
            }
            let keyCue = DeadlineFinder.lastCue(in: c.key)
            if cue == .until { return Result(date: c.found.date, sure: clean) }
            if c.keyBefore, !letters, keyCue == .until { return Result(date: c.found.date, sure: clean) }
            if c.keyBefore, !letters, keyCue == .end { return Result(date: c.found.date, sure: false) }
            return nil
        }

        /// Garantie: „2 Jahre ab …“ wird gerechnet, „bis …“ gilt direkt, ein reines Kaufdatum ergibt keine Frist.
        private func warranty(_ c: Candidate, cue: Cue?, letters: Bool, clean: Bool) -> Result? {
            let inLine = DeadlineFinder.spans(in: full as String)
                .filter { $0.location >= lineRange.location && $0.location < lineEnd }
            let keyCue = DeadlineFinder.lastCue(in: c.key)
            let ends = cue == .until || (cue == nil && (keyCue == .until || ["garantie endet", "warranty expires", "gwarancja do"].contains(c.key)))
            if let span = inLine.first {
                if ends { return Result(date: c.found.date, sure: clean) }
                guard cue == .start || c.found.date <= today,
                      let date = span.apply(to: c.found.date, sign: 1, calendar) else { return nil }
                return Result(date: date, sure: clean && cue == .start)
            }
            if cue == .start || (!c.found.sameLine && letters && cue == nil) { return nil }
            return Result(date: c.found.date, sure: clean && ends)
        }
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
        var length: Int
        var hasYear: Bool
        var sameLine: Bool = true
        /// „03/04/2028“ in einem englischen Papier: Tag und Monat lassen sich nicht unterscheiden.
        var isAmbiguous = false

        var end: Int { location + length }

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

    private static let englishHint = regex(
        "(?<![\\p{L}])(?:expiry|expires|expiration|valid|until|thru|warranty|notice|cancel|before|contract|inspection|by|end)(?![\\p{L}])")

    /// Alle Daten der Zeile, nach Stelle sortiert. Überlappende Treffer zählen einmal (genaueres Muster gewinnt).
    static func scan(_ folded: String, allowMonthYearShort: Bool = false, now: Date = .now,
                     calendar: Calendar = DateScan.calendar) -> [Found] {
        let ns = folded as NSString
        let full = NSRange(location: 0, length: ns.length)
        let isEnglish = englishHint?.firstMatch(in: folded, range: full) != nil
        var taken: [NSRange] = []
        var out: [Found] = []

        func free(_ r: NSRange) -> Bool { !taken.contains { NSIntersectionRange($0, r).length > 0 } }
        func int(_ m: NSTextCheckingResult, _ i: Int) -> Int? { Int(ns.substring(with: m.range(at: i))) }
        func str(_ m: NSTextCheckingResult, _ i: Int) -> String { ns.substring(with: m.range(at: i)) }
        func add(_ m: NSTextCheckingResult, _ date: Date?, hasYear: Bool = true, ambiguous: Bool = false) {
            guard let date, free(m.range) else { return }
            taken.append(m.range)
            out.append(Found(date: date, location: m.range.location, length: m.range.length, hasYear: hasYear, isAmbiguous: ambiguous))
        }
        func each(_ r: NSRegularExpression?, _ body: (NSTextCheckingResult) -> Void) {
            r?.matches(in: folded, range: full).forEach(body)
        }

        each(iso) { m in add(m, make(int(m, 3), int(m, 2), int(m, 1), calendar)) }
        each(numericDMY) { m in
            guard var d = int(m, 1), var mo = int(m, 2), var y = int(m, 3) else { return }
            if y < 100 { y += 2000 }
            if mo > 12 && d <= 12 { swap(&d, &mo) }  // amerikanische Schreibweise 12/31/2027
            let unclear = d <= 12 && mo <= 12 && d != mo && str(m, 0).contains("/") && isEnglish
            add(m, make(d, mo, y, calendar), ambiguous: unclear)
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
