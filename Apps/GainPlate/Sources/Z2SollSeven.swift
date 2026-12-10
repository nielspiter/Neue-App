import Foundation

/// GP-0351 (Bündel 10, Soll-Abgleich Video 7): Rechenteil der drei neuen Vorschau-Punkte (`Z2PreviewFlags.macroField`,
/// `mealsRecent`, `progressGoal`). Keine eigenen Zahlen: alles kommt aus `Z2MealsTab`, `Z2ProgressBoard.targetWeek`
/// (die eine Zählung „im Tagesziel“, GP-0349) und den Grenzen von `Z2Balance.state` (95 % bis 115 % bzw. 105 %).

// MARK: Mahlzeiten: „Zuletzt gegessen“ im Verbund

enum Z2MealsRecent {
    /// Höchstens so viele Gerichte unter „Zuletzt gegessen“ (die Tageszeiten darunter zeigen den Rest).
    static let shownLimit = 5

    /// Die jüngsten verschiedenen Gerichte (Reihenfolge aus `Z2MealsTab.recent`), ohne die schon unter „Passt noch in
    /// deinen Tag“ gezeigten, damit kein Gericht zweimal direkt untereinander steht.
    static func lastEaten(_ recent: [Meal], excluding fitting: [Meal], limit: Int = shownLimit) -> [Meal] {
        let shown: Set<String> = Set(fitting.map { Z2MealsTab.key($0.name) })
        return Array(recent.filter { !shown.contains(Z2MealsTab.key($0.name)) }.prefix(max(limit, 0)))
    }

    /// GP-0352 (Bündel 11, Punkt 9): Gerichte für die Tageszeiten ohne die schon unter „Zuletzt gegessen“ und „Passt noch
    /// in deinen Tag“ gezeigten (gleicher Name zählt als dasselbe Gericht, wie `lastEaten`).
    static func timeOfDaySource(_ recent: [Meal], lastEaten: [Meal], fitting: [Meal]) -> [Meal] {
        let shown: Set<String> = Set((lastEaten + fitting).map { Z2MealsTab.key($0.name) })
        return recent.filter { !shown.contains(Z2MealsTab.key($0.name)) }
    }
}

// MARK: Fortschritt: Ziel und Tagesziel ohne Sollbereich

enum Z2TargetProgress {
    /// Oben im Fortschritt (Gegenstück zu `Z2GoalRangeSummaryCard`): Ziel, Tagesziel, Wochenschnitt mit Lage
    /// (drunter, drin, drüber) und Annäherung, Zähler „x von y Tagen im Tagesziel“ aus derselben Woche wie die Wochenkarte.
    struct Summary: Equatable {
        var goal: Z2TargetRange.Goal
        var target: Double
        var average: Double?
        var state: Z2Balance.State?
        var inTarget: Int
        var rated: Int
        /// true = näher am Tagesziel als in der Woche davor; sonst nil oder false (dann steht nichts, wie GP-0347).
        var approaching: Bool?
    }

    /// Bereich „im Tagesziel“ um ein Tagesziel, mit denselben Grenzen wie `Z2Balance.state` und `Z2Balance.targetZone`.
    static func zone(target: Double, isBudget: Bool) -> (low: Double, high: Double)? {
        guard target > 0 else { return nil }
        let upper: Double = isBudget ? NewDayScore.budgetFullUntil : NewDayScore.gainFullUntil
        return (target * NewDayStatus.reachedShare, target * upper)
    }

    /// Wie `Z2ProgressBoard.approaching`, nur gegen die Zone um das Tagesziel statt gegen den Sollbereich.
    static func approaching(thisWeek: Double?, lastWeek: Double?, target: Double, isBudget: Bool) -> Bool? {
        guard let now = thisWeek, let before = lastWeek,
              let band: (low: Double, high: Double) = Self.zone(target: target, isBudget: isBudget) else {
            return nil
        }
        func distance(_ value: Double) -> Double {
            value < band.low ? band.low - value : (value > band.high ? value - band.high : 0)
        }
        return distance(now) < distance(before)
    }

    /// nil ohne Plan oder ohne Tagesziel (dann zeigt die Seite die Karte nicht). Das Ziel nach den Schutzregeln
    /// (`Z2TargetRange.effectiveGoal`: Abnehmen nur freigegeben und nie im Schutzfall).
    static func summary(plan: GainPlan?, week: Z2ProgressBoard.TargetWeek, target: Double, isBudget: Bool,
                        lastWeekAverage: Double?, protection: Bool) -> Summary? {
        guard plan != nil, target > 0 else { return nil }
        let average: Double? = week.average
        let goal: Z2TargetRange.Goal = Z2TargetRange.effectiveGoal(Z2TargetRange.goal(of: plan), protection: protection)
        // GP-0352 (Bündel 11, Punkt 5): der Wochenschnitt wird am Schnitt der Tagesziele derselben gezählten Tage
        // gemessen (jeder Tag mit seinem Ziel, wie „x von y“), nicht am heutigen Tagesziel.
        let rating: Double = week.averageTarget.flatMap { $0 > 0 && $0.isFinite ? $0 : nil } ?? target
        return Summary(goal: goal, target: target, average: average,
                       state: average.map { Z2Balance.state(eaten: $0, goal: rating, isBudget: isBudget) },
                       inTarget: week.inTarget, rated: week.ratedCount,
                       approaching: approaching(thisWeek: average, lastWeek: lastWeekAverage, target: rating,
                                                isBudget: isBudget))
    }

    /// Schlüssel des Satzes zum Wochenschnitt (Zahl kommt über `Z2Units.sentence`).
    static func statusKey(_ state: Z2Balance.State) -> String {
        switch state {
        case .under: return "gp351.goal.under"
        case .inTarget: return "gp351.goal.inside"
        case .over: return "gp351.goal.over"
        }
    }
}
