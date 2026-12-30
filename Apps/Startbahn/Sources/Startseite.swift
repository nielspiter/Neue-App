import Foundation
import SwiftData

/// Was der Start zeigt: die Regeln, ohne Aussehen. Eine Seite hat genau ein Thema.
enum StartPage {
    case empty
    /// Der nächste Flug ging ohne den Nutzer (annulliert oder nicht mitgenommen), seine geplante Ankunft ist noch nicht vorbei.
    case cancelled(Flight)
    /// Am Ziel, laut Plan gelandet, und niemand hat gesagt, wann wirklich. Höchstens zwölf Stunden lang.
    case landed(Flight)
    /// Gelandet, aber der Anschluss war laut Plan schon weg: bis zu dessen geplanter Ankunft geht es darum, wie man weiterkommt.
    case stranded(Flight, next: Flight)
    case next(Flight)

    static func of(_ flights: [Flight], now: Date) -> StartPage {
        let journey = Journey(flights)
        let all = journey.taken.filter { $0.isUpcoming(now: now) }.sorted { $0.departure < $1.departure }
        // Ein Anschluss, der schon weg ist, wird nie das Thema, in dem man sitzt.
        let coming = all.filter { journey.tooLate[$0.uuid] == nil }, sure = coming.first { journey.seat($0) == .yes }, leaves: Date = sure?.departure ?? .distantFuture
        // Wer gerade fliegt, sucht keinen Ersatz.
        let flies = leaves <= now
        if !flies, let c = grounded(flights, now: now).first(where: { !journey.isArranged($0, now: now) }), c.scheduledDeparture <= leaves { return .cancelled(c) }
        // Ein Flug, in dem man nach den Einträgen gerade sitzt, geht vor einem, bei dem es niemand weiß.
        if flies, let sure, let first = coming.first, journey.seat(first) == .open, !Plan.belongs(first, before: sure) { return .next(sure) }
        if let next = all.first, let first = journey.tooLate[next.uuid], first.arrival <= now, first.destination == next.origin { return .stranded(first.flight, next: next) }
        let soon = now.addingTimeInterval(86_400)
        if !coming.contains(where: { $0.departure < soon }), let l = lastLanded(journey, now: now) { return .landed(l) }
        guard let first = coming.first else { return .empty }
        return .next(delayedFeeder(of: first, in: coming) ?? first)
    }

    /// Ein Zubringer, der jetzt erst nach seinem Anschluss abfliegt, bleibt das Thema: In ihm sitzt man, nicht im Anschluss.
    private static func delayedFeeder(of first: Flight, in coming: [Flight]) -> Flight? {
        coming.filter { Plan.belongs($0, before: first) }.min { $0.scheduledDeparture < $1.scheduledDeparture }
    }

    static func upcoming(_ flights: [Flight], now: Date) -> [Flight] {
        Plan.taken(flights).filter { $0.isUpcoming(now: now) }.sorted { $0.departure < $1.departure }
    }

    /// Eigene Flüge, die ohne den Nutzer gingen, bis zu ihrer geplanten Ankunft; waren sie vorher verspätet, bis zur erwarteten.
    static func grounded(_ flights: [Flight], now: Date) -> [Flight] {
        flights.filter { !$0.isSample && $0.isGrounded && max($0.scheduledArrival, $0.estimatedArrival ?? $0.scheduledArrival) > now }.sorted { $0.scheduledDeparture < $1.scheduledDeparture }
    }

    private static func lastLanded(_ journey: Journey, now: Date) -> Flight? {
        journey.taken.filter { f in
            guard !f.isSample, !f.isGrounded, !f.isMissed, f.actualArrival == nil, f.arrival <= now, journey.tooLate[f.uuid] == nil else { return false }
            return now.timeIntervalSince(f.arrival) <= 12 * 3600
        }
        .max { $0.arrival < $1.arrival }
    }

    /// Gelandet, und die Zeit für den Umstieg zu `next` war zu kurz: Ob er weg ist, weiß nur der Nutzer. Bis zur geplanten Ankunft von `next` fragt
    /// der Start danach, auch wenn `next` laut Plan schon fliegt.
    static func perhapsMissed(_ next: Flight, in flights: [Flight], now: Date) -> Flight? {
        guard !next.isSample, next.actualArrival == nil, now < next.arrival, let first = Plan.tooShort(next, in: flights), first.arrival <= now else { return nil }
        return first
    }

    /// Solange der Anschluss danach noch nicht abflog: wohin jetzt, und wie viel Zeit bleibt.
    static func rush(_ next: Flight, in flights: [Flight], now: Date) -> (go: String, left: String)? {
        guard now < next.departure, perhapsMissed(next, in: flights, now: now) != nil else { return nil }
        return (next.gate.isEmpty ? T("conn.nowNoGate") : T("conn.now", next.gate.unbroken), T("conn.nowLeft", next.departure.span(from: now, in: next.originAirport?.timeZone)))
    }

    /// Der Zubringer, der laut Plan schon am Umsteigeort steht, während `flight` noch kommt.
    static func feeder(of flight: Flight, in flights: [Flight], now: Date) -> Flight? {
        guard now < flight.departure else { return nil }
        return Plan.taken(flights).filter { f in
            guard !f.isGrounded, !f.isMissed, f.uuid != flight.uuid, f.arrival <= now, let link = Plan.connection(from: f, to: flight) else { return false }
            return link.gapMinutes > 0
        }
        .max { $0.arrival < $1.arrival }
    }
}

/// Die Zeile unter dem Titel: wozu die große Zahl gehört, und was daran nicht stimmt. Es gilt genau der erste zutreffende Fall.
struct HeadLine: Equatable {
    enum Tone: Equatable { case plain, strong, caution, bad }

    /// „Heute“, nur vor der Verspätung; fällt weg, wenn es eng wird. Bei größter Schrift steht beides in einer Zeile: „Heute, 4 h verspätet“.
    var day = ""
    var text: String
    /// Datum, bei größter Schrift ohne: Dort steht es nur zum Vorlesen.
    var date = ""
    var flag = ""
    var tone = Tone.plain

    var spoken: String { [day, text, date, flag].filter { !$0.isEmpty }.joined(separator: ", ") }

    /// Die Verspätung hat dem Umstieg geschadet. Zu kurz oder weg: Das steht in Rot beim Umstieg, direkt über dem Knopf, und nur dort.
    static func connection(_ f: Flight, _ link: Plan.Connection?) -> (flag: String, tone: Tone)? {
        guard let link, link.isDelayed, f.departureDelayMinutes > 0 else { return nil }
        switch link.buffer {
        case .gone, .short: return ("", .plain)
        case .tight: return (T("state.tight"), .caution)
        case .good, .planned: return nil
        }
    }

    static func of(_ f: Flight, link: Plan.Connection?, flights: [Flight], now: Date) -> HeadLine {
        let zone = f.originAirport?.timeZone, city = f.originAirport?.city ?? f.origin
        let days = f.departure.daysAhead(of: now, in: zone), late = f.departureDelayMinutes
        // Der Zubringer ging ohne einen: Ob man in diesem sitzt, weiß die App nicht.
        if TravelDay(f).inAir(now), !flights.isEmpty, Plan.risk(for: f, in: flights) != nil { return HeadLine(text: T("hero.to", f.destinationAirport?.city ?? f.destination), flag: T("state.risk"), tone: .bad) }
        if TravelDay(f).inAir(now) { return HeadLine(text: T("hero.to", f.destinationAirport?.city ?? f.destination) + " · " + T("flights.underway")) }
        let title = f.departure.departureTitle(from: now, city: city, in: zone)
        if let state = connection(f, link) {
            return HeadLine(day: days <= 0 ? T("flights.today") : days == 1 ? T("flights.tomorrow") : "", text: T("flights.delayed", late.hoursMinutes),
                            flag: state.flag, tone: state.tone)
        }
        if abs(late) >= 15 { return HeadLine(text: title, flag: T(late > 0 ? "flights.delayed" : "flights.earlier", abs(late).hoursMinutes), tone: .strong) }
        // „Laut Plan gelandet“ nur, solange niemand die echte Ankunft eingetragen hat.
        if let feeder = StartPage.feeder(of: f, in: flights, now: now), feeder.actualArrival == nil { return HeadLine(text: T("flights.connecting", city)) }
        if Plan.risk(for: f, in: flights) != nil { return HeadLine(text: title, flag: T("state.risk"), tone: .bad) }
        return HeadLine(text: title, date: f.isSample ? f.sampleMark : f.departure.shortDay(in: zone))
    }
}

/// Texte für das Blatt „Nächste Schritte“.
enum NextSteps {
    /// `cancelled`: Der Zubringer ging ohne den Nutzer. Ob annulliert oder nicht mitgenommen, sagen die Texte.
    enum Reason: Equatable { case gone, short, cancelled }

    static func title(_ reason: Reason) -> String {
        switch reason {
        case .gone: return T("steps.title.gone")
        case .short: return T("steps.title.short")
        case .cancelled: return T("state.risk")
        }
    }

    /// „LH 400 · Frankfurt 10:05 → New York JFK“, bei zu kurzer Zeit „Frankfurt 09:15 → LH 400 um 10:05“.
    static func sub(_ reason: Reason, first: Flight, next: Flight) -> String {
        let zone = next.originAirport?.timeZone, city = next.originAirport?.city ?? next.origin
        let leaves = next.departure.clock(in: zone)
        if reason == .short { return T("steps.sub.short", city, first.arrival.clock(in: zone), next.displayNumber, leaves) }
        return next.displayNumber + " · " + city + " " + leaves + " → " + (next.destinationAirport?.city ?? next.destination)
    }

    /// Was die App nicht weiß, steht immer darunter.
    static func note(_ reason: Reason, first: Flight, next: Flight) -> String {
        switch reason {
        case .gone: return T("steps.unknown", next.displayNumber)
        case .short: return T("steps.maybe")
        case .cancelled: return T(first.disruption == .deniedBoarding ? "steps.riskNoteDenied" : "steps.riskNote", first.displayNumber)
        }
    }

    /// Der neue Anschluss kommt dazu; der verpasste bleibt unter „Rechte“, weil seine geplante Ankunft zählt. `false`: nicht gesichert.
    @MainActor
    @discardableResult
    static func replace(_ missed: Flight, with draft: FlightDraft, flights: [Flight], context: ModelContext) -> Bool {
        guard let new = draft.flight() else { return false }
        new.sourceRaw = missed.sourceRaw
        context.insert(new)
        Plan.replace(missed, with: new, in: flights)
        return context.keep(tells: false)
    }

    /// Bitte an die Airline zum Kopieren. Ohne Buchungscode entfällt der letzte Satz.
    static func letter(_ reason: Reason, first: Flight, next: Flight) -> String {
        let code = first.bookingCode.isEmpty ? next.bookingCode : first.bookingCode, gap = "\u{1}"
        let key = reason != .cancelled ? "steps.letter" : first.disruption == .deniedBoarding ? "steps.letterDenied" : "steps.letterCancelled"
        let text = T(key, first.displayNumber,
                     first.scheduledDeparture.fullDay(in: first.originAirport?.timeZone), next.displayNumber, code.isEmpty ? gap : code)
        guard let hole = text.range(of: gap), let stop = text.range(of: ". ", options: .backwards, range: text.startIndex..<hole.lowerBound) else { return text }
        return String(text[..<stop.lowerBound]) + "."
    }
}
