import Foundation

/// Tageswerte für die schlanke „Heute“-Seite der neuen Oberfläche (Paket P3). Ohne SwiftUI, damit ohne Bildschirm
/// testbar. Keine eigene Rechnung: Ziele aus `DayTargets` (Plan), Summe aus `[Meal].totals`, Rest aus `RemainingValue`
/// (nie eine Minuszahl), Rundung der Schätzungen wie auf der alten Tageskarte.
struct NewTodaySummary: Equatable {
    var eaten: Nutrients
    var targets: DayTargets
    /// Rest an Kalorien; über dem Ziel steht „erreicht“, nie eine Minuszahl.
    var left: RemainingValue
    var hasEstimates: Bool
    var mealCount: Int
    /// Halten, Körperumbau, Definieren, Abnehmen: das Ziel ist ein Budget, kein Soll zum Auffüllen („übrig“).
    var isBudget: Bool

    static func make(plan: GainPlan?, meals: [Meal], day: Date, calendar: Calendar = .current) -> NewTodaySummary {
        let dayMeals: [Meal] = meals.on(day, calendar: calendar)
        let totals: Nutrients = dayMeals.totals
        let targets: DayTargets = DayTargets.make(plan: plan, on: day, calendar: calendar)
        let estimates: Bool = dayMeals.hasEstimates
        let span = dayMeals.kcalSpan
        let left: RemainingValue = RemainingValue.make(value: totals.kcal, target: targets.kcal, low: span.low,
                                                       high: span.high, step: estimates ? 100 : 50)
        let budget: Bool = (plan?.currentPhase ?? .gain) != .gain || RecompGoal.isActive(plan)
        return NewTodaySummary(eaten: totals, targets: targets, left: left, hasEstimates: estimates,
                               mealCount: dayMeals.count, isBudget: budget)
    }

    /// Gegessen eines Nährwerts (Eiweiß, Kohlenhydrate, Fett).
    func eatenAmount(_ macro: SurfaceMacro) -> Double {
        switch macro {
        case .protein: return eaten.protein
        case .carbs: return eaten.carbs
        case .fat: return eaten.fat
        }
    }

    /// Ziel eines Nährwerts; `nil` ohne Plan (dann nur „gegessen“).
    func targetAmount(_ macro: SurfaceMacro) -> Double? {
        switch macro {
        case .protein: return targets.protein
        case .carbs: return targets.carbs
        case .fat: return targets.fat
        }
    }

    /// Anteil für den Ring, 0…1.
    var kcalProgress: Double { min(max(eaten.kcal / max(targets.kcal, 1), 0), 1) }
}
