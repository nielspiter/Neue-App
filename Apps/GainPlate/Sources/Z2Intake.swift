import Foundation

/// GP-0355 (Video 10.12., C8–C10), GP-0374: Zahlen auf „Heute“: eine große („kcal bis zum Zielbereich“, „kcal gegessen“
/// oder „kcal über dem Zielbereich“) und die Summe über der Liste. Kein „Verbraucht“, kein Satz „Noch ca. … kcal bis zum Tagesziel“.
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
        /// GP-0371 (P18): Sollbereich, wenn einer gilt. Bis zu seinem Ende ist der Tag nicht „darüber“.
        var rangeLow: Double? = nil
        var rangeHigh: Double? = nil

        var hasGoal: Bool { goal > 0 && goal.isFinite }
        /// Ab hier ist der Tag „darüber“: das Ende des Sollbereichs, ohne Sollbereich das Tagesziel.
        var top: Double { max(goal, rangeHigh.map { $0.isFinite ? $0 : 0 } ?? 0) }
        /// Im Zielbereich: ab seinem Anfang (GP-0374), nicht erst ab dem Tagesziel. Der grüne Rand und das Wort meinen dasselbe.
        var isInRange: Bool {
            guard hasGoal, let rangeLow, rangeLow > 0, rangeHigh != nil else { return false }
            return eaten >= rangeLow && eaten <= top
        }
        /// Bis zum Anfang des Zielbereichs, ohne Bereich bis zum Tagesziel; nie unter 0.
        var remaining: Double { hasGoal ? max((rangeLow ?? goal) - eaten, 0) : 0 }
        /// Zugeführt über dem Ende des Sollbereichs (ohne Sollbereich: über dem Tagesziel), nie unter 0.
        var over: Double { hasGoal ? max(eaten - top, 0) : 0 }
        var isOver: Bool { hasGoal && eaten > top }
    }

    static func values(goal: Double, eaten: Double, hasEstimates: Bool) -> Values {
        // GP-0350: dieselbe Rundung wie die Zählung.
        Values(goal: goal, eaten: Z2OneCount.shownKcal(eaten, hasEstimates: hasEstimates), hasEstimates: hasEstimates)
    }

    static func values(summary: NewTodaySummary) -> Values {
        values(goal: summary.targets.kcal, eaten: summary.eaten.kcal, hasEstimates: summary.hasEstimates)
    }

    /// Mit dem Sollbereich des Tages (ohne: unverändert).
    static func values(_ values: Values, range: Z2TargetRange.Range?) -> Values {
        var out: Values = values
        out.rangeLow = range?.low
        out.rangeHigh = range?.high
        return out
    }

    static let eatenKey = "gp355.intake.eaten"
    static let remainingKey = "gp355.intake.remaining"
    /// Vorhandener ruhiger Begriff „Über dem Tagesziel“ (GP-0328).
    static let overKey = "gp328.over"
    /// GP-0371: über dem Ende des Sollbereichs bzw. noch darin.
    static let overRangeKey = "gp371.intake.over"
    static let insideKey = "gp300.range.inside"

    /// Die beiden Überschriften der Karte, in dieser Reihenfolge.
    static func titleKeys(_ values: Values) -> [String] {
        if values.isInRange { return [eatenKey, insideKey] }
        return [eatenKey, values.isOver ? (values.rangeHigh == nil ? overKey : overRangeKey) : remainingKey]
    }

    /// Zahl der zweiten Spalte: verbleibend bzw. darüber; im Sollbereich das Zugeführte; ohne Tagesziel nil („–“).
    static func secondNumber(_ values: Values) -> Double? {
        guard values.hasGoal else { return nil }
        if values.isInRange { return values.eaten }
        return values.isOver ? values.over : values.remaining
    }

    /// Wort neben der großen Zahl (GP-0374: die Zahl steht über dem Teller, nie darin).
    static func plateLabelKey(_ values: Values) -> String {
        if values.isInRange { return "gp374.plate.eaten" }
        guard values.isOver else { return values.rangeLow == nil ? "gp370.plate.left" : "gp374.plate.toRange" }
        return values.rangeHigh == nil ? "gp370.plate.over" : "gp371.plate.over"
    }

    /// Neue Gestaltung: Steht „Zielbereich“ schon mit seiner Linie am Bogen, sagen Zahl und Satz es kürzer. Vorgelesen wird immer
    /// der volle Text (`accessibilityText`), dort gibt es keinen Bogen.
    static func boldLabelKey(_ values: Values, namesRange: Bool) -> String {
        let key: String = plateLabelKey(values)
        return namesRange && key == "gp374.plate.toRange" ? boldOpenKey : key
    }
    static let boldOpenKey = "look.today.open"
    static let boldGoalKey = "look.today.goal"

    /// Vorlesetext (Zahlen schon in der gewählten Einheit, darum `Z2Units.sentence`).
    static func accessibilityText(_ values: Values) -> String {
        let number: String = Z2Units.energyNumber(values.eaten)
        let eaten: String = values.hasEstimates ? Z2Units.sentence("gp291.approx", number) : number
        guard let second = secondNumber(values) else { return Z2Units.sentence("gp355.intake.ax.noGoal", eaten) }
        if values.isInRange { return Z2Units.sentence("gp355.intake.ax.noGoal", eaten) + ", " + T(insideKey) }
        if !values.isOver, values.rangeLow != nil {
            return Z2Units.sentence("gp374.intake.ax", eaten, Z2Units.energyNumber(second))
        }
        let overAx: String = values.rangeHigh == nil ? "gp355.intake.ax.over" : "gp371.intake.ax.over"
        return Z2Units.sentence(values.isOver ? overAx : "gp355.intake.ax", eaten,
                                Z2Units.energyNumber(second))
    }

    /// GP-0374: der eine Satz unter der Zahl. „Dein geplantes Abendessen reicht dafür.“ nur, wenn Gegessenes und
    /// Geplantes zusammen wirklich im Zielbereich liegen; sonst stehen dort die Grenzen des Bereichs. `nil` ohne Bereich.
    enum Sentence: Equatable {
        case reached(String)
        case inside(low: Double, high: Double)
        case band(low: Double, high: Double)
        /// Über dem Zielbereich: ein ruhiger Satz ohne Wertung.
        case over
    }

    /// `reachesProtein`: Das Geplante bringt auch das Eiweiß ans Ziel (`plannedReachesProtein`); dann sagt der Satz das mit.
    static func sentence(_ values: Values, planned: [(kcal: Double, kind: TodayTimeGroups.Kind)] = [],
                         reachesProtein: Bool = false) -> Sentence? {
        guard values.hasGoal, let low = values.rangeLow, let high = values.rangeHigh else { return nil }
        if values.isInRange { return .inside(low: low, high: high) }
        if values.isOver { return .over }
        let more: Double = planned.reduce(0) { $0 + max($1.kcal, 0) }
        if more > 0, values.eaten + more >= low, values.eaten + more <= high {
            let kinds: [TodayTimeGroups.Kind] = planned.filter { $0.kcal > 0 }.map { $0.kind }
            let key: String = kinds.count == 1 ? plannedKey(kinds[0]) : "gp374.planned.reaches"
            return .reached(reachesProtein ? key + proteinSuffix : key)
        }
        return .band(low: low, high: high)
    }

    /// „Eine große Zahl“: Nennt der Satz die Grenzen schon, stehen sie nicht noch einmal am Teller.
    static func namesLimits(_ sentence: Sentence?) -> Bool {
        switch sentence {
        case .inside(_, _)?, .band(_, _)?: return true
        case .reached(_)?, .over?, nil: return false
        }
    }

    /// Im Zielbereich ist die große Zahl das Gegessene; die Überschrift der Liste nennt die Summe dann nicht noch einmal.
    static func bigNumberIsEaten(_ values: Values) -> Bool { values.isInRange }

    static let proteinSuffix = ".protein"
    static let overSentenceKey = "gp377.over.sentence"

    /// Nur wenn Gegessenes und Geplantes zusammen das Eiweißziel erreichen und das Gegessene allein noch nicht.
    static func plannedReachesProtein(eaten: Double, planned: Double, goal: Double?) -> Bool {
        guard let goal, goal > 0, planned > 0 else { return false }
        return eaten < goal && eaten + planned >= goal
    }

    static func plannedKey(_ kind: TodayTimeGroups.Kind) -> String { "gp374.planned.reaches." + kind.rawValue }

    static let keys: [String] = [eatenKey, remainingKey, overKey, "gp355.intake.ax", "gp355.intake.ax.over",
                                 "gp355.intake.ax.noGoal", "gp370.plate.left", "gp370.plate.over",
                                 "gp370.plate.open", insideKey,
                                 overRangeKey, "gp374.plate.eaten", "gp374.plate.toRange", "gp374.intake.ax", "gp374.planned.reaches", "gp371.plate.over", "gp371.intake.ax.over", overSentenceKey]
        + ["gp374.planned.reaches" + proteinSuffix]
        + TodayTimeGroups.Kind.allCases.flatMap { [plannedKey($0), plannedKey($0) + proteinSuffix] }
}
