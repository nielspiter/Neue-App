import Foundation

/// Wie eine Einheit zu ihrer Hausrunde passt. Die ganze Regel (auch in `APP.md`, mit Falltabelle in `Tests/RundenRegelTests.swift`):
///
/// 1. **Runde:** Eine Runde ist eine feste Referenzstrecke, Linie und Länge. Sie entsteht aus zwei passenden Einheiten; die **längere**
///    der beiden ist die Referenz. Danach ändert sie sich nie mehr von selbst, egal wie oft jemand abkürzt oder Umwege macht.
/// 2. **Dazu gehört** eine Einheit, wenn Start und Ziel höchstens 150 m daneben liegen, die Länge höchstens 10 % abweicht und je 90 %
///    der Wege übereinander liegen (`RouteMatcher.isSameRoute`), auch andersherum gelaufen.
/// 3. **Vergleichbar** (`whole`) ist sie nur, wenn sie an der ganzen Referenz vorbeikommt und selbst nirgends abweicht: kein Stück ab
///    75 m, das mehr als 40 m neben dem anderen Weg liegt, und Start und Ziel liegen zueinander wie bei der Referenz (75 m). Dann darf das GPS die Länge um 6 bis 7 % anders messen (je ±3 % bei beiden).
///    Fehlt etwas von der Strecke, gilt es strenger: Wer in einer Pause ohne Aufzeichnung weitergeht (mehr als rund 30 m) oder wessen Lauf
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

    /// So weit daneben (m) gilt ein Punkt noch als auf dem Weg.
    static let corridor = 40.0
    private static let step = 25.0
    /// So viele Punkte (alle 25 m) in Folge müssen daneben liegen, damit es kein GPS-Ausreißer ist: 75 m.
    private static let stretch = 3
    /// Bis zu so vielen Metern springt das GPS auch im Stehen, wenn eine Pause endet. Mehrere Pausen im Stehen summieren sich deshalb nicht.
    private static let drift = 30.0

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
        if skipped(points) - skipped(shape) > 20 { return .shorter }
        if share < 0.98, longestOff(reference, from: mine) > 0 { return .shorter }
        return laps(mine, reference, share: share)
    }

    /// Weg (m), der in Pausen ohne Aufzeichnung zurückgelegt wurde: Luftlinien über die Unterbrechungen, ab 30 m und dann ganz.
    /// Hat die Referenz dieselbe Lücke, zählt sie nicht noch einmal.
    private static func skipped(_ pts: [GeoPoint]) -> Double {
        pts.indices.dropFirst().reduce(0) { sum, i in
            guard pts[i].gap == true else { return sum }
            let way = pts[i - 1].distance(to: pts[i])
            return way >= drift ? sum + way : sum
        }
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
