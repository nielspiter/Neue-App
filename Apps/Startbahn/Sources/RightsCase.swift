import Foundation

/// Ein Fall unter „Rechte“, ohne Aussehen: Titel ist das Ergebnis oder die offene Frage, darunter genau das, was sie beantwortet.
/// Kein Betrag, solange eine Frage offen ist, die über ja oder nein entscheidet; einzige Ausnahme ist der Grund, dann steht die Bedingung dabei.
struct RightsCase {
    /// Offene Frage mit Antworten auf der Seite.
    enum Question: Equatable {
        case stay, booking, carrier, seat, notice, rerouted, rerouteDeparture
        /// Ob dieser Flug mit dem davor in einer Buchung steht.
        case bookingLeg(UUID)
        /// Ob man in diesem Flug saß.
        case flew(UUID)
    }

    /// Der eine volle Knopf.
    enum Action: Equatable { case letter, enterArrival, whatHappened, chooseAirport }

    enum Line: Equatable {
        case carrier, seat, cause, notice, rerouted, rerouteDeparture, booking
        /// Bei mehr als einem Umstieg je Umstieg eine Zeile.
        case bookingLeg(UUID)
        case flew(UUID)
        /// Wer eine weitere Strecke auf dem Weg in die EU flog.
        case otherCarrier(UUID)
        /// Ob man vor diesem Flug nur umstieg.
        case stay(UUID)
        case deadline
        /// Tatsache mit Haken oder Kreuz.
        case check(String, Bool)
        /// Tatsache mit Wert.
        case fact(String, String)
        /// Ein Flug der Reise.
        case leg(UUID)
    }

    let title: String
    var amount = 0
    /// Unter dem Betrag die Bedingung, sonst die Erklärung.
    var note = ""
    /// Bis wann um Antwort gebeten wurde; leer, wenn die App es nicht weiß. Steht der Vermerk nicht schon im Titel, auch wann gefordert.
    var reply = ""
    /// Der Vermerk steht vor der Erklärung, weil eine Frage offen ist.
    var replyLeads = false
    /// Nur bei einer Reise in einer Buchung: worauf das Ergebnis beruht.
    var basis = ""
    var question: Question?
    var action: Action?
    var lines: [Line] = []
    /// Verspätung für die Bahn.
    var delay: Int?

    /// `parts`: „Teils“ gewählt, also je Umstieg fragen.
    static func make(_ claim: Claim, now: Date = .now, parts: Bool = false) -> RightsCase {
        let r = claim.rights
        var c = pending(claim, now: now, parts: parts) ?? settled(claim, now: now)
        c.delay = r.verdict == .ukRules || c.question == .rerouted || c.question == .rerouteDeparture ? nil : claim.delayMeasured
        c.lines = lines(claim, question: c.question)
        if claim.booking == .together, c.question == nil, ![.unclear, .advise].contains(r.verdict) { c.basis = T("rights.trip") }
        if claim.mayPayTwice, c.amount > 0 { c.basis = T("rights.second") }
        if claim.hidesReplacement, c.question == nil, c.action != .enterArrival {
            if c.amount > 0 { c.basis = [c.basis, T("rights.replacementLate")].filter { !$0.isEmpty }.joined(separator: " ") } else {
                c.note = [c.note, T("rights.replacementLate")].filter { !$0.isEmpty }.joined(separator: " ")
            }
        }
        guard let asked = claimedTitle(claim) else { return c }
        if claim.booking == .open {
            // Die Frage bleibt der Titel, der Vermerk steht gleich darunter.
            c.reply = [asked, reply(claim, now: now)].filter { !$0.isEmpty }.joined(separator: " · ")
            c.replyLeads = true
        } else if c.amount == 0 {
            c.reply = asked
        } else if !claim.claimedPart.isEmpty, !claim.mayPayTwice { c.basis = T("rights.claimedPart") }
        return c
    }

    /// „Gefordert am 26. Dez.“, bei einem Teil der Reise „Für OS 111 am 26. Dez. gefordert“.
    static func claimedTitle(_ c: Claim) -> String? {
        guard let at = c.claimedAt?.dayMonth() else { return nil }
        return c.claimedPart.isEmpty ? T("rights.head.claimed", at) : T("rights.head.claimedPart", Claim.numbers(c.claimedPart), at.unbroken)
    }

    // MARK: Offene Fragen

    /// Erst der Flughafen, dann der Aufenthalt, die Buchung, ob man mitflog, die Ankunft, wer flog, dann Vorlauf und Ersatzflug. `nil`, wenn nichts
    /// mehr offen ist.
    private static func pending(_ c: Claim, now: Date, parts: Bool) -> RightsCase? {
        let r = c.rights
        if r.verdict == .unknown {
            let code = c.first.originAirport == nil ? c.first.origin : c.last.destination
            return RightsCase(title: T("rights.head.unknown"), note: T("rights.unknownText", code), action: .chooseAirport)
        }
        if let next = c.stayAt {
            return RightsCase(title: T("rights.stayQuestion", next.originAirport?.city ?? next.origin), note: T("rights.stayText"), question: .stay)
        }
        if r.verdict == .needsBooking, let leg = c.askLeg ?? (parts ? c.legs.dropFirst().first : nil), let i = c.legs.firstIndex(where: { $0.uuid == leg.uuid }), i > 0 {
            return RightsCase(title: T("rights.bookingLegQuestion", c.legs[i - 1].displayNumber.unbroken, leg.displayNumber.unbroken), note: T("rights.bookingLegText"),
                              question: .bookingLeg(leg.uuid))
        }
        if r.verdict == .needsBooking {
            return RightsCase(title: T("rights.bookingQuestion"), note: T("rights.bookingText", c.last.destinationAirport?.city ?? c.last.destination), question: .booking)
        }
        if let f = c.flewLeg {
            // Vor der Landung weiß das noch niemand.
            guard c.hasLanded(now) else { return RightsCase(title: T("rights.head.before"), note: T("rights.arrivalText")) }
            return RightsCase(title: T("rights.flewQuestion", f.displayNumber.unbroken), note: T("rights.flewText"), question: .flew(f.uuid))
        }
        if c.awaitsArrival { return awaiting(c, now: now) }
        switch r.verdict {
        case .needsAirline: return airline(c)
        case .needsNotice: return RightsCase(title: T("rights.noticeQuestion"), note: T("rights.noticeText"), question: .notice)
        case .needsReroute where Eu261.asksForReroute(c.input):
            let planned = c.subject.scheduledDeparture.clock(in: c.subject.originAirport?.timeZone), late = max(0, c.input.arrivalDelayMinutes ?? 0).hoursMinutes
            return RightsCase(title: T("rights.rerouteQuestion"), note: T("rights.rerouteText", planned, late), question: .rerouteDeparture)
        case .needsReroute:
            // Geht es um einen Flug außerhalb dieses Falls, steht seine Nummer dabei.
            let which = c.flights.contains { $0.uuid == c.subject.uuid } ? "" : c.subject.displayNumber.unbroken + ": "
            return RightsCase(title: which + T("rights.reroutedQuestion"), note: T("rights.reroutedText"), question: .rerouted)
        default: return nil
        }
    }

    private static func airline(_ c: Claim) -> RightsCase {
        guard c.carrierLeg.carrier != nil else {
            // Bei mehreren Strecken steht dabei, um welche es geht.
            let which = c.outside.count > 1 ? c.carrierLeg.displayNumber.unbroken + ": " : ""
            return RightsCase(title: which + T("rights.carrierQuestion"), note: T("rights.carrierNote"), question: .carrier)
        }
        return RightsCase(title: T("rights.seat.title", c.carrierLeg.airlineCode), note: T("rights.seat.text"), question: .seat)
    }

    /// Die echte Ankunft fehlt. Vor der Landung fragt die App nicht danach, sondern nur, wer fliegt.
    private static func awaiting(_ c: Claim, now: Date) -> RightsCase {
        let late = c.input.arrivalDelayMinutes ?? 0
        let note = c.isEstimate && late > 0 ? T(c.booking == .together ? "rights.estimatePlan" : "rights.estimate", late.hoursMinutes) : T("rights.arrivalText")
        if c.hasLanded(now) { return RightsCase(title: T("rights.head.arrival"), note: note, action: .enterArrival) }
        if c.asksCarrier, c.rule == .unclear, c.rights.verdict != .unclear { return airline(c) }
        return RightsCase(title: T("rights.head.before"), note: note)
    }

    // MARK: Ergebnisse

    private static func settled(_ c: Claim, now: Date) -> RightsCase {
        let r = c.rights
        switch r.verdict {
        case .likely, .depends:
            var out = RightsCase(title: T("rights.head.likely"), amount: r.amount, note: T("rights.perPerson"), action: .letter)
            if case .depends = r.verdict {
                out = RightsCase(title: T("rights.head.cause"), amount: r.amount, note: T("rights.perPersonDepends"), action: .letter)
            }
            if r.reduced { out.note += ", " + T(reducedKey(c.input.disruption), Double(r.tier).money()) }
            guard let claimed = claimedTitle(c) else { return out }
            var done = RightsCase(title: claimed, amount: r.amount, note: out.note)
            done.reply = reply(c, now: now)
            return done
        case .movedForward:
            // Vor dem Abflug kein Knopf: Als „annulliert“ verschwände der Flug vom Start, obwohl man ihn noch nimmt.
            let asks = c.subject.disruption == .none && c.subject.departure <= now
            return RightsCase(title: T("rights.head.early"), note: T("rights.earlyText"), action: asks ? .whatHappened : nil)
        case .ukRules:
            let leaves = c.first.originAirport?.country == "GB"
            return RightsCase(title: T("rights.head.uk"), note: T(leaves ? "rights.ukText" : "rights.ukTextTo"))
        case .unclear: return RightsCase(title: T("rights.head.unclear"), note: T("rights.unclearText"))
        case .advise: return RightsCase(title: T("rights.head.advise"), note: T("rights.adviseText"))
        default:
            if c.first.isMissed { return RightsCase(title: T("rights.head.none"), note: T(c.legs.count > 1 ? "rights.missedTrip" : "rights.missedAlone")) }
            var note = c.rule.noteKey.map { T($0) } ?? T("rights.fromThree")
            if c.input.disruption == .cancellation, c.rule == .counts { note = "" }
            // Getrennt gebucht: Der Anschluss zählt nicht mit.
            if c.booking == .alone, c.linked.count > 1, c.rule == .counts { note = T("rights.alone") }
            return RightsCase(title: T("rights.head.none"), note: note)
        }
    }

    static func reply(_ c: Claim, now: Date) -> String {
        guard c.claimedAt != nil, let by = c.replyBy else { return "" }
        return T(Calendar.current.startOfDay(for: now) > by ? "rights.replyWas" : "rights.replyBy", by.dayMonth())
    }

    /// Warum es nur die Hälfte ist: bei Verspätung die Zeit, sonst der Ersatzflug.
    static func reducedKey(_ d: Eu261.Disruption) -> String { d == .delay ? "rights.reducedDelay" : "rights.reduced" }

    // MARK: Zeilen

    /// Zuerst Menüs, dann die Frist, dann Tatsachen, am Ende die Flüge der Reise.
    private static func lines(_ c: Claim, question: Question?) -> [Line] {
        let r = c.rights, input = c.input, flights = c.flights.count == 1 ? [] : c.flights.map { Line.leg($0.uuid) }
        let stays = c.stays.map { Line.stay($0.uuid) }, flew = c.flewAnswers.map { Line.flew($0.uuid) }
        // Zwei Flüge: eine Zeile; mehr: je beantwortetem Umstieg eine, sonst ließe sich „teils“ nicht zeigen.
        let bookings: [Line] = c.linked.count == 2 ? [.booking] : c.linked.dropFirst().filter { $0.bookedTogether != nil }.map { Line.bookingLeg($0.uuid) }
        guard r.verdict != .unknown, c.booking != .open else { return stays + (c.linked.count > 2 ? bookings : []) + flights }
        var out: [Line] = []
        let cancelled = input.disruption == .cancellation, left = cancelled || input.disruption == .deniedBoarding, answered = c.asksCarrier && c.carrierLeg.carrier != nil
        if answered { out.append(.carrier) }
        if answered, c.carrierLeg.carrier == .ticket, c.carrierLeg.airline == nil, c.carrierLeg.airlineInEU != nil { out.append(.seat) }
        out += c.outside.filter { $0.carrier != nil && $0.uuid != c.carrierLeg.uuid }.map { Line.otherCarrier($0.uuid) }
        // Der Grund entscheidet über Geld, außer bei Nichtbeförderung; „außergewöhnlich“ bleibt immer änderbar.
        let causeMatters = (r.amount > 0 || question == .rerouted || input.cause == .extraordinary) && input.disruption != .deniedBoarding
        if causeMatters, !c.awaitsArrival { out.append(.cause) }
        if cancelled, input.cancellationNoticeDays != nil { out.append(.notice) }
        if left, input.rerouted != nil, question != .rerouted { out.append(.rerouted) }
        if cancelled, c.subject.rerouteEarlierMinutes != nil, Eu261.asksForReroute(input) { out.append(.rerouteDeparture) }
        out += flew + stays + bookings
        if r.amount > 0, !c.awaitsArrival { out.append(.deadline) }
        return out + facts(c, question: question, answered: answered) + flights
    }

    private static func facts(_ c: Claim, question: Question?, answered: Bool) -> [Line] {
        let r = c.rights, input = c.input
        guard question != .carrier, question != .seat, question != .notice, question != .rerouteDeparture, !c.first.isMissed, r.verdict != .needsFlew,
              r.verdict != .advise else { return [] }
        var out: [Line] = []
        let outside = c.rule == .outside
        if input.disruption == .deniedBoarding { out.append(.check(T("rights.check.denied"), true)) }
        if r.verdict == .movedForward { out.append(.check(T("rights.check.early", input.departureEarlierMinutes.hoursMinutes), true)) }
        if !c.awaitsArrival, let late = input.arrivalDelayMinutes, [.none, .delay].contains(input.disruption), r.verdict != .movedForward {
            if outside {
                out.append(.fact(T("detail.arrival"), late > 0 ? T("rights.later", late.hoursMinutes) : T("rights.onTime")))
            } else if r.amount == 0 {
                let text = late > 0 ? T("rights.check.delay", late.hoursMinutes) : T("rights.check.onTime")
                out.append(late >= 180 ? .check(text, true) : .fact(text, T("rights.under3")))
            }
        }
        guard r.verdict != .unclear else { return out }
        let from = c.first.originAirport
        if from?.inEU261Area == true {
            // Norwegen, Island, Liechtenstein und die Schweiz gehören nicht zur EU, die Verordnung gilt dort trotzdem.
            let name = from.flatMap { EuArea.outsideEU.contains($0.country) ? AppLang.locale.localizedString(forRegionCode: $0.country) : nil }
            out.append(.check(name.map { T("rights.check.departArea", $0) } ?? T("rights.check.departEU"), true))
        } else if c.asksCarrier, !answered {
            out.append(.fact(T("rights.carrierQuestion"), T("rights.later.step")))
        } else if !answered {
            out.insert(.check(T("rights.check.arriveEU"), false), at: r.verdict == .ukRules ? out.count : 0)
        }
        // Nur wo sie die Höhe bestimmt.
        let shows = r.amount > 0 || c.awaitsArrival || r.verdict == .movedForward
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

/// Wie lange vorher eine Annullierung mitgeteilt wurde, in den Stufen der Verordnung. Gespeichert werden Tage, wie in älteren Fassungen.
enum Notice: Int, CaseIterable {
    case week = 0, two = 7, more = 14

    init(days: Int) { self = days < 7 ? .week : days < 14 ? .two : .more }

    var text: String {
        switch self {
        case .week: return T("notice.week")
        case .two: return T("notice.two")
        case .more: return T("notice.more")
        }
    }
}

/// Das Schreiben an die Airline. Name und Konto stehen nur in diesem Wert im Speicher des offenen Blatts: Es gibt keinen Weg, sie zu sichern.
struct ClaimLetter: Equatable {
    /// Absätze aus `letter.body`: Anschrift, Betreff, Anrede, Flug, Nachweise, Zahlung, Gruß.
    let paragraphs: [String]
    var iban = ""
    var name = ""

    init(claim: Claim, amount: Int) {
        var all = Self.body(claim, amount: amount)
        if claim.booking == .together, all.indices.contains(3) { all[3] = Self.trip(claim, amount: amount) }
        paragraphs = all
    }

    private static func body(_ claim: Claim, amount: Int) -> [String] {
        let flight = claim.subject, what: String
        switch claim.input.disruption {
        case .cancellation: what = T("letter.cancelled")
        case .deniedBoarding: what = T("letter.denied")
        default: what = T("letter.delayed", max(0, claim.input.arrivalDelayMinutes ?? 0).hoursMinutes)
        }
        let text = T("letter.body", airline(flight), flight.displayNumber.unbroken, flight.scheduledDeparture.fullDay(in: flight.originAirport?.timeZone),
                 flight.originAirport?.city ?? flight.origin, flight.destinationAirport?.city ?? flight.destination,
                 what, Double(amount).money(), flight.bookingCode.ifEmpty(gap))
        return withoutGap(text).components(separatedBy: "\n\n")
    }

    /// Eine Reise in einer Buchung: alle geplanten Flüge, die ganze Strecke und was schiefging.
    private static func trip(_ claim: Claim, amount: Int) -> String {
        let number = claim.subject.displayNumber.unbroken, what: String
        switch claim.input.disruption {
        case .cancellation: what = T("letter.trip.cancelled", number)
        case .deniedBoarding: what = T("letter.trip.denied", number)
        default: what = T("letter.trip.delayed", max(0, claim.input.arrivalDelayMinutes ?? 0).hoursMinutes)
        }
        // Kam der Ersatzflug aus eigenem Grund zu spät, gehört er dazu.
        let all = claim.legs + (claim.legs.contains { $0.uuid == claim.subject.uuid } ? [] : [claim.subject])
        let numbers = all.map { $0.displayNumber.unbroken }.formatted(.list(type: .and).locale(AppLang.locale))
        let from = claim.first.originAirport?.city ?? claim.first.origin, to = claim.last.destinationAirport?.city ?? claim.last.destination
        let code = claim.legs.first { !$0.bookingCode.isEmpty }?.bookingCode ?? gap
        return withoutGap(T("letter.trip", from, to, claim.first.scheduledDeparture.fullDay(in: claim.first.originAirport?.timeZone), numbers, what, Double(amount).money(), code))
    }

    private static let gap = "\u{1}"

    /// Ohne Buchungscode entfällt der ganze Satz dazu.
    private static func withoutGap(_ text: String) -> String {
        guard let hole = text.range(of: gap), let stop = text.range(of: ". ", options: .backwards, range: text.startIndex..<hole.lowerBound) else { return text }
        return String(text[..<stop.lowerBound]) + String(text[hole.upperBound...])
    }

    /// Flog eine andere, richtet sich die Forderung an sie. Ihren Namen kennt die App nicht.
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

    /// Der kleine Satz nach dem Kopieren.
    var afterCopy: String { T(isComplete ? "rights.copied" : "letter.copiedGaps") }

    /// Der Knopf nach dem Kopieren mit Lücken: genau das, was noch fehlt.
    var fillTitle: String? {
        switch (hasName, hasIBAN) {
        case (true, true): return nil
        case (false, false): return T("letter.fillBoth")
        case (false, true): return T("letter.fillName")
        case (true, false): return T("letter.fillIBAN")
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
