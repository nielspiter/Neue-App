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

    /// Schnitt in kcal auf 50 gerundet (Prüfung 30.11.): Ein Schnitt aus Schätzungen und Tagen mit Lücken ist nie
    /// auf die kcal genau, die Karte zeigt ihn deshalb immer mit „≈“.
    var roundedAvgKcal: Double { (avgKcal / 50).rounded() * 50 }

    /// Vergleich mit dem Ziel („Ziel im Schnitt …“) erst, wenn mindestens die Hälfte der Tage im Zeitraum Einträge hat.
    /// Bei weniger Tagen sagt der Schnitt zu wenig über den Zeitraum, dann steht nur, woraus er gerechnet ist.
    /// Halten, Definieren, Abnehmen: so nah am Tagesziel zählt ein Tag als „im Ziel“.
    static let budgetBand = 0.1

    var comparesWithTarget: Bool { loggedDays > 0 && loggedDays * 2 >= days }

    /// Heute zählt erst, wenn das Ziel schon erreicht ist; ein halber Tag würde den Durchschnitt sonst nach unten ziehen.
    /// Paket P9 (G-A11): als „nicht alles eingetragen“ markierte Tage (`incompleteDays`) zählen nicht, weder im Schnitt
    /// noch bei „im Ziel“.
    static func make(meals: [Meal], plan: GainPlan?, days: Int, incompleteDays: Set<String> = [], now: Date = .now,
                     calendar: Calendar = .current) -> PeriodSummary {
        let today = calendar.startOfDay(for: now)
        var logged = 0, reached = 0, likely = 0
        var kcal = 0.0, protein = 0.0, target = 0.0
        var estimates = false
        let budget: Bool = (plan?.currentPhase ?? .gain) != .gain
        // Einmal nach Tag gruppieren statt je Tag alle Mahlzeiten zu durchsuchen.
        let byDay: [Date: [Meal]] = Dictionary(grouping: meals) { calendar.startOfDay(for: $0.date) }
        for offset in 0..<days {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { continue }
            let dayMeals = byDay[calendar.startOfDay(for: day)] ?? []
            guard !dayMeals.isEmpty, !incompleteDays.contains(DayCompleteness.dayKey(day, calendar: calendar)) else { continue }
            let dayTarget = plan?.kcalTarget(on: day, calendar: calendar) ?? 0
            let low = dayMeals.kcalSpan.low
            let total = dayMeals.totals.kcal
            // Aufbau: im Ziel, wenn auch das untere Ende das Ziel erreicht. Halten, Definieren, Abnehmen: im Ziel heißt
            // nah am Ziel (±10 %), nie „je weniger, desto besser“ (keine Belohnung fürs Unterschreiten, 3.12.2026).
            let isReached = dayTarget > 0 && (budget ? abs(total - dayTarget) <= dayTarget * PeriodSummary.budgetBand
                                                     : low >= dayTarget)
            if offset == 0 && !isReached { continue }
            logged += 1
            kcal += total
            protein += dayMeals.totals.protein
            target += dayTarget
            estimates = estimates || dayMeals.hasEstimates
            if isReached { reached += 1 } else if !budget && dayTarget > 0 && total >= dayTarget { likely += 1 }
        }
        let n = Double(max(logged, 1))
        return PeriodSummary(days: days, loggedDays: logged, avgKcal: logged > 0 ? kcal / n : 0,
                             avgProtein: logged > 0 ? protein / n : 0, avgTarget: logged > 0 ? target / n : 0,
                             reachedDays: reached, likelyDays: likely, hasEstimates: estimates)
    }
}
