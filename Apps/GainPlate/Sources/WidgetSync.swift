import Foundation
import PhotoCoreShared

extension GainWidgetValues {
    /// Tageswerte aus den heutigen Mahlzeiten, gleiche Rechnung wie Ring und Tagebuch.
    init(todayMeals meals: [Meal], kcalTarget: Double, proteinTarget: Double) {
        let totals = meals.totals
        let span = meals.kcalSpan
        let protein = meals.proteinSpan
        self.init(target: kcalTarget, eaten: totals.kcal, low: span.low, high: span.high,
                  hasEstimates: meals.hasEstimates, protein: totals.protein, proteinTarget: proteinTarget,
                  proteinLow: protein.low, proteinHigh: protein.high)
    }
}

/// Was das Tages-Widget aus Plan und heutigen Einträgen zeigt: Werte von heute, dazu die Ziele der nächsten sieben Tage.
struct GainWidgetPlan: Equatable {
    var today: GainWidgetValues
    var kcal: [Int: Double]
    var protein: [Int: Double]

    /// `nil` ohne Plan: Das Widget bleibt bei „einrichten“.
    init?(meals: [Meal], plan: GainPlan?, now: Date = .now, calendar: Calendar = .current) {
        guard let plan else { return nil }
        today = GainWidgetValues(todayMeals: meals.on(now, calendar: calendar), kcalTarget: plan.kcalTarget(on: now, calendar: calendar),
                                 proteinTarget: plan.proteinTarget(on: now, calendar: calendar))
        kcal = [:]
        protein = [:]
        let start = calendar.startOfDay(for: now)
        for offset in 0..<7 {
            guard let day = calendar.date(byAdding: .day, value: offset, to: start) else { continue }
            let weekday: Int = calendar.component(.weekday, from: day)
            kcal[weekday] = plan.kcalTarget(on: day, calendar: calendar)
            protein[weekday] = plan.proteinTarget(on: day, calendar: calendar)
        }
    }

    func write(to store: SharedSnapshot) {
        today.write(to: store)
        GainWidget.writeWeekdayTargets(kcal, to: store)
        GainWidget.writeWeekdayProteinTargets(protein, to: store)
    }
}

extension GainWidgetDay {
    /// Die letzten sieben Tage bis `now` für das Wochen-Widget: gegessen mit Spanne (gleiche Rechnung wie im Tagebuch)
    /// und das Tagesziel. Ein Fastentag-Eintrag zählt als eingetragen (mit 0 kcal).
    static func week(meals: [Meal], plan: GainPlan?, now: Date = .now, calendar: Calendar = .current) -> [GainWidgetDay] {
        let today = calendar.startOfDay(for: now)
        return (0..<7).reversed().compactMap { offset -> GainWidgetDay? in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
            let dayMeals = meals.on(day, calendar: calendar)
            let span = dayMeals.kcalSpan
            return GainWidgetDay(day: day, kcal: dayMeals.totals.kcal.rounded(), low: span.low.rounded(), high: span.high.rounded(),
                                 target: DayTargets.make(plan: plan, on: day, calendar: calendar).kcal.rounded(),
                                 logged: !dayMeals.isEmpty)
        }
    }
}
