import Foundation

/// Die eine Stelle, die aus allen Flügen die Fälle für „Rechte“ bildet. Jeder eigene Flug steht in genau einem Fall, egal welchen man öffnet.
///
/// GRUNDREGEL (Runde 12): Einen Betrag oder „kein Anspruch“ nennt die App nur in den sicher abgedeckten Fällen. Fehlt oder widerspricht eine
/// Angabe, fragt sie genau diese. Alles andere heißt „Hier kann ein Anspruch bestehen. Bitte prüfen lassen.“, ohne Betrag, Summe und Schreiben.
///
/// SICHER ABGEDECKT, jeweils für einen Flug oder für Flüge, die laut Nutzer eine Buchung ohne Aufenthalt dazwischen sind, mit eingetragener
/// Ankunft am letzten Ziel (geprüft in `Claim.checked`):
///  1. Alles geflogen: Die Ankunft am letzten Ziel entscheidet.
///  2. Anschluss verpasst, weil der Flug davor laut den eingetragenen Zeiten zu spät kam: ebenso, mit oder ohne eingetragenen neuen Flug.
///  3. EIN Flug annulliert, Vorlauf und Ersatz beantwortet. Kam der Ersatz aus eigenem Grund drei Stunden zu spät, zählt der höhere Betrag.
///  4. EIN Flug ohne den Nutzer abgeflogen (überbucht), Ersatz beantwortet: derselbe Weg wie 3, nur ohne die Frage nach dem Vorlauf.
///  5. Mindestens 14 Tage vorher umgebucht, danach alles geflogen und jeder Umstieg erreicht: Es zählt der neue Plan.
///  6. Nicht an Bord, weil ein Flug aus einer anderen Buchung oder Reise zu spät kam: kein Anspruch für diesen Flug.
/// NICHT sicher und darum „prüfen lassen“: mehrere Störungen, die verschiedene Beträge ergeben; ein verpasster Flug ohne erkennbaren Grund; zwei
/// verschiedene Ankünfte; widersprüchliche Antworten zum Aufenthalt; weitere Störungen nach einer frühen Umbuchung; Vorverlegung mit Kürzung.
///
/// Wie Fälle entstehen:
/// 1. Ersatz: Ein Flug, mit dem man statt eines annullierten, überbuchten oder verpassten weiterkam, gehört zu diesem. Außer beim verpassten gilt das, wenn
///    der Nutzer es sagt, die eingetragene Ankunft dazu passt oder beide in dieselbe Reise passen; „Nein“ trennt sie immer. Auch ein Umweg oder ein
///    Flug gleich bis zu einem späteren Ziel zählt, wenn der Nutzer sagt, dass es Ersatz gab (`Plan.detour`).
/// 2. Plan: Es zählt, was zuletzt geplant war. Ein mindestens 14 Tage vorher annullierter Flug gehört nicht mehr dazu; was dann geplant war, rückt nach.
/// 3. Folge: Jeder Flug hat höchstens einen vor sich und einen nach sich: gleicher Flughafen, unter 24 Stunden.
/// 4. Aufenthalt: Er trennt die Folge. Kommt sie an einen Ort zurück, liegt er irgendwo dazwischen; gibt es dafür nur eine Stelle, ist es diese.
///    Sonst, und ab vier Stunden Umstieg, fragt die App. Hin- und Rückflug bleiben so auch in einer Buchung zwei Reisen (EuGH C-173/07).
/// 5. Buchung, je Umstieg: Was übrig bleibt, ist nur in einer Buchung EINE Reise, sonst zählt jeder Flug für sich.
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
        let instead = Instead(own), nearby = Nearby(own.map(\.flight), instead)
        let planned = own.filter { instead.owner[$0.id] == nil && !$0.flight.cancelledEarly }
        var found = own.filter { instead.owner[$0.id] == nil && $0.flight.cancelledEarly }.map { Claim($0.flight, instead: instead) }
        var runs: [UUID: [Flight]] = [:]
        for path in Self.paths(planned) {
            let parts = Self.cut(path), answered = path.filter { $0.stayed != nil }
            // Was zwischen zwei Aufenthalten liegt, auch über getrennte Buchungen: Dort bleibt die Antwort zur Buchung änderbar.
            var trips: [[Flight]] = []
            for part in parts {
                if part.startsTrip || trips.isEmpty { trips.append([]) }
                trips[trips.count - 1] += part.legs
            }
            for trip in trips { for f in trip { runs[f.uuid] = trip } }
            for part in parts { found += Self.claims(part, run: runs[part.legs[0].uuid] ?? part.legs, stays: answered, instead, nearby) }
        }
        // Was zu keiner Reise gehört, etwa der neue Flug bei getrennter Buchung, steht für sich.
        let known = Set(found.flatMap { $0.flights.map(\.uuid) })
        found += own.filter { !known.contains($0.id) }.map { Claim($0.flight) }
        found = found.map { $0.checked(in: nearby) }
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
        let flight: Flight, id: UUID, from: String, to: String, out: Date, into: Date, isGrounded: Bool

        init(_ f: Flight) {
            flight = f
            id = f.uuid
            from = f.origin
            to = f.destination
            out = f.scheduledDeparture
            into = f.scheduledArrival
            isGrounded = f.isGrounded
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
            let next = first.isGrounded ? first : all.first { $0.isGrounded && $0.to == first.to } ?? first
            before[next.id, default: []].append(a)
        }
        var after: [UUID: Leg] = [:]
        var starts: [Leg] = []
        for b in planned {
            guard let all = before[b.id], let last = all.max(by: { $0.into < $1.into }) else { starts.append(b); continue }
            // Geplant war der, der ohne einen ging, nicht der Ersatz auf derselben Strecke.
            let a = last.isGrounded ? last : all.filter { $0.isGrounded && $0.from == last.from }.max { $0.into < $1.into } ?? last
            after[a.id] = b
        }
        return starts.map { start in
            var path = [start]
            while let next = after[path[path.count - 1].id] { path.append(next) }
            return path.map(\.flight)
        }
    }

    // MARK: Aufenthalt

    /// Flüge ohne bekannten Aufenthalt und ohne getrennte Buchung dazwischen.
    struct Part {
        let legs: [Flight]
        /// Vor diesem Flug ist noch offen, ob man nur umstieg.
        var ask: Int?
        /// Die Antworten widersprechen sich: Die Folge kommt zurück, und nirgends will jemand geblieben sein.
        var isTorn = false
        /// Beginnt nach einem Aufenthalt, nicht nur mit einer neuen Buchung.
        var startsTrip: Bool
    }

    private static func gap(_ legs: [Flight], _ i: Int) -> TimeInterval { legs[i].scheduledDeparture.timeIntervalSince(legs[i - 1].scheduledArrival) }

    /// Kommt die Folge an einen Ort zurück: alle Stellen dazwischen, an denen der Aufenthalt liegen kann.
    private static func loop(_ legs: [Flight]) -> [Int] {
        for k in legs.indices.dropFirst() {
            if let i = legs[..<k].lastIndex(where: { $0.origin == legs[k].destination }) { return Array(i + 1...k) }
        }
        return []
    }

    static func cut(_ path: [Flight]) -> [Part] {
        var pieces: [(legs: [Flight], starts: Bool)] = []
        var legs: [Flight] = [], starts = true
        for f in path {
            if let before = legs.last {
                // Wieder an einem Ort der Reise und dort länger geblieben, oder gleich wieder zurück: Dort lag sicher ein Aufenthalt.
                let home = f.stayed == nil && legs.contains { $0.origin == f.origin } && f.scheduledDeparture.timeIntervalSince(before.scheduledArrival) >= stay
                let stayed = f.stayed == true || home || before.origin == f.destination
                if stayed || f.bookedTogether == false {
                    pieces.append((legs, starts))
                    legs = []
                    starts = stayed
                }
            }
            legs.append(f)
        }
        pieces.append((legs, starts))
        return pieces.flatMap { split($0.legs, starts: $0.starts) }
    }

    private static func split(_ all: [Flight], starts: Bool) -> [Part] {
        var out: [Part] = [], legs = all, starts = starts, isTorn = false
        var open: [Int] = []
        while true {
            let circle = loop(legs)
            if circle.isEmpty {
                open = legs.indices.dropFirst().filter { legs[$0].stayed == nil && gap(legs, $0) >= stay }
                break
            }
            open = circle.filter { legs[$0].stayed == nil }
            if open.count > 1 { break }
            guard let at = open.first else { isTorn = true; break }
            // Nur noch eine Stelle möglich.
            out.append(Part(legs: Array(legs[..<at]), startsTrip: starts))
            legs = Array(legs[at...])
            starts = true
        }
        // Zuerst neben dem gestörten Flug fragen, dort die längste Pause.
        let near = open.filter { legs[$0].isDisturbed || legs[$0 - 1].isDisturbed }
        let ask = (near.isEmpty ? open : near).max { (gap(legs, $0), -$0) < (gap(legs, $1), -$1) }
        out.append(Part(legs: legs, ask: ask, isTorn: isTorn, startsTrip: starts))
        return out
    }

    // MARK: Buchung

    private static func claims(_ part: Part, run: [Flight], stays: [Flight], _ instead: Instead, _ nearby: Nearby) -> [Claim] {
        let legs = part.legs, linked = run.count > 1 ? run : []
        // Ist ein Umstieg der Reise schon beantwortet, geht es je Umstieg weiter, und die Antwort bleibt auch bei einzelnen Flügen änderbar.
        let some = run.dropFirst().contains { $0.bookedTogether != nil }
        let single = legs.map { Claim($0, instead: instead, linked: some ? linked : [], stays: stays) }
        guard legs.count > 1 else { return single }
        if part.ask == nil, !part.isTorn, legs.dropFirst().allSatisfy({ $0.bookedTogether == true }) {
            return [Claim(legs, instead: instead, booking: .together, linked: linked, stays: stays)]
        }
        guard matters(legs, instead, nearby) else {
            // Gefragt wird nicht, aber als eine Buchung könnte die Verordnung für jeden dieser Flüge gelten.
            let counts = Claim(legs, instead: instead, booking: .together).rule != .outside
            return single.map { $0.within(counting: counts) }
        }
        if part.isTorn { return [Claim(legs, instead: instead, booking: .together, linked: linked, stays: stays, isTorn: true)] }
        if let ask = part.ask { return [Claim(legs, instead: instead, booking: .open, stayAt: legs[ask], linked: linked, stays: stays)] }
        return [Claim(legs, instead: instead, booking: .open, askLeg: some ? legs.dropFirst().first { $0.bookedTogether == nil } : nil, linked: linked, stays: stays)]
    }

    /// Nur fragen, wenn etwas schiefging und irgendeine Antwort zu Geld oder einer weiteren Frage führt.
    private static func matters(_ legs: [Flight], _ instead: Instead, _ nearby: Nearby) -> Bool {
        if legs.contains(where: \.isCancelled), nearby.wasRebooked(next: legs) { return true }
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

/// Womit man statt eines annullierten, überbuchten oder verpassten Flugs weiterkam.
struct Instead {
    private(set) var ways: [UUID: [Flight]] = [:]
    /// Für welchen Flug einer einsprang.
    private(set) var owner: [UUID: UUID] = [:]
    /// Geplante Flüge, die der Ersatz für einen früheren mit abdeckt.
    private(set) var skipped: Set<UUID> = []

    init(_ legs: [Trips.Leg]) {
        let own = legs.map(\.flight), days = Timeline(own)
        for m in own where m.isMissed || m.isGrounded {
            let near = days.around(m), same = m.isMissed ? Plan.route(of: m, in: near) : Self.standIn(for: m, in: near).map { [$0] } ?? []
            let other = same.isEmpty && !m.isMissed ? Self.detour(for: m, in: near) : nil
            let way = other?.way ?? same
            guard let first = way.first else { continue }
            // Zweimal ausgefallen, einmal Ersatz: Der zweite gehört zum ersten.
            if m.isGrounded, let other = owner[first.uuid] {
                owner[m.uuid] = other
                ways[other]?.insert(m, at: 0)
                continue
            }
            ways[m.uuid] = way
            for f in way where owner[f.uuid] == nil { owner[f.uuid] = m.uuid }
            for f in other?.skipped ?? [] {
                skipped.insert(f.uuid)
                if ways[f.uuid] == nil { ways[f.uuid] = way }
            }
        }
        // Kommt der Ersatz erst nach dem Anschluss an, trug ein späterer Flug auf dessen Strecke weiter.
        for c in own where c.isGrounded && owner[c.uuid] == nil {
            guard let late = ways[c.uuid]?.last else { continue }
            let near = days.around(c), free = near.filter { owner[$0.uuid] == nil && !$0.isGrounded && !$0.isMissed }
            guard let next = free.first(where: { $0.actualArrival == nil && Plan.belongs(c, before: $0) }), late.scheduledArrival > next.scheduledDeparture else { continue }
            guard let other = free.first(where: { f in
                f.uuid != next.uuid && f.origin == next.origin && f.destination == next.destination && f.scheduledDeparture >= late.scheduledArrival
                    && f.scheduledDeparture.timeIntervalSince(next.scheduledDeparture) < 2 * 86_400 && !Plan.startsAnew(f, after: next, in: near)
            }) else { continue }
            ways[next.uuid] = [other]
            owner[other.uuid] = next.uuid
        }
    }

    /// Der Ersatz für einen ausgefallenen Flug, wenn es dafür einen Anhalt gibt: Nur dieselbe Strecke könnte auch eine andere Reise sein. Kommen
    /// zwei Flüge in Frage, weiß die App nicht, welcher es war.
    private static func standIn(for c: Flight, in flights: [Flight]) -> Flight? {
        guard c.rerouted != false, !c.cancelledEarly, let r = Plan.replacement(for: c, in: flights), !isOtherTrip([r], than: c, in: flights) else { return nil }
        // Am Tag davor geflogen, und niemand hat gesagt, dass es Ersatz gab: Zurück kann man auch mit dem Zug gefahren sein. Erst fragen.
        if c.rerouted == nil, c.actualArrival == nil, r.departure < c.scheduledDeparture, !Plan.isSameDay(r, c) { return nil }
        guard !flights.contains(where: { $0.uuid != r.uuid && Plan.isReplacement($0, for: c, in: flights) }) else { return nil }
        return c.rerouted == true || c.actualArrival != nil || fits([r], for: c, in: flights) ? r : nil
    }

    /// Dasselbe für einen Ersatz auf anderer Strecke.
    private static func detour(for c: Flight, in flights: [Flight]) -> (way: [Flight], skipped: [Flight])? {
        guard c.rerouted != false, !c.cancelledEarly, let d = Plan.detour(for: c, in: flights), !Plan.isLongBefore(d.way[0], c),
              !isOtherTrip(d.way, than: c, in: flights) else { return nil }
        return c.rerouted == true || fits(d.way, for: c, in: flights) ? d : nil
    }

    /// War zwischen `c` und `f` schon der Weg zurück geplant und fiel auch er aus, kann ein Flug an einem anderen Tag die nächste Reise sein. Dann
    /// steht die Ankunft nicht fest, und die App fragt danach beim ausgefallenen Flug, statt die von `f` zu nehmen. Ein ausgefallener Ersatz für den
    /// Zubringer ist kein Weg zurück.
    private static func isOtherTrip(_ way: [Flight], than c: Flight, in flights: [Flight]) -> Bool {
        let f = way[0]
        if Plan.isSameDay(f, c) { return false }
        // Passt die eingetragene Ankunft zu diesem Weg, war er es.
        if let at = c.actualArrival, abs(way[way.count - 1].arrival.timeIntervalSince(at)) <= 6 * 3600 { return false }
        let (first, second) = f.scheduledDeparture < c.scheduledDeparture ? (f, c) : (c, f)
        let torn = flights.filter { ($0.isGrounded || $0.isMissed) && Plan.belongs($0, before: c) }
        return flights.contains { x in
            !x.isSample && (x.isGrounded || x.isMissed) && x.uuid != c.uuid && x.destination == c.origin && x.scheduledDeparture >= first.scheduledArrival
                && x.scheduledArrival <= second.scheduledDeparture && (x.origin == c.destination || !torn.contains { $0.origin == x.origin })
        }
    }

    /// Hängt an `c` und an diesem Ersatz derselbe Flug, davor oder danach?
    private static func fits(_ way: [Flight], for c: Flight, in flights: [Flight]) -> Bool {
        flights.contains { x in
            guard x.uuid != c.uuid, !way.contains(where: { $0.uuid == x.uuid }) else { return false }
            return Plan.belongs(x, before: c) && Plan.belongs(x, before: way[0]) || Plan.belongs(c, before: x) && Plan.belongs(way[way.count - 1], before: x)
        }
    }

    /// Was für `f` einsprang, soweit es zu diesen Flügen gehört.
    func flights(for f: Flight, among legs: [Flight]) -> [Flight] {
        (ways[f.uuid] ?? []).filter { o in legs.contains { $0.uuid == owner[o.uuid] } }
    }
}

/// Was die übrigen eigenen Flüge über einen Fall sagen: ob man überhaupt an Bord sein konnte und ob zwei Einträge einander widersprechen.
struct Nearby {
    private let days: Timeline<Flight>
    private let instead: Instead
    private let known: [UUID: Flight]

    init(_ own: [Flight], _ instead: Instead) {
        days = Timeline(own)
        known = Dictionary(own.map { ($0.uuid, $0) }, uniquingKeysWith: { a, _ in a })
        self.instead = instead
    }

    private func has(_ flights: [Flight], _ f: Flight) -> Bool { flights.contains { $0.uuid == f.uuid } }

    /// Wann man am Ziel von `x` war, mit welchem Flug auch immer. `nil`: Das weiß niemand.
    private func landing(_ x: Flight, _ depth: Int) -> Date? {
        guard depth < 8 else { return x.arrival }
        if x.isMissed || x.isGrounded {
            if let way = (instead.ways[x.uuid] ?? []).last(where: { $0.destination == x.destination && !$0.isGrounded }), way.uuid != x.uuid { return landing(way, depth + 1) }
            return x.actualArrival ?? Plan.replacement(for: x, in: days.around(x))?.arrival
        }
        if let at = x.actualArrival { return at }
        return x.flew != true && isHeld(x, depth: depth + 1) ? nil : x.arrival
    }

    private func catches(_ x: Flight, _ b: Flight, _ depth: Int = 0) -> Bool { landing(x, depth).map { Plan.reaches(b, at: $0, after: planned(x, before: b)) } ?? false }

    /// Mit welchem Flug der Umstieg zu `b` geplant war: Knapp wurde er erst durch den Ersatz für einen ausgefallenen. In einer Buchung hat die Airline auch den so geplant.
    private func planned(_ x: Flight, before b: Flight) -> Flight {
        guard b.bookedTogether != true, let old = instead.owner[x.uuid].flatMap({ known[$0] }), old.isGrounded, Plan.belongs(old, before: b) else { return x }
        return old
    }

    /// Kam man nach den eingetragenen Zeiten nicht rechtzeitig zu `b`? `gone`: erst, wenn `b` laut Plan schon weg war.
    func isHeld(_ b: Flight, gone: Bool = false, depth: Int = 0) -> Bool {
        let feeders = days.around(b).filter { $0.uuid != b.uuid && $0.destination == b.origin && $0.scheduledArrival <= b.scheduledDeparture }
        guard !feeders.isEmpty else { return false }
        return !feeders.contains { x in
            guard gone else { return catches(x, b, depth) }
            return landing(x, depth).map { $0 < b.departure } ?? true
        }
    }

    /// Ein ausgefallener Flug, dessen Ersatz einer von diesen sein könnte; gesagt hat das noch niemand.
    func undecided(_ flights: [Flight]) -> Flight? {
        flights.flatMap { f in
            days.around(f).filter { c in
                guard c.isGrounded, !has(flights, c), c.rerouted == nil, !c.cancelledEarly else { return false }
                return Plan.isReplacement(f, for: c, in: days.around(c)) || Plan.detour(for: c, in: days.around(c))?.way.contains { $0.uuid == f.uuid } == true
            }
        }
        .min { $0.scheduledDeparture < $1.scheduledDeparture }
    }

    /// Hängt an diesen Flügen einer, der mindestens 14 Tage vorher annulliert wurde?
    func wasRebooked(next legs: [Flight]) -> Bool {
        days.around(legs[0]).contains { old in old.cancelledEarly && legs.contains { Plan.belongs(old, before: $0) || Plan.belongs($0, before: old) } }
    }

    /// Mindestens 14 Tage vorher umgebucht, und danach ging noch etwas schief: Welche Reise dann galt, weiß die App nicht. Sicher ist es nur,
    /// wenn alle Flüge des Falls geflogen sind und jeder Umstieg nach den eingetragenen Zeiten passte.
    func isRebuilt(_ c: Claim) -> Bool {
        func apart(_ f: Flight?) -> Bool { f.map { $0.bookedTogether == false || $0.stayed == true } ?? false }
        let near = days.around(c.first)
        for old in near where old.cancelledEarly && !has(c.flights, old) {
            let successor = c.flights.first { Plan.isReplacement($0, for: old, in: near) }
            var before = near.filter { Plan.belongs($0, before: old) && $0.origin != old.destination && !apart(successor) }
            let after = near.filter { Plan.belongs(old, before: $0) && $0.destination != old.origin && !apart($0) }
            if apart(old) {
                // Der alte Flug war getrennt, der neue steht jetzt mit dem davor in einer Reise.
                if successor != nil, before.contains(where: { has(c.flights, $0) }) { return true }
                before = []
            }
            guard let new = successor else {
                if (before + after).contains(where: { has(c.flights, $0) }) { return true }
                continue
            }
            if before.isEmpty, after.isEmpty { continue }
            if c.flights.contains(where: { $0.isGrounded || $0.isMissed }) { return true }
            if !zip(c.legs, c.legs.dropFirst()).allSatisfy({ catches($0, $1) }) { return true }
            if after.contains(where: { !has(c.legs, $0) || !Plan.belongs(new, before: $0) }) { return true }
            if before.contains(where: { f in
                let was = old.scheduledDeparture.timeIntervalSince(f.scheduledArrival), now = new.scheduledDeparture.timeIntervalSince(f.scheduledArrival)
                return !has(c.legs, f) || !Plan.belongs(f, before: new) || new.stayed == nil && was >= Trips.stay && now < Trips.stay
            }) { return true }
        }
        return false
    }

    /// Zwei Flüge, von denen man nur in einem gesessen haben kann, und niemand hat gesagt, in welchem: der, nach dem zu fragen ist.
    func doubted(_ flights: [Flight]) -> Flight? {
        func aboard(_ f: Flight) -> Bool { !f.isGrounded && !f.isMissed }
        for f in flights where aboard(f) {
            for x in days.around(f) where x.uuid != f.uuid && x.origin == f.origin && aboard(x) && !has(flights, x) {
                let isFirst = f.departure <= x.departure, first = isFirst ? f : x, new = isFirst ? x : f
                // Zur selben Zeit in der Luft.
                if first.departure == new.departure || new.departure < first.arrival {
                    let open = first.flew != true ? first : new
                    if open.flew != true { return open }
                }
                // Ein neuer Flug auf der Strecke eines Anschlusses, den man nach den Zeiten nicht erreicht hat.
                if x.destination == f.destination, new.departure.timeIntervalSince(first.departure) < 2 * 86_400, first.flew != true, isHeld(first) { return first }
            }
        }
        return nil
    }
}

extension Flight {
    /// Mindestens 14 Tage vorher annulliert: Dafür gibt es nichts, und für die Reise zählt, was danach geplant war.
    var cancelledEarly: Bool { isCancelled && (cancellationNoticeDays ?? 0) >= 14 }

    /// Etwas ging schief, das Geld bedeuten kann.
    var isDisturbed: Bool { isGrounded || isMissed || arrivalDelayMinutes >= 180 || departureEarlierMinutes > 60 }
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
    /// Offen, ob dieser Flug mit dem davor in einer Buchung steht. `nil`: nach allen zusammen fragen.
    let askLeg: Flight?
    /// Beantwortete Aufenthalte: Die Antwort bleibt änderbar.
    let stays: [Flight]
    /// Alle, die nach Plan zusammengehören: Dann bleibt die Antwort „eine Buchung“ änderbar.
    let linked: [Flight]
    /// Mit diesem Flug kam man am Ziel an.
    let arriving: Flight
    /// Der Flug, nach dessen Airline die App fragt.
    let carrierLeg: Flight
    /// Auf dem Weg in die EU: alle Abflüge außerhalb. Bei jedem zählt, wer flog.
    let outside: [Flight]
    let isEstimate: Bool
    /// Der gestörte Flug: Grund, Vorlauf und Ersatzflug gehören zu ihm.
    private(set) var subject: Flight
    private(set) var input: Eu261.Input
    private(set) var rights: Eu261.Result
    let rule: Eu261.DelayRule
    /// Offen, ob der Nutzer in diesem Flug saß.
    private(set) var flewLeg: Flight?
    /// Der Ersatzflug war selbst mindestens drei Stunden zu spät: Dafür kann eine zweite Zahlung möglich sein (EuGH, 12.3.2020, C-832/18).
    private(set) var mayPayTwice = false
    /// Der Flug allein liegt vielleicht außerhalb der Verordnung, die ganze Reise in einer Buchung nicht, und nach der Buchung fragt niemand.
    private var tripCounts = false

    /// Jede Störung für sich gerechnet.
    private let outcomes: [Outcome]
    private let isTorn: Bool
    /// Zwei Ursachen: Neben dem ausgefallenen Flug riss auch ein verspäteter einen Umstieg.
    private let isTangled: Bool
    /// Womit man statt eines dieser Flüge weiterkam.
    private let ways: [UUID: [Flight]]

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
        askLeg = nil
        self.stays = Self.touching([f], stays)
        self.linked = linked
        arriving = f
        subject = f
        carrierLeg = f
        outside = f.asksCarrier ? [f] : []
        let input = f.rightsInput, rights = f.rights
        self.input = input
        self.rights = rights
        rule = Eu261.delayRule(input)
        isEstimate = f.arrivalIsEstimate
        outcomes = [Outcome(subject: f, input: input, rights: rights)]
        isTorn = false
        isTangled = false
        ways = [:]
    }

    /// Ein Flug für sich; annulliert oder überbucht mit dem, was für ihn einsprang.
    init(_ f: Flight, instead: Instead, linked: [Flight] = [], stays: [Flight] = []) {
        if f.isGrounded, !instead.flights(for: f, among: [f]).isEmpty {
            self.init([f], instead: instead, booking: .alone, linked: linked, stays: stays)
        } else {
            self.init(f, linked: linked, stays: stays)
        }
    }

    private static func touching(_ legs: [Flight], _ stays: [Flight]) -> [Flight] {
        stays.filter { s in legs.contains { $0.uuid == s.uuid || Plan.belongs($0, before: s) } }
    }

    /// Alle Flüge als ein Ganzes; `open`: noch ohne Antwort, also ohne Ergebnis.
    init(_ legs: [Flight], instead: Instead, booking: Booking, stayAt: Flight? = nil, askLeg: Flight? = nil, linked: [Flight] = [], stays: [Flight] = [],
         isTorn: Bool = false) {
        let last = legs[legs.count - 1]
        var flights = legs, ways: [UUID: [Flight]] = [:]
        for leg in legs {
            let way = instead.flights(for: leg, among: legs)
            if !way.isEmpty { ways[leg.uuid] = way }
            for f in way where !flights.contains(where: { $0.uuid == f.uuid }) { flights.append(f) }
        }
        let arriving = (ways[last.uuid] ?? []).last { $0.destination == last.destination && !$0.isGrounded } ?? last
        let area = Area(legs)
        let landing = Self.landing(legs, arriving: arriving)
        let late = landing.at.map { Int($0.timeIntervalSince(last.scheduledArrival) / 60) }

        var all: [Outcome] = [], isTangled = false
        func judge(_ f: Flight, _ late: Int?) { all.append(Outcome(f, late: late, isEstimate: landing.isEstimate, legs: legs, flights: flights, ways: ways, area: area)) }
        for f in flights where f.isGrounded { judge(f, late) }
        if all.isEmpty {
            judge(Self.cause(legs, ways), late)
        } else {
            for f in flights where !f.isGrounded && !f.isMissed && f.arrivalDelayMinutes >= 180 {
                // Wann man am Ziel war, weiß noch niemand: Davon hängt ab, was die Verspätung des Ersatzflugs wert ist.
                guard let late else {
                    if !legs.contains(where: { $0.uuid == f.uuid }) { judge(f, nil) }
                    continue
                }
                if let i = legs.firstIndex(where: { $0.uuid == f.uuid }) {
                    if i < legs.count - 1 {
                        if !Self.reached(i + 1, legs, ways) { isTangled = true }
                    } else if Self.reached(i, legs, ways) {
                        // Der letzte Flug kam aus eigenem Grund zu spät, nicht weil der davor ausfiel.
                        judge(f, late)
                    }
                } else {
                    // Der Ersatzflug hat seinen eigenen Plan (EuGH, 12.3.2020, C-832/18).
                    judge(f, f.uuid == arriving.uuid ? f.arrivalDelayMinutes : min(late, f.arrivalDelayMinutes))
                }
            }
        }
        // Der mit dem höchsten Rang zählt, und nur er; bei Gleichstand der erste.
        let found = all.dropFirst().reduce(all[0]) { $1.rank > $0.rank ? $1 : $0 }

        self.legs = legs
        self.flights = flights
        self.booking = booking
        self.stayAt = stayAt
        self.askLeg = askLeg
        self.stays = Self.touching(legs, stays)
        self.linked = linked
        self.arriving = arriving
        self.isTorn = isTorn
        self.isTangled = isTangled
        self.ways = ways
        outcomes = all
        subject = found.subject
        carrierLeg = area.carrierLeg
        outside = area.asks ? area.outside : []
        input = found.input
        rights = booking == .open ? Eu261.waiting(found.input, stay: stayAt != nil) : found.rights
        rule = area.isDoubtful ? .unclear : Eu261.delayRule(found.input)
        isEstimate = landing.isEstimate && found.input.arrivalDelayMinutes != nil
    }

    /// Ankunft am letzten Ziel: eingetragen, sonst aus dem Flug geschätzt, mit dem man weiterkam. Riss die Kette und steht nichts Neues da,
    /// weiß es niemand.
    private static func landing(_ legs: [Flight], arriving: Flight) -> (at: Date?, isEstimate: Bool) {
        let last = legs[legs.count - 1]
        if let at = arriving.actualArrival ?? last.actualArrival { return (at, false) }
        if arriving.uuid != last.uuid { return (arriving.arrival, true) }
        let torn = legs.contains { $0.isGrounded || $0.isMissed } || Plan.lost(last, in: legs) != nil
        return torn ? (nil, false) : (last.estimatedArrival, last.estimatedArrival != nil)
    }

    /// Der Flug, dessen Verspätung zählt: Nur ein wirklich verpasster Anschluss macht den davor zur Ursache.
    private static func cause(_ legs: [Flight], _ ways: [UUID: [Flight]]) -> Flight {
        var i = legs.count - 1
        while i > 0, legs[i].isMissed || Plan.lost(legs[i], in: legs) != nil || stranded(i, legs, ways) { i -= 1 }
        return legs[i]
    }

    /// Riss die Kette schon davor und steht kein neuer Flug da, saß man auch in `legs[i]` nicht, solange es niemand sagt.
    private static func stranded(_ i: Int, _ legs: [Flight], _ ways: [UUID: [Flight]]) -> Bool {
        guard i > 1, !legs[i].isGrounded, legs[i].flew != true, legs[i - 1].actualArrival == nil, ways[legs[i - 1].uuid] == nil else { return false }
        return legs[i - 1].isMissed || Plan.lost(legs[i - 1], in: legs) != nil || stranded(i - 1, legs, ways)
    }

    /// Mit den eingetragenen Zeiten kam man vom Flug davor (oder seinem Ersatz) rechtzeitig zu `legs[i]`.
    private static func reached(_ i: Int, _ legs: [Flight], _ ways: [UUID: [Flight]]) -> Bool {
        guard i > 0 else { return true }
        let a = legs[i - 1]
        // Kam man schon zum Flug davor nicht und trug nichts Neues ein, dann auch zu diesem nicht.
        if ways[a.uuid] == nil, a.actualArrival == nil, a.flew != true, !reached(i - 1, legs, ways) { return false }
        let way = (ways[a.uuid] ?? []).last { $0.destination == a.destination && !$0.isGrounded }
        let at = way?.arrival ?? (a.isGrounded || a.isMissed ? a.actualArrival : a.arrival)
        return at.map { Plan.reaches(legs[i], at: $0, after: a) } ?? false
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
            // Beginn in Großbritannien: Gilt EU-Recht nicht, dann die britische Regelung, wie bei einem einzelnen Flug.
            if a?.country == "GB" { isDoubtful = false } else if asks { isDoubtful = foreign != nil } else if let a, let b, !a.inEU261Area, b.country != "GB" {
                isDoubtful = legs.contains { $0.originAirport?.inEU261Area == true || $0.destinationAirport?.inEU261Area == true }
            } else { isDoubtful = false }
        }
    }

    // MARK: Eine Störung

    private struct Outcome {
        let subject: Flight
        let input: Eu261.Input
        let rights: Eu261.Result

        init(subject: Flight, input: Eu261.Input, rights: Eu261.Result) {
            self.subject = subject
            self.input = input
            self.rights = rights
        }

        init(_ f: Flight, late: Int?, isEstimate: Bool, legs: [Flight], flights: [Flight], ways: [UUID: [Flight]], area: Area) {
            let first = legs[0], whole = f.isGrounded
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
            // Der eingetragene Ersatz beantwortet, ob es einen gab und wann er abfliegen sollte.
            func isNew(_ r: Flight) -> Bool { !r.isGrounded && !legs.contains { $0.uuid == r.uuid } }
            if whole, let r = (ways[f.uuid] ?? []).first(where: isNew) ?? flights.first(where: { isNew($0) && $0.origin == f.origin && $0.destination == f.destination }) {
                i.rerouted = f.rerouted ?? true
                i.rerouteEarlierMinutes = f.rerouteEarlierMinutes ?? max(0, Int(f.scheduledDeparture.timeIntervalSince(r.scheduledDeparture) / 60))
            }
            self.init(subject: f, input: i, rights: area.isDoubtful ? Eu261.doubtful(i) : Eu261.evaluate(i))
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

        /// Verneint nur, weil der Grund außergewöhnlich war.
        var isExcused: Bool { input.cause == .extraordinary && (input.arrivalDelayMinutes ?? 0) >= 180 }
    }

    // MARK: Die Schranke

    /// Lässt einen Betrag und „kein Anspruch“ nur in den sicher abgedeckten Fällen durch (Liste ganz oben). Sonst stellt sie die eine Frage, die
    /// fehlt, oder sagt „prüfen lassen“.
    func checked(in nearby: Nearby) -> Claim {
        guard booking != .open, rights.verdict != .unknown else { return self }
        if isTorn { return advising }
        let verdict = rights.verdict, isNone = verdict == .none, whole = flights.filter(\.isGrounded)
        let aboard = flights.filter { !$0.isGrounded && !$0.isMissed }
        if first.isMissed {
            if isNone, flights.count > 1 || legs.count > 1 { return self }
            // Nicht an Bord, weil ein Flug davor aus einer anderen Buchung oder Reise zu spät kam: Dafür gibt es nichts.
            let known = nearby.isHeld(first) && whole.isEmpty && !aboard.contains { $0.arrivalDelayMinutes >= 180 }
            var c = self
            c.rights = known ? Eu261.nothing(input) : Eu261.advise(input)
            return c
        }
        if rights.amount > 0 || isNone, flights.contains(where: \.isDisturbed), nearby.isRebuilt(self) { return advising }
        // Kam ein möglicher Ersatz selbst drei Stunden zu spät, hängt auch das „kein Anspruch“ an der Frage, ob er einer war.
        if isNone, rule != .outside, aboard.contains(where: { $0.arrivalDelayMinutes >= 180 && $0.cause != .extraordinary }), let c = nearby.undecided(flights) { return asking(replacementOf: c) }
        if isNone, outcomes.allSatisfy({ $0.rights.verdict == .none }), !outcomes.contains(where: \.isExcused) { return self }

        // Saß man überhaupt darin?
        if first.isGrounded {
            if nearby.isHeld(first, gone: true) { return advising }
        } else if first.flew != true, nearby.isHeld(first) { return asking(first) }
        if let c = nearby.undecided(flights) { return asking(replacementOf: c) }
        if let f = nearby.doubted(flights) { return asking(f) }
        guard isNone || rights.amount > 0 else { return self }
        guard flights.count > 1 else { return settled }

        // Ein Anschluss fehlt, ohne dass die Zeiten sagen, warum.
        for (i, leg) in legs.enumerated() where leg.isMissed && !explains(i) { return advising }
        // Zwei verschiedene Ankünfte am letzten Ziel.
        if arriving.uuid != last.uuid, let one = arriving.actualArrival, let other = last.actualArrival, abs(one.timeIntervalSince(other)) > 15 * 60 { return advising }
        guard whole.isEmpty else {
            // Eine Annullierung und dazu ein Ersatzflug mit eigener Verspätung: Der höhere Betrag zählt. Sonst müssen alle dasselbe ergeben.
            let some = outcomes.filter { o in whole.count > 1 || legs.contains { $0.uuid == o.subject.uuid } && (o.subject.cause != .extraordinary || o.subject.disruption == .deniedBoarding) }
            return isTangled || Set(some.map(\.rights.amount)).count > 1 ? advising : settled
        }
        // Zwei Gründe, und an einem knappen Umstieg hängt, welcher zählt.
        for i in legs.indices.dropFirst() {
            let a = legs[i - 1], b = legs[i], differs = (a.cause == .extraordinary) != (b.cause == .extraordinary)
            guard differs, !a.isMissed, !b.isMissed, b.flew != true else { continue }
            if Plan.lost(b, in: legs) != nil || Self.stranded(i, legs, ways) ? b.cause != .unknown : Plan.missed(after: a, in: legs)?.uuid == b.uuid { return asking(b) }
        }
        let other = aboard.contains { f in
            f.arrivalDelayMinutes >= 180 && (f.cause == .extraordinary) != (subject.cause == .extraordinary) && !legs.contains { $0.uuid == f.uuid }
        }
        return other ? advising : settled
    }

    /// Ein ausgefallener Flug, von dessen Ersatz nur die Ankunft dasteht, und es gibt nichts oder nur die Hälfte: Ob der Ersatz selbst zu spät kam,
    /// kann die App dann nicht wissen (EuGH, 12.3.2020, C-832/18).
    var hidesReplacement: Bool {
        guard rule != .outside || tripCounts, rights.verdict == .none || rights.reduced else { return false }
        return legs.contains { $0.isGrounded && $0.rerouted != false && ways[$0.uuid] == nil }
    }

    fileprivate func within(counting trip: Bool) -> Claim {
        var c = self
        c.tripCounts = trip
        return c
    }

    private var advising: Claim {
        var c = self
        c.rights = Eu261.advise(input)
        return c
    }

    private func asking(_ f: Flight) -> Claim {
        var c = self
        c.rights = Eu261.asksFlew(input)
        c.flewLeg = f
        return c
    }

    /// Einer dieser Flüge könnte der Ersatz für `f` sein: erst fragen, ob es einen gab.
    private func asking(replacementOf f: Flight) -> Claim {
        var c = self, i = f.rightsInput
        i.arrivalDelayMinutes = nil
        i.rerouted = nil
        c.subject = f
        c.input = i
        c.rights = Eu261.asksRerouted(i)
        return c
    }

    private var settled: Claim {
        // Vorverlegt und zugleich gekürzt: Ob gekürzt werden darf, ist nicht sicher.
        if rights.amount > 0, rights.reduced, input.departureEarlierMinutes > 60 { return advising }
        var c = self
        // Beide müssen für sich etwas ergeben: der ausgefallene Flug und die eigene Verspätung des Ersatzflugs.
        let paid = outcomes.filter { $0.rights.amount > 0 }.map(\.subject)
        c.mayPayTwice = paid.contains(where: \.isGrounded) && paid.contains { f in !f.isGrounded && !legs.contains { $0.uuid == f.uuid } }
        return c
    }

    /// Riss die Kette vor `legs[i]` durch den Flug davor?
    private func explains(_ i: Int) -> Bool {
        guard i > 0 else { return false }
        let a = legs[i - 1]
        if a.isMissed || a.isGrounded || ways[a.uuid] != nil { return true }
        if a.actualArrival == nil, a.flew != true, explains(i - 1) { return true }
        return !Plan.reaches(legs[i], at: a.arrival, after: a)
    }

    // MARK: Antworten

    /// „Alle Flüge in einer Buchung?“ gilt für alle, die nach Plan zusammengehören. War die Reise schon als Ganzes gefordert, bleibt das bei
    /// jedem ihrer Flüge stehen, auch wenn die Antwort sie trennt. War nur der letzte Flug für sich gefordert, bleibt es bei ihm.
    static func answer(_ together: Bool?, for legs: [Flight]) {
        if let last = legs.last, let at = last.claimedAt, last.claimedAlone != true, legs.dropFirst().allSatisfy({ $0.bookedTogether == true }) {
            for leg in legs where leg.claimedAt == nil {
                leg.claimedAt = at
                leg.replyBy = last.replyBy
            }
        }
        for leg in legs.dropFirst() { leg.bookedTogether = together }
    }

    /// „Sind Sie mit … geflogen?“ Bei „Nein“ ist ein späterer eigener Flug auf derselben Strecke der neue. Eine andere Antwort löst das wieder.
    static func answerFlew(_ yes: Bool?, for f: Flight, in flights: [Flight]) {
        if f.link == .answer {
            f.replacedBy = nil
            f.link = nil
        }
        f.flew = yes
        if yes == true {
            // Vorher hieß es, man saß in keinem von beiden: Jetzt ist klar, womit es statt des früheren weiterging.
            let earlier = flights.filter { m in
                let gap = f.scheduledDeparture.timeIntervalSince(m.scheduledDeparture)
                return !m.isSample && m.flew == false && m.replacedBy == nil && m.origin == f.origin && m.destination == f.destination && gap > 0 && gap < 2 * 86_400
                    && !Plan.startsAnew(f, after: m, in: flights)
            }
            if !flights.contains(where: { $0.replacedBy == f.uuid }), let old = earlier.max(by: { $0.scheduledDeparture < $1.scheduledDeparture }) {
                Plan.replace(old, with: f, in: flights, by: .answer)
            }
        }
        guard yes == false else { return }
        let later = flights.filter { n in
            guard n.uuid != f.uuid, !n.isSample, !n.isGrounded, !n.isMissed, n.origin == f.origin, n.destination == f.destination else { return false }
            let gap = n.scheduledDeparture.timeIntervalSince(f.scheduledDeparture)
            return gap > 0 && gap < 2 * 86_400 && !flights.contains { $0.replacedBy == n.uuid } && !Plan.startsAnew(n, after: f, in: flights)
        }
        if let new = later.min(by: { $0.scheduledDeparture < $1.scheduledDeparture }) { Plan.replace(f, with: new, in: flights, by: .answer) }
    }

    /// Flüge mit beantworteter Frage, ob man darin saß: Die Antwort bleibt änderbar.
    var flewAnswers: [Flight] { legs.filter { $0.flew != nil || $0.link == .answer } }

    /// Wer flog, entscheidet nur bei einer Reise von außerhalb in die EU.
    var asksCarrier: Bool { Eu261.asksCarrier(from: first.originAirport, to: last.destinationAirport) }

    // MARK: Ankunft

    /// Es fehlt die echte Ankunft (siehe `Flight.awaitsArrival`), hier die am letzten Ziel.
    var awaitsArrival: Bool {
        // Erst muss feststehen, worum es geht; „prüfen lassen“ wartet auf nichts mehr.
        if [.needsFlew, .advise].contains(rights.verdict) || !flights.contains(where: { $0.uuid == subject.uuid }) { return false }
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

    /// Vorher fragt niemand, wann man ankam oder ob man mitflog.
    func hasLanded(_ now: Date) -> Bool { (flewLeg ?? arriving).arrival <= now }

    /// Verspätung für die Bahn (siehe `Flight.delayOnRunway` und `delayMeasured`).
    var delayOnRunway: Int? { isSettled ? flights.count == 1 ? first.delayOnRunway : Eu261.runwayDelay(input, rights.verdict, rule) : nil }
    var delayMeasured: Int? { isSettled ? flights.count == 1 ? first.delayMeasured : Eu261.measuredDelay(input, rights.verdict, rule) : nil }

    private var isSettled: Bool { booking != .open && ![.needsFlew, .advise].contains(rights.verdict) }

    // MARK: Gefordert

    private var claimed: [Flight] { flights.filter { $0.claimedAt != nil } }

    /// Schon gefordert, ganz oder zum Teil: Dann zählt der Fall nicht mehr zur Summe. Ältere Fassungen vermerkten das nur an einem Flug.
    var claimedAt: Date? { last.claimedAt ?? claimed.compactMap(\.claimedAt).min() }
    var replyBy: Date? { last.claimedAt != nil ? last.replyBy : claimed.min { ($0.claimedAt ?? .distantFuture) < ($1.claimedAt ?? .distantFuture) }?.replyBy }

    /// Nur für diese Flüge gefordert, nicht für die ganze Reise. Leer, wenn alles oder nichts gefordert ist.
    var claimedPart: [Flight] { flights.count > 1 && (last.claimedAt == nil || booking == .open) ? claimed : [] }

    /// Der Vermerk steht an jedem Flug des Falls, damit er eine andere Antwort und einen gelöschten Flug übersteht.
    func markClaimed(letterCopied: Bool, now: Date = .now) {
        for f in flights {
            f.markClaimed(letterCopied: letterCopied, now: now)
            f.claimedAlone = flights.count == 1
        }
    }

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
