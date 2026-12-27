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

/// Welcher Flug einen anderen ersetzt, und was daraus wird, wenn ein Anschluss verpasst ist. Wie daraus Fälle werden, steht nur in `Trips`.
extension Plan {
    // MARK: Ersatz

    /// Der eingetragene Ersatzflug für einen annullierten oder ohne den Nutzer abgeflogenen Flug: dieselbe Strecke, höchstens zwei Tage entfernt. Ist die Ankunft mit dem Ersatz
    /// schon eingetragen, muss er auch ungefähr dann gelandet sein; sonst ist es ein anderer Flug auf derselben Strecke.
    static func replacement(for c: Flight, in flights: [Flight]) -> Flight? {
        guard c.isGrounded, !c.isSample else { return nil }
        return flights.filter { f in
            guard f.uuid != c.uuid, !f.isSample, !f.isGrounded, !f.isMissed, f.origin == c.origin, f.destination == c.destination else { return false }
            if let arrived = c.actualArrival, abs(f.arrival.timeIntervalSince(arrived)) > 6 * 3600 { return false }
            return abs(f.departure.timeIntervalSince(c.scheduledDeparture)) < 2 * 86_400
        }
        .min { abs($0.departure.timeIntervalSince(c.scheduledDeparture)) < abs($1.departure.timeIntervalSince(c.scheduledDeparture)) }
    }

    /// Ein Ersatz auf anderer Strecke: über einen anderen Ort ans Ziel oder gleich bis zu einem späteren Ziel derselben Reise. `skipped`: die
    /// geplanten Flüge danach, die er mit abdeckt. `nil` auch, wenn mehrere Wege in Frage kommen: Dann weiß die App nicht, welcher es war.
    static func detour(for c: Flight, in flights: [Flight]) -> (way: [Flight], skipped: [Flight])? {
        guard c.isGrounded, !c.isSample else { return nil }
        let own = flights.filter { !$0.isSample && $0.uuid != c.uuid }, free = own.filter { !$0.isGrounded && !$0.isMissed }
        func next(_ f: Flight, _ all: [Flight]) -> Flight? { all.filter { belongs(f, before: $0) }.min { $0.scheduledDeparture < $1.scheduledDeparture } }
        var later: [Flight] = [], seen: Set<String> = [c.origin, c.destination]
        while let n = next(later.last ?? c, own), n.stayed != true, n.bookedTogether != false, seen.insert(n.destination).inserted { later.append(n) }
        var found: [(way: [Flight], skipped: [Flight])] = []
        for start in free where start.origin == c.origin && start.destination != c.destination && abs(start.departure.timeIntervalSince(c.scheduledDeparture)) < 2 * 86_400 {
            var way = [start]
            while way.count < 4 {
                let at = way[way.count - 1].destination
                if at == c.destination { found.append((way, [])); break }
                if let i = later.firstIndex(where: { $0.destination == at }) { found.append((way, Array(later[...i]))); break }
                guard let n = next(way[way.count - 1], free), n.destination != c.origin else { break }
                way.append(n)
            }
        }
        guard found.count == 1, !found[0].skipped.contains(where: { $0.flew == true }) else { return nil }
        return found[0]
    }

    /// Fiel ein Flug davor aus, kann der Ersatz gleich bis ans Ziel gegangen und vor dem Abflug des letzten Flugs gelandet sein.
    static func earliestArrival(of f: Flight, in flights: [Flight]) -> Date {
        var at = f
        for _ in 0..<4 {
            guard at.stayed != true, let a = flights.filter({ $0.isSample == f.isSample && belongs($0, before: at) }).max(by: { $0.scheduledArrival < $1.scheduledArrival }) else { break }
            if a.isGrounded || a.isMissed { return a.scheduledDeparture.addingTimeInterval(-86_400) }
            at = a
        }
        return f.earliestArrival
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
            next = flights.filter { !$0.isMissed && !$0.isGrounded && belongs(f, before: $0) }.min { $0.scheduledDeparture < $1.scheduledDeparture }
        }
        // Führt der Weg nicht ans Ziel, gehört nur der neue Flug selbst dazu; was danach kommt, kann eine andere Reise sein.
        return out.last?.destination == missed.destination ? out : Array(out.prefix(1))
    }

    /// Neuer Flug statt des verpassten. Fliegt er gleich weiter bis zu einem späteren Ziel derselben Reise, sind auch die Flüge dazwischen verpasst.
    /// `link`: von der App erkannt oder mit einer Antwort gesetzt, sonst vom Nutzer selbst eingetragen.
    static func replace(_ missed: Flight, with new: Flight, in flights: [Flight], by link: Flight.Link? = nil) {
        func set(_ f: Flight) {
            f.replacedBy = new.uuid
            f.link = link
            f.flew = nil
        }
        set(missed)
        guard new.destination != missed.destination else { return }
        let legs = trip(with: missed, in: flights.filter { $0.uuid != new.uuid })
        guard let from = legs.firstIndex(where: { $0.uuid == missed.uuid }),
              let to = legs.lastIndex(where: { $0.destination == new.destination }), to > from else { return }
        legs[from...to].forEach(set)
    }

    /// Ein Flug wird gelöscht: Was er ersetzt hat, gilt wieder als offen.
    static func forget(_ f: Flight, in flights: [Flight]) {
        for other in flights where other.replacedBy == f.uuid {
            other.replacedBy = nil
            other.link = nil
        }
    }

    /// Ein von Hand eingetragener Flug auf der Strecke eines verlorenen Anschlusses, nach der Ankunft des ersten Flugs: Er ist der neue Anschluss.
    /// War der Umstieg nur zu kurz, genügt ein späterer Flug auf derselben Strecke, solange niemand sagt, im ersten angekommen zu sein.
    static func lostFlight(replacedBy new: Flight, in flights: [Flight]) -> Flight? {
        flights.first { b in
            guard !b.isSample, !b.isMissed, b.uuid != new.uuid, b.origin == new.origin, b.destination == new.destination,
                  new.scheduledDeparture > b.departure, new.scheduledDeparture.timeIntervalSince(b.scheduledDeparture) < 2 * 86_400 else { return false }
            guard let a = lost(b, in: flights) ?? (b.actualArrival == nil ? tooShort(b, in: flights) : nil) else { return false }
            return new.scheduledDeparture > a.arrival
        }
    }

    /// Nach einer Änderung an `f`: Steht für einen Anschluss, der jetzt weg ist, schon ein neuer Flug da, gehören beide zusammen. Passt der Umstieg
    /// wieder, löst sich, was die App selbst verknüpft hat.
    static func relink(after f: Flight, in flights: [Flight]) {
        guard !f.isSample else { return }
        let linked = Dictionary(grouping: flights.filter { $0.link == .app && $0.replacedBy != nil }, by: \.replacedBy)
        for (id, old) in linked {
            guard let new = flights.first(where: { $0.uuid == id }) else { continue }
            old.forEach { $0.replacedBy = nil }
            let still = lostFlight(replacedBy: new, in: flights).map { b in old.contains { $0.uuid == b.uuid } } ?? false
            for b in old { if still { b.replacedBy = new.uuid } else { b.link = nil } }
        }
        for b in flights where !b.isSample && !b.isMissed && !b.isGrounded && belongs(f, before: b) {
            let others = flights.filter { n in
                !n.isSample && !n.isGrounded && !n.isMissed && !flights.contains { $0.replacedBy == n.uuid } && lostFlight(replacedBy: n, in: flights)?.uuid == b.uuid
            }
            if let new = others.min(by: { $0.scheduledDeparture < $1.scheduledDeparture }) { replace(b, with: new, in: flights, by: .app) }
        }
    }

    // MARK: Verlorener Anschluss

    /// Der Zubringer, der erst nach dem Abflug von `b` ankommt. `nil`, sobald ein anderer Flug rechtzeitig dort ist.
    static func lost(_ b: Flight, in flights: [Flight]) -> Flight? {
        guard !b.isGrounded, b.flew != true else { return nil }
        let feeders = flights.filter { $0.isSample == b.isSample && !$0.isGrounded && !$0.isMissed && belongs($0, before: b) }
        guard feeders.allSatisfy({ connection(from: $0, to: b)?.buffer == .gone }) else { return nil }
        return feeders.min { $0.arrival < $1.arrival }
    }

    /// Der Zubringer, mit dem der Umstieg zu `b` nach den eingetragenen Zeiten zu kurz ist: Ob es reichte, weiß nur, wer dabei war.
    static func tooShort(_ b: Flight, in flights: [Flight]) -> Flight? {
        guard !b.isGrounded, !b.isMissed, b.flew != true else { return nil }
        let feeders = flights.filter { $0.isSample == b.isSample && !$0.isGrounded && !$0.isMissed && belongs($0, before: b) }
        guard feeders.allSatisfy({ connection(from: $0, to: b)?.buffer.isAlarm == true }) else { return nil }
        return feeders.filter { connection(from: $0, to: b)?.buffer == .short }.max { $0.arrival < $1.arrival }
    }

    /// Was im Logbuch zählt: wirklich geflogen. Ein Flug, der ohne einen ging, stünde mit eingetragenem Ersatz sonst doppelt da, und wer den Anschluss
    /// verlor oder gar nicht zu ihm kam, saß nicht darin. Eine eingetragene Ankunft oder „geflogen“ gilt immer.
    static func flown(_ flights: [Flight], now: Date) -> [Flight] {
        let days = Timeline(flights), instead = Instead(flights.filter { !$0.isSample }.map(Trips.Leg.init))
        return flights.filter { f in
            guard !f.isSample, f.isFlown(now: now) else { return false }
            if f.isGrounded { return instead.ways[f.uuid] == nil && replacement(for: f, in: days.around(f)) == nil && detour(for: f, in: days.around(f)) == nil }
            return sat(f)
        }
        func sat(_ f: Flight, _ depth: Int = 0) -> Bool {
            if f.actualArrival != nil || f.flew == true { return true }
            guard depth < 8, instead.ways[f.uuid] == nil, !instead.skipped.contains(f.uuid) else { return depth >= 8 }
            let near = days.around(f)
            guard lost(f, in: near) == nil else { return false }
            // Zum Abflugort kam man nur mit einem dieser Flüge. Früh annullierte zählen nicht: Danach war etwas anderes geplant.
            let feeders = near.filter { !$0.isSample && !$0.cancelledEarly && belongs($0, before: f) }
            return feeders.isEmpty || feeders.contains { brought($0, to: f, depth + 1) }
        }
        /// Kam man mit `a` oder seinem Ersatz rechtzeitig zu `f`? Gab es einen Ersatz und weiß niemand, wann er ankam, gilt: ja.
        func brought(_ a: Flight, to f: Flight, _ depth: Int) -> Bool {
            guard a.isGrounded || a.isMissed else { return sat(a, depth) }
            let other = instead.ways[a.uuid]?.last ?? replacement(for: a, in: days.around(a))
            if let other, other.destination != a.destination { return true }
            guard let at = other?.arrival ?? a.actualArrival else { return a.rerouted == true }
            return at < f.departure
        }
    }

    /// Alle Flüge, die nach Plan mit `f` zusammenhängen (siehe `Trips`).
    static func trip(with f: Flight, in flights: [Flight]) -> [Flight] { Trips(flights).linked(with: f) }
}
