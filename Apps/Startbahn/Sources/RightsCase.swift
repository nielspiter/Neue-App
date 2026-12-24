import Foundation

/// Ein Fall unter „Rechte“, ohne Aussehen: Titel ist das Ergebnis oder die offene Frage, darunter genau das, was sie beantwortet.
/// Kein Betrag, solange eine Frage offen ist, die über ja oder nein entscheidet; einzige Ausnahme ist der Grund, dann steht die Bedingung dabei.
struct RightsCase {
    /// Offene Frage mit Antworten auf der Seite.
    enum Question: Equatable { case carrier, seat, rerouted, rerouteDeparture }

    /// Der eine volle Knopf.
    enum Action: Equatable { case letter, enterArrival, whatHappened, chooseAirport, openNext }

    enum Line: Equatable {
        case carrier, seat, cause, rerouted, rerouteDeparture
        case deadline
        /// Tatsache mit Haken oder Kreuz.
        case check(String, Bool)
        /// Tatsache mit Wert.
        case fact(String, String)
    }

    let title: String
    var amount = 0
    /// Unter dem Betrag die Bedingung, sonst die Erklärung.
    var note = ""
    /// Bis wann um Antwort gebeten wurde; leer, wenn die App es nicht weiß.
    var reply = ""
    var question: Question?
    var action: Action?
    var lines: [Line] = []
    /// Verspätung für die Bahn.
    var delay: Int?
    /// Anschluss, für den dieser Flug zu spät kam.
    var missed: Flight?

    static func make(_ f: Flight, flights: [Flight] = [], now: Date = .now) -> RightsCase {
        let input = f.rightsInput, r = f.rights
        let missed = Plan.missed(after: f, in: flights)
        var c = pending(f, input: input, result: r) ?? settled(f, input: input, result: r, missed: missed, now: now)
        c.missed = missed
        c.delay = r.verdict == .ukRules || c.question == .rerouted || c.question == .rerouteDeparture ? nil : f.delayMeasured
        c.lines = lines(f, input: input, result: r, question: c.question)
        return c
    }

    // MARK: Offene Fragen

    /// Erst der Flughafen, dann die Ankunft, dann wer flog, dann der Ersatzflug. `nil`, wenn nichts mehr offen ist.
    private static func pending(_ f: Flight, input: Eu261.Input, result r: Eu261.Result) -> RightsCase? {
        if r.verdict == .unknown {
            let code = f.originAirport == nil ? f.origin : f.destination
            return RightsCase(title: T("rights.head.unknown"), note: T("rights.unknownText", code), action: .chooseAirport)
        }
        if f.awaitsArrival {
            let note = f.arrivalIsEstimate && f.arrivalDelayMinutes > 0 ? T("rights.estimate", f.arrivalDelayMinutes.hoursMinutes) : T("rights.arrivalText")
            return RightsCase(title: T("rights.head.arrival"), note: note, action: .enterArrival)
        }
        switch r.verdict {
        case .needsAirline where f.carrier == nil:
            return RightsCase(title: T("rights.carrierQuestion"), note: T("rights.carrierNote"), question: .carrier)
        case .needsAirline:
            return RightsCase(title: T("rights.seat.title", f.airlineCode), note: T("rights.seat.text"), question: .seat)
        case .needsReroute where Eu261.asksForReroute(input):
            let planned = f.scheduledDeparture.clock(in: f.originAirport?.timeZone), late = max(0, f.arrivalDelayMinutes).hoursMinutes
            return RightsCase(title: T("rights.rerouteQuestion"), note: T("rights.rerouteText", planned, late), question: .rerouteDeparture)
        case .needsReroute:
            return RightsCase(title: T("rights.reroutedQuestion"), note: T("rights.reroutedText"), question: .rerouted)
        default: return nil
        }
    }

    // MARK: Ergebnisse

    private static func settled(_ f: Flight, input: Eu261.Input, result r: Eu261.Result, missed: Flight?, now: Date) -> RightsCase {
        switch r.verdict {
        case .likely, .depends:
            var c = RightsCase(title: T("rights.head.likely"), amount: r.amount, note: T("rights.perPerson"), action: .letter)
            if case .depends = r.verdict {
                c = RightsCase(title: T("rights.head.cause"), amount: r.amount, note: T("rights.perPersonDepends"), action: .letter)
            }
            if r.reduced { c.note += ", " + T(reducedKey(input.disruption), Double(r.tier).money()) }
            guard let claimed = f.claimedAt else { return c }
            var done = RightsCase(title: T("rights.head.claimed", claimed.dayMonth()), amount: r.amount, note: c.note)
            done.reply = reply(f, now: now)
            return done
        case .movedForward:
            // Vor dem Abflug kein Knopf: Als „annulliert“ verschwände der Flug vom Start, obwohl man ihn noch nimmt.
            let asks = f.disruption == .none && f.departure <= now
            return RightsCase(title: T("rights.head.early"), note: T("rights.earlyText"), action: asks ? .whatHappened : nil)
        case .ukRules:
            let leaves = f.originAirport?.country == "GB"
            return RightsCase(title: T("rights.head.uk"), note: T(leaves ? "rights.ukText" : "rights.ukTextTo"))
        default:
            let rule = Eu261.delayRule(input)
            var note = rule.noteKey.map { T($0) } ?? T("rights.fromThree")
            if input.disruption == .cancellation, rule == .counts { note = "" }
            if missed != nil, rule == .counts { note = T("rights.alone") }
            return RightsCase(title: T("rights.head.none"), note: note, action: missed == nil ? nil : .openNext)
        }
    }

    static func reply(_ f: Flight, now: Date) -> String {
        guard f.claimedAt != nil, let by = f.replyBy else { return "" }
        return T(Calendar.current.startOfDay(for: now) > by ? "rights.replyWas" : "rights.replyBy", by.dayMonth())
    }

    /// Warum es nur die Hälfte ist: bei Verspätung die Zeit, sonst der Ersatzflug.
    static func reducedKey(_ d: Eu261.Disruption) -> String { d == .delay ? "rights.reducedDelay" : "rights.reduced" }

    // MARK: Zeilen

    /// Zuerst Menüs, dann die Frist, dann Tatsachen. Bei einer Annullierung steht davor, wie lange vorher.
    private static func lines(_ f: Flight, input: Eu261.Input, result r: Eu261.Result, question: Question?) -> [Line] {
        guard r.verdict != .unknown else { return [] }
        var out: [Line] = []
        let cancelled = input.disruption == .cancellation, answered = f.asksCarrier && f.carrier != nil
        if cancelled, let c = r.checks.first(where: { $0.key == "rights.check.notice" }) {
            out.append(.check(T(c.key, Int(c.value) ?? 0), c.passed ?? true))
        }
        if answered { out.append(.carrier) }
        if answered, f.carrier == .ticket, f.airline == nil, f.airlineInEU != nil { out.append(.seat) }
        // Der Grund entscheidet über Geld, außer bei Nichtbeförderung; „außergewöhnlich“ bleibt immer änderbar.
        let causeMatters = (r.amount > 0 || question == .rerouted || input.cause == .extraordinary) && input.disruption != .deniedBoarding
        if causeMatters, !f.awaitsArrival { out.append(.cause) }
        if cancelled, f.rerouted != nil, question != .rerouted { out.append(.rerouted) }
        if cancelled, input.rerouteEarlierMinutes != nil, Eu261.asksForReroute(input) { out.append(.rerouteDeparture) }
        if r.amount > 0, !f.awaitsArrival { out.append(.deadline) }
        return out + facts(f, input: input, result: r, question: question, answered: answered)
    }

    private static func facts(_ f: Flight, input: Eu261.Input, result r: Eu261.Result, question: Question?, answered: Bool) -> [Line] {
        guard question != .carrier, question != .seat, question != .rerouteDeparture else { return [] }
        var out: [Line] = []
        let outside = Eu261.delayRule(input) == .outside
        if input.disruption == .deniedBoarding { out.append(.check(T("rights.check.denied"), true)) }
        if r.verdict == .movedForward { out.append(.check(T("rights.check.early", f.departureEarlierMinutes.hoursMinutes), true)) }
        if !f.awaitsArrival, let late = input.arrivalDelayMinutes, [.none, .delay].contains(input.disruption), r.verdict != .movedForward {
            if outside {
                out.append(.fact(T("detail.arrival"), late > 0 ? T("rights.later", late.hoursMinutes) : T("rights.onTime")))
            } else if r.amount == 0 {
                let text = late > 0 ? T("rights.check.delay", late.hoursMinutes) : T("rights.check.onTime")
                out.append(late >= 180 ? .check(text, true) : .fact(text, T("rights.under3")))
            }
        }
        let from = f.originAirport
        if from?.inEU261Area == true {
            // Norwegen, Island, Liechtenstein und die Schweiz gehören nicht zur EU, die Verordnung gilt dort trotzdem.
            let name = from.flatMap { EuArea.outsideEU.contains($0.country) ? AppLang.locale.localizedString(forRegionCode: $0.country) : nil }
            out.append(.check(name.map { T("rights.check.departArea", $0) } ?? T("rights.check.departEU"), true))
        } else if f.asksCarrier, !answered {
            out.append(.fact(T("rights.carrierQuestion"), T("rights.later.step")))
        } else if !answered {
            out.insert(.check(T("rights.check.arriveEU"), false), at: r.verdict == .ukRules ? out.count : 0)
        }
        // Nur wo sie die Höhe bestimmt.
        let shows = r.amount > 0 || f.awaitsArrival || r.verdict == .movedForward
        if shows, !outside, question == nil, let km = r.distanceKm {
            out.append(.fact(T("rights.check.distance", Int(km.rounded())), distance(km)))
        }
        return out
    }

    /// „bis 1.500 km“: die Stufe, nicht die Strecke.
    static func distance(_ km: Double) -> String {
        km <= 1500 ? T("rights.upTo", 1500.0.whole) : km <= 3500 ? T("rights.upTo", 3500.0.whole) : T("rights.over", 3500.0.whole)
    }

    enum EuArea {
        static let outsideEU: Set<String> = ["CH", "NO", "IS", "LI"]
    }
}

/// Das Schreiben an die Airline. Name und Konto stehen nur in diesem Wert im Speicher des offenen Blatts: Es gibt keinen Weg, sie zu sichern.
struct ClaimLetter: Equatable {
    /// Absätze aus `letter.body`: Anschrift, Betreff, Anrede, Flug, Nachweise, Zahlung, Gruß.
    let paragraphs: [String]
    var iban = ""
    var name = ""

    init(flight: Flight, amount: Int) {
        // Flog eine andere, richtet sich die Forderung an sie. Ihren Namen kennt die App nicht.
        let what: String
        switch flight.rightsInput.disruption {
        case .cancellation: what = T("letter.cancelled")
        case .deniedBoarding: what = T("letter.denied")
        default: what = T("letter.delayed", max(0, flight.arrivalDelayMinutes).hoursMinutes)
        }
        paragraphs = T("letter.body", Self.airline(flight), flight.displayNumber.unbroken, flight.scheduledDeparture.fullDay(in: flight.originAirport?.timeZone),
                       flight.originAirport?.city ?? flight.origin, flight.destinationAirport?.city ?? flight.destination,
                       what, Double(amount).money(), flight.bookingCode.ifEmpty("—")).components(separatedBy: "\n\n")
    }

    static func airline(_ f: Flight) -> String {
        f.asksCarrier && f.carrier == .otherEU ? T("letter.carrier") : f.airline?.name ?? f.airlineCode
    }

    /// An welcher Stelle das Konto (nach der Zahlungsfrist) und der Name (nach dem Gruß) stehen.
    var accountIndex: Int { paragraphs.count - 2 }
    var nameIndex: Int { paragraphs.count - 1 }

    var hasIBAN: Bool { !iban.trimmingCharacters(in: .whitespaces).isEmpty }
    var hasName: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }
    var isComplete: Bool { hasIBAN && hasName }

    /// Zum Einfügen: Was fehlt, steht in eckigen Klammern, damit es auffällt.
    var plain: String {
        var out = paragraphs
        if out.indices.contains(accountIndex) { out[accountIndex] += "\n" + T("letter.account") + " " + (hasIBAN ? iban : T("letter.gapIBAN")) }
        if out.indices.contains(nameIndex) { out[nameIndex] += "\n" + (hasName ? name : T("letter.gapName")) }
        return out.joined(separator: "\n\n")
    }

    /// Was nach dem Kopieren noch zu tun ist.
    var afterCopy: String {
        switch (hasName, hasIBAN) {
        case (true, true): return T("rights.copied")
        case (false, false): return T("letter.copiedBoth")
        case (false, true): return T("letter.copiedName")
        case (true, false): return T("letter.copiedIBAN")
        }
    }

    /// Großbuchstaben in Vierergruppen, wie auf der Bankkarte. Geprüft wird die Nummer nicht.
    static func grouped(_ raw: String) -> String {
        let clean = Array(raw.uppercased().filter { $0.isASCII && ($0.isLetter || $0.isNumber) }.prefix(34))
        return stride(from: 0, to: clean.count, by: 4).map { String(clean[$0..<min($0 + 4, clean.count)]) }.joined(separator: " ")
    }
}

extension String {
    func ifEmpty(_ fallback: String) -> String { isEmpty ? fallback : self }
}
