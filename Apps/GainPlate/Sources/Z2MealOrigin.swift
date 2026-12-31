import Foundation
import SwiftData
import PhotoCore

/// D245 (D55, Inventar Nr. 63): Ursprungswerte einer Mahlzeit, beim ersten Ändern im Mahlzeit-Detail (Stufe 2) lokal am
/// Eintrag gemerkt (`Meal.originValuesData`). Kein Netz, kein iCloud-Weg.
struct MealOriginValues: Codable, Equatable {
    var kcal: Double
    var protein: Double
    var carbs: Double
    var fat: Double
    var kcalLow: Double
    var kcalHigh: Double
    var proteinLow: Double
    var proteinHigh: Double
    var confirmed: Bool
    var confidence: String
    var proteinConfidence: String

    init(_ meal: Meal) {
        kcal = meal.kcal
        protein = meal.protein
        carbs = meal.carbs
        fat = meal.fat
        kcalLow = meal.kcalLow
        kcalHigh = meal.kcalHigh
        proteinLow = meal.proteinLow
        proteinHigh = meal.proteinHigh
        confirmed = meal.confirmed
        confidence = meal.confidence
        proteinConfidence = meal.proteinConfidence
    }

    init(_ snapshot: MealSnapshot) {
        kcal = snapshot.kcal
        protein = snapshot.protein
        carbs = snapshot.carbs
        fat = snapshot.fat
        kcalLow = snapshot.kcalLow
        kcalHigh = snapshot.kcalHigh
        proteinLow = snapshot.proteinLow
        proteinHigh = snapshot.proteinHigh
        confirmed = snapshot.confirmed
        confidence = snapshot.confidence
        proteinConfidence = snapshot.proteinConfidence
    }

    func apply(to meal: Meal) {
        meal.kcal = kcal
        meal.protein = protein
        meal.carbs = carbs
        meal.fat = fat
        meal.kcalLow = kcalLow
        meal.kcalHigh = kcalHigh
        meal.proteinLow = proteinLow
        meal.proteinHigh = proteinHigh
        meal.confirmed = confirmed
        meal.confidence = confidence
        meal.proteinConfidence = proteinConfidence
    }
}

extension Meal {
    /// Gemerkte Ursprungswerte; nil, wenn der Eintrag nie geändert wurde.
    var originValues: MealOriginValues? {
        guard let originValuesData else { return nil }
        return try? JSONDecoder().decode(MealOriginValues.self, from: originValuesData)
    }
}

extension Z2EntryDetail {
    /// Beim ersten Ändern: Stand davor merken. Spätere Änderungen lassen den ersten Stand stehen.
    static func rememberOrigin(_ meal: Meal, before: MealSnapshot) {
        guard meal.originValuesData == nil else { return }
        meal.originValuesData = try? JSONEncoder().encode(MealOriginValues(before))
    }

    /// „Zurücksetzen“ nur bei einem Eintrag, dessen Werte von den gemerkten Ursprungswerten abweichen.
    static func canReset(_ meal: Meal) -> Bool {
        guard let origin = meal.originValues else { return false }
        return origin != MealOriginValues(meal)
    }

    /// Setzt die Werte auf den ersten Stand zurück. „Rückgängig“ in der einen Leiste bringt die Werte davor wieder.
    static func resetToOrigin(_ meal: Meal, defaults: UserDefaults = .standard, bar: UndoBar = .shared,
                              now: Date = Date(), fallback: Bool = SurfaceStyle.stage2Default) {
        guard isOn(defaults: defaults, fallback: fallback), canReset(meal), let origin = meal.originValues else { return }
        let before = MealSnapshot(meal)
        let rememberedData = meal.originValuesData
        origin.apply(to: meal)
        meal.originValuesData = nil
        bar.show(.changed, text: T("ns.undo.valuesReset"), mergeKey: AnyHashable(meal.id), now: now, undo: { context in
            before.restoreValues(into: meal)
            meal.originValuesData = rememberedData
            SaveTrouble.save(context)
        })
    }
}
