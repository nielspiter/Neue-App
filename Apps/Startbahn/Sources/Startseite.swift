import Foundation

/// Was der Start zeigt: die Regeln, ohne Aussehen. Eine Seite hat genau ein Thema.
enum StartPage {
    case empty
    /// Der nächste Flug ist annulliert, seine geplante Ankunft noch nicht vorbei.
    case cancelled(Flight)
    /// Am Ziel, laut Plan gelandet, und niemand hat gesagt, wann wirklich. Höchstens zwölf Stunden lang.
    case landed(Flight)
    case next(Flight)

    static func of(_ flights: [Flight], now: Date) -> StartPage {
        let coming = upcoming(flights, now: now)
        let leaves: Date = coming.first?.departure ?? .distantFuture
        if let c = cancellations(flights, now: now).first, c.scheduledDeparture <= leaves, !isReplaced(c, by: coming) { return .cancelled(c) }
        let soon = now.addingTimeInterval(86_400)
        if !coming.contains(where: { $0.departure < soon }), let l = lastLanded(flights, now: now) { return .landed(l) }
        guard let first = coming.first else { return .empty }
        return .next(delayedFeeder(of: first, in: coming) ?? first)
    }

    /// Ein Zubringer, der jetzt erst nach seinem Anschluss abfliegt, bleibt das Thema: In ihm sitzt man, nicht im Anschluss.
    private static func delayedFeeder(of first: Flight, in coming: [Flight]) -> Flight? {
        coming.filter { Plan.belongs($0, before: first) }.min { $0.scheduledDeparture < $1.scheduledDeparture }
    }

    static func upcoming(_ flights: [Flight], now: Date) -> [Flight] {
        flights.filter { $0.isUpcoming(now: now) }.sorted { $0.departure < $1.departure }
    }

    /// Eigene annullierte Flüge, deren geplanter Tag noch läuft.
    static func cancellations(_ flights: [Flight], now: Date) -> [Flight] {
        flights.filter { !$0.isSample && $0.isCancelled && $0.scheduledArrival > now }.sorted { $0.scheduledDeparture < $1.scheduledDeparture }
    }

    /// Ein Ersatzflug auf derselben Strecke ist schon eingetragen: Dann zählt dessen Abflug, nicht mehr die Absage.
    private static func isReplaced(_ c: Flight, by coming: [Flight]) -> Bool {
        coming.contains { f in
            guard !f.isSample, f.origin == c.origin, f.destination == c.destination else { return false }
            return abs(f.departure.timeIntervalSince(c.scheduledDeparture)) < 2 * 86_400
        }
    }

    private static func lastLanded(_ flights: [Flight], now: Date) -> Flight? {
        flights.filter { f in
            guard !f.isSample, !f.isCancelled, f.actualArrival == nil, f.arrival <= now else { return false }
            return now.timeIntervalSince(f.arrival) <= 12 * 3600
        }
        .max { $0.arrival < $1.arrival }
    }

    /// Der Zubringer, der laut Plan schon am Umsteigeort steht, während `flight` noch kommt.
    static func feeder(of flight: Flight, in flights: [Flight], now: Date) -> Flight? {
        guard now < flight.departure else { return nil }
        return flights.filter { f in
            guard !f.isCancelled, f.uuid != flight.uuid, f.arrival <= now, let link = Plan.connection(from: f, to: flight) else { return false }
            return link.gapMinutes > 0
        }
        .max { $0.arrival < $1.arrival }
    }
}

/// Die Zeile unter dem Titel: wozu die große Zahl gehört, und was daran nicht stimmt. Es gilt genau der erste zutreffende Fall.
struct HeadLine: Equatable {
    enum Tone: Equatable { case plain, strong, bad }

    /// „Heute“, nur vor der Verspätung; fällt weg, wenn es eng wird.
    var day = ""
    var text: String
    /// Datum, bei größter Schrift ohne: Dort steht es nur zum Vorlesen.
    var date = ""
    var flag = ""
    var tone = Tone.plain
    /// Tag und Ort, wenn `text` schon die Verspätung nennt: bei größter Schrift eine eigene Zeile darüber.
    var place = ""

    var spoken: String { [day, text, date, flag].filter { !$0.isEmpty }.joined(separator: ", ") }

    /// Die Verspätung hat dem Umstieg geschadet: Dann steht am Ende, was daraus folgt.
    static func connection(_ f: Flight, _ link: Plan.Connection?) -> (key: String, tone: Tone)? {
        guard let link, link.isDelayed, f.departureDelayMinutes > 0 else { return nil }
        switch link.buffer {
        case .gone: return ("state.gone", .bad)
        case .short: return ("state.short", .bad)
        case .tight: return ("state.tight", .strong)
        case .good, .planned: return nil
        }
    }

    static func of(_ f: Flight, link: Plan.Connection?, flights: [Flight], now: Date) -> HeadLine {
        let zone = f.originAirport?.timeZone, city = f.originAirport?.city ?? f.origin
        let days = f.departure.daysAhead(of: now, in: zone), late = f.departureDelayMinutes
        if TravelDay(f).inAir(now) { return HeadLine(text: T("hero.to", f.destinationAirport?.city ?? f.destination) + " · " + T("flights.underway")) }
        let title = f.departure.departureTitle(from: now, city: city, in: zone)
        if let state = connection(f, link) {
            return HeadLine(day: days <= 0 ? T("flights.today") : days == 1 ? T("flights.tomorrow") : "", text: T("flights.delayed", late.hoursMinutes),
                            flag: T(state.key), tone: state.tone, place: title)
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
        case .cancelled: return T("steps.riskNote", first.displayNumber)
        }
    }

    /// Bitte an die Airline zum Kopieren. Ohne Buchungscode entfällt der letzte Satz.
    static func letter(_ reason: Reason, first: Flight, next: Flight) -> String {
        let code = first.bookingCode.isEmpty ? next.bookingCode : first.bookingCode, gap = "\u{1}"
        let text = T(reason == .cancelled ? "steps.letterCancelled" : "steps.letter", first.displayNumber,
                     first.scheduledDeparture.fullDay(in: first.originAirport?.timeZone), next.displayNumber, code.isEmpty ? gap : code)
        guard let hole = text.range(of: gap), let stop = text.range(of: ". ", options: .backwards, range: text.startIndex..<hole.lowerBound) else { return text }
        return String(text[..<stop.lowerBound]) + "."
    }
}
