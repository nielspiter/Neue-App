import Foundation

/// Wochen- und Monatsblick (Vorbild MacroFactor, Yazio): Durchschnitt je eingetragenem Tag und wie viele Tage das Ziel
/// erreicht haben. Gleiche Regel wie das Tagebuch: „erreicht“ nur, wenn auch das untere Ende der Spannen reicht;
/// liegt nur die Mitte drüber, zählt der Tag als „wahrscheinlich“.
struct PeriodSummary: Equatable {
    /// Tage im Zeitraum (7 oder 30), heute eingeschlossen.
    let days: Int
    /// Tage mit mindestens einem Eintrag.
    let loggedDays: Int
    let avgKcal: Double
    let avgProtein: Double
    let avgTarget: Double
    let reachedDays: Int
    let likelyDays: Int
    /// Mindestens ein Tag mit unbestätigten Schätzungen: Durchschnitt mit „≈“ zeigen.
    let hasEstimates: Bool

    /// Heute zählt erst, wenn das Ziel schon erreicht ist; ein halber Tag würde den Durchschnitt sonst nach unten ziehen.
    static func make(meals: [Meal], plan: GainPlan?, days: Int, now: Date = .now, calendar: Calendar = .current) -> PeriodSummary {
        let today = calendar.startOfDay(for: now)
        var logged = 0, reached = 0, likely = 0
        var kcal = 0.0, protein = 0.0, target = 0.0
        var estimates = false
        for offset in 0..<days {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { continue }
            let dayMeals = meals.filter { calendar.isDate($0.date, inSameDayAs: day) }
            guard !dayMeals.isEmpty else { continue }
            let dayTarget = plan?.kcalTarget(on: day, calendar: calendar) ?? 0
            let low = dayMeals.kcalSpan.low
            let total = dayMeals.totals.kcal
            let isReached = dayTarget > 0 && low >= dayTarget
            if offset == 0 && !isReached { continue }
            logged += 1
            kcal += total
            protein += dayMeals.totals.protein
            target += dayTarget
            estimates = estimates || dayMeals.hasEstimates
            if isReached { reached += 1 } else if dayTarget > 0 && total >= dayTarget { likely += 1 }
        }
        let n = Double(max(logged, 1))
        return PeriodSummary(days: days, loggedDays: logged, avgKcal: logged > 0 ? kcal / n : 0,
                             avgProtein: logged > 0 ? protein / n : 0, avgTarget: logged > 0 ? target / n : 0,
                             reachedDays: reached, likelyDays: likely, hasEstimates: estimates)
    }
}
