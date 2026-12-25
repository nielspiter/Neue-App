import Foundation

/// Alle Flüge nach Tag geordnet. Zu einer Reise gehört nur, was wenige Tage auseinanderliegt; so bleibt auch ein volles Logbuch schnell.
struct Timeline {
    private let all: [(at: Date, flight: Flight)]

    init(_ flights: [Flight]) { all = flights.map { (at: $0.scheduledDeparture, flight: $0) }.sorted { $0.at < $1.at } }

    /// Flüge bis fünf Tage vor und nach `f`, er selbst eingeschlossen.
    func around(_ f: Flight) -> [Flight] {
        let from = f.scheduledDeparture.addingTimeInterval(-5 * 86_400), to = f.scheduledDeparture.addingTimeInterval(5 * 86_400)
        var low = 0, high = all.count
        while low < high {
            let middle = (low + high) / 2
            if all[middle].at < from { low = middle + 1 } else { high = middle }
        }
        return all[low...].prefix(while: { $0.at <= to }).map { $0.flight }
    }
}

/// Mehrere Flüge, die nach Plan zusammengehören, und was daraus wird, wenn ein Anschluss verpasst ist.
extension Plan {
    // MARK: Ersatz

    /// Der eingetragene Ersatzflug für einen annullierten Flug: dieselbe Strecke, höchstens zwei Tage entfernt. Ist die Ankunft mit dem Ersatz
    /// schon eingetragen, muss er auch ungefähr dann gelandet sein; sonst ist es ein anderer Flug auf derselben Strecke.
    static func replacement(for c: Flight, in flights: [Flight]) -> Flight? {
        guard c.isCancelled, !c.isSample else { return nil }
        return flights.filter { f in
            guard f.uuid != c.uuid, !f.isSample, !f.isCancelled, !f.isMissed, f.origin == c.origin, f.destination == c.destination else { return false }
            if let arrived = c.actualArrival, abs(f.arrival.timeIntervalSince(arrived)) > 6 * 3600 { return false }
            return abs(f.departure.timeIntervalSince(c.scheduledDeparture)) < 2 * 86_400
        }
        .min { abs($0.departure.timeIntervalSince(c.scheduledDeparture)) < abs($1.departure.timeIntervalSince(c.scheduledDeparture)) }
    }

    /// Womit man statt eines verpassten Flugs weiterkam, bis zu dessen Ziel. Leer, wenn nichts eingetragen ist.
    static func route(of missed: Flight, in flights: [Flight]) -> [Flight] {
        var out: [Flight] = []
        var next = flights.first { $0.uuid == missed.replacedBy }
        while let f = next, out.count < 5, !out.contains(where: { $0.uuid == f.uuid }) {
            // Auch der neue Flug kann verpasst sein: Dann zählt, was ihn ersetzt hat.
            if f.isMissed, let other = f.replacedBy {
                next = flights.first { $0.uuid == other }
                continue
            }
            out.append(f)
            guard f.destination != missed.destination else { break }
            next = flights.filter { !$0.isMissed && !$0.isCancelled && belongs(f, before: $0) }.min { $0.scheduledDeparture < $1.scheduledDeparture }
        }
        // Führt der Weg nicht ans Ziel, gehört nur der neue Flug selbst dazu; was danach kommt, kann eine andere Reise sein.
        return out.last?.destination == missed.destination ? out : Array(out.prefix(1))
    }

    /// Neuer Flug statt des verpassten. Fliegt er gleich weiter bis zu einem späteren Ziel derselben Reise, sind auch die Flüge dazwischen verpasst.
    static func replace(_ missed: Flight, with new: Flight, in flights: [Flight]) {
        missed.replacedBy = new.uuid
        guard new.destination != missed.destination else { return }
        let legs = trip(with: missed, in: flights.filter { $0.uuid != new.uuid })
        guard let from = legs.firstIndex(where: { $0.uuid == missed.uuid }),
              let to = legs.lastIndex(where: { $0.destination == new.destination }), to > from else { return }
        for leg in legs[from...to] { leg.replacedBy = new.uuid }
    }

    /// Ein Flug wird gelöscht: Was er ersetzt hat, gilt wieder als offen.
    static func forget(_ f: Flight, in flights: [Flight]) {
        for other in flights where other.replacedBy == f.uuid { other.replacedBy = nil }
    }

    /// Ein von Hand eingetragener Flug auf der Strecke eines verlorenen Anschlusses, nach der Ankunft des ersten Flugs: Er ist der neue Anschluss.
    static func lostFlight(replacedBy new: Flight, in flights: [Flight]) -> Flight? {
        flights.first { b in
            guard !b.isSample, !b.isMissed, b.uuid != new.uuid, b.origin == new.origin, b.destination == new.destination, let a = lost(b, in: flights) else { return false }
            return new.scheduledDeparture > a.arrival && new.scheduledDeparture.timeIntervalSince(b.scheduledDeparture) < 2 * 86_400
        }
    }

    // MARK: Verlorener Anschluss

    /// Der Zubringer, der erst nach dem Abflug von `b` ankommt. `nil`, sobald ein anderer Flug rechtzeitig dort ist.
    static func lost(_ b: Flight, in flights: [Flight]) -> Flight? {
        guard !b.isCancelled else { return nil }
        let feeders = flights.filter { $0.isSample == b.isSample && !$0.isCancelled && !$0.isMissed && belongs($0, before: b) }
        guard feeders.allSatisfy({ connection(from: $0, to: b)?.buffer == .gone }) else { return nil }
        return feeders.min { $0.arrival < $1.arrival }
    }

    /// Was im Logbuch zählt: wirklich geflogen. Ein annullierter Flug mit eingetragenem Ersatz stünde sonst doppelt da, und wer den Anschluss
    /// verlor, saß nicht darin.
    static func flown(_ flights: [Flight], now: Date) -> [Flight] {
        let days = Timeline(flights)
        return flights.filter { f in
            guard !f.isSample, f.isFlown(now: now) else { return false }
            if f.isCancelled { return replacement(for: f, in: days.around(f)) == nil }
            return f.actualArrival != nil || lost(f, in: days.around(f)) == nil
        }
    }

    // MARK: Reise

    /// Alle Flüge, die nach Plan zu `f` gehören, in ihrer Reihenfolge: je unter 24 Stunden Umstieg und nie zurück an einen Ort der Reise, denn
    /// Hin- und Rückflug sind keine Anschlüsse. Eingetragener Ersatz steht nicht darin, er führt zu dem Flug, den er ersetzt.
    static func trip(with f: Flight, in flights: [Flight]) -> [Flight] {
        let own = flights.filter { !$0.isSample }
        var instead: [UUID: Flight] = [:]
        for m in own {
            let others = m.isMissed ? route(of: m, in: own) : replacement(for: m, in: own).map { [$0] } ?? []
            for o in others where instead[o.uuid] == nil { instead[o.uuid] = m }
        }
        var start = f
        for _ in 0..<5 { if let m = instead[start.uuid] { start = m } }
        let planned = own.filter { instead[$0.uuid] == nil }
        func after(_ a: Flight) -> Flight? { planned.filter { belongs(a, before: $0) }.min { $0.scheduledDeparture < $1.scheduledDeparture } }
        var legs = [start]
        var places: Set<String> = [start.origin, start.destination]
        while let last = legs.last, let next = after(last), !places.contains(next.destination) {
            legs.append(next)
            places.insert(next.destination)
        }
        while let head = legs.first,
              let before = planned.filter({ belongs($0, before: head) && after($0)?.uuid == head.uuid }).max(by: { $0.scheduledArrival < $1.scheduledArrival }),
              !places.contains(before.origin) {
            legs.insert(before, at: 0)
            places.insert(before.origin)
        }
        return legs
    }
}

/// Wofür unter „Rechte“ eine Zeile steht: ein Flug oder, wenn der Nutzer es so angibt, eine ganze Reise in einer Buchung.
///
/// Eine Buchung mit mehreren Flügen ist ein Ganzes: Ob die Verordnung gilt, richtet sich nach dem ersten Abflugort und dem letzten Ziel (EuGH,
/// 31.5.2018, C-537/17, Rn. 18, 19, 25); die Entfernung ist der Großkreis zwischen beiden (EuGH, 7.9.2017, C-559/16; für Annullierung und
/// Nichtbeförderung ebenso Art. 7 Abs. 1 letzter Satz), und die Verspätung zählt am letzten Ziel. Ob es eine Buchung ist, weiß die App nicht,
/// darum fragt sie. Beginnt die Reise außerhalb der EU und steigt man um, sagt sie nur dann etwas zu, wenn alle Abflüge außerhalb mit einer
/// EU-Airline waren; sonst heißt es „unklar“.
struct Claim {
    enum Booking: Equatable { case alone, open, together }

    /// Die geplanten Flüge, um die es geht.
    let legs: [Flight]
    let booking: Booking
    /// Alle, die nach Plan zusammengehören: Dann bleibt die Antwort „eine Buchung“ änderbar.
    let linked: [Flight]
    /// Mit diesem Flug kam man am Ziel an.
    let arriving: Flight
    /// Der gestörte Flug: Grund, Vorlauf und Ersatzflug gehören zu ihm.
    let subject: Flight
    /// Der Flug, bei dem es zählt, wer ihn durchgeführt hat.
    let carrierLeg: Flight
    let input: Eu261.Input
    let rights: Eu261.Result
    let rule: Eu261.DelayRule
    let isEstimate: Bool

    var first: Flight { legs[0] }
    /// Der letzte geplante Flug. Mit seiner geplanten Ankunft wird verglichen, und an ihm hängt, ob schon gefordert ist.
    var last: Flight { legs[legs.count - 1] }

    /// Ein Flug für sich.
    init(_ f: Flight, linked: [Flight] = []) {
        legs = [f]
        booking = .alone
        self.linked = linked
        arriving = f
        subject = f
        carrierLeg = f
        input = f.rightsInput
        rights = f.rights
        rule = Eu261.delayRule(f.rightsInput)
        isEstimate = f.arrivalIsEstimate
    }

    /// Was zu `f` gehört, nach der Antwort des Nutzers. Gefragt wird erst, wenn etwas schiefging und die Antwort etwas ändert.
    static func of(_ f: Flight, in flights: [Flight]) -> Claim {
        guard !f.isSample else { return Claim(f) }
        let legs = Plan.trip(with: f, in: flights)
        guard legs.count > 1 else { return Claim(f) }
        let answers = legs.dropFirst().map(\.bookedTogether)
        if answers.allSatisfy({ $0 == true }) { return Claim(legs, in: flights, booking: .together) }
        if answers.contains(nil), Self.matters(legs, in: flights) { return Claim(legs, in: flights, booking: .open) }
        return Claim(f, linked: answers.contains(nil) ? [] : legs)
    }

    private static func matters(_ legs: [Flight], in flights: [Flight]) -> Bool {
        let hit = legs.contains { $0.isCancelled || $0.isMissed || $0.disruption == .deniedBoarding || $0.arrivalDelayMinutes >= 180 || $0.departureEarlierMinutes > 60 }
        guard hit || legs.dropLast().contains(where: { Plan.missed(after: $0, in: legs) != nil }) else { return false }
        return Claim(legs, in: flights, booking: .together).rights.verdict != .none || legs.contains { $0.rights.verdict != .none }
    }

    /// Alle Flüge als ein Ganzes; `open`: noch ohne Antwort, also ohne Ergebnis.
    private init(_ legs: [Flight], in flights: [Flight], booking: Booking) {
        let first = legs[0], last = legs[legs.count - 1]
        let way = last.isMissed ? Plan.route(of: last, in: flights) : []
        let arriving = way.last.flatMap { $0.destination == last.destination ? $0 : nil } ?? last
        let broken = legs.first { $0.isCancelled || $0.disruption == .deniedBoarding }
        let late = legs.dropLast().first { Plan.missed(after: $0, in: legs) != nil }
        let latest = legs.max { $0.arrivalDelayMinutes < $1.arrivalDelayMinutes }
        let subject: Flight = broken ?? late ?? latest ?? last
        let a = first.originAirport, b = last.destinationAirport
        /// Abflüge außerhalb: Bei einer Reise in die EU zählt, wer sie flog. `nil` = offen.
        let outside = legs.filter { $0.originAirport?.inEU261Area == false }
        func applies(_ f: Flight) -> Bool? {
            guard let from = f.originAirport, let to = f.destinationAirport else { return nil }
            return Eu261.applies(from: from, to: to, airlineCode: f.airlineCode, airlineInEU: f.airlineInEU, carrier: f.carrier)
        }
        let carrierLeg = outside.first { applies($0) == nil } ?? outside.first ?? first

        var input = subject.rightsInput
        input.from = first.origin
        input.to = last.destination
        input.airlineCode = carrierLeg.airlineCode
        input.airlineInEU = carrierLeg.airlineInEU
        input.carrier = carrierLeg.carrier
        input.flightDate = first.scheduledDeparture
        input.departureEarlierMinutes = legs.map(\.departureEarlierMinutes).max() ?? 0
        let landing = Self.landing(legs, arriving: arriving, flights: flights)
        let whole = [.cancellation, .deniedBoarding].contains(input.disruption)
        // Eine Schätzung reicht nur für die Verspätung, nie für den Ersatzflug.
        let at: Date? = whole && landing.isEstimate ? nil : landing.at
        input.arrivalDelayMinutes = at.map { Int($0.timeIntervalSince(last.scheduledArrival) / 60) }
        if !whole { input.disruption = (input.arrivalDelayMinutes ?? 0) >= 15 ? .delay : .none }

        let isDoubtful: Bool
        if a == nil || b == nil || a?.inEU261Area == true { isDoubtful = false } else if b?.inEU261Area == true {
            isDoubtful = outside.contains { applies($0) == false }
        } else {
            isDoubtful = legs.contains { f in [f.originAirport, f.destinationAirport].contains { $0?.inEU261Area == true || $0?.country == "GB" } }
        }
        self.legs = legs
        self.booking = booking
        linked = legs
        self.arriving = arriving
        self.subject = subject
        self.carrierLeg = carrierLeg
        self.input = input
        rights = booking == .open ? Eu261.waiting(input) : isDoubtful ? Eu261.doubtful(input) : Eu261.evaluate(input)
        rule = isDoubtful ? .unclear : Eu261.delayRule(input)
        isEstimate = at != nil && landing.isEstimate
    }

    /// Ankunft am letzten Ziel: eingetragen, sonst aus dem Flug geschätzt, mit dem man weiterkam. Riss die Kette und steht nichts Neues da,
    /// weiß es niemand.
    private static func landing(_ legs: [Flight], arriving: Flight, flights: [Flight]) -> (at: Date?, isEstimate: Bool) {
        let last = legs[legs.count - 1]
        if let at = arriving.actualArrival ?? last.actualArrival { return (at, false) }
        if arriving.uuid != last.uuid { return (arriving.arrival, true) }
        let torn = legs.contains { $0.isCancelled || $0.isMissed } || Plan.lost(last, in: legs) != nil
        return torn ? (nil, false) : (last.estimatedArrival, last.estimatedArrival != nil)
    }

    /// Die geplanten Flüge und, wenn es ein anderer war, der Flug, mit dem man ankam.
    var shown: [Flight] { legs.contains { $0.uuid == arriving.uuid } ? legs : legs + [arriving] }

    // MARK: Antworten

    /// „Alle Flüge in einer Buchung?“ gilt für alle, die nach Plan zusammengehören.
    static func answer(_ together: Bool?, for legs: [Flight]) { for leg in legs.dropFirst() { leg.bookedTogether = together } }

    /// Wer flog, entscheidet nur bei einer Reise von außerhalb in die EU.
    var asksCarrier: Bool { Eu261.asksCarrier(from: first.originAirport, to: last.destinationAirport) }

    // MARK: Ankunft

    /// Es fehlt die echte Ankunft (siehe `Flight.awaitsArrival`), hier die am letzten Ziel.
    var awaitsArrival: Bool {
        guard booking != .alone else { return first.awaitsArrival }
        if rights.verdict == .needsArrival { return true }
        let early = input.departureEarlierMinutes > 60 && (input.arrivalDelayMinutes ?? 0) < 180
        guard booking == .together, isEstimate, !early else { return false }
        if [.counts, .unclear].contains(rule) { return true }
        guard rule == .outside, let a = first.originAirport, let b = last.destinationAirport else { return false }
        return Eu261.ukMayApply(from: a, to: b)
    }

    /// Vorher fragt niemand, wann man ankam.
    func hasLanded(_ now: Date) -> Bool { arriving.arrival <= now }

    /// Verspätung für die Bahn (siehe `Flight.delayOnRunway` und `delayMeasured`).
    var delayOnRunway: Int? { booking == .open ? nil : booking == .alone ? first.delayOnRunway : Eu261.runwayDelay(input, rights.verdict, rule) }
    var delayMeasured: Int? { booking == .open ? nil : booking == .alone ? first.delayMeasured : Eu261.measuredDelay(input, rights.verdict, rule) }

    // MARK: Gefordert

    var claimedAt: Date? { last.claimedAt }
    var replyBy: Date? { last.replyBy }

    // MARK: Namen

    /// „OS 111 + LH 400“.
    var numbers: String { legs.map { $0.displayNumber.unbroken }.joined(separator: " + ") }
    var route: String { (first.originAirport?.city ?? first.origin) + " → " + (last.destinationAirport?.city ?? last.destination) }
    var townRoute: String { (first.originAirport?.town ?? first.origin) + " → " + (last.destinationAirport?.town ?? last.destination) }
    var name: String { numbers + " " + route }
    var day: String { first.scheduledDeparture.shortDay(in: first.originAirport?.timeZone) }
}
