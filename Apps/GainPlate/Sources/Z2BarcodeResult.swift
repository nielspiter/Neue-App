import Foundation

/// GP-0082 (D252, Stufe 2): Strichcode-Ergebnis zeigt dieselbe Karte wie das Foto-Ergebnis (Kopf mit kcal und Nährwerten
/// aus `NewMealSummaryHeader`, Weniger/Passt/Mehr und Summenzeile aus dem Mengen-Blatt D215/D244).
/// Reine Rechnung, keine Oberfläche. Werte kommen aus Packung oder eigenem Lebensmittel, keine Schätzung.
enum Z2BarcodeResult {
    /// Nur neue Oberfläche und Stufe 2; Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)`, nie über den rohen Schlüssel.
    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Ausgangsmenge für Weniger/Passt/Mehr: die Menge, mit der das Ergebnis erscheint (Portion laut Packung, sonst 100).
    static func baseGrams(servingGrams: Double?) -> Double {
        NewBarcodeLogic.defaultGrams(servingGrams: servingGrams)
    }

    /// Menge nach der Schnellwahl, immer vom Ausgangswert aus (wie im Foto-Ergebnis und in der Suche).
    static func amount(base: Double, step: Z2ItemAmounts.Nudge) -> Double {
        Z2SearchAmount.amount(base: base, step: step)
    }

    /// Welche Schnellwahl zur eingetragenen Menge passt; bei eigener Zahl oder leerem Feld keine.
    static func selection(base: Double, amount: Double?) -> Z2ItemAmounts.Nudge? {
        Z2SearchAmount.selection(base: base, amount: amount)
    }

    /// Summenzeile: Menge und die Werte, die der Kopf der Karte für diese Menge zeigt (damit beide gleich bleiben).
    static func sum(grams: Double?, values: NewBarcodeLogic.Amount) -> Z2ItemAmounts.Sum {
        guard let grams, grams > 0, grams.isFinite else { return .zero }
        return Z2ItemAmounts.Sum(grams: grams, kcal: values.kcal, protein: values.protein, carbs: values.carbs, fat: values.fat)
    }

    /// Änderung der kcal gegenüber der Ausgangsmenge für die Plakette am Kopf; nil, wenn es keine gültige Menge gibt.
    static func kcalDelta(grams: Double?, values: NewBarcodeLogic.Amount, baseValues: NewBarcodeLogic.Amount) -> Double? {
        guard let grams, grams > 0, grams.isFinite else { return nil }
        return values.kcal - baseValues.kcal
    }
}
