import Foundation

/// GP-0233 (Neubewertung 8.12. 15:30, Lücke 2; Messlatte B1.2 „gemischte Gerichte unsicherer“): Beispiel-Ergebnis für
/// das Belegfoto `privat-s2-beleg-b2-gemischt` (`-shotEstimate mixed` mit `-qaPhoto demo-oats`). Ein Haferbrei ist ein
/// gemischtes Gericht: Das Ergebnis trägt `mixedDish`, die Ansicht nennt dann `result.mixed` im Grund.
/// Keine erfundenen Zahlen: Jede Zutat kommt mit ihren Werten je 100 g aus der eingebauten Liste `BasicFoods`
/// (USDA FoodData Central); hier stehen nur Kennung, Gramm und Alltagsmenge. Im normalen Betrieb ohne Wirkung.
enum Z2MixedShot {
    struct Part {
        let id: String
        let grams: Double
        let measureKey: String
    }

    static let parts: [Part] = [
        Part(id: "oats", grams: 80, measureKey: "gp233.shot.measure.oats"),
        Part(id: "milkwhole", grams: 250, measureKey: "gp233.shot.measure.milk"),
        Part(id: "banana", grams: 120, measureKey: "gp233.shot.measure.banana"),
        Part(id: "peanutbutter", grams: 30, measureKey: "gp233.shot.measure.peanutbutter")
    ]

    /// Zutaten mit Werten aus der Liste; fehlt eine Kennung, fehlt die Zutat (nie geschätzt).
    static func items(foods: [BasicFood] = BasicFoods.all, language: String = BasicFoods.appLanguage) -> [MealItem] {
        parts.compactMap { part in
            guard let food = foods.first(where: { $0.id == part.id }) else { return nil }
            let factor = part.grams / 100
            return MealItem(name: language == "de" ? food.de : food.en, grams: part.grams,
                            kcal: (food.kcal * factor).rounded(), protein: rounded1(food.protein * factor),
                            carbs: rounded1(food.carbs * factor), fat: rounded1(food.fat * factor),
                            household: T(part.measureKey))
        }
    }

    static func sample(foods: [BasicFood] = BasicFoods.all) -> MealAnalysis? {
        let list = items(foods: foods)
        guard list.count == parts.count else { return nil }
        let total = Nutrients(kcal: list.reduce(0) { $0 + $1.kcal }, protein: rounded1(list.reduce(0) { $0 + $1.protein }),
                              carbs: rounded1(list.reduce(0) { $0 + $1.carbs }), fat: rounded1(list.reduce(0) { $0 + $1.fat }))
        return MealAnalysis(isFood: true, mealName: T("gp233.shot.name"), items: list, total: total,
                            confidence: "medium", gainTip: "", note: "", mixedDish: true, hiddenFat: "possible",
                            confidenceReason: T("gp233.shot.reason"), mainUncertainty: "none",
                            sizeAnchor: "", proteinConfidence: "medium", amountVisible: true)
    }

    private static func rounded1(_ value: Double) -> Double { (value * 10).rounded() / 10 }
}
