import Foundation

/// Das Bestzeit-Ich unterwegs: Wann war die Bestzeit an der Stelle, an der ich gerade bin?
///
/// Verglichen wird am selben Ort. Der eigene Weg läuft auf der Spur der Bestzeit mit und wird unterwegs sanft auf sie gezogen: Misst das GPS zu lang oder zu kurz,
/// oder kam es bei einem der beiden erst nach dem Start, wächst daraus kein Vorsprung, und die Zahl läuft in kleinen Schritten. Am Ziel steht genau der Abstand der Gesamtzeiten.
/// Auf einem Rundweg darf jemand woanders starten: Dann beginnt auch das Bestzeit-Ich dort und läuft über den Startpunkt hinweg weiter.
struct Rival {
    /// Ein Ort der Spur: Meter nach Osten und Norden, Weg vom ersten Ort der Bestzeit an (davor negativ) und wann sie hier war.
    private struct Stop {
        var x: Double
        var y: Double
        var along: Double
        var time: Double
    }

    /// Bis hierher (m) wird nur gesammelt, danach steht fest, wo der eigene Lauf begann.
    static let settling = 50.0
    /// So weit reicht die Spur über Start und Ziel hinaus.
    private static let beyond = 200.0
    /// So lange (s) kann der erste Ort noch ungenau sein: Danach wird der Startort ein zweites Mal gerechnet.
    private static let calming = 8.0

    private let origin: GeoPoint?
    private let stops: [Stop]
    /// Gesamtzeit der Bestzeit, ihre Länge und ihr Tempo (s je m).
    private let total: Double
    private let pace: Double
    /// Ein Rundweg, auf dem sich auch woanders starten lässt. Wer auf demselben Weg zurückkommt, startet an der Haustür oder gar nicht dort.
    private let isRing: Bool
    /// Wo die Bestzeit losging (vor ihrem ersten Ort, wenn das GPS spät kam), und wie lange sie dort stand.
    private let door: Double
    private let wait: Double

    /// Eigener Stand: Ort auf der Spur, gemessener Weg, letzter Ort und Laufrichtung.
    private var along = 0.0
    private var meters = 0.0
    private var last: Stop?
    /// Uhr des eigenen Laufs am ersten Ort.
    private var started = 0.0
    private var heading = Step(x: 0, y: 0)
    /// Uhr und gemessener Weg am ersten Ort nach `calming`.
    private var calm: (time: Double, meters: Double)?
    /// So viel später (s) ging das Bestzeit-Ich los, weil der eigene Lauf woanders auf dem Ring begann; nil, bis das feststeht.
    private var shift: Double?
    /// Woanders auf dem Ring gestartet, und das GPS kam spät: Niemand weiß, wie viel Weg davor lag.
    private(set) var isUnsure = false

    init(best: [GeoPoint], total: TimeInterval) {
        self.total = total
        let first = best.first ?? GeoPoint(lat: 0, lon: 0), end = best.last ?? first, late = max(0, first.time)
        origin = best.first
        var own: [Stop] = [], sum = 0.0
        for (i, p) in best.enumerated() {
            if i > 0 { sum += best[i - 1].step(to: p) }
            // Alle 15 m ein Ort: Dazwischen schwankt nur das GPS.
            guard i == 0 || i == best.count - 1 || p.gap == true || best[i + 1].gap == true || sum - (own.last?.along ?? 0) >= 15 else { continue }
            let at = Step(from: first, to: p)
            own.append(Stop(x: at.x, y: at.y, along: sum, time: p.time))
        }
        let length = max(sum, 1), pace = max(0.01, (end.time - first.time) / length)
        self.pace = pace
        // Von hinten nach vorn: So weit liegt der erste Ort hinter dem Ende. Negativ: Sie lief über den Startpunkt hinaus.
        let ahead = Self.direction(own), close = own.last.map { Step(x: -$0.x, y: -$0.y) } ?? ahead
        let closing = close.along(ahead) < 0 ? -close.length : close.length
        let isRing = length > 1000 && closing > -75 && closing < 40 + 1.25 * late / pace && !Self.returns(own, length: length)
        self.isRing = isRing
        if isRing {
            let bridge = max(0, closing), over = max(0, -closing), run = min(late, bridge * pace)
            door = -bridge
            wait = late - run
            let finish = own[own.count - 1].time
            // Das Ende der Runde noch einmal davor, ihr Anfang noch einmal dahinter.
            let before = own.filter { $0.along >= length - Self.beyond && $0.along <= length - over }
                .map { Stop(x: $0.x, y: $0.y, along: $0.along - length - closing, time: late - run - (finish - $0.time) + over * pace) }
            let after = own.filter { $0.along >= over && $0.along <= Self.beyond + over }
                .map { Stop(x: $0.x, y: $0.y, along: $0.along + length + closing, time: finish + run + $0.time - late - over * pace) }
            stops = before.filter { $0.along < 0 } + own + after.filter { $0.along > length }
        } else {
            door = -late / pace
            wait = 0
            // Gerade weiter, im Schnitt der Bestzeit: Wer davor startet, braucht dafür Zeit, die sie nicht brauchte.
            let back = Stop(x: -ahead.x * Self.beyond, y: -ahead.y * Self.beyond, along: -Self.beyond, time: late - Self.beyond * pace)
            stops = own.isEmpty ? [] : [back] + own
        }
    }

    init(best: [GeoPoint], total: TimeInterval, points: [GeoPoint]) {
        self.init(best: best, total: total)
        for p in points { advance(to: p) }
    }

    /// Der nächste Ort des eigenen Laufs.
    mutating func advance(to p: GeoPoint) {
        guard let origin, stops.count > 1 else { return }
        let at = Step(from: origin, to: p), here = Stop(x: at.x, y: at.y, along: 0, time: p.time)
        guard let before = last else {
            along = foot(here, near: 0, reach: Self.beyond, onlyAhead: false) ?? 0
            last = here
            started = p.time
            return
        }
        last = here
        guard p.gap != true else { return }
        let way = Step(x: here.x - before.x, y: here.y - before.y), far = way.length, keep = max(0, 1 - far / 15)
        // Ein Ort weit daneben ist kein Weg: Es zählt höchstens, was die Bestzeit hier in doppeltem Tempo geschafft hätte.
        let long = min(far, 2 * max(0, here.time - before.time) / min(pace, paceHere))
        heading = Step(x: heading.x * keep + way.x, y: heading.y * keep + way.y)
        meters += long
        along += long
        if let place = foot(here, near: along, reach: 100, onlyAhead: true) {
            // Nie mehr als ein Viertel des Schritts: Auch eine Ecke oder eine Pause macht keinen Sprung.
            let pull = (place - along) * min(1, long / 40)
            along += max(-long / 4, min(long / 4, pull))
        }
        if calm == nil, p.time >= started + Self.calming { calm = (time: p.time, meters: meters) }
        if shift == nil, !isUnsure, meters >= Self.settling { settle(at: here) }
    }

    /// Wo begann der eigene Lauf? Am selben Ort wie die Bestzeit, so weit das GPS und die Sekunden davor es zulassen; sonst zählt auf dem Ring der eigene Startort.
    private mutating func settle(at here: Stop) {
        let start = along - meters, unseen = started / pace
        func isDoor(_ start: Double) -> Bool { start >= door - 10 && start <= door + 1.25 * unseen + 10 }
        if !isRing || isDoor(start) {
            shift = 0
            return
        }
        // Der erste Ort ist oft der ungenaueste. Passt er nicht zur Haustür, zählt, woher der Weg danach kommt: dasselbe Tempo, zurück bis zum ersten Ort.
        if let calm, here.time > calm.time, let place = foot(here, near: along, reach: 100, onlyAhead: true) {
            let since = meters - calm.meters, before = since / (here.time - calm.time) * (calm.time - started)
            if isDoor(place - since - before) {
                shift = 0
                // Noch steht keine Zahl da: Der Fehler des ersten Orts muss nicht erst herauswandern.
                along = place
                return
            }
        }
        guard started <= RouteBook.lateStart else {
            isUnsure = true
            return
        }
        // Ob jemand in diesen wenigen Sekunden schon lief, ist offen: die Mitte.
        shift = time(at: start) - wait - started / 2
    }

    /// Abstand zur Bestzeit in Sekunden (positiv = langsamer); nil, solange nichts feststeht.
    func gap(elapsed: TimeInterval) -> TimeInterval? {
        guard let shift else { return nil }
        return elapsed - min(total, time(at: along) - shift)
    }

    /// So viele Meter weiter als ich ist das Bestzeit-Ich nach `elapsed` Sekunden (negativ: dahinter).
    func lead(elapsed: TimeInterval) -> Double {
        guard let shift, let first = stops.first, let end = stops.last else { return 0 }
        let clock = elapsed + shift
        guard clock > first.time else { return first.along - along }
        guard clock < end.time else { return end.along - along }
        var low = 1, high = stops.count - 1
        while low < high {
            let mid = (low + high) / 2
            if stops[mid].time < clock { low = mid + 1 } else { high = mid }
        }
        let a = stops[low - 1], b = stops[low]
        return a.along + (b.time > a.time ? (clock - a.time) / (b.time - a.time) : 1) * (b.along - a.along) - along
    }

    // MARK: Spur

    /// Richtung (Länge 1) der ersten 40 m.
    private static func direction(_ stops: [Stop]) -> Step {
        guard let at = stops.first(where: { hypot($0.x, $0.y) >= 40 }) ?? stops.last else { return Step(x: 1, y: 0) }
        let long = max(hypot(at.x, at.y), 0.001)
        return Step(x: at.x / long, y: at.y / long)
    }

    /// Kommt sie auf dem Weg zurück, auf dem sie losging?
    private static func returns(_ stops: [Stop], length: Double) -> Bool {
        guard let there = stops.first(where: { $0.along >= 100 }) else { return true }
        return stops.contains { $0.along > length - 150 && hypot($0.x - there.x, $0.y - there.y) < 30 }
    }

    private func index(_ along: Double) -> Int {
        var low = 1, high = stops.count - 1
        while low < high {
            let mid = (low + high) / 2
            if stops[mid].along < along { low = mid + 1 } else { high = mid }
        }
        return low
    }

    /// Tempo der Bestzeit (s je m) an dieser Stelle.
    private var paceHere: Double {
        let i = index(along), a = stops[i - 1], b = stops[i]
        return b.along > a.along && b.time > a.time ? (b.time - a.time) / (b.along - a.along) : pace
    }

    private func time(at along: Double) -> Double {
        guard stops.count > 1 else { return 0 }
        let i = index(along), a = stops[i - 1], b = stops[i], long = b.along - a.along
        guard long > 0 else { return b.time }
        // Hinter dem Ziel einer offenen Strecke wartet sie dort.
        if along >= b.along, i == stops.count - 1 { return isRing ? b.time : total }
        return a.time + (along - a.along) / long * (b.time - a.time)
    }

    /// Der Ort der Spur, der hier am nächsten liegt, höchstens `reach` neben dem erwarteten; nil abseits des Wegs. `onlyAhead`: nur, wo sie in dieselbe Richtung lief.
    private func foot(_ p: Stop, near: Double, reach: Double, onlyAhead: Bool) -> Double? {
        var best: (cost: Double, along: Double)?
        var i = index(near - reach)
        while i < stops.count, stops[i - 1].along <= near + reach {
            let a = stops[i - 1], b = stops[i], x = b.x - a.x, y = b.y - a.y, long = x * x + y * y
            i += 1
            guard long > 0, b.along > a.along else { continue }
            if onlyAhead {
                let turn = (heading.x * x + heading.y * y) / max(heading.length * long.squareRoot(), 0.001)
                guard turn > 0.5 else { continue }
            }
            let share = min(1, max(0, ((p.x - a.x) * x + (p.y - a.y) * y) / long)), beside = hypot(p.x - a.x - x * share, p.y - a.y - y * share)
            guard beside <= RouteFit.corridor else { continue }
            let at = a.along + share * (b.along - a.along), cost = beside + 0.2 * abs(at - near)
            if cost < best?.cost ?? .infinity { best = (cost: cost, along: at) }
        }
        return best?.along
    }
}
