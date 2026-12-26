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

    static let tagHeight: CGFloat = 40
    /// So weit darf ein Schild seitlich über den Teller ragen (auch auf schmalen iPhones im Seitenrand).
    static let tagOverhang: CGFloat = 16

    /// Ein Schild je Stück, Mitte auf der Winkelhalbierenden. Stieße es an ein anderes, rückt es nach außen. Ist ein Stück schmaler
    /// als 30° oder findet sich kein Platz, fehlt es; seine Tageszeit steht dann unter dem Teller.
    /// `texts`: Name, Wert und Breite des Schilds zu jedem Teil.
    static func tags(_ plate: Z2PlateDay, texts: [UUID: (title: String, value: String, width: CGFloat)], side: CGFloat,
                     food: CGFloat) -> [Tag] {
        var out: [Tag] = []
        for segment in plate.segments.sorted(by: { $0.length > $1.length }) where segment.length * 360 >= 30 {
            guard let text = texts[segment.id] else { continue }
            let taken: [CGRect] = out.map { $0.frame.insetBy(dx: -3, dy: -3) }
            let places: [CGRect] = [0.68, 0.78, 0.88, 0.98].map { (share: CGFloat) -> CGRect in
                tagFrame(turn: segment.middle, distance: food * share, width: text.width, side: side)
            }
            guard let frame = places.first(where: { place in !taken.contains { $0.intersects(place) } }) else { continue }
            out.append(Tag(id: segment.id, title: text.title, value: text.value, frame: frame))
        }
        return out
    }

    private static func tagFrame(turn: Double, distance: CGFloat, width: CGFloat, side: CGFloat) -> CGRect {
        let angle: Double = turn * 2 * .pi
        let centerX: CGFloat = side / 2 + CGFloat(sin(angle)) * distance
        let centerY: CGFloat = side / 2 - CGFloat(cos(angle)) * distance
        let last: CGFloat = max(side + tagOverhang - width, -tagOverhang)
        let left: CGFloat = min(max(centerX - width / 2, -tagOverhang), last)
        return CGRect(x: left, y: centerY - tagHeight / 2, width: width, height: tagHeight)
    }
}
