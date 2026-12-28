import Foundation

/// Was die Reiseregeln von einem Flug wissen müssen.
protocol Planned: AnyObject {
    var uuid: UUID { get }
    var origin: String { get }
    var destination: String { get }
    var scheduledDeparture: Date { get }
    var scheduledArrival: Date { get }
    var departure: Date { get }
    var arrival: Date { get }
    var actualArrival: Date? { get }
    var isSample: Bool { get }
    var isGrounded: Bool { get }
    var isMissed: Bool { get }
    var cancelledEarly: Bool { get }
    var rerouted: Bool? { get }
    var stayed: Bool? { get }
    var flew: Bool? { get }
    var replacedBy: UUID? { get }
}

extension Flight: Planned {}

/// Abschrift eines Flugs. Jede Angabe eines gespeicherten Flugs nachzuschlagen dauert; `Journey` fragt oft und liest darum jede nur einmal.
final class Leg: Planned {
    let flight: Flight
    let uuid: UUID, origin: String, destination: String
    let scheduledDeparture: Date, scheduledArrival: Date, departure: Date, arrival: Date, actualArrival: Date?
    let isSample: Bool, isGrounded: Bool, isMissed: Bool, cancelledEarly: Bool
    let rerouted: Bool?, stayed: Bool?, flew: Bool?, replacedBy: UUID?

    init(_ f: Flight) {
        flight = f
        (uuid, origin, destination) = (f.uuid, f.origin, f.destination)
        (scheduledDeparture, scheduledArrival, departure, arrival, actualArrival) = (f.scheduledDeparture, f.scheduledArrival, f.departure, f.arrival, f.actualArrival)
        (isSample, isGrounded, isMissed, cancelledEarly) = (f.isSample, f.isGrounded, f.isMissed, f.cancelledEarly)
        (rerouted, stayed, flew, replacedBy) = (f.rerouted, f.stayed, f.flew, f.replacedBy)
    }
}

/// Alle Flüge nach Tag geordnet. Zu einer Reise gehört nur, was wenige Tage auseinanderliegt; so bleibt auch ein volles Logbuch schnell.
struct Timeline<F: Planned> {
    private let all: [(at: Date, flight: F)]

    init(_ flights: [F]) { all = flights.map { (at: $0.scheduledDeparture, flight: $0) }.sorted { $0.at < $1.at } }

    /// Flüge bis fünf Tage vor und nach `f`, er selbst eingeschlossen.
    func around(_ f: F) -> [F] {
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
    // MARK: Wo eine neue Reise beginnt (`REISEREGEL.md`, Regel 4)

    /// Bringt `a` einen nach Plan zu `b`? Nur, solange man von dort nicht schon woandershin weiterflog: Der Flug vom Morgen führt nicht zum
    /// Rückflug am Abend. Fiel der Flug dazwischen aus, ist man noch dort.
    static func feeds<F: Planned>(_ a: F, _ b: F, in flights: [F]) -> Bool { belongs(a, before: b) && !wentOn(after: a, before: b, in: flights) }

    static func wentOn<F: Planned>(after a: F, before b: F, in flights: [F]) -> Bool {
        flights.contains {
            $0.uuid != b.uuid && $0.isSample == b.isSample && $0.origin == b.origin && $0.destination != b.destination && !$0.isGrounded && !$0.isMissed
                && $0.scheduledDeparture >= a.scheduledArrival && $0.scheduledDeparture < b.scheduledDeparture
        }
    }

    /// Kam man zwischen `c` und `f` nach Plan wieder dort an, wo beide beginnen? Dann gehören sie zu zwei Reisen, und keiner springt für den anderen
    /// ein, gleich welcher zuerst flog. Was ausfiel oder ohne einen abflog, brachte niemanden zurück. Fiel schon der Zubringer von `c` aus, kann ein
    /// späterer Flug dorthin dessen Ersatz sein und beweist nichts, außer er beginnt nach derselben Regel selbst neu. `except`: Flüge, von denen man
    /// das weiß.
    static func startsAnew<F: Planned>(_ f: F, after c: F, in flights: [F], except: (F) -> Bool = { _ in false }) -> Bool {
        let (first, second) = f.scheduledDeparture < c.scheduledDeparture ? (f, c) : (c, f)
        let back = flights.filter { x in
            x.uuid != c.uuid && x.uuid != f.uuid && x.isSample == f.isSample && !x.isGrounded && !x.isMissed && x.destination == second.origin && x.scheduledArrival <= second.scheduledDeparture
                && (first === c ? x.scheduledDeparture : x.scheduledArrival) >= first.scheduledDeparture && !except(x)
        }
        guard !back.isEmpty, first === c else { return !back.isEmpty }
        let torn = flights.filter { ($0.isGrounded || $0.isMissed) && belongs($0, before: c) }
        return back.contains { x in x.origin == c.destination || torn.allSatisfy { x.origin == $0.origin && startsAnew(x, after: $0, in: flights, except: except) } }
    }

    /// Derselbe Kalendertag am Abflugort, oder noch in der Nacht danach.
    static func isSameDay<F: Planned>(_ a: F, _ b: F) -> Bool {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = Airports.find(a.origin)?.timeZone ?? .current
        return cal.isDate(a.scheduledDeparture, inSameDayAs: b.scheduledDeparture) || abs(a.scheduledDeparture.timeIntervalSince(b.scheduledDeparture)) < 6 * 3600
    }

    // MARK: Ersatz

    /// Der eingetragene Ersatzflug für einen annullierten oder ohne den Nutzer abgeflogenen Flug, der nächste zuerst.
    static func replacement<F: Planned>(for c: F, in flights: [F]) -> F? { nearest(to: c, flights.filter { isReplacement($0, for: c, in: flights) && !isLongBefore($0, c) }) }

    /// Kann `f` der Ersatz für `c` sein: dieselbe Strecke, höchstens zwei Tage entfernt, dieselbe Reise?
    static func isReplacement<F: Planned>(_ f: F, for c: F, in flights: [F]) -> Bool { isSameRoute(f, c) && !startsAnew(f, after: c, in: flights) }

    /// Am Vorabend los kann noch der Ersatz sein. Noch früher ist es eher der Flug vom Tag davor: Das nimmt die App nicht an, sie fragt.
    static func isLongBefore<F: Planned>(_ f: F, _ c: F) -> Bool {
        c.actualArrival == nil && !c.cancelledEarly && c.scheduledDeparture.timeIntervalSince(f.departure) > 18 * 3600
    }

    /// Ist die Ankunft mit dem Ersatz schon eingetragen, muss er auch ungefähr dann gelandet sein; sonst ist es ein anderer Flug auf derselben Strecke.
    fileprivate static func isSameRoute<F: Planned>(_ f: F, _ c: F) -> Bool {
        guard c.isGrounded, !c.isSample, f.uuid != c.uuid, !f.isSample, !f.isGrounded, !f.isMissed, f.origin == c.origin, f.destination == c.destination else { return false }
        if let arrived = c.actualArrival, abs(f.arrival.timeIntervalSince(arrived)) > 6 * 3600 { return false }
        return abs(f.departure.timeIntervalSince(c.scheduledDeparture)) < 2 * 86_400
    }

    fileprivate static func nearest<F: Planned>(to c: F, _ flights: [F]) -> F? {
        flights.min { abs($0.departure.timeIntervalSince(c.scheduledDeparture)) < abs($1.departure.timeIntervalSince(c.scheduledDeparture)) }
    }

    /// Ein Ersatz auf anderer Strecke: über einen anderen Ort ans Ziel oder gleich bis zu einem späteren Ziel derselben Reise. `skipped`: die
    /// geplanten Flüge danach, die er mit abdeckt. `nil` auch, wenn mehrere Wege in Frage kommen: Dann weiß die App nicht, welcher es war.
    static func detour(for c: Flight, in flights: [Flight]) -> (way: [Flight], skipped: [Flight])? {
        guard c.isGrounded, !c.isSample else { return nil }
        let own = flights.filter { !$0.isSample && $0.uuid != c.uuid }, later = planned(after: c, in: own) { $0.stayed != true && $0.bookedTogether != false }
        let starts = own.filter { $0.origin == c.origin && $0.destination != c.destination && abs($0.departure.timeIntervalSince(c.scheduledDeparture)) < 2 * 86_400 && !startsAnew($0, after: c, in: own) }
        let found = ways(from: starts, to: c.destination, not: c.origin, later: later, in: own.filter { !$0.isGrounded && !$0.isMissed })
        guard found.count == 1, !found[0].skipped.contains(where: { $0.flew == true }) else { return nil }
        return found[0]
    }

    /// Zwei Flughäfen derselben Gegend, etwa Heathrow und Gatwick.
    static func isClose(_ a: String, _ b: String) -> Bool { a == b || Airports.distanceKm(a, b).map { $0 <= 100 } ?? false }

    /// Der Flug, der nach Plan auf `f` folgt.
    private static func next<F: Planned>(_ f: F, _ all: [F]) -> F? { all.filter { belongs(f, before: $0) }.min { $0.scheduledDeparture < $1.scheduledDeparture } }

    /// Was nach `c` in derselben Reise geplant war, bis sie an einen Ort zurückkommt.
    fileprivate static func planned<F: Planned>(after c: F, in own: [F], while goesOn: (F) -> Bool) -> [F] {
        var later: [F] = [], seen: Set<String> = [c.origin, c.destination]
        while let n = next(later.last ?? c, own), goesOn(n), seen.insert(n.destination).inserted { later.append(n) }
        return later
    }

    /// Alle Wege, die mit einem dieser Flüge beginnen und nach höchstens vier an `goal` oder einem späteren Ziel ankommen.
    fileprivate static func ways<F: Planned>(from starts: [F], to goal: String, not origin: String, later: [F], in free: [F]) -> [(way: [F], skipped: [F])] {
        var found: [(way: [F], skipped: [F])] = []
        for start in starts where free.contains(where: { $0.uuid == start.uuid }) {
            var way = [start]
            while way.count < 4 {
                let at = way[way.count - 1].destination
                if at == goal { found.append((way, [])); break }
                // Ein Flughafen neben dem ersten Ziel ist kein späteres: Dort kam man nur anders an.
                if !isClose(at, goal), let i = later.firstIndex(where: { $0.destination == at }) { found.append((way, Array(later[...i]))); break }
                guard let n = next(way[way.count - 1], free), n.destination != origin else { break }
                way.append(n)
            }
        }
        return found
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
    static func route<F: Planned>(of missed: F, in flights: [F]) -> [F] {
        var out: [F] = []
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
    /// Ein knapper Umstieg beweist nur am selben Tag etwas. `known`: Der Flug stand schon vorher da und kann zu einer anderen Reise gehören.
    static func lostFlight(replacedBy new: Flight, in flights: [Flight], known: Bool = false) -> Flight? {
        flights.first { b in
            guard !b.isSample, !b.isMissed, b.uuid != new.uuid, b.origin == new.origin, b.destination == new.destination,
                  new.scheduledDeparture > b.departure, new.scheduledDeparture.timeIntervalSince(b.scheduledDeparture) < 2 * 86_400 else { return false }
            let gone = lost(b, in: flights)
            guard let a = gone ?? (b.actualArrival == nil && isSameDay(b, new) ? tooShort(b, in: flights) : nil), new.scheduledDeparture > a.arrival else { return false }
            // Wer den Flug eben erst einträgt, kann den geplanten Rückweg nicht mehr angetreten haben.
            return !startsAnew(new, after: b, in: flights) { x in !known && x.origin == b.destination || flights.contains { $0.replacedBy == x.uuid } }
        }
    }

    /// Ein Flug kommt dazu: Auf der Strecke eines verlorenen Anschlusses ist er der neue. Zeigt er, dass ein früher eingetragener zu einer anderen Reise
    /// gehört, löst sich das wieder.
    static func add(_ f: Flight, to flights: [Flight]) {
        let all = flights.contains { $0.uuid == f.uuid } ? flights : flights + [f]
        if let lost = lostFlight(replacedBy: f, in: all) { replace(lost, with: f, in: all, by: .app) }
        relink(after: f, in: all)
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
                !n.isSample && !n.isGrounded && !n.isMissed && !flights.contains { $0.replacedBy == n.uuid } && lostFlight(replacedBy: n, in: flights, known: true)?.uuid == b.uuid
            }
            if let new = others.min(by: { $0.scheduledDeparture < $1.scheduledDeparture }) { replace(b, with: new, in: flights, by: .app) }
        }
    }

    // MARK: Verlorener Anschluss

    /// Der Zubringer, der erst nach dem Abflug von `b` ankommt. `nil`, sobald ein anderer Flug rechtzeitig dort ist.
    static func lost<F: Planned>(_ b: F, in flights: [F]) -> F? {
        guard !b.isGrounded, b.flew != true else { return nil }
        let feeders = flights.filter { $0.isSample == b.isSample && !$0.isGrounded && !$0.isMissed && feeds($0, b, in: flights) }
        guard feeders.allSatisfy({ connection(from: $0, to: b)?.buffer == .gone }) else { return nil }
        return feeders.min { $0.arrival < $1.arrival }
    }

    /// Der Zubringer, mit dem der Umstieg zu `b` nach den eingetragenen Zeiten zu kurz ist: Ob es reichte, weiß nur, wer dabei war.
    static func tooShort(_ b: Flight, in flights: [Flight]) -> Flight? {
        guard !b.isGrounded, !b.isMissed, b.flew != true else { return nil }
        let feeders = flights.filter { $0.isSample == b.isSample && !$0.isGrounded && !$0.isMissed && feeds($0, b, in: flights) }
        guard feeders.allSatisfy({ connection(from: $0, to: b)?.buffer.isAlarm == true }) else { return nil }
        return feeders.filter { connection(from: $0, to: b)?.buffer == .short }.max { $0.arrival < $1.arrival }
    }

    // MARK: Worin man sitzt (`Journey`)

    /// Die Flüge ohne die, an deren Stelle ein anderer eingetragen ist. Diese eine Regel gilt für Start, Gratis-Plätze, Erinnerungen und Logbuch.
    static func taken(_ flights: [Flight]) -> [Flight] { Journey(flights).taken }

    /// Setzt sich der Nutzer in diesen Flug? Nicht, wenn ein anderer an seiner Stelle eingetragen ist oder er weg ist, bevor man dort ankommt.
    static func isTaken(_ f: Flight, in flights: [Flight]) -> Bool {
        let j = Journey(flights)
        return !f.isGrounded && !f.isMissed && (f.actualArrival != nil || j.tooLate[f.uuid] == nil && j.taken.contains { $0.uuid == f.uuid })
    }

    /// Der Flug, mit dem man erst nach dem Abflug von `b` ankommt: ein verspäteter oder der Ersatz für einen ausgefallenen.
    static func gone(_ b: Flight, in flights: [Flight]) -> Flight? { Journey(flights).tooLate[b.uuid]?.flight }

    /// Was im Logbuch zählt: wirklich geflogen. Eine eingetragene Ankunft oder „geflogen“ gilt immer.
    static func flown(_ flights: [Flight], now: Date) -> [Flight] {
        let j = Journey(flights)
        // Einer ohne den Nutzer zählt nur, solange niemand eingetragen hat, womit es stattdessen weiterging.
        return flights.filter { !$0.isSample && $0.isFlown(now: now) && ($0.isGrounded ? j.ways[$0.uuid] == nil : j.seat($0) == .yes) }
    }

    /// Gelandet, und aus den Angaben geht nicht hervor, ob man darin saß: Das fragt die App, statt es zu behaupten.
    static func unsure(_ flights: [Flight], now: Date) -> [Flight] {
        let j = Journey(flights)
        return flights.filter { !$0.isSample && !$0.isGrounded && $0.isFlown(now: now) && j.seat($0) == .open }
    }

    /// Alle Flüge, die nach Plan mit `f` zusammenhängen (siehe `Trips`).
    static func trip(with f: Flight, in flights: [Flight]) -> [Flight] { Trips(flights).linked(with: f) }
}

/// In welchen Flügen man sitzt (`REISEREGEL.md`). Die Flüge werden einmal in der Reihenfolge ihres Plans durchgegangen; danach steht für jeden fest,
/// womit man an seinem Abflugort ankam und was ihn ersetzt. Von Zug und Bus weiß die App nichts: Wo es darauf ankommt, heißt die Antwort „offen“.
/// Für Geld genügt das nicht, dafür gilt `Instead`.
struct Journey {
    enum Seat { case yes, no, open }

    /// Womit es statt eines Flugs weiterging. `complete`: bis an sein Ziel oder weiter. Der letzte kann selbst ausgefallen sein, dann geht es um ihn.
    struct Way {
        let flights: [Leg]
        var skipped: [Leg] = []
        var complete = true
        var end: Leg { flights[flights.count - 1] }
    }

    private(set) var ways: [UUID: Way] = [:]
    /// Flüge, die man nicht mehr erreicht, und womit man dafür zu spät ankommt.
    private(set) var tooLate: [UUID: Leg] = [:]
    private let all: [Leg]
    private let days: Timeline<Leg>
    /// Alle, die für einen anderen einsprangen.
    private var used: Set<UUID> = []

    /// Bis hierhin zählt ein früherer Flug noch als Ersatz.
    static let earlier: TimeInterval = 12 * 3600

    /// Nichts fiel aus, nichts wurde verpasst, nichts ersetzt: Dann sitzt man in jedem Flug.
    private var isOrdinary: Bool { !hasGap && ways.isEmpty && tooLate.isEmpty }
    private let hasGap: Bool

    init(_ flights: [Flight]) {
        let flights = flights.map(Leg.init)
        all = flights
        hasGap = flights.contains { !$0.isSample && ($0.isGrounded || $0.isMissed) }
        let own = flights.filter { !$0.isSample }
        days = Timeline(own)
        used = Set(own.compactMap(\.replacedBy))
        for f in own.sorted(by: { $0.scheduledDeparture < $1.scheduledDeparture }) { solve(f) }
        // Beispiele: Ein verlorener Anschluss sieht dort aus wie ein echter.
        for f in flights where f.isSample { tooLate[f.uuid] = Plan.lost(f, in: flights) }
    }

    private mutating func solve(_ f: Leg) {
        guard ways[f.uuid] == nil else { return }
        let near = days.around(f)
        if f.isGrounded {
            if let w = instead(of: f, from: f.scheduledDeparture.addingTimeInterval(-Self.earlier), in: near) { put(w, for: f) }
        } else if f.replacedBy != nil {
            let way = Plan.route(of: f, in: near)
            if !way.isEmpty { put(Way(flights: way), for: f) }
        } else if Self.isOpen(f) {
            let came = arrivals(at: f, in: near)
            if let late = Plan.lost(f, in: near) ?? (came.contains { Self.there($0, at: f, soonest: true) < f.departure } ? nil : came.min { $0.arrival < $1.arrival }) {
                tooLate[f.uuid] = late
                if let w = instead(of: f, from: late.arrival, in: near) { put(w, for: f) }
            } else if isDoubtful(f, came, in: near), let new = instead(ofDoubtful: f, since: came.map(\.arrival).max(), in: near) {
                put(new, for: f)
            } else if let w = near.compactMap({ Plan.belongs($0, before: f) ? ways[$0.uuid] : nil }).first(where: { $0.end.isGrounded }),
                      let on = w.flights.dropLast().last, on.arrival >= f.departure {
                // Der Weg dorthin riss unterwegs, und schon sein erster Teil landet erst nach dem Abflug.
                put(Way(flights: w.flights), for: f)
            }
        }
    }

    /// Weder ausgefallen noch verpasst, und niemand hat gesagt, darin gesessen zu haben.
    private static func isOpen(_ f: Leg) -> Bool { !f.isGrounded && !f.isMissed && f.actualArrival == nil && f.flew != true }

    private mutating func put(_ w: Way, for f: Leg) {
        var w = w
        used.formUnion(w.flights.map(\.uuid))
        // Fiel auch der letzte Teil aus, geht es mit dessen Ersatz weiter.
        if w.end.isGrounded {
            solve(w.end)
            if let more = ways[w.end.uuid] { w = Way(flights: w.flights + more.flights, skipped: w.skipped + more.skipped, complete: more.complete) }
        }
        for x in [f] + w.skipped where ways[x.uuid] == nil { ways[x.uuid] = w }
    }

    private func isUsed(_ f: Leg) -> Bool { used.contains(f.uuid) }

    // MARK: Ankunft am Abflugort

    /// Der ausgefallene Flug, der nach Plan zu `f` führte: Knapp wurde der Umstieg erst durch seinen Ersatz.
    private func planned(_ f: Leg, _ near: [Leg]) -> Leg {
        let before = near.filter { Plan.belongs($0, before: f) }
        return before.filter { ways[$0.uuid] != nil }.max { $0.scheduledArrival < $1.scheduledArrival } ?? before.max { $0.scheduledArrival < $1.scheduledArrival } ?? f
    }

    /// Womit man statt der ausgefallenen Flüge an den Abflugort von `f` kam. Leer, wenn ihn ein gewöhnlicher Flug hinbringt oder es niemand weiß.
    private func arrivals(at f: Leg, in near: [Leg]) -> [Leg] {
        let before = near.filter { Plan.belongs($0, before: f) }
        guard before.contains(where: { ways[$0.uuid] != nil || tooLate[$0.uuid] != nil }) else { return [] }
        var out: [Leg] = []
        for a in before where !left(f, after: a, in: near) {
            if let end = ways[a.uuid]?.end {
                if end.isGrounded { return [] }
                // Endet der Ersatz anderswo in der Nähe, ist nur sicher, was bis dahin schon weg war.
                guard !isPart(f, of: a), end.destination == f.origin || Self.there(end, at: f, soonest: true) >= f.departure else { return [] }
                out.append(end)
            } else if let late = tooLate[a.uuid] {
                // Schon der davor ging ohne einen: Sicher weg ist auch dieser nur, wenn man bis dahin nicht einmal am Ort davor war.
                guard late.arrival >= f.departure else { return [] }
                out.append(late)
            } else if !a.isGrounded, !a.isMissed, !isUsed(a) { out.append(a) }
        }
        return out
    }

    private func isPart(_ f: Leg, of a: Leg) -> Bool { ways[a.uuid]?.flights.contains { $0.uuid == f.uuid } ?? false }

    /// Steht nicht fest, dass man `f` erreichte? Knapp, von einem Flughafen in der Nähe aus, oder der Zubringer fiel aus und nichts ist eingetragen.
    private func isDoubtful(_ f: Leg, _ came: [Leg], in near: [Leg]) -> Bool {
        guard !isOrdinary, f.stayed != true else { return false }
        if !came.isEmpty { return !came.contains { Plan.reaches(f, at: Self.there($0, at: f), after: planned(f, near)) } }
        let before = near.filter { !$0.cancelledEarly && Plan.feeds($0, f, in: near) }
        return !before.isEmpty && before.allSatisfy { a in
            if let end = ways[a.uuid]?.end { return end.isGrounded || end.destination != f.origin }
            return a.isGrounded || a.isMissed || tooLate[a.uuid] != nil
        }
    }

    /// Was zeigt, dass man in einem solchen Flug nicht saß: ein eingetragener Flug auf derselben Strecke noch am selben Tag, oder ein anderer Weg
    /// ans Ziel, der losging, als `f` noch in der Luft war.
    private func instead(ofDoubtful f: Leg, since: Date?, in near: [Leg]) -> Way? {
        let start = Swift.max(since ?? .distantPast, f.departure.addingTimeInterval(1))
        if let new = same(f, from: start, in: near.filter({ Plan.isSameDay(f, $0) })) { return Way(flights: [new]) }
        return instead(of: f, from: start, in: near.filter { $0.uuid == f.uuid || $0.departure >= start }).flatMap { $0.flights[0].departure < f.arrival ? $0 : nil }
    }

    /// Flog man nach der Ankunft mit `a` von dort schon wieder weg? Dann brachte dieser Flug einen nicht zu `f`.
    private func left(_ f: Leg, after a: Leg, in near: [Leg]) -> Bool {
        let landed = ways[a.uuid]?.end.arrival ?? a.arrival
        return near.contains {
            $0.uuid != f.uuid && $0.origin == f.origin && (hasLeft(instead: $0, after: landed, before: f)
                || !$0.isGrounded && ways[$0.uuid] == nil && tooLate[$0.uuid] == nil && !$0.isMissed && $0.departure >= landed && $0.departure < f.departure)
        }
    }

    /// Ging es statt mit `x` mit einem anderen Flug weg, auch von einem Flughafen in der Nähe? Dann war man danach nicht mehr dort.
    private func hasLeft(instead x: Leg, after landed: Date, before f: Leg) -> Bool {
        guard x.destination != f.destination, let w = ways[x.uuid], w.complete, !w.end.isGrounded, w.end.destination != f.origin else { return false }
        return w.flights[0].departure >= landed && w.end.departure < f.departure && !w.flights.contains { $0.uuid == f.uuid }
    }

    // MARK: Ersatz

    /// Womit es statt `c` weiterging, frühestens ab `start`: dieselbe Strecke, ein Weg über andere Orte, zuletzt einer mit Zug oder Bus dazwischen.
    private func instead(of c: Leg, from start: Date, in near: [Leg]) -> Way? {
        guard c.rerouted != false else { return nil }
        // Am Vorabend los: Der Weg zählt, wenn er erst danach ankommt.
        let able = near.filter { f in f.uuid != c.uuid && (f.isGrounded || !returned(to: c.origin, between: c, and: f, in: near)) }
        let later = Plan.planned(after: c, in: near) { $0.stayed != true }, free = able.filter { f in !f.isMissed && (f.isGrounded || ways[f.uuid] == nil) && !later.contains { $0.uuid == f.uuid } }
        func fits(_ w: (way: [Leg], skipped: [Leg])) -> Bool { w.way[w.way.count - 1].arrival >= start && w.way[0].departure >= start.addingTimeInterval(-Self.earlier) && !w.skipped.contains { $0.flew == true } }
        let starts = free.filter { $0.origin == c.origin && $0.destination != c.destination && $0.departure.timeIntervalSince(c.scheduledDeparture) < 2 * 86_400 }
        let flying = free.filter { !$0.isGrounded }, some = overland(c, from: start, later: later, in: flying)
        // Wer zuerst losfliegt, ist unterwegs: Der früheste Weg gilt, bei gleichem Beginn der, der ankam.
        var found = same(c, from: start, in: near).map { [Way(flights: [$0])] } ?? []
        found += Plan.ways(from: starts, to: c.destination, not: c.origin, later: later, in: flying).filter(fits).map { Way(flights: $0.way, skipped: $0.skipped) }
        found += Plan.ways(from: starts, to: c.destination, not: c.origin, later: later, in: free).filter(fits).compactMap { w in
            w.way.firstIndex { $0.isGrounded }.map { Way(flights: Array(w.way[...$0])) }
        }
        if let some, some.complete { found.append(some) }
        // Ist die Ankunft mit dem Ersatz eingetragen, muss er auch ungefähr dann gelandet sein.
        let fitting = found.filter { w in c.actualArrival.map { !w.skipped.isEmpty || w.end.isGrounded || abs(w.end.arrival.timeIntervalSince($0)) <= 6 * 3600 } ?? true }
        return fitting.min { $0.flights[0].departure < $1.flights[0].departure } ?? (some?.complete == false ? some : nil)
    }

    /// Dieselbe Strecke, höchstens zwei Tage entfernt.
    private func same(_ c: Leg, from start: Date, in near: [Leg]) -> Leg? {
        let some = near.filter { $0.arrival >= start && (c.isGrounded || $0.departure >= start) && !returned(to: c.origin, between: c, and: $0, in: near) }
        if c.isGrounded { return Plan.nearest(to: c, some.filter { Plan.isSameRoute($0, c) }) }
        return some.filter { f in
            f.uuid != c.uuid && f.origin == c.origin && f.destination == c.destination && !f.isGrounded && !f.isMissed && f.departure.timeIntervalSince(c.scheduledDeparture) < 2 * 86_400
        }
        .min { $0.departure < $1.departure }
    }

    /// War man zwischen `c` und `f` nach Plan wieder am Abflugort? Dann gehört `f` zu einer anderen Reise. Was für einen anderen einsprang oder
    /// ersetzt wurde, zählt nicht.
    private func returned(to place: String, between c: Leg, and f: Leg, in near: [Leg]) -> Bool {
        near.contains { x in
            guard x.uuid != c.uuid, x.uuid != f.uuid, x.destination == place, x.replacedBy == nil, !isUsed(x), ways[x.uuid] == nil else { return false }
            return Plan.startsAnew(f, after: c, in: [x])
        }
    }

    /// Ab oder zu einem anderen Flughafen in der Nähe. Jeder Flug führt näher ans Ziel; beginnt oder endet der Weg nicht dort, wo der Plan es
    /// vorsah, hilft nur die Nähe. Wie man dazwischen fuhr, weiß die App nicht, darum gilt das nie für Geld.
    private func overland(_ c: Leg, from start: Date, later: [Leg], in free: [Leg]) -> Way? {
        // Flüge mit eigenem Zubringer außerhalb dieses Wegs, und sei es Tage vorher, gehören zu einer anderen Reise.
        let near = days.around(c)
        func isLoose(_ f: Leg, _ way: [Leg]) -> Bool {
            f.stayed != true && !near.contains { x in
                x.uuid != c.uuid && x.destination == f.origin && x.scheduledArrival <= f.scheduledDeparture && x.replacedBy == nil && !isUsed(x) && !way.contains { $0.uuid == x.uuid }
                    && (Plan.belongs(x, before: f) || x.scheduledArrival > c.scheduledDeparture.addingTimeInterval(-86_400)) && !Plan.belongs(x, before: c)
            }
        }
        let there = near.filter { $0.destination == c.origin && !$0.isGrounded && !$0.isMissed && $0.arrival <= c.scheduledDeparture }.map(\.arrival).max()
        let start = Swift.max(start, there ?? start)
        var part: Way?
        for (i, goal) in ([c.destination] + later.map(\.destination)).enumerated() {
            guard let whole = Self.km(c.origin, goal), whole > 0 else { continue }
            var way: [Leg] = [], place = c.origin, at = start
            while way.count < 4, let last = Self.km(place, goal), last > 0 {
                let on = free.filter { f in
                    guard let from = Self.km(f.origin, goal), let to = Self.km(f.destination, goal), let ride = Self.km(place, f.origin) else { return false }
                    return f.departure >= at && f.departure.timeIntervalSince(way.last?.arrival ?? c.scheduledDeparture) < 86_400 && ride <= Self.ride && to < 0.9 * from && to < last && isLoose(f, way)
                }
                guard let f = on.min(by: { $0.departure < $1.departure }) else { break }
                way.append(f)
                (place, at) = (f.destination, f.arrival)
            }
            guard let first = way.first, let left = Self.km(place, goal), Self.close(c.origin, first.origin) || Self.close(place, goal) else { continue }
            if left <= Swift.min(300, whole / 2) { return Way(flights: way, skipped: later.prefix(i).filter { $0.departure < at && $0.flew != true }) }
            if Self.close(c.origin, first.origin) { part = Way(flights: way, complete: false) }
        }
        return part
    }

    /// So viele Kilometer fährt man höchstens, statt zu fliegen.
    private static let ride = 800.0
    private static func km(_ a: String, _ b: String) -> Double? { a == b ? 0 : Airports.distanceKm(a, b) }
    /// Wann man nach `a` am Abflugort von `f` steht. Landete man anderswo: eine halbe Stunde und 100 km in der Stunde. `soonest`: schneller geht es
    /// auch mit dem schnellsten Zug nicht, 20 Minuten und 200 km in der Stunde. Dazwischen weiß die App es nicht.
    private static func there(_ a: Leg, at f: Leg, soonest: Bool = false) -> Date {
        guard a.destination != f.origin, let way = km(a.destination, f.origin) else { return a.arrival }
        return a.arrival.addingTimeInterval(soonest ? 1200 + way * 18 : 1800 + way * 36)
    }
    private static func close(_ a: String, _ b: String) -> Bool { Plan.isClose(a, b) }

    // MARK: Antworten

    var taken: [Flight] { (ways.isEmpty ? all : all.filter { ways[$0.uuid] == nil || !Self.isOpen($0) }).map(\.flight) }

    /// Muss der Nutzer sich um den ausgefallenen Flug `c` nicht mehr kümmern? Ja, wenn der Ersatz bis ans Ziel eingetragen ist oder es jetzt um dessen
    /// ausgefallenen Teil geht. Führt er nur ein Stück weit, bis zu dessen Landung.
    func isArranged(_ c: Flight, now: Date) -> Bool {
        guard let w = ways[c.uuid] else { return false }
        if w.complete || w.end.isGrounded { return true }
        return w.end.arrival > now && (c.rerouted == true || w.flights[0].departure <= now)
    }

    /// `nil` für einen Flug, den diese Reise nicht kennt.
    func seat(_ f: Flight) -> Seat? {
        // Einmal der Reihe nach: Wer zu `f` führte, steht dann schon fest.
        if seats.known.isEmpty { for x in all.sorted(by: { $0.scheduledDeparture < $1.scheduledDeparture }) { seats.known[x.uuid] = seat(x, 0) } }
        return all.first { $0.flight === f }.flatMap { seats.known[$0.uuid] }
    }

    private final class Seats { var known: [UUID: Seat] = [:] }
    private let seats = Seats()

    private func seat(_ f: Leg, _ depth: Int) -> Seat {
        if let known = seats.known[f.uuid] { return known }
        if f.isGrounded || f.isMissed { return .no }
        if f.actualArrival != nil || f.flew == true { return .yes }
        if ways[f.uuid] != nil || tooLate[f.uuid] != nil { return .no }
        if isOrdinary { return .yes }
        guard depth < 8, f.stayed != true else { return .yes }
        // Zum Abflugort kam man nur mit einem dieser Flüge. Früh annullierte zählen nicht: Danach war etwas anderes geplant.
        let some = feeders(f)
        if some.isEmpty {
            // Von dort flog man schon weg. Riss in diesen Tagen etwas, ist ein Flug, der zum nächsten nicht passt, nur eine Vermutung.
            let near = days.around(f), isTorn = near.contains { $0.isGrounded || $0.isMissed || ways[$0.uuid] != nil || tooLate[$0.uuid] != nil }
            return isTorn && near.contains { Plan.belongs($0, before: f) } && isContradicted(f) ? .open : .yes
        }
        // Saß man nicht in dem Flug, der nach Plan zuletzt zu `f` führte, ist auch ein früherer nur eine Vermutung.
        let sure = some.filter { isCertain($0, for: f, depth + 1) }.max { $0.scheduledArrival < $1.scheduledArrival }
        if let sure, sure.actualArrival != nil || !some.contains(where: { $0.scheduledArrival > sure.scheduledArrival && seat($0, depth + 1) != .yes }) { return .yes }
        return some.contains { brought($0, to: f, depth + 1) } && !isContradicted(f) ? .yes : .open
    }

    /// Brachte `a` oder sein eingetragener Ersatz einen genau hin, oder sagt der Nutzer, dass er dort ankam? Alles andere ist nur angenommen.
    private func isCertain(_ a: Leg, for f: Leg, _ depth: Int) -> Bool {
        if let w = ways[a.uuid], w.complete, !w.end.isGrounded { return w.end.destination == f.origin && w.end.arrival < f.departure }
        if a.isGrounded || a.isMissed { return a.actualArrival.map { $0 < f.departure } ?? false }
        return seat(a, depth) == .yes && a.arrival < f.departure
    }

    /// Geht es am selben Tag danach anderswo weiter als dort, wo `f` landet? Dann saß man kaum darin. Beginnt später ein Flug dort, passt es doch.
    private func isContradicted(_ f: Leg) -> Bool {
        let later = days.around(f).filter {
            $0.uuid != f.uuid && $0.departure > f.departure && $0.departure.timeIntervalSince(f.departure) < 86_400 && !$0.isGrounded && !$0.isMissed && ways[$0.uuid] == nil && tooLate[$0.uuid] == nil
        }
        return !later.isEmpty && !later.contains { Self.close($0.origin, f.destination) && $0.departure > f.arrival }
    }

    private func feeders(_ f: Leg) -> [Leg] {
        let near = days.around(f)
        return near.filter { a in
            // Danach ging es nach Plan von dort schon wieder weg: Dieser Flug brachte einen nicht zu `f`.
            !a.cancelledEarly && Plan.belongs(a, before: f) && !near.contains {
                $0.uuid != f.uuid && $0.origin == f.origin && (hasLeft(instead: $0, after: a.arrival, before: f) || !$0.isGrounded && !$0.isMissed && ways[$0.uuid] == nil && $0.scheduledDeparture >= a.scheduledArrival && $0.scheduledDeparture < f.scheduledDeparture)
            }
        }
    }

    /// Stand man nach `a`, seinem Ersatz oder ohne ihn rechtzeitig am Abflugort von `f`?
    private func brought(_ a: Leg, to f: Leg, _ depth: Int) -> Bool {
        let missed = a.isGrounded || a.isMissed
        if !missed, seat(a, depth) == .yes { return a.arrival < f.departure }
        if let w = ways[a.uuid], w.complete, !w.end.isGrounded { return Self.there(w.end, at: f) < f.departure }
        if missed, let at = a.actualArrival { return at < f.departure }
        if missed, a.rerouted == true, ways[a.uuid] == nil { return true }
        // Dort, wo man hängen blieb, ist man ohnehin.
        if Self.close(stuck(a, depth), f.origin) { return true }
        // Ab vier Stunden Pause kann es ein Aufenthalt sein, wenn man auch ohne Flug dorthin kam.
        let pause = f.scheduledDeparture.timeIntervalSince(a.scheduledArrival), last = ways[a.uuid]?.end ?? a
        guard missed, !isUsed(a), f.stayed == nil, pause >= Trips.stay, seatBefore(a, depth) else { return false }
        return (Self.km(last.origin, f.origin) ?? 0) <= Swift.min(Self.ride, 100 * f.scheduledDeparture.timeIntervalSince(last.scheduledDeparture) / 3600)
    }

    /// Kam man wenigstens zum Abflugort von `a`?
    private func seatBefore(_ a: Leg, _ depth: Int) -> Bool {
        let some = feeders(a)
        return depth >= 8 || some.isEmpty || a.stayed == true || some.contains { brought($0, to: a, depth + 1) }
    }

    /// Wo die Kette riss, die zu `a` führte.
    private func stuck(_ a: Leg, _ depth: Int) -> String {
        if let w = ways[a.uuid], w.end.isGrounded { return w.end.origin }
        if let late = tooLate[a.uuid] { return late.destination }
        guard depth < 8, !seatBefore(a, depth), let before = feeders(a).max(by: { $0.scheduledArrival < $1.scheduledArrival }) else { return a.origin }
        return stuck(before, depth + 1)
    }
}
