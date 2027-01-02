import Foundation

/// Worin sich zwei Farbtypen unterscheiden, aus ihren festen Paletten gerechnet (getestet). Nur in der neuen Gestaltung.
enum TypeContrast {
    /// So viele Farben je Typ zeigt der Vergleich.
    static let shownColors = 4

    /// Ein oder zwei Unterschiede von `type` gegenüber `other`, der stärkste zuerst (Schlüssel, z. B. `cooler`).
    static func words(_ type: SeasonType, than other: SeasonType) -> [String] {
        let own = average(type), base = average(other)
        let lightness: Double = own.light - base.light
        let strength: Double = own.chroma - base.chroma
        let warmth: Double = own.warmth - base.warmth
        // Dieselben Gewichte wie in `ColorMath.changes`.
        let all: [(key: String, weight: Double)] = [
            (key: lightness > 0 ? "lighter" : "darker", weight: abs(lightness) / 10),
            (key: strength > 0 ? "stronger" : "softer", weight: abs(strength) / 14),
            (key: warmth > 0 ? "warmer" : "cooler", weight: abs(warmth) / 14)
        ]
        let ranked = all.sorted { $0.weight > $1.weight }
        let second: [String] = ranked.dropFirst().prefix(1).filter { $0.weight >= 0.6 }.map { $0.key }
        return Array(ranked.prefix(1).map { $0.key }) + second
    }

    /// „Sanfter Sommer ist kühler und gedeckter als Sanfter Herbst.“
    static func sentence(_ type: SeasonType, than other: SeasonType) -> String {
        let found: [String] = words(type, than: other).map { T("tdiff.\($0)") }
        guard let first = found.first else { return "" }
        let text: String = found.count > 1 ? T("tdiff.and", first, found[1]) : first
        return T("majority.diff", type.title, text, other.title)
    }

    /// Die Farben von `type`, die im anderen Typ am wenigsten vorkommen, in der gewohnten Reihenfolge.
    static func ownColors(_ type: SeasonType, notIn other: SeasonType) -> [NamedColor] {
        let order: [NamedColor] = type.railOrder
        let foreign: [NamedColor] = other.palette
        let ranked = order.map { color in (color: color, gap: ColorMath.nearest(to: color.hex, in: foreign)?.distance ?? 0) }
            .sorted { $0.gap > $1.gap }
        let chosen = Set(ranked.prefix(shownColors).map { $0.color })
        return order.filter { chosen.contains($0) }
    }

    private static func average(_ type: SeasonType) -> (light: Double, chroma: Double, warmth: Double) {
        let labs: [LabColor] = type.palette.map { ColorMath.lab($0.hex) }
        let count: Double = Double(max(labs.count, 1))
        let light: Double = labs.map(\.l).reduce(0, +) / count
        let chroma: Double = labs.map(\.chroma).reduce(0, +) / count
        let warmth: Double = labs.map(\.b).reduce(0, +) / count
        return (light: light, chroma: chroma, warmth: warmth)
    }
}
