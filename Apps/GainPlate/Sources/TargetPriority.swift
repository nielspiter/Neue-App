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
        guard let plan = planStore.plan else { return }
        guard let raised = protected(plan, currentKg: currentKg) else {
            let safe: GainPlan = withSafeSuggestion(plan, currentKg: currentKg)
            if safe != plan { planStore.plan = safe }
            return
        }
        SafetyNotice.save(raised.reason)
        planStore.plan = withSafeSuggestion(raised.plan, currentKg: currentKg)
    }

    // MARK: Rang 3: Vorschläge der App (N14)

    /// Gewicht, mit dem der Schutz rechnet: der Trend der Waage; ist die letzte Neu-Berechnung neuer als jede Wiegung, ihr Gewicht.
    static func weightKg(plan: GainPlan, weights: [(date: Date, kg: Double)], defaults: UserDefaults = .standard) -> Double {
        let trend: (date: Date, kg: Double)? = WeightTrend.smooth(weights).last
        if let calculated = Z2TargetRange.reference(for: plan, defaults: defaults), calculated.date > (trend?.date ?? .distantPast) {
            return calculated.kg
        }
        return trend?.kg ?? plan.startWeight
    }

    /// Niedrigstes Kalorienziel, das die App vorschlagen darf: Darunter höbe der Schutz es nach dem Übernehmen gleich wieder an.
    /// `nil` beim Abnehmen und Definieren (eigene Regeln).
    static func lowestOffer(_ plan: GainPlan, currentKg: Double) -> Double? {
        guard plan.currentPhase == .gain || plan.currentPhase == .maintain, currentKg > 0 else { return nil }
        return EffectProtection.lowestHandTarget(plan: plan, currentKg: currentKg)
    }

    /// Plan `next`, den die App statt `plan` anbietet: Was sie daran neu setzt, liegt gleich in den Grenzen des Schutzes.
    /// Unveränderte eigene Kalorien bleiben, wie sie sind; dort hebt der Schutz mit Meldung an.
    static func offered(_ next: GainPlan, from plan: GainPlan, currentKg: Double) -> GainPlan {
        let sets: Bool = next.style == .manual ? next.dayTargets != plan.dayTargets
            : (next.kcalTarget != plan.kcalTarget || next.style != plan.style)
        guard sets, var p = protected(next, currentKg: currentKg)?.plan else { return next }
        // Vor der Wahl schon mit beiden Zahlen angesagt.
        p.movedCarbs = next.movedCarbs
        // Bezugswert für „Weiter zunehmen“: Das Anheben ist keine Beobachtung der Waage.
        if let start = next.maintainStartKcal, start == next.kcalTarget { p.maintainStartKcal = p.kcalTarget }
        return p
    }

    /// Offener Kalorien-Vorschlag, der nach dem Übernehmen angehoben würde (kooperativ): gleich auf die Grenze setzen.
    static func withSafeSuggestion(_ plan: GainPlan, currentKg: Double) -> GainPlan {
        guard plan.style == .cooperative, let open = plan.suggestedTargets?.kcal,
              let low = lowestOffer(plan, currentKg: currentKg), open < low else { return plan }
        var p = plan
        p.suggestedTargets?.set(low, .kcal)
        return p
    }

    // MARK: Rang 1: Eiweiß

    /// „Trifft zu“ und ein Eiweißziel über dem vorsichtigen Wert: Dazu gibt es nur die Gesundheitsfrage, nie die neutrale.
    static func healthDecidesProtein(_ plan: GainPlan, answer: String?) -> Bool {
        answer == LoseHealthCheck.applies && HealthProtein.ownIsHigher(plan)
    }

    /// Steht die Gesundheitsfrage noch aus? Eine bewusste Antwort gilt bis zu dem Wert, den sie behalten hat.
    static func asksHealth(_ plan: GainPlan, answer: String?) -> Bool {
        guard healthDecidesProtein(plan, answer: answer) else { return false }
        // Im eigenen Programm gilt der Wert je kg: Ein neues Gewicht allein ist kein höheres Ziel (N16).
        if plan.style != .guided, let kept = plan.proteinHealthKeptPerKg { return HealthProtein.highestPerKg(plan) > kept + 0.001 }
        return HealthProtein.highest(plan) > (plan.proteinHealthKept ?? 0) + 0.5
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
