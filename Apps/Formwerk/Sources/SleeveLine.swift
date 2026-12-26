import CoreGraphics
import Foundation

/// Kleidung an der Körperlinie: Ein T-Shirt-Ärmel steht vom Arm ab, seine Kante macht eine kurze, fast waagerechte Einbuchtung.
/// Sie gehört nicht zum Körper und wird durch eine weiche Kurve vom Ärmel zum Arm ersetzt. Stofffalten am Rumpf werden leicht geglättet.
/// Nur die gezeichnete Linie ändert sich: Schultern und Taille misst `BodyOutline.trace` vorher an der Maske.
enum SleeveLine {
    /// In dieser Höhe (Körper-Maße) kann eine Ärmelkante liegen. Darunter sind Einbuchtungen Ellbogen oder Hand.
    private static let hemRows: ClosedRange<CGFloat> = 0.25...0.36
    /// Eine Ärmelkante springt auf höchstens dieser Höhe zurück ...
    private static let hemHeight: CGFloat = 0.016
    /// ... und mindestens so weit. Die Schulter eines Körpers fällt dort viel flacher ab.
    private static let hemDepth: CGFloat = 0.002
    /// Die Schulter wird bei 0,19 bis 0,21 gemessen; oberhalb dieser Höhe bleibt die Linie unberührt.
    private static let upperLimit: CGFloat = 0.225

    /// - Parameter points: geschlossene Linie in Körper-Maßen, im Uhrzeigersinn ab dem Scheitel. Anzahl und Reihenfolge bleiben gleich.
    static func smoothed(_ points: [CGPoint]) -> [CGPoint] {
        guard points.count > 40 else { return points }
        let right = trunk(outerArm(points, side: 1), side: 1)
        // Die linke Seite rückwärts: So läuft auch sie vom Scheitel über den Arm zum Rumpf.
        let mirrored: [CGPoint] = Array(right.reversed())
        let left = trunk(outerArm(mirrored, side: -1), side: -1)
        return Array(left.reversed())
    }

    /// Nur Stofffalten am Rumpf geglättet, die Ärmel bleiben ganz: für die Linie direkt auf dem Foto.
    static func withSleeves(_ points: [CGPoint]) -> [CGPoint] {
        guard points.count > 40 else { return points }
        let right = trunk(points, side: 1)
        let mirrored: [CGPoint] = Array(right.reversed())
        let left = trunk(mirrored, side: -1)
        return Array(left.reversed())
    }

    // MARK: Ärmelkante

    private static func outerArm(_ points: [CGPoint], side: CGFloat) -> [CGPoint] {
        guard let start = points.firstIndex(where: { $0.y >= 0.21 && $0.x * side > 0 }) else { return points }
        let tail = points[start...]
        let end = tail.firstIndex { $0.y > 0.44 || $0.x * side <= 0 } ?? points.count
        guard end - start >= 8 else { return points }
        guard let hem = hemIndex(points, start: start, end: end, side: side) else { return points }

        let top: CGFloat = max(points[hem].y - 0.06, upperLimit)
        let bottom: CGFloat = points[hem].y + 0.05
        guard let from = (start..<hem).first(where: { points[$0].y >= top }) else { return points }
        guard let to = ((hem + 1)..<end).first(where: { points[$0].y >= bottom }) else { return points }
        // Springt die Linie weit zurück, ist es ein angewinkelter Arm und kein Ärmel.
        guard points[to].x * side >= points[hem].x * side - 0.02 else { return points }
        let before = max(from - 2, start)
        let after = min(to + 2, end - 1)
        guard let slopeIn = slope(points[before], points[from]) else { return points }
        guard let slopeOut = slope(points[to], points[after]) else { return points }

        var result = points
        let a = points[from], b = points[to]
        let height: CGFloat = b.y - a.y
        for index in (from + 1)..<to {
            let t = CGFloat(index - from) / CGFloat(to - from)
            let x = curve(t, a.x, b.x, slopeIn * height, slopeOut * height)
            result[index] = CGPoint(x: x, y: a.y + height * t)
        }
        return result
    }

    /// Letzter Punkt vor dem größten kurzen Rücksprung nach innen; `nil`, wenn es keinen gibt.
    private static func hemIndex(_ points: [CGPoint], start: Int, end: Int, side: CGFloat) -> Int? {
        var best: Int?
        var depth = hemDepth
        for index in start..<end where hemRows.contains(points[index].y) {
            var next = index + 1
            while next < end, points[next].y - points[index].y <= hemHeight {
                let drop: CGFloat = (points[index].x - points[next].x) * side
                if drop > depth {
                    depth = drop
                    best = index
                }
                next += 1
            }
        }
        return best
    }

    /// Seitliche Bewegung je Höhe; `nil` ohne Höhenunterschied.
    private static func slope(_ a: CGPoint, _ b: CGPoint) -> CGFloat? {
        let height: CGFloat = b.y - a.y
        guard height > 0.004 else { return nil }
        return min(max((b.x - a.x) / height, -1), 1)
    }

    /// Weiche Kurve von `a` nach `b` mit den Steigungen `slopeA` und `slopeB` (Hermite).
    private static func curve(_ t: CGFloat, _ a: CGFloat, _ b: CGFloat, _ slopeA: CGFloat, _ slopeB: CGFloat) -> CGFloat {
        let rest: CGFloat = 1 - t
        let blend: CGFloat = t * t * (3 - 2 * t)
        let position: CGFloat = a + (b - a) * blend
        let leaving: CGFloat = slopeA * t * rest * rest
        let arriving: CGFloat = slopeB * t * t * rest
        return position + leaving - arriving
    }

    // MARK: Rumpf

    /// Von der Achsel bis zur Hüfte der Mittelwert über fünf Punkte, zu den Enden hin auslaufend.
    private static func trunk(_ points: [CGPoint], side: CGFloat) -> [CGPoint] {
        let half = points.count * 6 / 10
        guard let hand = points.firstIndex(where: { $0.y >= 0.44 }), hand < half else { return points }
        guard let armpit = (hand..<half).min(by: { points[$0].y < points[$1].y }) else { return points }
        // Ohne Luft zwischen Arm und Rumpf gibt es keine Achsel und keine Rumpfkante.
        guard points[armpit].y > 0.2, points[armpit].y < 0.4 else { return points }
        var last = armpit
        while last + 1 < half, points[last + 1].y <= 0.52, points[last + 1].x * side > 0 { last += 1 }
        guard last - armpit > 4 else { return points }
        var result = points
        for index in (armpit + 1)..<last {
            let reach = min(2, index - armpit - 1, last - index)
            guard reach > 0 else { continue }
            var sum: CGFloat = 0
            for near in (index - reach)...(index + reach) { sum += points[near].x }
            result[index].x = sum / CGFloat(reach * 2 + 1)
        }
        return result
    }
}

extension BodyOutline {
    /// Dieselbe Linie ohne Ärmelkanten und Stofffalten. Alle Maße bleiben, wie sie sind.
    func withoutSleeves() -> BodyOutline {
        guard bodyHeight > 0 else { return self }
        let body: [CGPoint] = points.map(inBody)
        var result = self
        result.points = SleeveLine.smoothed(body).map(inPhoto)
        result.photoPoints = SleeveLine.withSleeves(body).map(inPhoto)
        return result
    }

    /// Die Linie, wie sie auf dem Foto liegt: um die Ärmel herum statt hindurch.
    var onPhoto: BodyOutline {
        var result = self
        result.points = photoPoints ?? points
        return result
    }

    /// Gegenstück zu `inBody`.
    private func inPhoto(_ point: CGPoint) -> CGPoint {
        let x: Double = Double(point.x) * bodyHeight + axis
        let y: Double = Double(point.y) * bodyHeight + top
        return CGPoint(x: (x * 10_000).rounded() / 10_000, y: (y * 10_000).rounded() / 10_000)
    }
}
