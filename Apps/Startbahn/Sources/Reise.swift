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
        for b in flights where !b.isSample && !b.isMissed && !b.isCancelled && belongs(f, before: b) {
            let others = flights.filter { n in
                !n.isSample && !n.isCancelled && !n.isMissed && !flights.contains { $0.replacedBy == n.uuid } && lostFlight(replacedBy: n, in: flights)?.uuid == b.uuid
            }
            if let new = others.min(by: { $0.scheduledDeparture < $1.scheduledDeparture }) { replace(b, with: new, in: flights, by: .app) }
        }
    }

    // MARK: Verlorener Anschluss

    /// Der Zubringer, der erst nach dem Abflug von `b` ankommt. `nil`, sobald ein anderer Flug rechtzeitig dort ist.
    static func lost(_ b: Flight, in flights: [Flight]) -> Flight? {
        guard !b.isCancelled, b.flew != true else { return nil }
        let feeders = flights.filter { $0.isSample == b.isSample && !$0.isCancelled && !$0.isMissed && belongs($0, before: b) }
        guard feeders.allSatisfy({ connection(from: $0, to: b)?.buffer == .gone }) else { return nil }
        return feeders.min { $0.arrival < $1.arrival }
    }

    /// Der Zubringer, mit dem der Umstieg zu `b` nach den eingetragenen Zeiten zu kurz ist: Ob es reichte, weiß nur, wer dabei war.
    static func tooShort(_ b: Flight, in flights: [Flight]) -> Flight? {
        guard !b.isCancelled, !b.isMissed, b.flew != true else { return nil }
        let feeders = flights.filter { $0.isSample == b.isSample && !$0.isCancelled && !$0.isMissed && belongs($0, before: b) }
        guard feeders.allSatisfy({ connection(from: $0, to: b)?.buffer.isAlarm == true }) else { return nil }
        return feeders.filter { connection(from: $0, to: b)?.buffer == .short }.max { $0.arrival < $1.arrival }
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

    /// Alle Flüge, die nach Plan mit `f` zusammenhängen (siehe `Trips`).
    static func trip(with f: Flight, in flights: [Flight]) -> [Flight] { Trips(flights).linked(with: f) }
}
