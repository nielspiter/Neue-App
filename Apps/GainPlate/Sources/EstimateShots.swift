import Foundation

/// Beispiel-Ergebnisse nur für die Bilder 17a und 17b (`-shotEstimate plate|protein`, mit `-shotScan YES`).
/// Im normalen Betrieb ohne Wirkung: ohne das Startargument gilt die Antwort der KI.
enum EstimateShots {
    /// Welches Beispiel gezeigt wird; `nil` ohne Startargument.
    static var kind: String? {
        let raw: String = UserDefaults.standard.string(forKey: "shotEstimate") ?? ""
        return raw == "plate" || raw == "protein" || raw == "small" || raw == "mixed" ? raw : nil
    }

    /// Beispiel zum Demo-Foto (gegrillte Hähnchenschenkel):
    /// - `plate`: Tellergröße nicht zu sehen → „niedrig“ mit der Frage nach der Tellergröße (Rezept-Fassung 6).
    /// - `protein`: Kalorien „mittel“, Eiweiß mit eigener, niedrigerer Stufe.
    /// - `small`: ein einzelner Schenkel unter 300 kcal (Absicherung K: „Sehr grobe Schätzung“, Prüfer 5.12.2026).
    static var sample: MealAnalysis? {
        guard let kind else { return nil }
        // GP-0233: gemischtes Gericht (Haferbrei, Werte aus `BasicFoods`) für Belegfoto B1.2.
        if kind == "mixed" { return Z2MixedShot.sample() }
        if kind == "small" {
            let one = MealItem(name: T("ns.shot.small.item"), grams: 110, kcal: 255, protein: 27, carbs: 0, fat: 16,
                               household: T("ns.shot.small.measure"))
            return MealAnalysis(isFood: true, mealName: T("ns.shot.small.name"), items: [one],
                                total: Nutrients(kcal: 255, protein: 27, carbs: 0, fat: 16),
                                confidence: "medium", gainTip: "", note: "", mixedDish: false, hiddenFat: "unlikely",
                                confidenceReason: T("est6.shot.reason.protein"), mainUncertainty: "none",
                                sizeAnchor: T("est6.shot.anchor"), proteinConfidence: "medium", amountVisible: true)
        }
        let items: [MealItem] = [
            MealItem(name: T("est6.shot.item1"), grams: 300, kcal: 690, protein: 72, carbs: 0, fat: 45,
                     household: T("est6.shot.item1.measure")),
            MealItem(name: T("est6.shot.item2"), grams: 30, kcal: 60, protein: 0, carbs: 12, fat: 1,
                     household: T("est6.shot.item2.measure"))
        ]
        let total = Nutrients(kcal: 750, protein: 72, carbs: 12, fat: 46)
        if kind == "plate" {
            return MealAnalysis(isFood: true, mealName: T("est6.shot.name"), items: items, total: total,
                                confidence: "low", gainTip: "", note: "", mixedDish: false, hiddenFat: "possible",
                                confidenceReason: T("est6.shot.reason.plate"), mainUncertainty: "plate",
                                sizeAnchor: "", proteinConfidence: "low", amountVisible: false)
        }
        return MealAnalysis(isFood: true, mealName: T("est6.shot.name"), items: items, total: total,
                            confidence: "medium", gainTip: "", note: "", mixedDish: false, hiddenFat: "unlikely",
                            confidenceReason: T("est6.shot.reason.protein"), mainUncertainty: "none",
                            sizeAnchor: T("est6.shot.anchor"), proteinConfidence: "low", amountVisible: true)
    }
}
