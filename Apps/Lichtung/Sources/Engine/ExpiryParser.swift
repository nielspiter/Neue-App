import Foundation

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

    /// Nur „sicher“, wenn das Datum bei einem Veranstaltungs- oder „gültig bis“-Wort steht. Nur das wird vorausgewählt.
    var isSure: Bool { dateFromText && confidence >= ExpiryParser.sureConfidence }

    func isExpired(now: Date, calendar: Calendar = .current) -> Bool {
        calendar.startOfDay(for: now) > calendar.startOfDay(for: expiresOn)
    }
}

/// Liest aus dem Text eines Screenshots Art und Datum und entscheidet, ob er abgelaufen ist.
/// Reine Logik ohne Vision, damit sie getestet werden kann. Sprachen: DE, EN, FR, ES, IT, PT, NL, PL.
///
/// Grundsatz (Prüfung 22.12.2026, Lichtung-P1): Lieber „vermutlich“ als falsch „sicher“. Preise, Versionen und
/// Kaufdaten sind kein Ablaufdatum; mehrdeutige Angaben zählen mit dem späteren Tag und nie als sicher.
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
        (.ticket, ["*ticket*", "eintrittskarte*", "einlass", "konzert*", "admission", "billet", "billets", "entradas",
                   "tu entrada", "biglietto", "biglietti", "bilhete*", "toegangsbewijs", "bilet*", "fahrkarte*", "zugbindung",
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
    private static let amountBefore = compile(currency + #"\s*$|(?:preis|price|prix|precio|prezzo|preço|prijs|cena|summe|total|totale|gesamt|betrag|kostet|amount)\s*:?\s*$"#)
    private static let amountAfter = compile(#"^\s*(?:"# + currency + #"(?!\p{L})|%|,-|kg|km|mb|gb)"#)
    private static let versionBefore = compile(#"(?<!\p{L})(?:ios|ipados|macos|watchos|android|version|vers\.|ver\.|v|update|build|kapitel|abschnitt|§)\s*$"#)

    private static let iso = compile(#"(?<!\d)(20\d{2})-(\d{1,2})-(\d{1,2})(?!\d)"#)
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

    private static let english = regex(["the", "your", "valid", "departure", "departs", "flight", "seat", "date", "time", "order", "admission", "boarding pass", "expires"])

    /// Alle Daten im Text (ohne Rolle). Jahr fehlt → Jahr der Aufnahme (liegt das Datum dann > 60 Tage davor, das Folgejahr).
    static func dates(in text: String, captured: Date, calendar: Calendar) -> [Date] {
        found(in: text, captured: captured, calendar: calendar).map(\.date)
    }

    static func found(in text: String, captured: Date, calendar: Calendar) -> [FoundDate] {
        let low = normalized(text)
        let ns = low as NSString
        let whole = NSRange(location: 0, length: ns.length)
        let capYear = calendar.component(.year, from: captured)
        let isEnglish = english.firstMatch(in: low, range: whole) != nil
        var result: [FoundDate] = []

        func int(_ m: NSTextCheckingResult, _ i: Int) -> Int? {
            m.range(at: i).location == NSNotFound ? nil : Int(ns.substring(with: m.range(at: i)))
        }
        func day(_ d: Int, _ mo: Int, _ year: Int) -> Date? {
            guard (1...31).contains(d), (1...12).contains(mo), (2000...2100).contains(year),
                  let date = calendar.date(from: DateComponents(year: year, month: mo, day: d)),
                  calendar.component(.month, from: date) == mo else { return nil } // 31.2. gibt es nicht
            return date
        }
        /// Preis, Prozent oder Versionsnummer davor oder danach → kein Datum.
        func isNumberNotDate(_ range: NSRange) -> Bool {
            let from = max(0, range.location - 16)
            let before = ns.substring(with: NSRange(location: from, length: range.location - from))
            let end = range.location + range.length
            let after = ns.substring(with: NSRange(location: end, length: min(8, ns.length - end)))
            func hit(_ re: NSRegularExpression, _ s: String) -> Bool {
                re.firstMatch(in: s, range: NSRange(location: 0, length: (s as NSString).length)) != nil
            }
            return hit(amountBefore, before) || hit(versionBefore, before) || hit(amountAfter, after)
        }
        func add(_ m: NSTextCheckingResult, _ d: Int, _ mo: Int, _ y: Int?, certain: Bool = true) {
            guard !isNumberNotDate(m.range) else { return }
            var sure = certain
            var date: Date
            if var year = y {
                if year < 100 { year += 2000 }
                guard let exact = day(d, mo, year) else { return }
                date = exact
            } else {
                guard let guess = day(d, mo, capYear) else { return }
                date = guess
                if let limit = calendar.date(byAdding: .day, value: -60, to: captured), date < limit {
                    date = day(d, mo, capYear + 1) ?? date
                } else if date < calendar.startOfDay(for: captured) {
                    // „5.11.“ auf einem Bild vom 20.12.: vorbei oder nächstes Jahr? Nicht sicher.
                    sure = false
                }
            }
            result.append(FoundDate(date: date, role: role(ns, m.range), certain: sure))
        }

        for m in iso.matches(in: low, range: whole) {
            if let y = int(m, 1), let mo = int(m, 2), let d = int(m, 3) { add(m, d, mo, y) }
        }
        for m in dotYear.matches(in: low, range: whole) {
            if let d = int(m, 1), let mo = int(m, 2), let y = int(m, 3) ?? int(m, 4) { add(m, d, mo, y) }
        }
        for m in dotShort.matches(in: low, range: whole) {
            if let d = int(m, 1), let mo = int(m, 2) { add(m, d, mo, nil) }
        }
        for m in slash.matches(in: low, range: whole) {
            guard let a = int(m, 1), let b = int(m, 2), let y = int(m, 3) else { continue }
            if a > 12 { add(m, a, b, y) } else if b > 12 { add(m, b, a, y) }
            else if a == b || !isEnglish { add(m, a, b, y) }
            else {
                // 12/10/2026 auf Englisch: 12. Oktober oder 10. Dezember. Es zählt der spätere Tag, nie als sicher.
                add(m, min(a, b), max(a, b), y, certain: false)
            }
        }
        for m in dash.matches(in: low, range: whole) {
            if let d = int(m, 1), let mo = int(m, 2), let y = int(m, 3) { add(m, d, mo, y) }
        }
        for m in dayMonth.matches(in: low, range: whole) {
            let name = ns.substring(with: m.range(at: 2))
            guard let d = int(m, 1), let mo = months[name] else { continue }
            let y = int(m, 3)
            if y == nil && needYear.contains(name) { continue }
            add(m, d, mo, y)
        }
        for m in monthDay.matches(in: low, range: whole) {
            let name = ns.substring(with: m.range(at: 1))
            guard let mo = months[name], let d = int(m, 2) else { continue }
            let y = int(m, 3)
            if y == nil && needYear.contains(name) { continue }
            add(m, d, mo, y)
        }
        return result
    }

    // MARK: Rolle eines Datums

    private static let validUntilWords = ["gültig bis", "valid until", "valid through", "valid thru", "expires*", "expiry*", "expiration*",
                                          "ablauf*", "läuft ab", "valable jusqu*", "expire le", "válido hasta", "caduca*", "valido fino*",
                                          "scade*", "scadenza", "válido até", "expira*", "geldig tot*", "verloopt*", "ważny do",
                                          "ważna do", "ważne do", "einlösbar bis", "einzulösen bis"]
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
        (.pickup, regex(["abhol*", "lagerfrist*", "pick up by", "pickup*", "ready for pick*", "retrait*", "recog*", "ritiro*", "levantamento*",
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

    /// Das nächstgelegene Wort in dieser und der vorigen Zeile (höchstens 60 Zeichen) entscheidet, notfalls das direkt danach.
    private static func role(_ ns: NSString, _ range: NSRange) -> DateRole {
        let from = max(0, range.location - 60)
        var before = ns.substring(with: NSRange(location: from, length: range.location - from))
        let lines = before.components(separatedBy: "\n")
        if lines.count > 2 { before = lines.suffix(2).joined(separator: "\n") }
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
            return best.role == .pickup ? .pickup : .validUntil
        }
        return best.role
    }

    // MARK: Entscheidung

    /// nil = kein Vorschlag (kein bekannter Typ und kein „gültig bis“).
    static func evaluate(text: String, captured: Date, calendar: Calendar = .current) -> ExpiryFinding? {
        let kind = classify(text)
        // Kauf-, Bestell- und Rechnungsdaten sagen nichts darüber, wann etwas abläuft.
        let usable = found(in: text, captured: captured, calendar: calendar).filter { $0.role != .purchase }

        func after(_ days: Int, _ date: Date) -> Date { calendar.date(byAdding: .day, value: days, to: date) ?? date }

        if kind == .other {
            let low = normalized(text)
            guard validText.firstMatch(in: low, range: NSRange(location: 0, length: (low as NSString).length)) != nil,
                  let last = usable.map(\.date).max() else { return nil }
            return ExpiryFinding(kind: .other, expiresOn: last, dateFromText: true, confidence: 0.6)
        }
        if kind == .oneTimeCode {
            return ExpiryFinding(kind: kind, expiresOn: after(1, captured), dateFromText: false, confidence: 0.9)
        }
        if let last = usable.map(\.date).max() {
            let proven: Set<DateRole>
            switch kind {
            case .voucher: proven = [.validUntil]
            case .parcelCode: proven = [.validUntil, .pickup]
            default: proven = [.validUntil, .event]
            }
            let sure = usable.contains { found in
                found.certain && proven.contains(found.role)
            } && usable.allSatisfy { $0.certain || $0.date < last }
            // Abholcodes: ein paar Tage Puffer nach dem genannten Datum
            return ExpiryFinding(kind: kind, expiresOn: after(kind == .parcelCode ? 7 : 0, last), dateFromText: true,
                                 confidence: sure ? 0.9 : 0.6)
        }
        // Faustregel ohne Datum: so lange gilt so etwas meist
        let days: [ScreenshotKind: Int] = [.boardingPass: 3, .parcelCode: 14, .ticket: 120, .voucher: 365, .reservation: 60]
        return ExpiryFinding(kind: kind, expiresOn: after(days[kind] ?? 90, captured), dateFromText: false, confidence: 0.55)
    }
}
