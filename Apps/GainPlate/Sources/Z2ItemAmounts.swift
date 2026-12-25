import Foundation

/// GP-0045 (D215, Stufe 2, Nr. 10): Mengen-Blatt im Foto-Ergebnis. Reine Rechnung, keine Oberfläche.
/// Je Bestandteil die Schnellwahl „weniger / passt / mehr“ und die Summe über alle Bestandteile.
/// Nur Entwurf und Anzeige; `Estimate.swift` bleibt unberührt, eine geänderte Menge bleibt eine Schätzung.
enum Z2ItemAmounts {
    /// Stufe 2 und neue Oberfläche an (nur über `SurfaceStyle.current(defaults:)`, nie über den Schlüssel).
    static func isStage2(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Schnellwahl je Bestandteil.
    enum Nudge: CaseIterable, Identifiable {
        case less, fits, more
        var id: Self { self }
        /// Faktor auf die Gramm der ganzen Portion laut KI (immer vom Original aus, nie aufeinander gestapelt).
        var factor: Double {
            switch self {
            case .less: return 0.75
            case .fits: return 1
            case .more: return 1.25
            }
        }
        var titleKey: String {
            switch self {
            case .less: return "s2.items.less"
            case .fits: return "s2.items.fits"
            case .more: return "s2.items.more"
            }
        }
    }

    static let roundingStep: Double = 5
    static let minGrams: Double = 5
    static let maxGrams: Double = 5000

    /// Gramm nach der Schnellwahl: Original mal Faktor, auf 5 g gerundet, mindestens 5 g, höchstens 5000 g.
    /// „Passt“ gibt das Original unverändert zurück. Ungültige Eingaben (null, negativ, unendlich) bleiben, wie sie sind.
    static func nudged(_ grams: Double, step nudge: Nudge) -> Double {
        guard grams > 0, grams.isFinite else { return grams }
        if nudge == .fits { return grams }
        let raw = grams * nudge.factor
        let rounded = (raw / roundingStep).rounded() * roundingStep
        return min(max(rounded, minGrams), maxGrams)
    }

    /// Der Eintrag für `gramEdits`: nil, wenn die Wahl die Menge nicht ändert („passt“ setzt zurück).
    static func edit(original: Double, step nudge: Nudge) -> Double? {
        guard original > 0, original.isFinite else { return nil }
        let value = nudged(original, step: nudge)
        return abs(value - original) < 0.5 ? nil : value
    }

    /// Welche Schnellwahl gerade gilt: ohne Änderung „passt“; passt die Änderung zu keiner Wahl (eigene Gramm), nil.
    static func selection(original: Double, edit: Double?) -> Nudge? {
        guard let edit else { return .fits }
        for option in [Nudge.less, .more] {
            if let value = Z2ItemAmounts.edit(original: original, step: option), abs(value - edit) < 0.5 { return option }
        }
        return nil
    }

    /// GP-0376: Reihenfolge auf der Seite „Stimmen die Mengen?“: meiste Kalorien zuerst, sonst wie erkannt. Nach der
    /// Schätzung, nicht nach Änderungen, damit beim Einstellen keine Zeile springt.
    static func order(_ items: [MealItem]) -> [Int] {
        items.indices.sorted { a, b in items[a].kcal == items[b].kcal ? a < b : items[a].kcal > items[b].kcal }
    }

    /// Wert am Lineal nach dem Ziehen: nach links ziehen heißt mehr. Rastet auf 5 g, bleibt zwischen 5 und 5000 g.
    static func ruled(from start: Double, shift: Double, stepWidth: Double) -> Double {
        guard stepWidth > 0, start.isFinite, shift.isFinite else { return start }
        let raw: Double = start - shift / stepWidth * roundingStep
        return min(max((raw / roundingStep).rounded() * roundingStep, minGrams), maxGrams)
    }

    /// Eine Raste weiter; von einem krummen Wert zur nächsten Raste in dieser Richtung (122 → 125 oder 120).
    static func stepped(_ grams: Double, up: Bool) -> Double {
        let steps: Double = grams / roundingStep
        let next: Double = up ? steps.rounded(.down) + 1 : steps.rounded(.up) - 1
        return min(max(next * roundingStep, minGrams), maxGrams)
    }

    /// Eintrag für `gramEdits` aus der gezeigten Menge (Portion mal Anteil); nil, wenn es die geschätzte Menge ist.
    static func edit(shown: Double, original: Double, amount: Double) -> Double? {
        guard let base = ItemGrams.baseGrams(shown: shown, amount: amount), abs(base - original) >= 0.5 else { return nil }
        return base
    }

    /// Summe über die nicht abgewählten Bestandteile, für die gezeigte Menge (Portion mal gegessener Anteil).
    struct Sum: Equatable {
        var grams: Double
        var kcal: Double
        var protein: Double
        var carbs: Double
        var fat: Double
        static let zero = Sum(grams: 0, kcal: 0, protein: 0, carbs: 0, fat: 0)
    }

    static func total(items: [MealItem], edits: [Int: Double], excluded: Set<Int>, amount: Double) -> Sum {
        guard amount > 0, amount.isFinite else { return .zero }
        let scaled = ItemGrams.apply(edits, to: items)
        var sum = Sum.zero
        for (index, item) in scaled.enumerated() where !excluded.contains(index) {
            sum.grams += item.grams * amount
            sum.kcal += item.kcal * amount
            sum.protein += item.protein * amount
            sum.carbs += item.carbs * amount
            sum.fat += item.fat * amount
        }
        return sum
    }
}
