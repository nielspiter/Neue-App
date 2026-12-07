import Foundation

/// GP-0074 (D244, Stufe 2, Nr. 61): Mengen-Blatt des Lebensmittel-Details aus der Suche, gleich wie im Foto-Ergebnis (D215).
/// Reine Rechnung, keine Oberfläche; Schnellwahl und Summe kommen aus `Z2ItemAmounts`. Werte aus der Datenbank, keine Schätzung.
enum Z2SearchAmount {
    /// Nur neue Oberfläche und Stufe 2; Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)`, nie über den rohen Schlüssel.
    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Menge nach der Schnellwahl, immer vom Ausgangswert aus (Weniger 75 %, Mehr 125 %, auf 5 gerundet); „Passt“ = Ausgangswert.
    static func amount(base: Double, step: Z2ItemAmounts.Nudge) -> Double {
        Z2ItemAmounts.edit(original: base, step: step) ?? base
    }

    /// Welche Schnellwahl zur eingetragenen Menge passt; bei eigener Zahl oder leerem Feld keine.
    static func selection(base: Double, amount: Double?) -> Z2ItemAmounts.Nudge? {
        guard let amount, amount > 0, amount.isFinite else { return nil }
        return Z2ItemAmounts.selection(original: base, edit: abs(amount - base) < 0.5 ? nil : amount)
    }

    /// Summenzeile: Menge und Werte für die eingetragene Menge, gleich gerundet wie die Werte oben im Blatt.
    static func sum(product: FoodProduct, amount: Double?) -> Z2ItemAmounts.Sum {
        guard let amount, amount > 0, amount.isFinite else { return .zero }
        let values = product.amount(grams: amount)
        return Z2ItemAmounts.Sum(grams: amount, kcal: values.kcal, protein: values.protein, carbs: values.carbs, fat: values.fat)
    }
}
