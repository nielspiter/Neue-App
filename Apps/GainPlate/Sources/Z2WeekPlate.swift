import Foundation

/// GP-0386: „Diese Woche im Schnitt“ als ein Teller: ein Durchschnittstag, jede Tageszeit ein Stück, so breit wie ihre
/// Kalorien. Reine Rechnung, damit Tests sie ohne Oberfläche prüfen; gezeichnet in `Z2WeekAverageRows`.
enum Z2WeekPlate {
    /// Eine Mahlzeit eines gewerteten Tages.
    struct Entry: Equatable {
        var id: UUID
        var kind: TodayTimeGroups.Kind
        var kcal: Double
        /// Name des Gerichts; leer = unbekannt.
        var name: String = ""
    }

    /// Eine Tageszeit im Schnitt. `id` ist die Kennung der Mahlzeit, deren Foto auf dem Stück liegt.
    struct Part: Equatable, Identifiable {
        var id: UUID
        var kind: TodayTimeGroups.Kind
        var kcal: Double
    }

    /// Anteile der Tageszeiten am gezeigten Schnitt, in fester Reihenfolge, auf 10 kcal gerundet. Den Rest trägt die größte,
    /// damit die Zeilen zusammen genau die Zahl darüber ergeben. Leere Tageszeiten fehlen.
    static func parts(_ entries: [Entry], average: Double) -> [Part] {
        guard average > 0, average.isFinite else { return [] }
        let valid: [Entry] = entries.filter { $0.kcal > 0 && $0.kcal.isFinite }
        let sum: Double = valid.reduce(0) { $0 + $1.kcal }
        guard sum > 0 else { return [] }
        let whole: Double = average.rounded()
        var shownNames: Set<String> = []
        var out: [Part] = TodayTimeGroups.Kind.allCases.compactMap { kind -> Part? in
            let inKind: [Entry] = valid.filter { $0.kind == kind }
            guard let picked = Self.picture(inKind, taken: shownNames) else { return nil }
            shownNames.insert(picked.name)
            let share: Double = inKind.reduce(0) { $0 + $1.kcal } / sum * whole
            return Part(id: picked.id, kind: kind, kcal: (share / 10).rounded() * 10)
        }
        guard let top = out.indices.max(by: { out[$0].kcal < out[$1].kcal }) else { return [] }
        let shown: Double = out.reduce(0) { $0 + $1.kcal }
        out[top].kcal += whole - shown
        return out.filter { $0.kcal > 0 }
    }

    /// Die größte Mahlzeit der Tageszeit; GP-0387: steht ihr Gericht schon auf einem anderen Stück, die größte mit einem anderen
    /// Gericht. So zeigen vier Tageszeiten vier Bilder, solange es vier verschiedene Gerichte gibt.
    static func picture(_ entries: [Entry], taken: Set<String>) -> Entry? {
        let sorted: [Entry] = entries.sorted { $0.kcal > $1.kcal }
        return sorted.first { $0.name.isEmpty || !taken.contains($0.name) } ?? sorted.first
    }

    /// Der Teller dazu; voller Kreis wie auf „Heute“ das Ende des Zielbereichs, ohne Bereich das Tagesziel.
    static func plate(_ parts: [Part], goal: Double, low: Double?, high: Double?) -> Z2PlateDay? {
        guard !parts.isEmpty else { return nil }
        let portions: [Z2PlateDay.Portion] = parts.map { Z2PlateDay.Portion(id: $0.id, name: "", kcal: $0.kcal, protein: 0) }
        return Z2PlateDay.make(portions: portions, shownEaten: parts.reduce(0) { $0 + $1.kcal }, goal: goal, low: low, high: high)
    }

    // MARK: Schilder auf den Stücken

    /// Name und Kalorien einer Tageszeit, direkt auf ihrem Stück.
    struct Tag: Equatable, Identifiable {
        var id: UUID
        var title: String
        var value: String
        var frame: CGRect
    }

    static let tagHeight: CGFloat = 28
    /// Luft zwischen einem Schild neben dem Teller und dem Porzellan.
    static let tagGap: CGFloat = 4
    /// So weit darf ein Schild neben dem Teller über dessen Kante hinausreichen (Seitenrand auf schmalen iPhones).
    static let tagReach: CGFloat = 76

    /// Ein Schild je Stück, ganz innerhalb des Stücks, damit der grüne Rand frei bleibt. Ist der Name dafür zu lang, steht das Schild
    /// neben dem Teller auf Höhe seines Stücks. Ist ein Stück schmaler als 30° oder findet sich kein Platz, fehlt es; seine Tageszeit
    /// steht dann unter dem Teller. `texts`: Name, Wert und Breite des Schilds zu jedem Teil.
    static func tags(_ plate: Z2PlateDay, texts: [UUID: (title: String, value: String, width: CGFloat)], side: CGFloat,
                     food: CGFloat) -> [Tag] {
        var out: [Tag] = []
        for segment in plate.segments.sorted(by: { $0.length > $1.length }) where segment.length * 360 >= 30 {
            guard let text = texts[segment.id] else { continue }
            let taken: [CGRect] = out.map { $0.frame.insetBy(dx: -3, dy: -3) }
            let inner: CGRect? = innerFrame(segment, width: text.width, side: side, food: food)
            let found: CGRect? = inner ?? outerFrame(segment, width: text.width, side: side, taken: taken)
            guard let frame = found else { continue }
            out.append(Tag(id: segment.id, title: text.title, value: text.value, frame: frame))
        }
        return out
    }

    /// Liegt das Schild ganz auf dem Stück? Alle Ecken im Winkel des Stücks und zwei Punkt vom Rand der Essfläche entfernt.
    static func isInside(_ frame: CGRect, _ segment: Z2PlateDay.Segment, side: CGFloat, food: CGFloat) -> Bool {
        let middle: CGFloat = side / 2
        if frame.contains(CGPoint(x: middle, y: middle)) { return false }
        for x in [frame.minX, frame.maxX] {
            for y in [frame.minY, frame.maxY] {
                let dx: Double = Double(x - middle)
                let dy: Double = Double(middle - y)
                if hypot(dx, dy) > Double(food) - 2 { return false }
                let turn: Double = atan2(dx, dy) / (2 * .pi)
                let full: Double = turn < 0 ? turn + 1 : turn
                if full < segment.start || full > segment.end { return false }
            }
        }
        return true
    }

    /// Der Platz auf dem Stück, der seiner Mitte am nächsten liegt.
    private static func innerFrame(_ segment: Z2PlateDay.Segment, width: CGFloat, side: CGFloat, food: CGFloat) -> CGRect? {
        let wanted: CGPoint = place(turn: segment.middle, distance: food * 0.62, side: side)
        var best: CGRect? = nil
        var least: CGFloat = .infinity
        for step in 0...24 {
            let turn: Double = segment.start + segment.length * Double(step) / 24
            for ring in 0...12 {
                let share: CGFloat = 0.35 + CGFloat(ring) * 0.04
                let center: CGPoint = place(turn: turn, distance: food * share, side: side)
                let away: CGFloat = hypot(center.x - wanted.x, center.y - wanted.y)
                guard away < least else { continue }
                let frame: CGRect = tagFrame(center: center, width: width)
                guard isInside(frame, segment, side: side, food: food) else { continue }
                best = frame
                least = away
            }
        }
        return best
    }

    /// Neben dem Teller, links oder rechts, wo das Stück liegt: so nah wie möglich, ohne das Porzellan zu berühren.
    private static func outerFrame(_ segment: Z2PlateDay.Segment, width: CGFloat, side: CGFloat, taken: [CGRect]) -> CGRect? {
        let middle: CGFloat = side / 2
        let radius: CGFloat = middle + tagGap
        let half: CGFloat = tagHeight / 2
        let isRight: Bool = sin(segment.middle * 2 * .pi) >= 0
        var best: CGRect? = nil
        var least: Double = .infinity
        for step in 0...24 {
            let turn: Double = segment.start + segment.length * Double(step) / 24
            let away: Double = abs(turn - segment.middle)
            guard away < least, (sin(turn * 2 * .pi) >= 0) == isRight else { continue }
            let centerY: CGFloat = place(turn: turn, distance: radius, side: side).y
            guard centerY - half >= 0, centerY + half <= side else { continue }
            let near: CGFloat = max(abs(centerY - middle) - half, 0)
            let reach: CGFloat = near < radius ? (radius * radius - near * near).squareRoot() : 0
            let left: CGFloat = isRight ? middle + reach : middle - reach - width
            let frame = CGRect(x: left, y: centerY - half, width: width, height: tagHeight)
            guard frame.minX >= -tagReach, frame.maxX <= side + tagReach else { continue }
            guard !taken.contains(where: { $0.intersects(frame) }) else { continue }
            best = frame
            least = away
        }
        return best
    }

    private static func place(turn: Double, distance: CGFloat, side: CGFloat) -> CGPoint {
        let angle: Double = turn * 2 * .pi
        return CGPoint(x: side / 2 + CGFloat(sin(angle)) * distance, y: side / 2 - CGFloat(cos(angle)) * distance)
    }

    private static func tagFrame(center: CGPoint, width: CGFloat) -> CGRect {
        CGRect(x: center.x - width / 2, y: center.y - tagHeight / 2, width: width, height: tagHeight)
    }
}
