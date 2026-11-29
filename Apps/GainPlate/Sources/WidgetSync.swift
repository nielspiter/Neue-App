import Foundation

extension GainWidgetValues {
    /// Tageswerte aus den heutigen Mahlzeiten, gleiche Rechnung wie Ring und Tagebuch.
    init(todayMeals meals: [Meal], kcalTarget: Double, proteinTarget: Double) {
        let totals = meals.totals
        let span = meals.kcalSpan
        self.init(target: kcalTarget, eaten: totals.kcal, low: span.low, high: span.high,
                  hasEstimates: meals.hasEstimates, protein: totals.protein, proteinTarget: proteinTarget)
    }
}
