import Foundation

/// GP-0386: „Diese Woche im Schnitt“ als ein Teller: ein Durchschnittstag, jede Tageszeit ein Stück, so breit wie ihre
/// Kalorien. Reine Rechnung, damit Tests sie ohne Oberfläche prüfen; gezeichnet in `Z2WeekAverageRows`.
enum Z2WeekPlate {
    /// Eine Mahlzeit eines gewerteten Tages.
    struct Entry: Equatable {
        var id: UUID
        var kind: TodayTimeGroups.Kind
        var kcal: Double
    }

    /// Eine Tageszeit im Schnitt. `id` ist die Kennung ihrer größten Mahlzeit (Stück und Foto).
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
        var out: [Part] = TodayTimeGroups.Kind.allCases.compactMap { kind -> Part? in
            let inKind: [Entry] = valid.filter { $0.kind == kind }
            guard let largest = inKind.max(by: { $0.kcal < $1.kcal }) else { return nil }
            let share: Double = inKind.reduce(0) { $0 + $1.kcal } / sum * whole
            return Part(id: largest.id, kind: kind, kcal: (share / 10).rounded() * 10)
        }
        guard let top = out.indices.max(by: { out[$0].kcal < out[$1].kcal }) else { return [] }
        let shown: Double = out.reduce(0) { $0 + $1.kcal }
        out[top].kcal += whole - shown
        return out.filter { $0.kcal > 0 }
    }

    /// Der Teller dazu; voller Kreis wie auf „Heute“ das Ende des Zielbereichs, ohne Bereich das Tagesziel.
    static func plate(_ parts: [Part], goal: Double, low: Double?, high: Double?) -> Z2PlateDay? {
        guard !parts.isEmpty else { return nil }
        let portions: [Z2PlateDay.Portion] = parts.map { Z2PlateDay.Portion(id: $0.id, name: "", kcal: $0.kcal, protein: 0) }
        return Z2PlateDay.make(portions: portions, shownEaten: parts.reduce(0) { $0 + $1.kcal }, goal: goal, low: low, high: high)
    }
}
