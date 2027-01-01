import Foundation

/// Fristen-Erkennung auf dem Gerät (SOLL.md P6, Freigabetest „Fristen nie geraten“): Eine Frist entsteht nur, wenn ein
/// Schlüsselwort („gültig bis“, „Kündigungsfrist“ …, 8 Sprachen) und ein Datum zusammengehören. Zeitspannen (Tage,
/// Wochen, Monate, Jahre) werden nur gerechnet, wenn der Bezug klar ist („6 Wochen zum …“, „2 Jahre ab …“) und das Datum
/// direkt folgt: „4 Wochen zum Monatsende. Nächste Rechnung: 01.04.2027“ nennt kein Datum für die Frist. Zwischen
/// Schlüsselwort und Datum dürfen nur bekannte Bezugs- und Füllwörter stehen (`link`); alles andere, Vergangenes und
/// Unklares ergibt keine Frist („bitte eintragen“). Jede Frist trägt die Zeile als Textstelle.
enum DeadlineFinder {
    struct Hit: Equatable {
        var kind: Deadline.Kind
        var date: Date
        var quote: String
        var page: Int
        var line: Int
        var certainty: Certainty
        /// Nur, wenn gerechnet wurde.
        var reckoning: Reckoning? = nil

        var deadline: Deadline {
            Deadline(kind: kind, date: date, quote: quote, page: page, line: line, certainty: certainty, reckoning: reckoning)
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
    /// Können auch den Beginn meinen: „Vertrag läuft ab 01.01.2027“ ist keine Frist, „läuft ab am …“ schon.
    private static let weakWords: Set<String> = ["lauft ab"]
    /// Auf Rechnungen heißt so auch der Zahltag: nie „sicher“, und mit Zahlungswörtern in der Zeile gar keine Frist.
    private static let dueWords: Set<String> = ["scadenza", "echeance", "vencimiento"]
    private static let paymentWords = words([
        "rechnung", "zahlung", "zahlbar", "fattura", "pagamento", "pagare", "facture", "paiement", "payer", "factura", "pago", "pagar",
        "invoice", "payment", "fatura"])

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
                                      next: i + 1 < lines.count ? folded[i + 1] : "", isBelowBirth: isBelowBirth(i, in: folded), now: now,
                                      calendar: calendar)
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
                                    certainty: r.sure ? .sure : .likely, reckoning: r.reckoning))
                    break
                }
            }
        }
        return hits
    }

    private static let birthWords = words(["geburt\\p{L}*", "geboren", "birth", "born", "naissance", "nacimiento", "nascita", "nascimento",
                                           "geboorte\\p{L}*", "urodzenia"])

    /// Steht direkt über dieser Beschriftung die für das Geburtsdatum, beide ohne eigenes Datum? Dann folgt darunter zuerst das Geburtsdatum.
    /// Dazwischen darf dieselbe Beschriftung in einer zweiten Sprache stehen.
    static func isBelowBirth(_ i: Int, in folded: [String]) -> Bool {
        var at = i - 1
        while at >= 0, !folded[at].contains(where: \.isNumber) {
            if birthWords?.firstMatch(in: folded[at], range: NSRange(location: 0, length: (folded[at] as NSString).length)) != nil { return true }
            guard hasKeyword(folded[at]) else { return false }
            at -= 1
        }
        return false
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
        "bis", "spatestens", "endet", "until", "ends", "by", "no later than", "latest", "jusqu", "au plus tard", "hasta", "entro", "fino", "ate",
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

    /// Das letzte Bezugswort im Text (es steht dem Datum am nächsten).
    static func lastCue(in text: String) -> Cue? { lastCueMatch(in: text)?.cue }

    private static func lastCueMatch(in text: String) -> (cue: Cue, end: Int)? {
        let range = NSRange(location: 0, length: (text as NSString).length)
        var best: (cue: Cue, end: Int)?
        for (cue, regex) in cuePatterns {
            guard let m = regex?.matches(in: text, range: range).last else { continue }
            let end = m.range.location + m.range.length
            if end > (best?.end ?? -1) { best = (cue, end) }
        }
        return best
    }

    // MARK: Bezug zwischen Schlüsselwort, Zeitspanne und Datum

    /// Was zwischen zwei Stellen steht.
    enum Link: Equatable {
        /// Nichts (nur Leerzeichen, Doppelpunkt, Klammer).
        case none
        /// Ein Bezugswort, das direkt vor dem Datum steht.
        case cue(Cue)
        /// Nur Füllwörter („ist fällig im“).
        case filler
        /// Satzende oder ein fremdes Wort („Monatsende“, „Rechnung“): Das Datum gehört nicht sicher dazu.
        case foreign
    }

    private static let fillers: Set<String> = [
        "der", "die", "das", "dem", "den", "des", "am", "im", "in", "auf", "zur", "ist", "wird", "werden", "kann", "muss", "gilt", "fallig",
        "monat", "jahr", "einschliesslich", "einschl", "inkl", "incl", "langstens", "voraussichtlich", "verlangert", "verlangerung",
        "vertrag", "vertrags", "vertrages", "laufzeit", "vertragslaufzeit", "mindestlaufzeit", "vertragsablauf", "schriftlich", "ordentlich",
        "the", "of", "on", "is", "are", "due", "at", "no", "later", "than", "inclusive", "month", "year", "be", "must", "contract", "term",
        "agreement", "extended",
        "le", "la", "les", "l", "d", "du", "de", "au", "plus", "tard", "est", "mois", "annee", "inclus", "contrat", "prolonge",
        "el", "los", "del", "en", "es", "mas", "tardar", "mes", "ano", "contrato",
        "il", "lo", "della", "dell", "di", "e", "mese", "anno", "compreso", "contratto",
        "o", "a", "os", "do", "da", "em",
        "het", "van", "op", "maand", "jaar",
        "dnia", "dniem", "w", "r", "miesiac", "rok", "umowy", "wlacznie", "to", "al"]
    /// Nur bei Garantien: Wörter, die ein Kaufdatum ankündigen.
    private static let purchaseWords: Set<String> = [
        "rechnung", "beleg", "kaufbeleg", "kassenbon", "bon", "lieferung", "lieferdatum", "ubergabe", "datum", "date", "invoice", "receipt",
        "delivery", "facture", "ticket", "livraison", "factura", "recibo", "entrega", "fecha", "fattura", "scontrino", "consegna", "data",
        "fatura", "talao", "factuur", "levering", "paragon", "faktura", "dostawy"]
    private static let cueTokens: Set<String> = Set((startWords + untilWords + endWords + directUntil)
        .flatMap { $0.split(separator: " ").map(String.init) })
    private static let abbreviations = try? NSRegularExpression(pattern: "(?<![\\p{L}])(einschl|inkl|incl|ca|voraussichtl)\\.")
    /// „bis zum“ heißt „bis“.
    private static let untilTo = try? NSRegularExpression(pattern: "(?<![\\p{L}])bis\\s+(?:spatestens\\s+)?zum(?![\\p{L}])")
    private static let sentenceBreak = try? NSRegularExpression(pattern: "[.;!?•|](?=[\\s)]|$)")

    private static func matches(_ regex: NSRegularExpression?, _ s: String) -> Bool {
        regex?.firstMatch(in: s, range: NSRange(location: 0, length: (s as NSString).length)) != nil
    }

    /// Endet zwischen den beiden Stellen ein Satz?
    static func hasBreak(_ s: String) -> Bool { matches(sentenceBreak, s) }

    private static func tokens(_ s: String) -> [String] {
        s.split { !$0.isLetter && !$0.isNumber }.map(String.init)
    }

    /// Nur Füllwörter (und, bei Garantien, Kaufwörter)?
    private static func onlyFillers(_ s: String, purchase: Bool = false) -> Bool {
        tokens(s).allSatisfy { fillers.contains($0) || purchase && purchaseWords.contains($0) }
    }

    /// Bezug zwischen Schlüsselwort und Datum. `strict`: jedes Wort dazwischen muss bekannt sein. Sonst (Text vor dem
    /// Datum, Schlüsselwort dahinter) zählt nur, was nach dem letzten Satzende und ab dem letzten Bezugswort steht.
    static func link(_ text: String, strict: Bool = true, purchase: Bool = false) -> Link {
        let ns = NSMutableString(string: text)
        abbreviations?.replaceMatches(in: ns, range: NSRange(location: 0, length: ns.length), withTemplate: "$1")
        untilTo?.replaceMatches(in: ns, range: NSRange(location: 0, length: ns.length), withTemplate: "bis")
        var gap = ns as String
        if tokens(gap).isEmpty { return .none }
        if hasBreak(gap) {
            guard !strict, let last = sentenceBreak?.matches(in: gap, range: NSRange(location: 0, length: ns.length)).last else { return .foreign }
            gap = (gap as NSString).substring(from: last.range.location + last.range.length)
            if tokens(gap).isEmpty { return .none }
        }
        guard let cue = lastCueMatch(in: gap) else {
            return onlyFillers(gap, purchase: purchase) && !gap.contains(",") ? .filler : .foreign
        }
        // Nach dem Bezugswort darf nichts Fremdes mehr kommen: „zum Monatsende, Rechnung 01.04.“ zählt nicht.
        let tail = (gap as NSString).substring(from: cue.end)
        guard onlyFillers(tail, purchase: purchase), !tail.contains(",") else { return .foreign }
        if strict {
            let known = tokens(gap).allSatisfy { t in
                fillers.contains(t) || cueTokens.contains(t) || t.hasSuffix("beginn") || purchase && purchaseWords.contains(t)
            }
            guard known else { return .foreign }
        }
        return .cue(cue.cue)
    }

    /// „3 Monate zum 31.12.2027“, „vor Ablauf (31.12.)“, „zum Ende der Laufzeit am …“: Nach dem Bezugswort dürfen nur
    /// Artikel und das Vertragsende stehen. Monats-, Quartals- oder Jahresende sind Ziele ohne eigenes Datum.
    private static let boundNotice = "(?:(?:(?:de|di|d'|of|im|mit)\\s*)?(?:frist|kundigungsfrist|notice|preavis|preaviso|preavviso|antelacion|anticipo|antecedencia|voraus|wypowiedzenia)\\s+)?"
    private static let boundConnector = "(?:vor|zum|before|prior\\s+to|avant|antes|prima|voor|tegen|przed)(?![\\p{L}\\p{N}])"
    private static let boundArticle = "dem|den|der|des|the|of|on|am|le|la|du|de|del|della|do|da|het|van|op|il|el|o|dniem"
    private static let boundTarget = "ablauf|ende|vertragsende|vertragsablauf|laufzeitende|laufzeit|vertragslaufzeit|mindestlaufzeit|vertrags|vertrages|end|expiry|expiration|contract|term|agreement|echeance|terme|fin|contrat|vencimiento|contrato|fine|termine|scadenza|contratto|fim|termo|einde|looptijd|koncem|uplywem|umowy"
    private static let boundSameLine = try? NSRegularExpression(pattern: [
        "^\\s*", boundNotice, boundConnector, "(?:\\s+(?:l'|dell')?(?:", boundArticle, "|", boundTarget, ")(?![\\p{L}\\p{N}]))*[\\s(:]*$"
    ].joined())
    /// Datum erst in der nächsten Zeile: Dann nur „zum ⏎ 31.12.2027“, kein Ziel davor.
    private static let boundNextLine = try? NSRegularExpression(pattern: [
        "^\\s*", boundNotice, boundConnector, "(?:\\s+(?:", boundArticle, ")(?![\\p{L}\\p{N}]))*\\s*$"
    ].joined())

    static func isBound(_ between: String, sameLine: Bool) -> Bool { matches(sameLine ? boundSameLine : boundNextLine, between) }

    // MARK: Zeitspannen

    /// Eine Zeitspanne im Text („6 Wochen“, „drei Monate“, „2 Jahre“).
    struct Span: Equatable {
        var value: Int
        var unit: Calendar.Component
        var location: Int
        var end: Int
        /// „verlängert sich um ein Jahr“: Verlängerung, keine Kündigungsfrist.
        var isRenewal: Bool

        func reckoning(base: Date, isAfter: Bool, _ calendar: Calendar) -> Reckoning {
            let part: Reckoning.Unit
            switch unit {
            case .day: part = .day
            case .weekOfYear: part = .week
            case .year: part = .year
            default: part = .month
            }
            return Reckoning(value: value, unit: part, base: DayCode.string(base, calendar: calendar), isAfter: isAfter)
        }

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
        var reckoning: Reckoning? = nil
    }

    /// Eine Zeile mit Nachbarzeilen; Stellen zählen im zusammengesetzten Text „vorige ⏎ Zeile ⏎ nächste“.
    struct Context {
        let now: Date
        let calendar: Calendar
        private let full: NSString
        private let lineRange: NSRange
        private let line: String
        private let next: String
        private let isBelowBirth: Bool

        init(prev: String, line: String, next: String, isBelowBirth: Bool = false, now: Date, calendar: Calendar) {
            self.isBelowBirth = isBelowBirth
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

        /// Text zwischen zwei Stellen ohne die Daten und Zeitspannen darin.
        private func words(_ from: Int, _ to: Int, without found: [DateScan.Found]) -> String {
            guard from < to else { return "" }
            let out = NSMutableString(string: text(from, to))
            func blank(_ start: Int, _ end: Int) {
                guard start >= from, end <= to, start < end else { return }
                let r = NSRange(location: start - from, length: end - start)
                out.replaceCharacters(in: r, with: String(repeating: " ", count: r.length))
            }
            found.forEach { blank($0.location, $0.end) }
            DeadlineFinder.spans(in: full as String).forEach { blank($0.location, $0.end) }
            return out as String
        }

        /// Ein Datum, das zum Schlüsselwort gehören könnte.
        private struct Candidate {
            var found: DateScan.Found
            var keyBefore: Bool
            /// Nächstgelegenes Schlüsselwort derselben Art.
            var key: String
            var keyRange: NSRange
            /// Text zwischen Schlüsselwort und Datum (Schlüsselwort dahinter: Text vor dem Datum), ohne Daten und Spannen.
            var gap: String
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

            func isDash(_ s: String) -> Bool {
                let t = s.trimmingCharacters(in: .whitespaces)
                return !t.isEmpty && t.allSatisfy { "-–—".contains($0) }
            }
            func make(_ list: [DateScan.Found], keyBefore: Bool) -> [Candidate] {
                var out: [Candidate] = []
                for (i, f) in list.enumerated() {
                    // Zeitraum „01.01.2027 – 01.01.2030“: Es zählt das Ende.
                    if i + 1 < list.count {
                        let between = text(f.end, list[i + 1].location)
                        if isDash(between) || DeadlineFinder.link(between) == .cue(.until) { continue }
                    }
                    let nearest = keys.last { $0.location + $0.length <= f.location } ?? firstKey
                    var from = nearest.location + nearest.length
                    if keyBefore {
                        // Ein zweites Datum hinter demselben Schlüsselwort braucht einen eigenen Bezug („… bis 31.12.2028“).
                        if i > 0, list[i - 1].location >= from {
                            let between = text(list[i - 1].end, f.location)
                            guard isDash(between) || DeadlineFinder.link(between) == .cue(.until) else { continue }
                        }
                    } else {
                        from = i > 0 ? list[i - 1].end : lineRange.location
                    }
                    out.append(Candidate(found: f, keyBefore: keyBefore, key: full.substring(with: nearest), keyRange: nearest,
                                         gap: words(from, f.location, without: list)))
                }
                return out
            }
            let after = inLine.filter { $0.location >= firstKey.location + firstKey.length }
            let before = inLine.filter { $0.location < firstKey.location }
            // Die nächste Zeile zählt nur, wenn hinter dem Schlüsselwort kein Datum steht und sie nicht selbst eine Frist beschreibt.
            // Hinter dem Datum darf dort nichts Fremdes folgen („01.07.2027 Beitragsanpassung“).
            let below = !after.isEmpty || DeadlineFinder.hasKeyword(next) ? [] : scan(next, offset: lineEnd + 1, sameLine: false)
                .filter { DeadlineFinder.onlyFillers(text($0.end, full.length)) }
            return make(after, keyBefore: true) + make(below, keyBefore: true) + Array(make(before, keyBefore: false).reversed())
        }

        private func accept(_ kind: Deadline.Kind, _ c: Candidate) -> Result? {
            // „45“ kann hier 1945 sein: lieber keine Frist als ein Geburtstag.
            if isBelowBirth, !c.found.sameLine, !hasFullYear(text(c.found.location, c.found.end)) { return nil }
            var link = DeadlineFinder.link(c.gap, strict: c.keyBefore, purchase: kind == .warrantyEnd)
            if !c.keyBefore {
                // Datum steht vor dem Schlüsselwort: Dazwischen darf nichts Fremdes stehen.
                let between = words(c.found.end, c.keyRange.location, without: [])
                let ok = !DeadlineFinder.hasBreak(between) && (kind != .cancelBy || !between.contains(","))
                    && DeadlineFinder.onlyFillers(between)
                if !ok { link = .foreign }
            }
            let clean = c.keyBefore && c.found.sameLine && c.found.hasYear && !c.found.isAmbiguous
            var result: Result?
            switch kind {
            case .cancelBy: result = cancel(c, link: link, clean: clean)
            case .warrantyEnd: result = warranty(c, link: link, clean: clean)
            default:
                if link == .foreign || link == .cue(.start) { return nil }
                if !c.found.sameLine {
                    // „6 Wochen vor Vertragsende ⏎ 01.07.2027“: Das Datum der nächsten Zeile gehört nicht sicher dazu.
                    let inLine = DeadlineFinder.spans(in: full as String).contains { $0.location >= lineRange.location && $0.location < lineEnd }
                    if link == .filler || inLine { return nil }
                }
                if link == .none && DeadlineFinder.weakWords.contains(c.key) { return nil }
                if kind == .inspection && c.found.date <= today { return nil }
                let due = DeadlineFinder.dueWords.contains(c.key)
                if due && DeadlineFinder.matches(DeadlineFinder.paymentWords, line) { return nil }
                result = Result(date: c.found.date, sure: clean && link != .filler && !due && !DeadlineFinder.weakWords.contains(c.key))
            }
            // Vergangenes ist keine Frist mehr, an die man erinnern könnte.
            guard var r = result, r.date >= today else { return nil }
            r.usesNext = !c.found.sameLine
            return r
        }

        private func hasFullYear(_ date: String) -> Bool { date.range(of: "\\d{4}", options: .regularExpression) != nil }

        /// Kündigung: nur mit klarem Bezug („3 Monate vor Ablauf …“, „6 Wochen zum …“, „kündbar bis …“).
        private func cancel(_ c: Candidate, link: Link, clean: Bool) -> Result? {
            let spans = DeadlineFinder.spans(in: full as String).filter { !$0.isRenewal }
            let bound = spans.last { span in
                guard span.end <= c.found.location,
                      DeadlineFinder.isBound(text(span.end, c.found.location), sameLine: c.found.sameLine) else { return false }
                // Kündigungswort und Zeitspanne stehen im selben Satz.
                let keyEnd = c.keyRange.location + c.keyRange.length
                let between = c.keyBefore ? text(keyEnd, span.location) : text(c.found.end, c.keyRange.location)
                return !DeadlineFinder.hasBreak(between) && !between.contains(",")
            }
            if let bound {
                var base = c.found.date
                guard var date = bound.apply(to: base, sign: -1, calendar) else { return nil }
                // Ohne Jahr im Papier: Ist die Kündigungsfrist dieses Jahr schon vorbei, gilt die nächste.
                if !c.found.hasYear, date < today,
                   let end = calendar.date(byAdding: .year, value: 1, to: c.found.date),
                   let later = bound.apply(to: end, sign: -1, calendar) {
                    date = later
                    base = end
                }
                let usesPrev = bound.location < lineRange.location
                return Result(date: date, sure: clean && !usesPrev, usesPrev: usesPrev,
                              reckoning: bound.reckoning(base: base, isAfter: false, calendar))
            }
            // Eine Spanne ohne klaren Bezug zum Datum: nicht raten.
            if spans.contains(where: { $0.location >= lineRange.location && $0.location < lineEnd }) { return nil }
            if DeadlineFinder.noticeWords.contains(c.key) {
                guard c.keyBefore, link == .cue(.until) || link == .none else { return nil }
                return Result(date: c.found.date, sure: clean)
            }
            if link == .cue(.until) { return Result(date: c.found.date, sure: clean) }
            let isDirect = link == .none || (link == .cue(.end) && DeadlineFinder.tokens(c.gap) == ["zum"])
            guard c.keyBefore, isDirect else { return nil }
            switch DeadlineFinder.lastCue(in: c.key) {
            case .until: return Result(date: c.found.date, sure: clean)
            case .end: return Result(date: c.found.date, sure: false)
            default: return nil
            }
        }

        /// Garantie: „2 Jahre ab …“ wird gerechnet, „bis …“ gilt direkt, ein reines Kaufdatum ergibt keine Frist.
        private func warranty(_ c: Candidate, link: Link, clean: Bool) -> Result? {
            guard link != .foreign else { return nil }
            let span = DeadlineFinder.spans(in: full as String)
                .first { $0.location >= lineRange.location && $0.location < lineEnd }
            let keyEnds = DeadlineFinder.lastCue(in: c.key) == .until || ["garantie endet", "warranty expires", "gwarancja do"].contains(c.key)
            let ends = link == .cue(.until) || (link == .none && keyEnds)
            if let span {
                if ends { return Result(date: c.found.date, sure: clean) }
                guard link == .cue(.start) || (link == .none || link == .filler) && c.found.date <= today,
                      let date = span.apply(to: c.found.date, sign: 1, calendar) else { return nil }
                return Result(date: date, sure: clean && link == .cue(.start),
                              reckoning: span.reckoning(base: c.found.date, isAfter: true, calendar))
            }
            if link == .cue(.start) || (!c.found.sameLine && link == .filler) { return nil }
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

    /// Dazu Kürzel, die nur neben einem zweiten Monat eindeutig sind („sie“ und „set“ sind auch gewöhnliche Wörter).
    private static let pairMonths: [String: Int] = {
        let more = ["janv": 1, "ene": 1, "gen": 1, "sty": 1, "fevr": 2, "lut": 2, "maa": 3, "kwi": 4, "mag": 5, "cze": 6, "giu": 6,
                    "mrz": 3, "juil": 7, "lug": 7, "lip": 7, "aou": 8, "sie": 8, "wrz": 9, "paz": 10, "ott": 10, "lis": 11, "gru": 12]
        return months.merging(more) { known, _ in known }
    }()
    private static let pairAlternation: String = pairMonths.keys.sorted { $0.count > $1.count }.joined(separator: "|")

    private static func regex(_ p: String) -> NSRegularExpression? { try? NSRegularExpression(pattern: p) }

    private static let numericDMY = regex("(?<!\\d)(\\d{1,2})[./-](\\d{1,2})[./-](\\d{4}|\\d{2})(?!\\d)")
    private static let iso = regex("(?<!\\d)(\\d{4})-(\\d{2})-(\\d{2})(?!\\d)")
    /// Tag mit oder ohne Endung: „1er“, „1st“, „1°“, „1.º“, „1o“, „1e“, „1.“. Nach dem Punkt darf das Leerzeichen fehlen („1.März“).
    private static let dayPart = "(?<!\\d)(\\d{1,2})(?:\\.\\s*|(?:\\s?(?:er|st|nd|rd|th)|(?:ste|de|ro|e|o)|\\.?\\s?[°º]|\\.o)?\\s+)(?:(?:de|of)\\s+)?"
    /// Zwischen Monat und Jahr: „March 2039“, „marzo del 2039“, „March, 2039“. Nach einem Komma kann auch ein Betrag oder Messwert stehen
    /// („3 mars, 2000 euros“); das ist kein Jahr.
    private static let yearLead = "(?:\\s+(?:del?\\s+)?|,\\s+(?=\\d{4}(?!\\d|[.,]\\d|\\s?(?:[€$£%]|eur|usd|gbp|pln|zl|km|kwh|stk|st\\.|"
        + "(?:uhr|h|hrs?|hours?|heures?|chf|fr|francs?|franken|dollars?)(?![\\p{L}])))))"
    /// „03 MAR/MARS 2039“ auf mehrsprachigen Ausweisen, auch mit drei Monaten. Nur hier darf das Jahr zweistellig sein.
    private static let pairedDMY = regex(dayPart + "(" + pairAlternation + ")\\.?\\s*/\\s*(" + pairAlternation + ")\\.?(?:\\s*/\\s*(" + pairAlternation
        + ")\\.?)?\\s+(\\d{4}|\\d{2}(?!\\s\\d))(?!\\d)")
    private static let writtenDMY = regex(dayPart + "(" + monthAlternation + ")\\.?" + yearLead + "(\\d{4})(?!\\d)")
    private static let writtenMDY = regex("(?<![\\p{L}])(" + monthAlternation + ")\\.?\\s+(?:the\\s+)?(\\d{1,2})(?:st|nd|rd|th)?,?\\s+(\\d{4})(?!\\d)")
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
        /// „39“ ist 2039. Mehr als 30 Jahre voraus gilt kein Papier: „64“ und „98“ liegen im letzten Jahrhundert.
        func fullYear(_ short: Int) -> Int {
            let full = 2000 + short
            return full <= calendar.component(.year, from: now) + 30 ? full : full - 100
        }
        func each(_ r: NSRegularExpression?, _ body: (NSTextCheckingResult) -> Void) {
            r?.matches(in: folded, range: full).forEach(body)
        }

        each(iso) { m in add(m, make(int(m, 3), int(m, 2), int(m, 1), calendar)) }
        each(numericDMY) { m in
            guard var d = int(m, 1), var mo = int(m, 2), var y = int(m, 3) else { return }
            if y < 100 { y = fullYear(y) }
            if mo > 12 && d <= 12 { swap(&d, &mo) }  // amerikanische Schreibweise 12/31/2027
            let unclear = d <= 12 && mo <= 12 && d != mo && str(m, 0).contains("/") && isEnglish
            add(m, make(d, mo, y, calendar), ambiguous: unclear)
        }
        // Nennen beide Sprachen verschiedene Monate oder gibt es den Tag nicht, ist es kein Datum; auch der Rest („April 2039“) zählt dann nicht.
        func addOrBlock(_ m: NSTextCheckingResult, _ date: Date?) {
            add(m, date)
            if date == nil { taken.append(m.range) }
        }
        each(pairedDMY) { m in
            let named = [2, 3, 4].filter { m.range(at: $0).location != NSNotFound }.map { pairMonths[str(m, $0)] }
            var year = int(m, 5)
            // „39“ ist 2039; „80“ wäre ein Geburtsjahr und kein Datum in der Zukunft.
            if let short = year, short < 100 {
                let full = 2000 + short
                year = full <= calendar.component(.year, from: now) + 30 ? full : nil
            }
            addOrBlock(m, Set(named).count == 1 ? make(int(m, 1), named[0], year, calendar) : nil)
        }
        each(writtenDMY) { m in addOrBlock(m, make(int(m, 1), months[str(m, 2)], int(m, 3), calendar)) }
        each(writtenMDY) { m in add(m, make(int(m, 2), months[str(m, 1)], int(m, 3), calendar)) }
        each(writtenMY) { m in add(m, endOfMonth(months[str(m, 1)], int(m, 2), calendar)) }
        each(numericMY) { m in add(m, endOfMonth(int(m, 1), int(m, 2), calendar)) }
        if allowMonthYearShort {
            each(shortMY) { m in
                guard let mo = int(m, 1), let y = int(m, 2) else { return }
                add(m, endOfMonth(mo, fullYear(y), calendar))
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
