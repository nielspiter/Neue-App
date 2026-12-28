import Foundation
import PhotoCore

/// Rangfolge der Tagesziele (N10 bis N12, 28.12.2026), einmal für alle Wege:
/// 1. Gesundheitsschutz: Untergrenze der Kalorien, Schutzfall, „trifft zu“ beim Eiweiß.
/// 2. Eigenes Ziel (`OwnTargets`).
/// 3. Vorschlag der App.
/// Rang 1 hebt eigene Kalorien mit Meldung an und stellt beim Eiweiß die Gesundheitsfrage. Rang 2 bleibt darüber hinaus unberührt.
enum TargetPriority {
    /// Selbst gesetzte Kohlenhydrate, die eine andere Änderung verschiebt: immer mit beiden Zahlen ansagen.
    struct CarbsMove: Codable, Equatable {
        var from: Double
        var to: Double
    }

    // MARK: Rang 1: Kalorien

    /// Eigene Kalorien unter der Grenze (`EffectProtection.lowestHandKcal`): angehobener Plan und Grund, sonst `nil`.
    static func protected(_ plan: GainPlan, currentKg: Double, healthAnswer: String? = LoseHealthCheck.answer(),
                          released: Bool = EffectProtection.handLossReleased) -> (plan: GainPlan, reason: SafetyNotice.Reason)? {
        guard var raised = EffectProtection.handAdjusted(plan, currentKg: currentKg, healthAnswer: healthAnswer, released: released)
        else { return nil }
        // Schon beim Vorschlag angekommen (bis auf die Rundung): keine zweite, neutrale Frage dazu.
        if let open = raised.plan.suggestedTargets?.kcal, abs(open - raised.plan.kcalTarget) <= 10 {
            raised.plan.dropSuggestion(.kcal)
        }
        return raised
    }

    /// Dieselbe Regel für den gespeicherten Plan, mit Meldung.
    @MainActor
    static func protect(planStore: PlanStore, currentKg: Double) {
        guard let plan = planStore.plan, let raised = protected(plan, currentKg: currentKg) else { return }
        SafetyNotice.save(raised.reason)
        planStore.plan = raised.plan
    }

    // MARK: Rang 1: Eiweiß

    /// „Trifft zu“ und ein Eiweißziel über dem vorsichtigen Wert: Dazu gibt es nur die Gesundheitsfrage, nie die neutrale.
    static func healthDecidesProtein(_ plan: GainPlan, answer: String?) -> Bool {
        answer == LoseHealthCheck.applies && HealthProtein.ownIsHigher(plan)
    }

    /// Steht die Gesundheitsfrage noch aus? Eine bewusste Antwort gilt bis zu dem Wert, den sie behalten hat.
    static func asksHealth(_ plan: GainPlan, answer: String?) -> Bool {
        healthDecidesProtein(plan, answer: answer) && HealthProtein.highest(plan) > (plan.proteinHealthKept ?? 0) + 0.5
    }

    // MARK: Ausgleich

    /// Nach einer selbsttätigen Änderung an Kalorien oder Eiweiß: Kohlenhydrate gleichen aus. Sind sie selbst gesetzt, gleicht das Fett
    /// aus; geht das nicht, wandern sie und `movedCarbs` sagt es an.
    static func balanced(_ plan: GainPlan, from old: GainPlan) -> GainPlan {
        var p = plan
        let fat: Double = ((p.kcalTarget - p.proteinTarget * 4 - old.carbsTarget * 4) / 9).rounded()
        if old.own.contains(.carbs), !old.own.contains(.fat), NutritionGoalField.fat.range.contains(fat) {
            p.carbsTarget = old.carbsTarget
            p.fatTarget = fat
            return p
        }
        p.carbsTarget = GoalModes.carbs(kcal: p.kcalTarget, plan: p)
        if let move = carbsMove(from: old, to: p) { p.movedCarbs = CarbsMove(from: old.movedCarbs?.from ?? move.from, to: move.to) }
        return p
    }

    /// Verschiebt eine Änderung selbst gesetzte Kohlenhydrate? Für die Ansage vor der Wahl.
    static func carbsMove(from old: GainPlan, to new: GainPlan) -> CarbsMove? {
        guard old.own.contains(.carbs), abs(new.carbsTarget - old.carbsTarget) >= 0.5 else { return nil }
        return CarbsMove(from: old.carbsTarget, to: new.carbsTarget)
    }
}
