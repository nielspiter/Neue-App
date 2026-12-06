import Foundation

/// GP-0047 (D217, Inventar Nr. 64 und 67): Regeln der Formulare „Eigene Mahlzeit“ und „Eigenes Lebensmittel“ auf der neuen
/// Oberfläche, ohne Ansicht, damit Tests sie festhalten. Es gelten genau die Prüfungen des alten Formulars; neu ist nur,
/// dass der Grund, warum der Hauptknopf noch aus ist, benannt wird.
enum OwnFormRules {
    /// Neue Formulare nur auf der neuen Oberfläche mit Stufe 2; Stufe 1 und die alte Oberfläche behalten das alte Formular.
    static func usesNewForm(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.current(defaults: defaults) == .stage2
    }

    /// Was beim Lebensmittel noch fehlt, damit gesichert werden kann.
    enum FoodIssue: Equatable {
        case needsKcal
        case needsServingGrams
    }

    /// Wie im alten Formular: Kalorien über 0 und, bei Werten je Portion, ein Portionsgewicht über 0.
    static func foodIssue(kcal: Double?, perPortion: Bool, servingGrams: Double?) -> FoodIssue? {
        if (kcal ?? 0) <= 0 { return .needsKcal }
        if perPortion && (servingGrams ?? 0) <= 0 { return .needsServingGrams }
        return nil
    }

    static func canSaveFood(kcal: Double?, perPortion: Bool, servingGrams: Double?) -> Bool {
        foodIssue(kcal: kcal, perPortion: perPortion, servingGrams: servingGrams) == nil
    }

    static func foodHintKey(_ issue: FoodIssue?) -> String? {
        switch issue {
        case .needsKcal: return "gp47.food.hint.kcal"
        case .needsServingGrams: return "gp47.food.hint.serving"
        case nil: return nil
        }
    }

    /// Hinweis „Bitte prüfen“ nur bei speicherbaren, aber unplausiblen Werten (wie im alten Formular; kein Verbot).
    static func showsImplausibleHint(canSave: Bool, per100: Nutrients) -> Bool {
        canSave && !OwnFoodMath.isPlausible(per100)
    }

    /// Was bei der Mahlzeit noch fehlt: mindestens eine Zutat.
    enum DishIssue: Equatable { case needsItem }

    static func dishIssue(itemCount: Int) -> DishIssue? { itemCount > 0 ? nil : .needsItem }

    static func canSaveDish(itemCount: Int) -> Bool { dishIssue(itemCount: itemCount) == nil }

    static func dishHintKey(_ issue: DishIssue?) -> String? { issue == nil ? nil : "gp47.dish.hint.items" }

    /// „Zutat hinzufügen“ (eigene Werte): Menge und Kalorien je 100 g über 0.
    static func canAddManualItem(grams: Double?, kcal100: Double?) -> Bool {
        (grams ?? 0) > 0 && (kcal100 ?? 0) > 0
    }

    /// Portionen wie im alten Formular: 1 bis 24.
    static let portionRange: ClosedRange<Int> = 1...24
}
