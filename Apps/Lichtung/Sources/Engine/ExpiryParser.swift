import Foundation
import PhotoCore

/// Art eines Screenshots, die ein Ablaufdatum haben kann.
enum ScreenshotKind: String, Codable, CaseIterable, Sendable {
    case boardingPass, ticket, parcelCode, oneTimeCode, voucher, reservation, other
}

/// Ergebnis der Ablauf-Prüfung eines Screenshots (alles auf dem Gerät, aus erkanntem Text).
struct ExpiryFinding: Equatable, Codable, Sendable {
    let kind: ScreenshotKind
    /// Der Tag, ab dem der Screenshot als erledigt gilt.
    let expiresOn: Date
    /// true, wenn ein Datum im Bild gelesen wurde; false = Faustregel aus Art + Aufnahmedatum.
    let dateFromText: Bool
    /// 0…1, wird als Sicherheitsstufe angezeigt.
    let confidence: Double
    /// Das Datum, wie es im Bild steht (ohne die Puffer-Tage bei Abholcodes). Nur das darf als „gelesen“ gezeigt werden.
    var readDate: Date? = nil

    /// Nur „sicher“, wenn die App das ganze Bild verstanden hat (`SureRule`). Nur das wird vorausgewählt.
    var isSure: Bool { dateFromText && confidence >= ExpiryParser.sureConfidence }

    func isExpired(now: Date, calendar: Calendar = TextLanguage.calendar) -> Bool { Self.isOver(expiresOn, now: now, calendar: calendar) }

    /// Vorbei erst nach einem vollen Tag Abstand: Ein Nachtflug vom 24. landet am 25., ein Konzert endet nach Mitternacht, und in einer
    /// anderen Zeitzone ist hier schon der nächste Tag, während die Bordkarte noch gebraucht wird.
    static func isOver(_ day: Date, now: Date, calendar: Calendar = TextLanguage.calendar) -> Bool {
        let start = calendar.startOfDay(for: day)
        guard let safe = calendar.date(byAdding: .day, value: 1, to: start) else { return false }
        return calendar.startOfDay(for: now) > calendar.startOfDay(for: safe)
    }
}

/// Liest aus dem Text eines Screenshots Art und Datum und entscheidet, ob er abgelaufen ist.
/// Reine Logik ohne Vision, damit sie getestet werden kann. Sprachen: DE, EN, FR, ES, IT, PT, NL, PL.
///
/// Hier wird das Datum gelesen, bis zu dem etwas gilt. Ob das „sicher vorbei“ heißt, entscheidet allein `SureRule`: Alles, was dort
/// nicht vollständig verstanden wird, steht unter „Zum Prüfen“ und wird nie vorausgewählt.
enum ExpiryParser {
    static let sureConfidence = 0.8

    // MARK: Wörter suchen (Wortgrenzen)

    /// Schreibweise: `wort` = ganzes Wort, `wort*` = Wortanfang (Zusammensetzungen), `*wort*` = auch mitten im Wort.
    private static func regex(_ words: [String]) -> NSRegularExpression {
        let parts = words.map { word -> String in
            var core = word
            let open = core.hasPrefix("*"), tail = core.hasSuffix("*")
            if open { core.removeFirst() }
            if tail { core.removeLast() }
            return (open ? "" : #"(?<![\p{L}\p{N}])"#) + NSRegularExpression.escapedPattern(for: core)
                + (tail ? "" : #"(?![\p{L}\p{N}])"#)
        }
        return compile("(?:" + parts.joined(separator: "|") + ")")
    }

    private static func compile(_ pattern: String) -> NSRegularExpression {
        // Alle Muster stehen fest im Quelltext und werden in den Tests benutzt.
        // swiftlint:disable:next force_try
        try! NSRegularExpression(pattern: pattern, options: [.caseInsensitive])
    }

    /// Kleinschreibung und gerade Apostrophe, damit „d’embarquement“ gefunden wird.
    private static func normalized(_ text: String) -> String {
        text.lowercased().replacingOccurrences(of: "’", with: "'")
    }

    // MARK: Art erkennen

    private static let keywordList: [(ScreenshotKind, [String])] = [
        (.oneTimeCode, ["bestätigungscode*", "verification code*", "einmalcode*", "einmal-code*", "sicherheitscode*",
                        "code de vérification", "código de verificación", "codice di verifica", "código de verificação",
                        "verificatiecode*", "kod weryfikacyjny", "one-time code*", "one-time pass*", "otp", "tan:*"]),
        (.boardingPass, ["boarding*", "bordkarte*", "carte d'embarquement", "tarjeta de embarque", "carta d'imbarco",
                         "cartão de embarque", "instapkaart*", "karta pokładowa", "gate", "flug", "flugnummer", "flight*",
                         "vol", "vuelo", "volo", "numer lotu"]),
        (.parcelCode, ["abholcode*", "abholung*", "paketshop*", "packstation*", "sendungsnummer*", "pickup code*", "tracking",
                       "point relais", "code de retrait", "código de recogida", "codice di ritiro", "afhaalcode*", "kod odbioru",
                       "paczkomat*"]),
        (.voucher, ["gutschein*", "*gutschein", "coupon*", "voucher*", "rabatt*", "bon de réduction", "cupón", "cupones",
                    "buono sconto", "buono regalo", "cupão", "kortingscode*", "kupon*"]),
        (.reservation, ["reservierung*", "*reservierung", "reservation*", "réservation*", "reserva", "prenotazione",
                        "reservering*", "rezerwacja", "check-in", "buchungsnummer", "booking*"]),
        (.ticket, ["*ticket*", "eintrittskarte*", "einlass", "konzert*", "admission", "billet", "billets", "billete*", "entradas",
                   "tu entrada", "biglietto", "biglietti", "bilhete*", "toegangsbewijs", "bilet*", "treinkaart*", "fahrkarte*", "zugbindung",
                   "sitzplatz*", "seat"]),
    ]
    private static let keywords: [(ScreenshotKind, [NSRegularExpression])] = keywordList.map { entry in
        (entry.0, entry.1.map { regex([$0]) })
    }

    static func classify(_ text: String) -> ScreenshotKind {
        let t = normalized(text)
        let whole = NSRange(location: 0, length: (t as NSString).length)
        var best: (ScreenshotKind, Int) = (.other, 0)
        for (kind, words) in keywords {
            let hits = words.reduce(0) { $0 + ($1.firstMatch(in: t, range: whole) != nil ? 1 : 0) }
            if hits > best.1 { best = (kind, hits) }
        }
        return best.0
    }

    // MARK: Daten lesen

    /// Wozu ein Datum im Bild gehört, nach dem nächstgelegenen Wort.
    enum DateRole: Equatable, Sendable { case validUntil, event, pickup, purchase, plain }

    struct FoundDate: Equatable, Sendable {
        let date: Date
        let role: DateRole
        /// false bei mehrdeutiger Schreibweise (US/EU) oder fehlendem Jahr mit Tag vor der Aufnahme.
        let certain: Bool
        /// Spätester Tag, der mit der Schreibweise gemeint sein kann.
        let latest: Date
        /// Fundstelle im Text.
        let range: NSRange
    }

    /// Alles, was im Text nach einem Datum aussieht. `doubt` = etwas davon ließ sich nicht sicher deuten.
    struct Reading: Equatable, Sendable {
        var dates: [FoundDate] = []
        var doubt = false
    }

    /// Ganze Monatsnamen und übliche Abkürzungen. Nur ganze Wörter zählen („Mail“ ist nicht „Mai“).
    private static let months: [String: Int] = {
        let table: [(Int, String)] = [
            (1, "januar jänner jan january janvier janv enero ene gennaio gen janeiro januari styczeń stycznia sty"),
            (2, "februar feber feb february février févr fév febrero febbraio fevereiro fev februari luty lutego lut"),
            (3, "märz mär mrz march mar mars marzo março maart mrt marzec marca"),
            (4, "april apr avril avr abril abr aprile kwiecień kwietnia kwi"),
            (5, "mai may mayo maggio mag maio mei maj maja"),
            (6, "juni jun june juin junio giugno giu junho czerwiec czerwca cze"),
            (7, "juli jul july juillet juil julio luglio lug julho lipiec lipca lip"),
            (8, "august aug août aoû agosto ago augustus sierpień sierpnia sie"),
            (9, "september sep sept septembre septiembre settembre set setembro wrzesień września wrz"),
            (10, "oktober okt october oct octobre octubre ottobre ott outubro out październik października paź"),
            (11, "november nov novembre noviembre novembro listopad listopada lis"),
            (12, "dezember dez december dec décembre déc diciembre dicembre dic dezembro grudzień grudnia gru"),
        ]
        var m: [String: Int] = [:]
        for (number, names) in table { for name in names.split(separator: " ") { m[String(name)] = number } }
        return m
    }()

    /// Kurzformen, die auch normale Wörter sind („3 out of 5“, „1 may apply“, „1 set“): nur mit Jahreszahl.
    private static let needYear: Set<String> = ["out", "set", "ago", "may", "mar", "march", "mag", "gen", "lis", "lut", "sie", "gru"]

    private static let currency = #"(?:€|\$|£|chf|eur|euro|euros|usd|gbp|pln|zł|fr\.)"#
    private static let priceWord = #"(?:preis|price|prix|precio|prezzo|preço|prijs|cena|summe|total|totale|gesamt|betrag|kostet|amount)"#
    /// Preis in derselben Zeile: Die Zahl ist kein Datum. Steht der Preis erst in der nächsten Zeile, bleibt es ein Datum, aber mit Zweifel.
    private static let amountBefore = compile(currency + #"[^\S\n]*$|"# + priceWord + #"[^\S\n]*:?[^\S\n]*$"#)
    private static let amountAfter = compile(#"^[^\S\n]*(?:"# + currency + #"(?!\p{L})|%|,-|kg|km|mb|gb)"#)
    private static let amountNear = compile(#"^\s*"# + currency + #"(?!\p{L})"#)
    private static let amountAbove = compile(currency + #"\s*$|"# + priceWord + #"\s*:?\s*$"#)
    private static let versionBefore = compile(#"(?<!\p{L})(?:ios|ipados|macos|watchos|android|version|vers\.|ver\.|v|update|build|kapitel|abschnitt|§)\s*$"#)

    private static let iso = compile(#"(?<!\d)(20\d{2})[-/.](\d{1,2})[-/.](\d{1,2})(?!\d)"#)
    /// 03.11.2026 · 3. 11. 2026 · 3.11.26
    private static let dotYear = compile(#"(?<![\d.:/,-])(\d{1,2})\.\s?(\d{1,2})\.(?:\s?(\d{4})|(\d{2}))(?![\d:]|[.,]\d)"#)
    /// 3.11. – ohne Jahr nur mit Schlusspunkt, sonst ist es ein Preis oder eine Version.
    private static let dotShort = compile(#"(?<![\d.:/,-])(\d{1,2})\.\s?(\d{1,2})\.(?!\s?\d{4}(?!\d)|\d)"#)
    private static let slash = compile(#"(?<![\d.:/,-])(\d{1,2})/(\d{1,2})/(\d{4}|\d{2})(?!\d)"#)
    private static let dash = compile(#"(?<![\d.:/,-])(\d{1,2})-(\d{1,2})-(\d{4})(?!\d)"#)
    /// 3. November 2026 · 12 May 2025 · 3 de noviembre de 2026
    private static let dayMonth = compile(#"(?<![\d.:/,-])(\d{1,2})(?:\.|er|st|nd|rd|th|º|°)?\s+(?:de\s+)?(\p{L}{3,})(?!\p{L})\.?(?:,?\s+(?:de\s+)?(\d{4})(?!\d))?"#)
    /// May 12, 2025 · Nov 3
    private static let monthDay = compile(#"(?<![\p{L}\d]|\d\s|\d\.\s)(\p{L}{3,})\.?\s+(\d{1,2})(?:st|nd|rd|th)?(?![\d:.\p{L}])(?:,?\s+(\d{4})(?!\d))?"#)

    /// 25OCT26 · 03NOV · wie auf Bordkarten
    private static let compact = compile(#"(?<![\p{L}\d])(\d{1,2})(jan|feb|mar|mär|mrz|apr|may|mai|jun|jul|aug|sept|sep|oct|okt|nov|dec|dez|dic|déc|fev|fév|ene|abr|ago|ott|gen|mag|giu|lug)(\d{4}|\d{2})?(?![\p{L}\d])"#)
    /// „25 Oct 27“: zweistelliges Jahr nach dem Monatsnamen, oder doch eine Uhrzeit?
    private static let shortYear = compile(#"^,?[^\S\n]*'?([2-5]\d)(?![\d:.,])"#)

    private static let rangeEnd = compile(#"^[^\S\n]?[–—-][^\S\n]?(\d{1,2})(?!\d|:)(?:st|nd|rd|th)?(?:,?\s+(20\d{2}))?"#)

    /// Was wie ein Datum aussieht, aber von keinem der Muster oben gelesen wurde → Zweifel.
    private static let leftoverLong = compile(#"(?<!\d)\d{1,4}[^\S\n]?[./-][^\S\n]?\d{1,2}[^\S\n]?[./-][^\S\n]?\d{2,4}(?!\d)"#)
    private static let leftoverShort = compile(#"(?<![\d.,:/-])(\d{1,2})[./](\d{1,2})(?![\d.,:/])"#)
    private static let leftoverMonthYear = compile(#"(?<![\d./-])\d{1,2}[^\S\n]*[/.-][^\S\n]*20\d{2}(?!\d)"#)
    private static let leftoverName = compile(#"(?<!\d)\d{1,2}\.?[^\S\n]+\p{L}{3,}\.?[^\S\n]+20\d{2}(?!\d)|\p{L}{3,}\.?[^\S\n]+\d{1,2},?[^\S\n]+20\d{2}(?!\d)"#)
    private static let anyYear = compile(#"(?<!\d)(20\d{2})(/\d{2})?(?!\d)"#)
    private static let anyWord = compile(#"(?<!\p{L})\p{L}{3,}(?!\p{L})"#)

    /// Wörter, die es nur im Englischen gibt: Zahlen-Daten können dann Monat/Tag/Jahr sein.
    private static let englishWords = ["the", "your", "you", "valid", "departure", "departs", "flight*", "seat*", "date", "time", "order",
                                       "admission", "boarding pass", "expires", "doors", "row", "section", "venue", "until", "through", "on",
                                       "at", "and", "for", "from", "to", "event", "passenger*", "reservation", "please", "show", "starts"]
    private static let english = regex(englishWords)
    /// Wörter aus Sprachen, in denen der Tag immer vor dem Monat steht.
    private static let dayFirstWords = ["bis", "und", "uhr", "für", "flug*", "bordkarte*", "einlass*", "gültig*", "reservierung*", "anreise*", "abreise*",
                                        "hinfahrt*", "rückfahrt*", "fahrkarte*", "eintrittskarte*", "gutschein*", "abholcode*", "sitzplatz*", "konzert*",
                                        "vol", "départ*", "le", "du", "au", "carte d'embarquement", "valable*", "séance", "siège", "arrivée",
                                        "vuelo", "salida*", "tarjeta de embarque", "válido*", "hasta", "asiento", "fecha", "llegada",
                                        "volo", "partenza*", "carta d'imbarco", "valido*", "biglietto", "arrivo",
                                        "voo", "partida*", "cartão de embarque", "até", "bilhete*", "assento", "chegada",
                                        "vlucht*", "vertrek*", "instapkaart*", "geldig*", "aankomst",
                                        "wylot*", "karta pokładowa", "ważny*", "ważna*", "bilet*", "przyjazd"]
    private static let dayFirst = regex(dayFirstWords)

    /// Alle Daten im Text (ohne Rolle). Jahr fehlt → Jahr der Aufnahme (liegt das Datum dann > 60 Tage davor, das Folgejahr).
    static func dates(in text: String, captured: Date, calendar: Calendar) -> [Date] {
        read(text, captured: captured, calendar: calendar).dates.map(\.date)
    }

    private static func hit(_ re: NSRegularExpression, _ s: String) -> Bool {
        re.firstMatch(in: s, range: NSRange(location: 0, length: (s as NSString).length)) != nil
    }

    static func read(_ text: String, captured: Date, calendar: Calendar) -> Reading {
        let low = normalized(text)
        let ns = low as NSString
        let whole = NSRange(location: 0, length: ns.length)
        let capYear = calendar.component(.year, from: captured)
        let isEnglish = hit(english, low), isDayFirst = hit(dayFirst, low)
        var result = Reading()
        var covered: [NSRange] = []

        func int(_ m: NSTextCheckingResult, _ i: Int) -> Int? {
            m.range(at: i).location == NSNotFound ? nil : Int(ns.substring(with: m.range(at: i)))
        }
        func day(_ d: Int, _ mo: Int, _ year: Int) -> Date? {
            guard (1...31).contains(d), (1...12).contains(mo), (2000...2100).contains(year),
                  let date = calendar.date(from: DateComponents(year: year, month: mo, day: d)),
                  calendar.component(.month, from: date) == mo else { return nil } // 31.2. gibt es nicht
            return date
        }
        func before(_ range: NSRange) -> String {
            let from = max(0, range.location - 16)
            return ns.substring(with: NSRange(location: from, length: range.location - from))
        }
        func after(_ range: NSRange) -> String {
            let end = range.location + range.length
            return ns.substring(with: NSRange(location: end, length: min(12, ns.length - end)))
        }
        /// Preis, Prozent oder Versionsnummer in derselben Zeile → kein Datum.
        func isNumberNotDate(_ range: NSRange) -> Bool {
            hit(amountBefore, before(range)) || hit(versionBefore, before(range)) || hit(amountAfter, after(range))
        }
        /// `y` nil = kein Jahr angegeben. `fullYear` = vierstellig, dann kann es kein Preis sein.
        func add(_ m: NSTextCheckingResult, _ d: Int, _ mo: Int, _ y: Int?, fullYear: Bool = false, certain: Bool = true) {
            covered.append(m.range)
            if !fullYear, isNumberNotDate(m.range) { result.doubt = true; return }
            // „Rückfahrt 25.10.2026“, darunter „€ 59,80“: Datum zählt, aber nichts wird als sicher behauptet.
            if hit(amountNear, after(m.range)) || hit(amountAbove, before(m.range)) { result.doubt = true }
            var sure = certain
            var date: Date
            var latest: Date
            if var year = y {
                if year < 100 { year += 2000 }
                guard let exact = day(d, mo, year) else { result.doubt = true; return }
                date = exact
                latest = exact
            } else {
                guard let guess = day(d, mo, capYear) else { result.doubt = true; return }
                date = guess
                latest = guess
                if let limit = calendar.date(byAdding: .day, value: -60, to: captured), date < limit {
                    date = day(d, mo, capYear + 1) ?? date
                    latest = date
                } else if date < calendar.startOfDay(for: captured) {
                    // „5.11.“ auf einem Bild vom 20.12.: vorbei oder nächstes Jahr? Nicht sicher.
                    sure = false
                    latest = day(d, mo, capYear + 1) ?? date
                }
                // „25 Oct 27“: Ist die Zahl dahinter das Jahr, gilt der spätere Tag.
                let rest = after(m.range)
                if let short = shortYear.firstMatch(in: rest, range: NSRange(location: 0, length: (rest as NSString).length)),
                   let yy = Int((rest as NSString).substring(with: short.range(at: 1))), let other = day(d, mo, 2000 + yy) {
                    sure = false
                    date = max(date, other)
                    latest = max(latest, other)
                }
            }
            result.dates.append(FoundDate(date: date, role: role(ns, m.range), certain: sure, latest: latest, range: m.range))
        }
        /// Zahlen-Datum a/b/Jahr. Nur wenn die Sprache eindeutig den Tag zuerst nennt, ist es sicher.
        func numeric(_ m: NSTextCheckingResult, _ a: Int, _ b: Int, _ y: Int, dots: Bool) {
            let full = y >= 1000
            if a > 12 || a == b { add(m, a, b, y, fullYear: full); return }
            if b > 12 { add(m, b, a, y, fullYear: full); return }
            let clear = dots ? (!isEnglish || isDayFirst) : (isDayFirst && !isEnglish)
            if clear {
                add(m, a, b, y, fullYear: full)
            } else {
                // 12/10/2026: 12. Oktober oder 10. Dezember. Es zählt der spätere Tag, nie als sicher.
                add(m, min(a, b), max(a, b), y, fullYear: full, certain: false)
            }
        }

        for m in iso.matches(in: low, range: whole) {
            if let y = int(m, 1), let mo = int(m, 2), let d = int(m, 3) { add(m, d, mo, y, fullYear: true) }
        }
        for m in dotYear.matches(in: low, range: whole) {
            if let a = int(m, 1), let b = int(m, 2), let y = int(m, 3) ?? int(m, 4) { numeric(m, a, b, y, dots: true) }
        }
        for m in dotShort.matches(in: low, range: whole) {
            if let d = int(m, 1), let mo = int(m, 2) { add(m, d, mo, nil) }
        }
        for m in slash.matches(in: low, range: whole) {
            if let a = int(m, 1), let b = int(m, 2), let y = int(m, 3) { numeric(m, a, b, y, dots: false) }
        }
        for m in dash.matches(in: low, range: whole) {
            if let a = int(m, 1), let b = int(m, 2), let y = int(m, 3) { numeric(m, a, b, y, dots: false) }
        }
        func named(_ m: NSTextCheckingResult, dayAt: Int, nameAt: Int, yearAt: Int, needsYear: Bool) {
            let name = ns.substring(with: m.range(at: nameAt))
            guard let d = int(m, dayAt), let mo = months[name] else { return }
            let y = int(m, yearAt)
            if y == nil && needsYear && needYear.contains(name) { result.doubt = true; return }
            add(m, d, mo, y, fullYear: (y ?? 0) >= 1000)
        }
        for m in dayMonth.matches(in: low, range: whole) { named(m, dayAt: 1, nameAt: 2, yearAt: 3, needsYear: true) }
        for m in monthDay.matches(in: low, range: whole) where !covered.contains(where: { NSIntersectionRange($0, m.range).length > 0 }) {
            named(m, dayAt: 2, nameAt: 1, yearAt: 3, needsYear: true)
            // „Oct 18–20, 2026“: Es zählt der letzte Tag.
            let end = m.range.location + m.range.length
            let rest = ns.substring(from: end)
            if let r = rangeEnd.firstMatch(in: rest, range: NSRange(location: 0, length: (rest as NSString).length)),
               let last = Int((rest as NSString).substring(with: r.range(at: 1))), let mo = months[ns.substring(with: m.range(at: 1))],
               let date = day(last, mo, r.range(at: 2).location == NSNotFound ? capYear : Int((rest as NSString).substring(with: r.range(at: 2))) ?? capYear) {
                result.dates.append(FoundDate(date: date, role: role(ns, m.range), certain: false, latest: date, range: m.range))
                result.doubt = true
            }
        }
        for m in compact.matches(in: low, range: whole) { named(m, dayAt: 1, nameAt: 2, yearAt: 3, needsYear: false) }

        if !result.doubt { result.doubt = hasLeftovers(low, covered: covered, last: result.dates.map(\.date).max(), calendar: calendar) }
        return result
    }

    /// Gibt es im Text noch etwas, das ein weiteres Datum sein kann („25/10“, „12/2026“, „25. října 2027“, „Saison 2026/27“)?
    private static func hasLeftovers(_ low: String, covered: [NSRange], last: Date?, calendar: Calendar) -> Bool {
        let ns = low as NSString
        let whole = NSRange(location: 0, length: ns.length)
        func free(_ range: NSRange) -> Bool { !covered.contains { NSIntersectionRange($0, range).length > 0 } }
        for re in [leftoverLong, leftoverMonthYear, leftoverName] where re.matches(in: low, range: whole).contains(where: { free($0.range) }) {
            return true
        }
        for m in leftoverShort.matches(in: low, range: whole) where free(m.range) {
            guard let a = Int(ns.substring(with: m.range(at: 1))), let b = Int(ns.substring(with: m.range(at: 2))), a > 0, b > 0 else { continue }
            guard (a <= 31 && b <= 12) || (a <= 12 && b <= 31) else { continue }
            let from = max(0, m.range.location - 16), end = m.range.location + m.range.length
            let price = hit(amountAbove, ns.substring(with: NSRange(location: from, length: m.range.location - from)))
                || hit(amountNear, ns.substring(with: NSRange(location: end, length: min(12, ns.length - end))))
            if !price { return true }
        }
        let lastYear = last.map { calendar.component(.year, from: $0) } ?? 0
        for m in anyYear.matches(in: low, range: whole) where free(m.range) {
            if m.range(at: 2).location != NSNotFound { return true }
            if let y = Int(ns.substring(with: m.range(at: 1))), y > lastYear { return true }
        }
        for m in anyWord.matches(in: low, range: whole) where free(m.range) {
            let word = ns.substring(with: m.range)
            if months[word] != nil && !needYear.contains(word) { return true }
        }
        return false
    }

    // MARK: Rolle eines Datums

    private static let validUntilWords = ["gültig bis", "valid until", "valid through", "valid thru", "expires*", "expiry*", "expiration*",
                                          "ablauf*", "läuft ab", "valable jusqu*", "expire le", "válido hasta", "caduca*", "valido fino*",
                                          "scade*", "scadenza", "válido até", "expira*", "geldig tot*", "verloopt*", "ważny do",
                                          "ważna do", "ważne do", "einlösbar bis", "einzulösen bis",
                                          "lagerfrist*", "abholfrist*", "pick up by"]
    private static let rolePatterns: [(role: DateRole, regex: NSRegularExpression)] = [
        (.validUntil, regex(validUntilWords)),
        (.event, regex([
            "flug*", "abflug*", "flight*", "departure*", "departs", "depart", "boarding*", "bordkarte*", "vol", "départ*", "embarquement",
            "vuelo", "salida*", "volo", "partenza*", "partida*", "vlucht", "vertrek*", "wylot*", "odlot*", "instapkaart*",
            "abfahrt*", "ankunft*", "arrival*", "arrives", "zugbindung*", "hinfahrt*", "rückfahrt*",
            "einlass*", "beginn*", "doors*", "starts", "admission", "konzert*", "concert*", "vorstellung*", "veranstaltung*", "eintrittskarte*",
            "event*", "show", "spieltag", "aufführung*", "kino", "cinema", "theater*", "museum*", "séance", "función", "spettacolo", "koncert*",
            "anreise*", "abreise*", "check-in", "check-out", "aufenthalt*", "tisch", "table for", "reservierung für", "reservierung am",
            "arrivée", "llegada", "arrivo", "chegada", "aankomst", "przyjazd", "wyjazd", "termin", "appointment",
        ])),
        (.pickup, regex(["abhol*", "pickup*", "ready for pick*", "retrait*", "recog*", "ritiro*", "levantamento*",
                         "afhalen*", "afhaal*", "odbior*", "odbiór*"])),
        (.purchase, regex(["gekauft*", "kaufdatum", "kauf vom", "bestellt*", "bestelldatum*", "bestellung vom", "buchungsdatum", "gebucht*",
                           "buchung vom", "rechnung*", "ausgestellt*", "ausstellungsdatum", "erstellt*", "vorverkauf*", "verkauf*",
                           "geburtsdatum", "geboren", "gesendet*", "bezahlt*", "zahlung*",
                           "purchase*", "ordered*", "order date", "order placed", "booked*", "booking date", "issued*", "issue date", "invoice*",
                           "paid*", "date of birth", "birth*", "sent",
                           "acheté*", "date d'achat", "commandé*", "date de commande", "émis*", "facture*", "né le",
                           "comprado*", "fecha de compra", "fecha de pedido", "emitido*", "factura*", "nacimiento",
                           "acquistato*", "data acquisto", "data di acquisto", "data ordine", "emesso*", "fattura*", "nascita",
                           "data de compra", "data da compra", "fatura*", "nascimento",
                           "gekocht*", "besteld*", "aankoopdatum", "besteldatum", "factuur*", "geboortedatum",
                           "kupiono*", "data zakupu", "zamówiono*", "data zamówienia", "faktura*", "wystawiono*", "urodzenia"])),
        (.plain, regex(["gültig ab", "valid from", "valable à partir*", "valable du", "válido desde", "valido dal", "geldig vanaf",
                        "ważny od", "stand", "stand:", "aktualisiert*", "updated*", "seit", "since"])),
    ]
    /// „bis 31.1.2026“ direkt vor dem Datum.
    private static let untilBefore = compile(#"(?<!\p{L})(?:bis|bis zum|until|till|through|jusqu'au|hasta|hasta el|fino al|até|até a|tot|tot en met|do dnia)\s*:?\s*$"#)
    private static let validText = regex(validUntilWords)

    /// Das nächstgelegene Wort davor (höchstens 60 Zeichen, auch über Zeilen hinweg) entscheidet, notfalls das direkt danach.
    private static func role(_ ns: NSString, _ range: NSRange) -> DateRole {
        let from = max(0, range.location - 60)
        let before = ns.substring(with: NSRange(location: from, length: range.location - from))
        let b = before as NSString
        let bWhole = NSRange(location: 0, length: b.length)
        let end = range.location + range.length
        let after = ns.substring(with: NSRange(location: end, length: min(24, ns.length - end)))
            .components(separatedBy: "\n").first ?? ""
        let aWhole = NSRange(location: 0, length: (after as NSString).length)

        var best: (role: DateRole, distance: Int) = (.plain, Int.max)
        for (role, re) in rolePatterns {
            if let last = re.matches(in: before, range: bWhole).last {
                let distance = b.length - (last.range.location + last.range.length)
                if distance < best.distance { best = (role, distance) }
            }
        }
        if best.distance == Int.max {
            for (role, re) in rolePatterns {
                if let first = re.firstMatch(in: after, range: aWhole), first.range.location < best.distance {
                    best = (role, first.range.location)
                }
            }
        }
        if best.role != .purchase, untilBefore.firstMatch(in: before, range: bWhole) != nil {
            return .validUntil
        }
        return best.role
    }

    // MARK: Spätester genannter Tag

    private static let looseYear = compile(#"(?<!\d)\d{1,4}[^\S\n]?[./-][^\S\n]?\d{1,2}[^\S\n]?[./-][^\S\n]?(\d{2})(?!\d)"#)

    /// „12/27“, „12-27“, „12.27“, „09 / ’28“: Monat mit zweistelligem Jahr (Nachprüfung 27.12.2026, N3).
    private static let shortMonthYear = compile(#"(?<!\d)(?<!\d[.:/,-])(0?[1-9]|1[0-2])[^\S\n]?([./-])[^\S\n]?['‘´`]?(\d{2})(?![\d:]|[^\S\n]?[./,-]\d)"#)
    /// „Dez 27“, „Dezember ’27“, „déc. 27“; nicht „Nov 27, 2025“ und nicht „Oktober 14:30“.
    /// Auch „dezembro de 27“ und „diciembre del 27“ (F3).
    private static let nameShortYear = compile(#"(?<!\p{L})(\p{L}{3,})\.?[^\S\n]*(?:del?[^\S\n]+)?[/-]?[^\S\n]*['‘´`]?(\d{2})(?![\d:]|[.,]\d|(?:st|nd|rd|th)(?!\p{L})|,?\s+(?:de\s+)?(?:19|20)\d{2}(?!\d))"#)
    /// „Saison 26/27“
    private static let shortSeason = compile(#"(?<!\d)(?<!\d[.:/,-])(\d{2})/(\d{2})(?![\d:]|[./,-]\d)"#)
    /// „Sommer ’27“
    private static let apostropheYear = compile(#"(?<![\p{L}\d])['‘´`](\d{2})(?![\d'‘´`])"#)
    /// „01/25-12/27“: Es zählt der zweite Monat (F3).
    private static let monthRange = compile(#"(?<!\d)(?:0?[1-9]|1[0-2])[./]\d{2}[^\S\n]?[-–—][^\S\n]?(0?[1-9]|1[0-2])[./](\d{2})(?!\d)"#)
    /// „EXP 12 27“: Monat und Jahr nur mit Leerraum getrennt, darum nur hinter einem Wort für die Gültigkeit (F3).
    private static let spacedMonthYear = compile(#"(?<!\p{L})(?:exp\p{L}*|mhd|best before|thru|until|gültig bis|bis|hasta|até|fino al|jusqu'au|tot|do)\.?[^\S\n]*:?\s*(0?[1-9]|1[0-2])[^\S\n]+(\d{2})(?![\d:]|[.,/-]\d|[^\S\n]*(?:uhr|h|am|pm|€|\$|£|%)(?!\p{L}))"#)
    /// „Ende 27“, „Q3 27“, „KW 45/27“ (F3): Es zählt das Jahresende.
    private static let partOfYear = compile(#"(?<!\p{L})(?:(?:jahres)?ende|end(?: of)?|fin(?:ales)?|fine|final|fim|eind(?:e)?|koniec|końc(?:a|u|em)|q[1-4]|[1-4]\.?[^\S\n]?quartal|(?:kw|cw|wk|week|woche|sem\p{L}*|settimana|tydz\p{L}*)\.?[^\S\n]*\d{1,2})[^\S\n]*(?:del?[^\S\n]+)?[/.-]?[^\S\n]*['‘´`]?(\d{2})(?![\d:]|[.,/-]\d)"#)
    /// „Mitte 27“, „Herbst 27“, „Vignette 27“ (S3): Nach diesen Wörtern steht oft auch eine andere Zahl. Darum zählt sie nur ohne Einheit
    /// („Winter 35 €“, „Sommer 30 Grad“) und höchstens zehn Jahre voraus. „Mi“ ist Mittwoch, „été“ nach „a“ kein Sommer, „lata 30“ sind Jahre (R1).
    private static let seasonWords = #"mitte|anfang|frühling|frühjahr|sommer|herbst|winter|vignette|mid|early|late|spring|summer|autumn|fall|"#
        + #"début|mi(?=-\d{2}(?!\.))|printemps|(?<!(?:a|ai|as|ont|avait|avez|avons)\s)été|automne|hiver|"#
        + #"mediados|principios|primavera|verano|otoño|invierno|metà|inizio|estate|autunno|inverno|meados|início|verão|outono|begin|lente|zomer|herfst|"#
        + #"połow[aęyąo]|połowie|począt(?:ek|ku|kiem)|wiosn[aęyąo]|wiośnie|lato|latem|(?:do|końca|koniec|połowy|początku)\s+lata|jesie(?:ń|ni|nią)|zim[aęyąo]|zimie"#
    private static let unitAfter = #"[^\S\n]*(?:[€$£%°](?!\d)|(?:euros?|eur|usd|gbp|chf|pln|zł|grad|degrees?|degrés?|grados?|gradi|graus?|graden|stopni\p{L}*|"#
        + #"minut\p{L}*|min|mins|sekund\p{L}*|sek|sec|stunden?|std|hours?|heures?|horas?|ore|uur|uhr|gramm?|gram\p{L}*|kg|ml|cl|cm|mm|km|g|l|m)(?!\p{L}))"#
    private static let season = compile(#"(?<!\p{L})(?:"# + seasonWords + #")[^\S\n]*(?:del?[^\S\n]+)?[/.-]?[^\S\n]*['‘´`]?(\d{2})(?![\p{L}\d:]|[.,/-]\d|"# + unitAfter + ")")
    /// „24 Monate Garantie“, „3 Jahre gültig“ (F3): Der Beginn kann im Bild fehlen, darum lässt sich das Ende nicht ausrechnen.
    private static let promise = regex(["garantie*", "gewährleistung*", "warranty", "guarantee*", "garantía", "garantia", "garanzia", "gwarancj*",
                                        "gültig*", "einlösbar*", "valid*", "valable*", "válid*", "geldig*", "ważn*",
                                        "läuft", "expires*", "expire dans", "caduca*", "scade*", "expira*", "verloopt*", "wygasa*"])
    private static let duration = compile(#"(?<![\p{L}\d])(?<!(?:seit|since|depuis|hace|sinds)\s)(?:\d{1,3}|eine?[nmrs]?|zwei|drei|vier|fünf|zehn|one|two|three|four|five|ten|une?|deux|trois|quatre|cinq|dix|una?o?|dos|tres|cuatro|cinco|diez|due|tre|quattro|cinque|dieci|uma?|dois|três|quatro|dez|[eé][eé]n|twee|drie|vijf|tien|jeden|dwa|trzy|pięć)[^\S\n-]*-?[^\S\n]*(?:monat\p{L}*|jahr\p{L}*|mon\.|j\.|months?|years?|mths?\.?|yrs?\.?|mois|ans?|années?|mes(?:es)?|años?|mes[ei]|ann[oi]|mês|anos?|maand(?:en)?|jaar|jaren|miesi\p{L}+|rok|roku|lata?)(?!\p{L})"#)
    /// „24 Mon Garantie“, „Garantie: 24 Mon“; sonst ist „Mon“ ohne Punkt auch der englische Montag („valid Sun 18 Mon 19“, R1).
    private static let shortMonths = compile(#"(?<!\p{L})(?:garantie|gewährleistung)\p{L}*[^\S\n]*:?[^\S\n]*\d{1,3}[^\S\n]*mon(?!\p{L})|(?<!\d)\d{1,3}[^\S\n]*mon[^\S\n]+(?:garantie|gewährleistung)"#)
    /// „09.35 Uhr“, „9.35 am“
    private static let clockAfter = compile(#"^[^\S\n]*(?:uhr|h|am|pm|uur)(?!\p{L})"#)
    private static let untilAnywhere = compile(#"(?<!\p{L})(?:bis|until|till|through|thru|exp|jusqu'au|hasta|fino al|até|tot|do)(?!\p{L})"#)

    /// Der späteste Tag, der irgendwie im Bild steht, egal wozu. Auch „12/2027“, „bis 2028“ oder „Saison 2026/27“ (dann das Jahresende).
    /// Liegt er in der Zukunft, darf der Screenshot nicht unter „Alte Screenshots“ stehen, auch wenn die App ihn sonst nicht einordnen
    /// kann („Garantie bis 12.03.2028“, „Arzttermin 12.03.2027“).
    static func furthestDay(in text: String, captured: Date, calendar: Calendar = TextLanguage.calendar) -> Date? {
        let low = normalized(text)
        let ns = low as NSString
        let whole = NSRange(location: 0, length: ns.length)
        let reading = read(text, captured: captured, calendar: calendar)
        var days = reading.dates.map(\.latest)
        func free(_ range: NSRange) -> Bool { !reading.dates.contains { NSIntersectionRange($0.range, range).length > 0 } }
        // Weiter als 30 Jahre voraus ist es kein Datum, sondern eine Zahl.
        let limit = calendar.component(.year, from: captured) + 30
        func add(year: Int) {
            guard year <= limit, let end = calendar.date(from: DateComponents(year: year, month: 12, day: 31)) else { return }
            days.append(end)
        }
        for m in anyYear.matches(in: low, range: whole) where free(m.range) {
            let year = Int(ns.substring(with: m.range(at: 1))) ?? 0
            add(year: m.range(at: 2).location == NSNotFound ? year : year + 1)
        }
        for m in looseYear.matches(in: low, range: whole) where free(m.range) { add(year: 2000 + (Int(ns.substring(with: m.range(at: 1))) ?? 0)) }
        // Zweistelliges Jahr: Es zählt das Monatsende, wenn es nach der Aufnahme liegt. Im Zweifel wird nichts vorgeschlagen; „Seite 12/27“
        // bleibt darum auch stehen.
        func add(month: Int, year: Int) {
            guard year <= limit, let start = calendar.date(from: DateComponents(year: year, month: month, day: 1)),
                  let next = calendar.date(byAdding: .month, value: 1, to: start),
                  let end = calendar.date(byAdding: .day, value: -1, to: next), end > captured else { return }
            days.append(end)
        }
        func number(_ m: NSTextCheckingResult, _ i: Int) -> Int { Int(ns.substring(with: m.range(at: i))) ?? 0 }
        let promises = hit(validText, low) || hit(untilAnywhere, low)
        for m in shortMonthYear.matches(in: low, range: whole) where free(m.range) {
            if ns.substring(with: m.range(at: 2)) == "." {
                // Mit Punkt kann es auch eine Uhrzeit, ein Preis oder eine Version sein.
                let from = max(0, m.range.location - 16), end = m.range.location + m.range.length
                let before = ns.substring(with: NSRange(location: from, length: m.range.location - from))
                let after = ns.substring(with: NSRange(location: end, length: min(12, ns.length - end)))
                if hit(clockAfter, after) || hit(versionBefore, before) { continue }
                if !promises, hit(amountBefore, before) || hit(amountAfter, after) { continue }
            }
            add(month: number(m, 1), year: 2000 + number(m, 3))
        }
        // Auch wenn schon ein Tag daraus gelesen wurde: „Dez 27“ kann der 27. Dezember oder der Dezember 2027 sein.
        for m in nameShortYear.matches(in: low, range: whole) {
            if let month = months[ns.substring(with: m.range(at: 1))] { add(month: month, year: 2000 + number(m, 2)) }
        }
        for m in shortSeason.matches(in: low, range: whole) where free(m.range) && number(m, 2) == number(m, 1) + 1 && number(m, 1) >= 20 {
            add(year: 2000 + number(m, 2))
        }
        for m in apostropheYear.matches(in: low, range: whole) { add(year: 2000 + number(m, 1)) }
        for m in monthRange.matches(in: low, range: whole) { add(month: number(m, 1), year: 2000 + number(m, 2)) }
        for m in spacedMonthYear.matches(in: low, range: whole) where free(m.range) { add(month: number(m, 1), year: 2000 + number(m, 2)) }
        for m in partOfYear.matches(in: low, range: whole) { add(year: 2000 + number(m, 1)) }
        // Nach „Sommer“ oder „Anfang“ höchstens zehn Jahre voraus.
        for m in season.matches(in: low, range: whole) where 2000 + number(m, 1) <= limit - 20 { add(year: 2000 + number(m, 1)) }
        // Garantie oder Gültigkeit über Monate oder Jahre: nie vorschlagen, auch wenn der genannte Tag (Kauf, Ausgabe) vorbei ist.
        if (hit(promise, low) && hit(duration, low)) || hit(shortMonths, low) { add(year: limit) }
        return days.max()
    }

    // MARK: Entscheidung

    /// nil = kein Vorschlag (kein bekannter Typ und kein „gültig bis“).
    static func evaluate(text: String, captured: Date, calendar: Calendar = TextLanguage.calendar) -> ExpiryFinding? {
        let kind = classify(text)
        let low = normalized(text)
        let reading = read(text, captured: captured, calendar: calendar)
        // Kauf-, Bestell- und Rechnungsdaten sagen nichts darüber, wann etwas abläuft.
        let usable = reading.dates.filter { $0.role != .purchase }

        func after(_ days: Int, _ date: Date) -> Date { calendar.date(byAdding: .day, value: days, to: date) ?? date }

        if kind == .other {
            guard hit(validText, low), let last = usable.map(\.date).max() else { return nil }
            return ExpiryFinding(kind: .other, expiresOn: last, dateFromText: true, confidence: 0.6, readDate: last)
        }
        if kind == .oneTimeCode {
            return ExpiryFinding(kind: kind, expiresOn: after(1, captured), dateFromText: false, confidence: 0.9)
        }
        if let last = usable.map(\.date).max() {
            let sure = SureRule.isSure(kind: kind, text: text, reading: reading, captured: captured, calendar: calendar)
            // Abholcodes: ein paar Tage Puffer nach dem genannten Datum
            return ExpiryFinding(kind: kind, expiresOn: after(kind == .parcelCode ? 7 : 0, last), dateFromText: true,
                                 confidence: sure ? 0.9 : 0.6, readDate: last)
        }
        // Faustregel ohne Datum: so lange gilt so etwas meist
        let days: [ScreenshotKind: Int] = [.boardingPass: 3, .parcelCode: 14, .ticket: 120, .voucher: 365, .reservation: 60]
        return ExpiryFinding(kind: kind, expiresOn: after(days[kind] ?? 90, captured), dateFromText: false, confidence: 0.55)
    }
}
