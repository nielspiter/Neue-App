import Foundation

/// Wie eine Einheit zu ihrer Hausrunde passt. Die ganze Regel (auch in `APP.md`, mit Falltabelle in `Tests/RundenRegelTests.swift`):
///
/// 1. **Runde:** Eine Runde ist eine feste Referenzstrecke, Linie und Länge. Sie entsteht aus zwei passenden Einheiten; die **längere**
///    der beiden ist die Referenz. Danach ändert sie sich nie mehr von selbst, egal wie oft jemand abkürzt oder Umwege macht.
/// 2. **Dazu gehört** eine Einheit, wenn Start und Ziel höchstens 150 m daneben liegen, die Länge höchstens 10 % abweicht und je 90 %
///    der Wege übereinander liegen (`RouteMatcher.isSameRoute`), auch andersherum gelaufen.
/// 3. **Vergleichbar** (`whole`) ist sie nur, wenn sie an der ganzen Referenz vorbeikommt und selbst nirgends abweicht: kein Stück ab
///    75 m, das mehr als 40 m neben dem anderen Weg liegt, und Start und Ziel liegen zueinander wie bei der Referenz (75 m). Dann darf das GPS die Länge um 6 bis 7 % anders messen (je ±3 % bei beiden).
///    Fehlt etwas von der Strecke, gilt es strenger: Wer in Pausen ohne Aufzeichnung weitergeht (einmal rund 30 m, über alle
///    Pausen zusammen rund 35 m und 5 m je Pause, in Laufrichtung gemessen) oder wessen Lauf
///    mehr als 2 % kürzer ist und an einer Stelle der Referenz über 40 m vorbeiläuft, ist die kürzere Runde gelaufen. Bei Runden, die
///    mehrmals am Start vorbeiführen (Laufbahn), zählt auch, wie oft.
///    Alles andere ist kürzer, länger oder eine andere Strecke: Es zählt als Einheit, aber nie als Bestzeit und ohne Abstand.
///    Eine eigene Angabe („Das war die ganze Runde“, `Activity.ownWhole`) geht der Messung vor.
/// 4. **Neue Runde:** Sind drei Einheiten auf dieselbe Weise anders (zwei, solange die Runde selbst erst einmal ganz gelaufen wurde),
///    fragt Lapio einmal. Bei „Ja“ bekommen sie eine eigene Runde mit
///    eigener Bestzeit, die alte bleibt unverändert. Bei „Nein“ fragt Lapio für diese Strecke nicht wieder.
enum RouteFit: String, Codable {
    case whole, shorter, longer, other

    /// „kürzere Runde“, „mit Umweg“, „andere Strecke“; nil bei der ganzen Runde.
    var word: String? {
        switch self {
        case .whole: return nil
        case .shorter: return T("sum.short")
        case .longer: return T("sum.long")
        case .other: return T("sum.other")
        }
    }

    /// Warum ein solcher Lauf nicht als Bestzeit zählt, mit der Strecke, die fehlt oder dazukam; nil bei der ganzen Runde. Unter 0,1 km sagte die
    /// Zahl nichts, dann steht der Grund ohne Zahl da. Der Satz stimmt auch, wenn das GPS den Lauf trotz fehlendem Stück länger misst.
    func why(distance: Double, usual: Double) -> String? {
        let short = usual - distance, least = 0.095 * Units.unitMeters
        switch self {
        case .whole: return nil
        case .shorter: return short >= least ? T("sum.not.shorter", Units.distance(short), Units.distanceUnit) : T("sum.not.shorter.bit")
        case .longer: return -short >= least ? T("sum.not.longer", Units.distance(-short), Units.distanceUnit) : T("sum.not.longer.bit")
        case .other: return T("sum.not.other")
        }
    }

    /// So weit daneben (m) gilt ein Punkt noch als auf dem Weg.
    static let corridor = 40.0
    private static let step = 25.0
    /// So viele Punkte (alle 25 m) in Folge müssen daneben liegen, damit es kein GPS-Ausreißer ist: 75 m.
    private static let stretch = 3

    /// `points` und `distance`: die Einheit; `shape` und `length`: die Referenz. Ohne Spur entscheidet nur die Länge.
    static func of(points: [GeoPoint], distance: Double, shape: [GeoPoint], length: Double) -> RouteFit {
        guard distance > 0, length > 0 else { return .other }
        let share = distance / length
        guard points.count > 1, shape.count > 1 else {
            return share < 0.97 ? .shorter : (share > 1.06 ? .longer : .whole)
        }
        if share < 0.94 { return .shorter }
        if share > 1.07 { return .longer }
        let mine = RouteMath.resample(points, every: step), reference = RouteMath.resample(shape, every: step)
        if longestOff(reference, from: mine) >= stretch { return share < 0.98 ? .shorter : .other }
        if longestOff(mine, from: reference) >= stretch { return .longer }
        if apart(points, shape) > 75 { return share < 0.98 ? .shorter : .other }
        let paused = Skipped(points), usual = Skipped(shape)
        if paused.single - usual.single > 20 || paused.sum - max(0, usual.sum) >= Skipped.limit { return .shorter }
        if share < 0.98, longestOff(reference, from: mine) > 0 { return .shorter }
        return laps(mine, reference, share: share)
    }

    /// Mehrere gleiche Runden hintereinander: Eine fehlende liegt nirgends daneben und ist bei 20 Runden nur 5 % Länge. Darum wird gezählt, wie
    /// oft der Weg am Start der Referenz vorbeikommt. Beides muss passen, Zahl und Länge, sonst machte schlechtes GPS am Start eine Runde zu viel.
    private static func laps(_ run: [GeoPoint], _ reference: [GeoPoint], share: Double) -> RouteFit {
        let wanted = passes(reference, at: reference[0]), done = passes(run, at: reference[0])
        guard wanted > 2, done != wanted, abs(share - 1) > 0.5 / Double(wanted - 1), (share < 1) == (done < wanted) else { return .whole }
        return share < 1 ? .shorter : .longer
    }

    /// So oft kommt der Weg an diesem Ort vorbei (40 m); erst wer 70 m entfernt war, kommt wieder.
    private static func passes(_ pts: [GeoPoint], at place: GeoPoint) -> Int {
        var count = 0, near = false
        for p in pts {
            let far = p.distance(to: place)
            if !near, far <= corridor { count += 1; near = true } else if near, far >= 70 { near = false }
        }
        return count
    }

    /// Wie viel anders Start und Ziel zueinander liegen als bei der Referenz (m). Bei einem Rundweg liegt das Ende neben dem Anfang; wer
    /// 100 m vor der Haustür aufhört, fiele sonst nicht auf. Andersherum gelaufen zählt gleich.
    private static func apart(_ run: [GeoPoint], _ reference: [GeoPoint]) -> Double {
        func way(_ pts: [GeoPoint]) -> (x: Double, y: Double) {
            guard let a = pts.first, let b = pts.last else { return (x: 0, y: 0) }
            return (x: (b.lon - a.lon) * 111_195 * cos(a.lat * .pi / 180), y: (b.lat - a.lat) * 111_195)
        }
        let a = way(run), b = way(reference)
        return min(hypot(a.x - b.x, a.y - b.y), hypot(a.x + b.x, a.y + b.y))
    }

    /// Meiste Punkte in Folge von `a`, die weiter als `corridor` von jedem Punkt aus `b` entfernt sind.
    private static func longestOff(_ a: [GeoPoint], from b: [GeoPoint]) -> Int {
        let near = PointGrid(b, reach: corridor)
        var longest = 0, now = 0
        for p in a {
            now = near.contains(p) ? 0 : now + 1
            longest = max(longest, now)
        }
        return longest
    }
}

/// Was an einem Lauf, der als ganze Runde zählt, trotzdem fehlen kann. Das sagt die Auswertung dazu, statt es still zu werten.
enum RouteShortfall: Equatable {
    /// So viele Meter fehlen aus den Pausen.
    case pauses(Double)
    /// So viele Meter vor der Wende umgedreht.
    case turn(Double)
    /// So viele Meter fehlen an Start und Ziel zusammen.
    case ends(Double)

    var meters: Double {
        switch self {
        case .pauses(let meters), .turn(let meters), .ends(let meters): return meters
        }
    }

    var text: String {
        switch self {
        case .pauses(let meters): return T("sum.short.pauses", Self.rounded(meters))
        case .turn(let meters): return T("sum.short.turn", Self.rounded(meters))
        case .ends(let meters): return T("sum.short.ends", Self.rounded(meters))
        }
    }

    /// Auf 10 m: Genauer weiß es das GPS nicht.
    static func rounded(_ meters: Double) -> Int { max(10, Int((meters / 10).rounded()) * 10) }

    /// Nur für Läufe, die als ganze Runde gemessen sind. Fehlt an mehreren Stellen etwas, zählt die größte.
    static func of(points: [GeoPoint], shape: [GeoPoint]) -> RouteShortfall? {
        guard points.count > 1, shape.count > 1 else { return nil }
        var found: [RouteShortfall] = []
        let paused = Skipped(points), usual = Skipped(shape)
        if paused.sum - max(0, usual.sum) >= 15 { found.append(.pauses(paused.way - max(0, usual.way))) }
        if let early = beforeTurn(points, shape), early >= 20 { found.append(.turn(early)) }
        if let missing = atEnds(points, shape), missing >= 30 { found.append(.ends(missing)) }
        return found.max { $0.meters < $1.meters }
    }

    /// Später gestartet und früher beendet: So viele Meter der Referenz fehlen an beiden Enden zusammen. Wer weiter weg losläuft oder über das Ziel
    /// hinaus, bekommt es gutgeschrieben: Woanders auf dem Ring zu starten und dort aufzuhören ist die ganze Runde. nil ohne klare Richtung.
    static func atEnds(_ run: [GeoPoint], _ reference: [GeoPoint]) -> Double? {
        guard let first = run.first, let last = run.last, let direction = RouteMatcher.direction(run, reference) else { return nil }
        let line = RouteMath.resample(direction == .reversed ? RouteMath.reversed(reference) : reference, every: 10)
        guard line.count >= 40 else { return nil }
        // Je 150 m, vom Start und vom Ziel aus.
        let head = Array(line.prefix(16)), tail = Array(line.suffix(16).reversed())
        let isRing = head[0].distance(to: tail[0]) <= 75
        // Auch die Referenz kann vor ihrem ersten Ort schon gelaufen sein: Dieses Stück ist kein Weg, den der Lauf mehr hat.
        let unseen = RouteMath.unseen(reference)
        var start = missing(first, own: head, other: isRing ? tail : [], unseen: direction == .reversed ? 0 : unseen)
        // Kam das erste GPS erst nach einigen Sekunden, lief die Uhr schon: Dieser Weg bringt keinen Vorteil.
        if start > 0 { start = max(0, start - RouteMath.unseen(run)) }
        return start + missing(last, own: tail, other: isRing ? head : [], unseen: direction == .reversed ? unseen : 0)
    }

    /// So weit liegt `p` hinter dem Ende `own[0]` in der Runde, gemessen entlang der ersten 40 m; davor negativ. Biegt der Weg an der Haustür ab,
    /// liegt ein Ort jenseits des Endes auf dem Stück am anderen Ende (`other`), dann zählt dessen Weg. `unseen`: So viel Weg fehlt der Referenz selbst vor `own[0]`.
    private static func missing(_ p: GeoPoint, own: [GeoPoint], other: [GeoPoint], unseen: Double) -> Double {
        let aside = own.map { $0.distance(to: p) }.min() ?? 0
        let beyond = other.map { $0.distance(to: p) }
        if let near = beyond.indices.min(by: { beyond[$0] < beyond[$1] }), aside - beyond[near] > 20 { return -10 * Double(near) }
        let way = Step(from: own[0], to: own[4])
        let along = way.length > 0 ? Step(from: own[0], to: p).along(way) / way.length : 0
        return along < 0 ? min(0, along + unseen) : along
    }

    /// Hin und zurück auf demselben Weg: So viele Meter vor der Wende der Referenz war der Lauf am weitesten. nil bei anderen Strecken.
    static func beforeTurn(_ run: [GeoPoint], _ shape: [GeoPoint]) -> Double? {
        let line = RouteMath.resample(shape, every: 25), half = line.count / 2
        guard line.count >= 20 else { return nil }
        var together = 0
        for i in 0..<half where line[i].distance(to: line[line.count - 1 - i]) <= RouteMatcher.corridor { together += 1 }
        guard Double(together) >= 0.9 * Double(half) else { return nil }
        // Richtung, in der die Wende liegt, aus den 100 m davor und danach.
        let middle = line[half], before = line[half - 4], after = line[min(line.count - 1, half + 4)]
        let a = Step(from: before, to: middle), b = Step(from: after, to: middle)
        let way = Step(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
        guard way.length >= 40 else { return nil }
        func ahead(_ p: GeoPoint) -> Double { Step(from: middle, to: p).along(way) / way.length }
        let turn = line[(half - 4)...min(line.count - 1, half + 4)].map { ahead($0) }.max() ?? 0
        guard let mine = run.filter({ $0.distance(to: middle) <= 150 }).map({ ahead($0) }).max() else { return nil }
        return turn - mine
    }
}

/// Weg, der in Pausen ohne Aufzeichnung zurückgelegt wurde, in Laufrichtung gemessen. Springt das GPS im Stehen, geht es mal vor, mal zurück,
/// und über mehrere Pausen hebt sich das auf. Wer jedes Mal weitergeht, sammelt Meter. Die Luftlinie allein könnte beides nicht trennen.
struct Skipped {
    /// Ab so vielen Metern über alle Pausen fehlt ein Stück der Runde.
    static let limit = 35.0
    /// So viel je Pause ist normal: der letzte und der erste Schritt, bis die Uhr steht oder läuft.
    static let perPause = 5.0

    /// Alle Pausen zusammen, abzüglich `perPause`.
    var sum = 0.0
    /// Alle Pausen zusammen, wie gemessen.
    var way = 0.0
    /// Nur Pausen, die schon allein zählen: 30 m weiter in Laufrichtung oder 60 m in irgendeine.
    var single = 0.0

    init(_ pts: [GeoPoint]) {
        for i in pts.indices.dropFirst() where pts[i].gap == true {
            let jump = Step(from: pts[i - 1], to: pts[i]), forward = Self.forward(jump, before: Self.heading(pts, at: i - 1, by: -1), after: Self.heading(pts, at: i, by: 1))
            way += forward
            sum += forward - Self.perPause
            if forward >= 30 || jump.length >= 60 { single += jump.length }
        }
    }

    /// Weg entlang der Strecke, auch um eine Ecke: Aus der Luftlinie über die Ecke werden wieder beide Seiten.
    private static func forward(_ jump: Step, before: Step?, after: Step?) -> Double {
        // Ohne erkennbare Richtung (nur wenige Meter zwischen zwei Pausen) zählt die Luftlinie.
        guard let one = before ?? after else { return jump.length }
        let other = after ?? one, bend = 1 + one.along(other)
        // Fast umgedreht: Dann sagt nur die Richtung davor etwas.
        let way = bend < 0.5 ? jump.along(one) : (jump.along(one) + jump.along(other)) / bend
        return max(-jump.length, min(way, 1.5 * jump.length))
    }

    /// Laufrichtung (Länge 1) vor (`by` −1) oder nach (`by` 1) einer Pause, aus rund 30 m Weg ohne eine weitere Pause.
    private static func heading(_ pts: [GeoPoint], at start: Int, by step: Int) -> Step? {
        var i = start
        while true {
            let next = i + step
            guard pts.indices.contains(next), pts[max(i, next)].gap != true else { break }
            i = next
            if pts[start].distance(to: pts[i]) >= 30 { break }
        }
        let way = step < 0 ? Step(from: pts[i], to: pts[start]) : Step(from: pts[start], to: pts[i])
        guard way.length >= 10 else { return nil }
        return Step(x: way.x / way.length, y: way.y / way.length)
    }
}

/// Kurzer Weg in Metern nach Osten und Norden.
struct Step {
    var x: Double
    var y: Double

    init(x: Double, y: Double) { self.x = x; self.y = y }

    init(from a: GeoPoint, to b: GeoPoint) {
        x = (b.lon - a.lon) * 111_195 * cos(a.lat * .pi / 180)
        y = (b.lat - a.lat) * 111_195
    }

    var length: Double { hypot(x, y) }
    func along(_ other: Step) -> Double { x * other.x + y * other.y }
}

/// Punkte in Kästchen sortiert, damit „liegt einer in der Nähe?“ auch bei langen Touren sofort beantwortet ist.
private struct PointGrid {
    private struct Cell: Hashable { let x: Int, y: Int }
    private let origin: GeoPoint
    private let east: Double
    private let reach: Double
    private var cells: [Cell: [(x: Double, y: Double)]] = [:]

    init(_ points: [GeoPoint], reach: Double) {
        origin = points.first ?? GeoPoint(lat: 0, lon: 0)
        east = 111_195 * cos(origin.lat * .pi / 180)
        self.reach = reach
        for p in points {
            let at = place(p)
            cells[cell(at), default: []].append(at)
        }
    }

    private func place(_ p: GeoPoint) -> (x: Double, y: Double) {
        (x: (p.lon - origin.lon) * east, y: (p.lat - origin.lat) * 111_195)
    }

    private func cell(_ at: (x: Double, y: Double)) -> Cell {
        Cell(x: Int((at.x / reach).rounded(.down)), y: Int((at.y / reach).rounded(.down)))
    }

    func contains(_ p: GeoPoint) -> Bool {
        let at = place(p), middle = cell(at)
        for x in (middle.x - 1)...(middle.x + 1) {
            for y in (middle.y - 1)...(middle.y + 1) {
                for other in cells[Cell(x: x, y: y)] ?? [] where hypot(other.x - at.x, other.y - at.y) <= reach { return true }
            }
        }
        return false
    }
}
