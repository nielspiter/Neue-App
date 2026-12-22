import Foundation

/// GP-0355 (Video 10.12., C8–C10): Kalorien-Karte auf „Heute“ ab Werk mit genau zwei Zahlen: „Zugeführt“ und
/// „Verbleibend“ (Tagesziel minus zugeführt). Kein „Verbraucht“, kein Satz „Noch ca. … kcal bis zum Tagesziel“.
/// Liegt der Tag darüber, heißt die zweite Zahl „Über dem Tagesziel“ (ruhig, ohne Warnfarbe), nie eine negative Zahl.
/// Eiweiß, Kohlenhydrate und Fett stehen darunter in einer eigenen Anzeige (`Z2MacroInfoCard`, nur zur Orientierung).
/// Die bisherige Karte (Bilanz-Formen A bis F bzw. Sollbereich-Karte) holt der Archiv-Schalter zurück
/// (`Z2Archive.Item.balanceCard`). Im Schutzfall und in der zahlenarmen Ansicht gibt es diese Karte nicht.
enum Z2Intake {
    struct Values: Equatable {
        /// Tagesziel in kcal; 0 = keins bekannt.
        var goal: Double
        /// Zugeführt in kcal, gerundet wie die eine Zählung (`Z2OneCount.shownKcal`).
        var eaten: Double
        var hasEstimates: Bool

        var hasGoal: Bool { goal > 0 && goal.isFinite }
        /// Tagesziel minus zugeführt, nie unter 0.
        var remaining: Double { hasGoal ? max(goal - eaten, 0) : 0 }
        /// Zugeführt über dem Tagesziel, nie unter 0.
        var over: Double { hasGoal ? max(eaten - goal, 0) : 0 }
        var isOver: Bool { hasGoal && eaten > goal }
    }

    static func values(goal: Double, eaten: Double, hasEstimates: Bool) -> Values {
        // GP-0350: dieselbe Rundung wie die Zählung.
        Values(goal: goal, eaten: Z2OneCount.shownKcal(eaten, hasEstimates: hasEstimates), hasEstimates: hasEstimates)
    }

    static func values(summary: NewTodaySummary) -> Values {
        values(goal: summary.targets.kcal, eaten: summary.eaten.kcal, hasEstimates: summary.hasEstimates)
    }

    static let eatenKey = "gp355.intake.eaten"
    static let remainingKey = "gp355.intake.remaining"
    /// Vorhandener ruhiger Begriff „Über dem Tagesziel“ (GP-0328).
    static let overKey = "gp328.over"

    /// Die beiden Überschriften der Karte, in dieser Reihenfolge.
    static func titleKeys(_ values: Values) -> [String] {
        [eatenKey, values.isOver ? overKey : remainingKey]
    }

    /// Zahl der zweiten Spalte: verbleibend bzw. darüber; ohne Tagesziel nil („–“).
    static func secondNumber(_ values: Values) -> Double? {
        guard values.hasGoal else { return nil }
        return values.isOver ? values.over : values.remaining
    }

    /// GP-0370: Zeile unter der großen Zahl in der Mitte des Tellers.
    static func plateLabelKey(_ values: Values) -> String { values.isOver ? "gp370.plate.over" : "gp370.plate.left" }

    /// Vorlesetext (Zahlen schon in der gewählten Einheit, darum `Z2Units.sentence`).
    static func accessibilityText(_ values: Values) -> String {
        let number: String = Z2Units.energyNumber(values.eaten)
        let eaten: String = values.hasEstimates ? Z2Units.sentence("gp291.approx", number) : number
        guard let second = secondNumber(values) else { return Z2Units.sentence("gp355.intake.ax.noGoal", eaten) }
        return Z2Units.sentence(values.isOver ? "gp355.intake.ax.over" : "gp355.intake.ax", eaten,
                                Z2Units.energyNumber(second))
    }

    static let keys: [String] = [eatenKey, remainingKey, overKey, "gp355.intake.ax", "gp355.intake.ax.over",
                                 "gp355.intake.ax.noGoal", "gp370.plate.left", "gp370.plate.over",
                                 "gp370.plate.eaten", "gp370.plate.open"]
}
