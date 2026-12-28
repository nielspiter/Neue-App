import Foundation

/// Neue Oberfläche: „Tagesziele“ als vier Zeilen (Kalorien, Eiweiß, Kohlenhydrate, Fett) wie beim Branchenführer.
/// Reine Regeln ohne Ansicht. Die Werte gehen immer auf: Kalorien = 4 × Eiweiß + 4 × Kohlenhydrate + 9 × Fett.
/// Wer Kalorien oder Eiweiß ändert, verschiebt die Kohlenhydrate; wer Kohlenhydrate oder Fett ändert, verschiebt die
/// Kalorien. Gilt nur im geführten Programm (dort stehen die Grundziele im Plan), Grenzen wie im Profil.
enum NutritionGoalField: String, CaseIterable, Identifiable {
    case kcal, protein, carbs, fat

    var id: String { rawValue }

    var titleKey: String {
        switch self {
        case .kcal: return "macro.kcal"
        case .protein: return "macro.protein"
        case .carbs: return "macro.carbs"
        case .fat: return "macro.fat"
        }
    }

    var range: ClosedRange<Double> {
        switch self {
        case .kcal: return ProgramRules.kcalRange
        case .protein: return 40...300
        case .carbs: return 0...900
        case .fat: return 20...300
        }
    }
}

enum NutritionGoalEdit {
    struct Values: Equatable {
        var kcal: Double
        var protein: Double
        var carbs: Double
        var fat: Double

        func value(_ field: NutritionGoalField) -> Double {
            switch field {
            case .kcal: return kcal
            case .protein: return protein
            case .carbs: return carbs
            case .fat: return fat
            }
        }
    }

    static func values(_ plan: GainPlan) -> Values {
        Values(kcal: plan.kcalTarget, protein: plan.proteinTarget, carbs: plan.carbsTarget, fat: plan.fatTarget)
    }

    static func clamp(_ value: Double, _ field: NutritionGoalField) -> Double {
        min(max(value.rounded(), field.range.lowerBound), field.range.upperBound)
    }

    /// Neuer Wert für ein Feld; die anderen passen sich so an, dass die Rechnung aufgeht.
    static func applying(_ field: NutritionGoalField, _ raw: Double, to old: Values) -> Values {
        var v = old
        let value: Double = clamp(raw, field)
        switch field {
        case .kcal:
            v.kcal = value
            balanceCarbs(&v)
        case .protein:
            v.protein = value
            balanceCarbs(&v)
        case .carbs:
            v.carbs = value
            balanceKcal(&v)
        case .fat:
            v.fat = value
            balanceKcal(&v)
        }
        return v
    }

    /// Kalorien fest: Rest in die Kohlenhydrate; reicht er nicht, sinkt das Fett (Eiweiß bleibt, wie gewählt).
    private static func balanceCarbs(_ v: inout Values) {
        let rest: Double = v.kcal - v.protein * 4 - v.fat * 9
        if rest >= 0 {
            v.carbs = (rest / 4).rounded(.down)
        } else {
            v.carbs = 0
            v.fat = max(((v.kcal - v.protein * 4) / 9).rounded(.down), 0)
        }
    }

    /// Nährwerte fest: Kalorien daraus; an den Grenzen gehen die Kalorien vor und die Kohlenhydrate passen sich an.
    private static func balanceKcal(_ v: inout Values) {
        let sum: Double = v.protein * 4 + v.carbs * 4 + v.fat * 9
        let kcal: Double = clamp(sum, .kcal)
        v.kcal = kcal
        if kcal != sum { balanceCarbs(&v) }
    }

    /// Von Hand geändert: Die bearbeiteten Werte gelten ab jetzt als selbst gesetzt (`OwnTargets`).
    static func apply(_ v: Values, to plan: GainPlan, carbsTyped: Bool = false) -> GainPlan {
        var p: GainPlan = OwnTargets.marking(OwnTargets.edited(from: values(plan), to: v, carbsTyped: carbsTyped), in: plan)
        p.set(v)
        p.movedCarbs = nil
        return p
    }
}
