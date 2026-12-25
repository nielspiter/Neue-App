import Foundation

/// Die eine Stelle, die aus allen Flügen die Fälle für „Rechte“ bildet. Jeder eigene Flug steht in genau einem Fall, egal welchen man öffnet.
///
/// 1. Ersatz: Ein Flug, mit dem man statt eines annullierten oder verpassten weiterkam, gehört zu diesem. Bei einer Annullierung gilt das, wenn
///    der Nutzer es sagt, die eingetragene Ankunft dazu passt oder beide in dieselbe Reise passen; „Nein“ trennt sie immer.
/// 2. Plan: Es zählt, was zuletzt geplant war. Ein mindestens 14 Tage vorher annullierter Flug gehört nicht mehr dazu; was dann geplant war, rückt nach.
/// 3. Folge: Jeder Flug hat höchstens einen vor sich und einen nach sich: gleicher Flughafen, unter 24 Stunden.
/// 4. Aufenthalt: Er trennt die Folge. Kommt sie an einen Ort zurück, liegt er irgendwo dazwischen; gibt es dafür nur eine Stelle, ist es diese.
///    Sonst, und ab vier Stunden Umstieg, fragt die App. Hin- und Rückflug bleiben so auch in einer Buchung zwei Reisen (EuGH C-173/07).
/// 5. Buchung: Was übrig bleibt, ist nur in einer Buchung EINE Reise, sonst zählt jeder Flug für sich.
/// Gefragt wird nur, wenn etwas schiefging und es Geld geben könnte. Bis zur Antwort nennt der Fall keinen Betrag.
struct Trips {
    /// Nach dem ersten geplanten Abflug geordnet.
    let claims: [Claim]
    private let place: [UUID: Int]
    private let runs: [UUID: [Flight]]

    /// Ab so langem Umstieg kann es auch ein Aufenthalt gewesen sein.
    static let stay: TimeInterval = 4 * 3600

    init(_ flights: [Flight]) {
        let own = flights.filter { !$0.isSample }.map(Leg.init).sorted { ($0.out, $0.flight.number, $0.id.uuidString) < ($1.out, $1.flight.number, $1.id.uuidString) }
        let instead = Instead(own)
        let planned = own.filter { instead.owner[$0.id] == nil && !$0.flight.cancelledEarly }
        var found = own.filter { instead.owner[$0.id] == nil && $0.flight.cancelledEarly }.map { Claim($0.flight, instead: instead) }
        var runs: [UUID: [Flight]] = [:]
        for path in Self.paths(planned) {
            for run in Self.cut(path) {
                for f in run.legs { runs[f.uuid] = run.legs }
                found += Self.claims(run, instead)
            }
        }
        // Was zu keiner Reise gehört, etwa der neue Flug bei getrennter Buchung, steht für sich.
        let known = Set(found.flatMap { $0.flights.map(\.uuid) })
        found += own.filter { !known.contains($0.id) }.map { Claim($0.flight) }
        found.sort { ($0.first.scheduledDeparture, $0.first.number, $0.first.uuid.uuidString) < ($1.first.scheduledDeparture, $1.first.number, $1.first.uuid.uuidString) }
        var place: [UUID: Int] = [:]
        for (i, c) in found.enumerated() { for f in c.flights { place[f.uuid] = i } }
        claims = found
        self.place = place
        self.runs = runs
    }

    func claim(of f: Flight) -> Claim { place[f.uuid].map { claims[$0] } ?? Claim(f) }

    /// Die Fälle zu diesen Flügen, jeder einmal, in ihrer Reihenfolge.
    func claims(for flights: [Flight]) -> [Claim] {
        var seen: Set<Int> = []
        return flights.compactMap { f in place[f.uuid].flatMap { seen.insert($0).inserted ? claims[$0] : nil } }
    }

    /// Alle Flüge ohne Aufenthalt dazwischen, zu denen `f` nach Plan gehört.
    func linked(with f: Flight) -> [Flight] { runs[f.uuid] ?? [f] }

    // MARK: Folge

    /// Ein Flug mit dem, was für die Folge zählt, einmal gelesen: Das hält auch ein volles Logbuch schnell.
    struct Leg {
        let flight: Flight, id: UUID, from: String, to: String, out: Date, into: Date, isCancelled: Bool

        init(_ f: Flight) {
            flight = f
            id = f.uuid
            from = f.origin
            to = f.destination
            out = f.scheduledDeparture
            into = f.scheduledArrival
            isCancelled = f.isCancelled
        }

        func leads(to b: Leg) -> Bool {
            guard to == b.from, id != b.id else { return false }
            let gap = b.out.timeIntervalSince(into)
            return gap >= 0 && gap < 86_400
        }
    }

    private static func paths(_ planned: [Leg]) -> [[Flight]] {
        let leaving = Dictionary(grouping: planned, by: \.from)
        var before: [UUID: [Leg]] = [:]
        for a in planned {
            let all = (leaving[a.to] ?? []).filter { a.leads(to: $0) }
            guard let first = all.first else { continue }
            let next = first.isCancelled ? first : all.first { $0.isCancelled && $0.to == first.to } ?? first
            before[next.id, default: []].append(a)
        }
        var after: [UUID: Leg] = [:]
        var starts: [Leg] = []
        for b in planned {
            guard let all = before[b.id], let last = all.max(by: { $0.into < $1.into }) else { starts.append(b); continue }
            // Geplant war der annullierte, nicht der selbst besorgte auf derselben Strecke.
            let a = last.isCancelled ? last : all.filter { $0.isCancelled && $0.from == last.from }.max { $0.into < $1.into } ?? last
            after[a.id] = b
        }
        return starts.map { start in
            var path = [start]
            while let next = after[path[path.count - 1].id] { path.append(next) }
            return path.map(\.flight)
        }
    }

    // MARK: Aufenthalt

    /// Flüge ohne bekannten Aufenthalt dazwischen. `ask`: Vor diesem Flug ist noch offen, ob man nur umstieg.
    struct Run {
        let legs: [Flight]
        var ask: Int?
        /// Beantwortete Aufenthalte an seinen Enden und darin.
        var stays: [Flight] = []
    }

    private static func gap(_ legs: [Flight], _ i: Int) -> TimeInterval { legs[i].scheduledDeparture.timeIntervalSince(legs[i - 1].scheduledArrival) }

    /// Kommt die Folge an einen Ort zurück: alle Stellen dazwischen, an denen der Aufenthalt liegen kann.
    private static func loop(_ legs: [Flight]) -> [Int] {
        for k in legs.indices.dropFirst() {
            if let i = legs[..<k].lastIndex(where: { $0.origin == legs[k].destination }) { return Array(i + 1...k) }
        }
        return []
    }

    /// Wo der Aufenthalt sicher liegt, wenn die Folge an einen Ort zurückkommt; `nil`, wenn man fragen muss.
    private static func turn(_ legs: [Flight], _ loop: [Int]) -> Int? {
        func longest(_ all: [Int]) -> Int? { all.max { gap(legs, $0) < gap(legs, $1) } }
        if loop.count == 1 { return loop[0] }
        let apart = loop.filter { legs[$0].bookedTogether == false }
        if !apart.isEmpty { return longest(apart) }
        let free = loop.filter { legs[$0].stayed == nil }
        // Überall „nur umgestiegen“ kann nicht stimmen: Dann war es die längste Pause.
        return free.count == 1 ? free[0] : free.isEmpty ? longest(loop) : nil
    }

    static func cut(_ path: [Flight]) -> [Run] {
        var parts: [[Flight]] = [], legs: [Flight] = []
        for f in path {
            // Wieder an einem Ort der Reise und dort länger geblieben: Sie ist zu Ende.
            let home = f.stayed == nil && legs.contains { $0.origin == f.origin } && f.scheduledDeparture.timeIntervalSince(legs[legs.count - 1].scheduledArrival) >= stay
            if !legs.isEmpty, f.stayed == true || home {
                parts.append(legs)
                legs = []
            }
            legs.append(f)
            while true {
                let circle = loop(legs)
                guard !circle.isEmpty, let at = turn(legs, circle) else { break }
                parts.append(Array(legs[..<at]))
                legs = Array(legs[at...])
            }
        }
        parts.append(legs)
        let answered = path.filter { $0.stayed != nil }
        return parts.map { legs in
            let circle = loop(legs)
            let open = circle.isEmpty ? legs.indices.dropFirst().filter { legs[$0].stayed == nil && legs[$0].bookedTogether == nil && gap(legs, $0) >= stay }
                                      : circle.filter { legs[$0].stayed == nil }
            // Zuerst neben dem gestörten Flug fragen, dort die längste Pause.
            let near = open.filter { legs[$0].isDisturbed || legs[$0 - 1].isDisturbed }
            let ask = (near.isEmpty ? open : near).max { (gap(legs, $0), -$0) < (gap(legs, $1), -$1) }
            return Run(legs: legs, ask: ask, stays: answered.filter { s in legs.contains { $0.uuid == s.uuid || Plan.belongs($0, before: s) } })
        }
    }

    // MARK: Buchung

    private static func claims(_ run: Run, _ instead: Instead) -> [Claim] {
        let legs = run.legs
        if let ask = run.ask {
            guard matters(legs, instead) else { return legs.map { Claim($0, instead: instead, stays: run.stays) } }
            return [Claim(legs, instead: instead, booking: .open, stayAt: legs[ask], stays: run.stays)]
        }
        var parts: [[Flight]] = []
        for f in legs { if parts.isEmpty || f.bookedTogether == false { parts.append([f]) } else { parts[parts.count - 1].append(f) } }
        return parts.flatMap { part -> [Claim] in
            if part.count == 1 { return [Claim(part[0], instead: instead, linked: legs.count > 1 ? legs : [], stays: run.stays)] }
            if part.dropFirst().allSatisfy({ $0.bookedTogether == true }) { return [Claim(part, instead: instead, booking: .together, linked: legs, stays: run.stays)] }
            guard matters(part, instead) else { return part.map { Claim($0, instead: instead, stays: run.stays) } }
            return [Claim(part, instead: instead, booking: .open, linked: legs, stays: run.stays)]
        }
    }

    /// Nur fragen, wenn etwas schiefging und irgendeine Antwort zu Geld oder einer weiteren Frage führt.
    private static func matters(_ legs: [Flight], _ instead: Instead) -> Bool {
        guard legs.contains(where: \.isDisturbed) || legs.dropLast().contains(where: { Plan.missed(after: $0, in: legs) != nil }) else { return false }
        if legs.contains(where: { Claim($0, instead: instead).rights.verdict != .none }) { return true }
        for i in legs.indices {
            for j in legs.indices where j > i {
                if Claim(Array(legs[i...j]), instead: instead, booking: .together).rights.verdict != .none { return true }
            }
        }
        return false
    }
}

/// Womit man statt eines annullierten oder verpassten Flugs weiterkam.
struct Instead {
    private(set) var ways: [UUID: [Flight]] = [:]
    /// Für welchen Flug einer einsprang.
    private(set) var owner: [UUID: UUID] = [:]

    init(_ legs: [Trips.Leg]) {
        let own = legs.map(\.flight), days = Timeline(own)
        for m in own where m.isMissed || m.isCancelled {
            let near = days.around(m), way = m.isMissed ? Plan.route(of: m, in: near) : Self.standIn(for: m, in: near).map { [$0] } ?? []
            guard let first = way.first else { continue }
            // Zweimal annulliert, einmal Ersatz: Der zweite gehört zum ersten.
            if m.isCancelled, let other = owner[first.uuid] {
                owner[m.uuid] = other
                ways[other]?.insert(m, at: 0)
                continue
            }
            ways[m.uuid] = way
            for f in way where owner[f.uuid] == nil { owner[f.uuid] = m.uuid }
        }
        // Kommt der Ersatz erst nach dem Anschluss an, trug ein späterer Flug auf dessen Strecke weiter.
        for c in own where c.isCancelled && owner[c.uuid] == nil {
            guard let late = ways[c.uuid]?.last else { continue }
            let free = days.around(c).filter { owner[$0.uuid] == nil && !$0.isCancelled && !$0.isMissed }
            guard let next = free.first(where: { $0.actualArrival == nil && Plan.belongs(c, before: $0) }), late.scheduledArrival > next.scheduledDeparture else { continue }
            guard let other = free.first(where: { f in
                f.uuid != next.uuid && f.origin == next.origin && f.destination == next.destination && f.scheduledDeparture >= late.scheduledArrival
                    && f.scheduledDeparture.timeIntervalSince(next.scheduledDeparture) < 2 * 86_400
            }) else { continue }
            ways[next.uuid] = [other]
            owner[other.uuid] = next.uuid
        }
    }

    /// Der Ersatz für einen annullierten Flug, wenn es dafür einen Anhalt gibt: Nur dieselbe Strecke könnte auch eine andere Reise sein.
    private static func standIn(for c: Flight, in flights: [Flight]) -> Flight? {
        guard c.rerouted != false, !c.cancelledEarly, let r = Plan.replacement(for: c, in: flights) else { return nil }
        if c.rerouted == true || c.actualArrival != nil { return r }
        return flights.contains { x in
            guard x.uuid != c.uuid, x.uuid != r.uuid else { return false }
            return Plan.belongs(x, before: c) && Plan.belongs(x, before: r) || Plan.belongs(c, before: x) && Plan.belongs(r, before: x)
        } ? r : nil
    }

    /// Was für `f` einsprang, soweit es zu diesen Flügen gehört.
    func flights(for f: Flight, among legs: [Flight]) -> [Flight] {
        (ways[f.uuid] ?? []).filter { o in legs.contains { $0.uuid == owner[o.uuid] } }
    }
}

extension Flight {
    /// Mindestens 14 Tage vorher annulliert: Dafür gibt es nichts, und für die Reise zählt, was danach geplant war.
    var cancelledEarly: Bool { isCancelled && (cancellationNoticeDays ?? 0) >= 14 }

    /// Etwas ging schief, das Geld bedeuten kann.
    var isDisturbed: Bool { isCancelled || isMissed || disruption == .deniedBoarding || arrivalDelayMinutes >= 180 || departureEarlierMinutes > 60 }
}

/// Ein Fall unter „Rechte“: ein Flug oder eine ganze Reise in einer Buchung. Gebildet werden Fälle nur in `Trips`.
///
/// Eine Buchung mit mehreren Flügen ist ein Ganzes: Ob die Verordnung gilt, richtet sich nach dem ersten Abflugort und dem letzten Ziel (EuGH,
/// 31.5.2018, C-537/17, Rn. 18, 19, 25); die Entfernung ist der Großkreis zwischen beiden (EuGH, 7.9.2017, C-559/16; für Annullierung und
/// Nichtbeförderung ebenso Art. 7 Abs. 1 letzter Satz), und die Verspätung zählt am letzten Ziel. Gingen mehrere Dinge schief, zählt das mit dem
/// höchsten Betrag, und es zählt einmal. „Unklar“ heißt es nur, wo Anfang und Ende außerhalb liegen und man in der EU umstieg, oder wo auf dem
/// Weg in die EU eine Airline von außerhalb flog.
struct Claim {
    enum Booking: Equatable { case alone, open, together }

    /// Die geplanten Flüge, um die es geht.
    let legs: [Flight]
    /// Dazu alle, mit denen man stattdessen weiterkam. Kein Flug steht in zwei Fällen.
    let flights: [Flight]
    let booking: Booking
    /// Offen, ob man vor diesem Flug nur umstieg.
    let stayAt: Flight?
    /// Beantwortete Aufenthalte: Die Antwort bleibt änderbar.
    let stays: [Flight]
    /// Alle, die nach Plan zusammengehören: Dann bleibt die Antwort „eine Buchung“ änderbar.
    let linked: [Flight]
    /// Mit diesem Flug kam man am Ziel an.
    let arriving: Flight
    /// Der gestörte Flug: Grund, Vorlauf und Ersatzflug gehören zu ihm.
    let subject: Flight
    /// Der Flug, nach dessen Airline die App fragt.
    let carrierLeg: Flight
    /// Auf dem Weg in die EU: alle Abflüge außerhalb. Bei jedem zählt, wer flog.
    let outside: [Flight]
    let input: Eu261.Input
    let rights: Eu261.Result
    let rule: Eu261.DelayRule
    let isEstimate: Bool

    var first: Flight { legs[0] }
    /// Der letzte geplante Flug. Mit seiner geplanten Ankunft wird verglichen.
    var last: Flight { legs[legs.count - 1] }

    static func of(_ f: Flight, in flights: [Flight]) -> Claim { f.isSample ? Claim(f) : Trips(flights).claim(of: f) }

    /// Ein Flug für sich, ohne Ersatz.
    init(_ f: Flight, linked: [Flight] = [], stays: [Flight] = []) {
        legs = [f]
        flights = [f]
        booking = .alone
        stayAt = nil
        self.stays = Self.touching([f], stays)
        self.linked = linked
        arriving = f
        subject = f
        carrierLeg = f
        outside = f.asksCarrier ? [f] : []
        input = f.rightsInput
        rights = f.rights
        rule = Eu261.delayRule(f.rightsInput)
        isEstimate = f.arrivalIsEstimate
    }

    /// Ein Flug für sich; annulliert mit dem, was für ihn einsprang.
    init(_ f: Flight, instead: Instead, linked: [Flight] = [], stays: [Flight] = []) {
        if f.isCancelled, !instead.flights(for: f, among: [f]).isEmpty {
            self.init([f], instead: instead, booking: .alone, linked: linked, stays: stays)
        } else {
            self.init(f, linked: linked, stays: stays)
        }
    }

    private static func touching(_ legs: [Flight], _ stays: [Flight]) -> [Flight] {
        stays.filter { s in legs.contains { $0.uuid == s.uuid || Plan.belongs($0, before: s) } }
    }

    /// Alle Flüge als ein Ganzes; `open`: noch ohne Antwort, also ohne Ergebnis.
    init(_ legs: [Flight], instead: Instead, booking: Booking, stayAt: Flight? = nil, linked: [Flight] = [], stays: [Flight] = []) {
        let first = legs[0], last = legs[legs.count - 1]
        var flights = legs
        for f in legs.flatMap({ instead.flights(for: $0, among: legs) }) where !flights.contains(where: { $0.uuid == f.uuid }) { flights.append(f) }
        let arriving = instead.flights(for: last, among: legs).last { $0.destination == last.destination && !$0.isCancelled } ?? last
        let area = Area(legs)
        let landing = Self.landing(legs, arriving: arriving)
        let late = landing.at.map { Int($0.timeIntervalSince(last.scheduledArrival) / 60) }

        // Jede Störung für sich gerechnet; die mit dem höchsten Rang zählt, und nur sie.
        var best: Outcome?
        func judge(_ f: Flight, _ late: Int?) {
            let o = Outcome(f, late: late, isEstimate: landing.isEstimate, legs: legs, flights: flights, area: area)
            if best.map({ o.rank > $0.rank }) ?? true { best = o }
        }
        let broken = flights.filter { $0.isCancelled || $0.disruption == .deniedBoarding }
        broken.forEach { judge($0, late) }
        if broken.isEmpty {
            let cause = legs.dropLast().first { Plan.missed(after: $0, in: legs) != nil } ?? legs.max { $0.arrivalDelayMinutes < $1.arrivalDelayMinutes }
            judge(cause ?? last, late)
        }
        if let late {
            for f in flights where !f.isCancelled && !f.isMissed && f.disruption != .deniedBoarding && f.arrivalDelayMinutes >= 180 && Plan.lost(f, in: legs) == nil {
                // Der Ersatzflug hat seinen eigenen Plan (EuGH, 12.3.2020, C-832/18).
                let isLeg = legs.contains { $0.uuid == f.uuid }
                judge(f, isLeg ? late : f.uuid == arriving.uuid ? f.arrivalDelayMinutes : min(late, f.arrivalDelayMinutes))
            }
        }
        let found = best ?? Outcome(last, late: late, isEstimate: landing.isEstimate, legs: legs, flights: flights, area: area)

        self.legs = legs
        self.flights = flights
        self.booking = booking
        self.stayAt = stayAt
        self.stays = Self.touching(legs, stays)
        self.linked = linked
        self.arriving = arriving
        subject = found.subject
        carrierLeg = area.carrierLeg
        outside = area.asks ? area.outside : []
        input = found.input
        rights = booking == .open ? Eu261.waiting(found.input, stay: stayAt != nil) : found.rights
        rule = area.isDoubtful ? .unclear : Eu261.delayRule(found.input)
        isEstimate = found.isEstimate
    }

    /// Ankunft am letzten Ziel: eingetragen, sonst aus dem Flug geschätzt, mit dem man weiterkam. Riss die Kette und steht nichts Neues da,
    /// weiß es niemand.
    private static func landing(_ legs: [Flight], arriving: Flight) -> (at: Date?, isEstimate: Bool) {
        let last = legs[legs.count - 1]
        if let at = arriving.actualArrival ?? last.actualArrival { return (at, false) }
        if arriving.uuid != last.uuid { return (arriving.arrival, true) }
        let torn = legs.contains { $0.isCancelled || $0.isMissed } || Plan.lost(last, in: legs) != nil
        return torn ? (nil, false) : (last.estimatedArrival, last.estimatedArrival != nil)
    }

    // MARK: Wo die Verordnung gilt

    private struct Area {
        let outside: [Flight]
        let carrierLeg: Flight
        let isDoubtful: Bool
        /// Von außerhalb in die EU.
        let asks: Bool

        init(_ legs: [Flight]) {
            let first = legs[0], a = first.originAirport, b = legs[legs.count - 1].destinationAirport
            let outside = legs.filter { $0.originAirport?.inEU261Area == false }
            asks = Eu261.asksCarrier(from: a, to: b)
            func flownFromEU(_ f: Flight) -> Bool? {
                guard let from = f.originAirport, let b else { return nil }
                return Eu261.applies(from: from, to: b, airlineCode: f.airlineCode, airlineInEU: f.airlineInEU, carrier: f.carrier)
            }
            let foreign = asks ? outside.first { flownFromEU($0) == false } : nil
            carrierLeg = foreign ?? outside.first { flownFromEU($0) == nil } ?? outside.first ?? first
            self.outside = outside
            if asks { isDoubtful = foreign != nil } else if let a, let b, !a.inEU261Area, a.country != "GB", b.country != "GB" {
                isDoubtful = legs.contains { $0.originAirport?.inEU261Area == true || $0.destinationAirport?.inEU261Area == true }
            } else { isDoubtful = false }
        }
    }

    // MARK: Eine Störung

    private struct Outcome {
        let subject: Flight
        let input: Eu261.Input
        let rights: Eu261.Result
        let isEstimate: Bool

        init(_ f: Flight, late: Int?, isEstimate: Bool, legs: [Flight], flights: [Flight], area: Area) {
            let first = legs[0], whole = f.isCancelled || f.disruption == .deniedBoarding
            var i = f.rightsInput
            i.from = first.origin
            i.to = legs[legs.count - 1].destination
            i.airlineCode = area.carrierLeg.airlineCode
            i.airlineInEU = area.carrierLeg.airlineInEU
            i.carrier = area.carrierLeg.carrier
            i.flightDate = first.scheduledDeparture
            i.departureEarlierMinutes = legs.map(\.departureEarlierMinutes).max() ?? 0
            // Eine Schätzung reicht nur für die Verspätung, nie für den Ersatzflug.
            i.arrivalDelayMinutes = whole && isEstimate ? nil : late
            if !whole { i.disruption = (i.arrivalDelayMinutes ?? 0) >= 15 ? .delay : .none }
            // Der eingetragene Ersatz beantwortet, ob es einen gab und wann er abflog.
            if f.isCancelled, let r = flights.first(where: { r in
                !r.isCancelled && r.origin == f.origin && r.destination == f.destination && !legs.contains { $0.uuid == r.uuid }
            }) {
                i.rerouted = f.rerouted ?? true
                i.rerouteEarlierMinutes = f.rerouteEarlierMinutes ?? max(0, Int(f.scheduledDeparture.timeIntervalSince(r.departure) / 60))
            }
            subject = f
            input = i
            rights = area.isDoubtful ? Eu261.doubtful(i) : Eu261.evaluate(i)
            self.isEstimate = isEstimate && i.arrivalDelayMinutes != nil
        }

        /// Fehlt der Vorlauf einer Annullierung, steht noch nicht fest, was überhaupt geplant war: Diese Frage kommt zuerst.
        var rank: Int {
            if rights.amount > 0 { return 1000 + rights.amount }
            switch rights.verdict {
            case .needsNotice: return 3000
            case .none: return 0
            case .unclear, .ukRules: return 1
            default: return 500
            }
        }
    }

    // MARK: Antworten

    /// „Alle Flüge in einer Buchung?“ gilt für alle, die nach Plan zusammengehören. War die Reise schon als Ganzes gefordert, bleibt das bei
    /// jedem ihrer Flüge stehen, auch wenn die Antwort sie trennt.
    static func answer(_ together: Bool?, for legs: [Flight]) {
        if let last = legs.last, let at = last.claimedAt, legs.dropFirst().allSatisfy({ $0.bookedTogether == true }) {
            for leg in legs where leg.claimedAt == nil {
                leg.claimedAt = at
                leg.replyBy = last.replyBy
            }
        }
        for leg in legs.dropFirst() { leg.bookedTogether = together }
    }

    /// Wer flog, entscheidet nur bei einer Reise von außerhalb in die EU.
    var asksCarrier: Bool { Eu261.asksCarrier(from: first.originAirport, to: last.destinationAirport) }

    // MARK: Ankunft

    /// Es fehlt die echte Ankunft (siehe `Flight.awaitsArrival`), hier die am letzten Ziel.
    var awaitsArrival: Bool {
        guard flights.count > 1 else { return first.awaitsArrival }
        if rights.verdict == .needsArrival { return true }
        // Dass es Ersatz gab, steht schon da.
        if rights.verdict == .needsReroute, input.rerouted == true, input.arrivalDelayMinutes == nil { return true }
        let early = input.departureEarlierMinutes > 60 && (input.arrivalDelayMinutes ?? 0) < 180
        guard booking != .open, isEstimate, !early else { return false }
        if [.counts, .unclear].contains(rule) { return true }
        guard rule == .outside, let a = first.originAirport, let b = last.destinationAirport else { return false }
        return Eu261.ukMayApply(from: a, to: b)
    }

    /// Vorher fragt niemand, wann man ankam.
    func hasLanded(_ now: Date) -> Bool { arriving.arrival <= now }

    /// Verspätung für die Bahn (siehe `Flight.delayOnRunway` und `delayMeasured`).
    var delayOnRunway: Int? { booking == .open ? nil : flights.count == 1 ? first.delayOnRunway : Eu261.runwayDelay(input, rights.verdict, rule) }
    var delayMeasured: Int? { booking == .open ? nil : flights.count == 1 ? first.delayMeasured : Eu261.measuredDelay(input, rights.verdict, rule) }

    // MARK: Gefordert

    private var claimed: [Flight] { flights.filter { $0.claimedAt != nil } }

    /// Schon gefordert, ganz oder zum Teil: Dann zählt der Fall nicht mehr zur Summe. Ältere Fassungen vermerkten das nur an einem Flug.
    var claimedAt: Date? { last.claimedAt ?? claimed.compactMap(\.claimedAt).min() }
    var replyBy: Date? { last.claimedAt != nil ? last.replyBy : claimed.min { ($0.claimedAt ?? .distantFuture) < ($1.claimedAt ?? .distantFuture) }?.replyBy }

    /// Nur für diese Flüge gefordert, nicht für die ganze Reise. Leer, wenn alles oder nichts gefordert ist.
    var claimedPart: [Flight] { flights.count > 1 && (last.claimedAt == nil || booking == .open) ? claimed : [] }

    /// Der Vermerk steht an jedem Flug des Falls, damit er eine andere Antwort und einen gelöschten Flug übersteht.
    func markClaimed(letterCopied: Bool, now: Date = .now) { flights.forEach { $0.markClaimed(letterCopied: letterCopied, now: now) } }
    func unmarkClaimed() { flights.forEach { $0.unmarkClaimed() } }

    // MARK: Namen

    /// „OS 111 + LH 400“.
    var numbers: String { Self.numbers(legs) }
    static func numbers(_ flights: [Flight]) -> String { flights.map { $0.displayNumber.unbroken }.joined(separator: " + ") }
    var route: String { places { $0?.city } }
    var townRoute: String { places { $0?.town } }

    /// „Wien → New York JFK“; ist der Aufenthalt offen, mit diesem Ort dazwischen, sonst stünde bei Hin- und Rückflug „Wien → Wien“ da.
    private func places(_ name: (Airport?) -> String?) -> String {
        let via = stayAt.map { [name($0.originAirport) ?? $0.origin] } ?? []
        return ([name(first.originAirport) ?? first.origin] + via + [name(last.destinationAirport) ?? last.destination]).joined(separator: " → ")
    }

    var name: String { numbers + " " + route }
    var day: String { first.scheduledDeparture.shortDay(in: first.originAirport?.timeZone) }
}
