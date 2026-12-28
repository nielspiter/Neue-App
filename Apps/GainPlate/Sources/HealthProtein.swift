import Foundation

/// Eiweißziel nach einer geänderten Gesundheits-Angabe (Entscheidung 28.12.2026): Wer später „trifft zu“ angibt, bekommt sofort
/// dasselbe vorsichtige Eiweißziel wie jemand, der es gleich angibt. Ein selbst eingetragenes höheres Ziel ändert die App nicht still,
/// sie fragt einmal. Zurück auf „Nichts davon“ erhöht nichts von selbst, sondern bietet die höhere Stufe an.
/// Geändert wird immer der Plan selbst; Heute, Ziel-Seiten, Wochen-Abgleich, Uhr und Widget lesen ihn.
enum HealthProtein {
    static let pendingKey = "gain.health.protein"

    /// Was nach der Antwort noch zu sagen oder zu fragen ist.
    enum Pending: String { case lowered, ask, offer }

    struct Change: Equatable {
        var plan: GainPlan
        var pending: Pending?
    }

    /// Ab diesem Abstand in g gilt ein Wert als höher (Ziele sind ganze Gramm).
    private static let tolerance = 0.5

    // MARK: Regeln ohne Ablage

    /// Vorsichtiger Wert: nach den Angaben gerechnet, ohne die höhere Stufe.
    static func cautious(_ plan: GainPlan) -> Double {
        if let formula = plan.proteinFormula { return formula }
        // Älterer Plan ohne den Merker: dieselbe Rechnung wie `GainPlan.make`.
        let experience: TrainingExperience? = TrainingExperience(rawValue: plan.trainingExperience ?? "")
        let perKg: Double = TrainingExperience.effect(experience, goal: plan.goal).proteinPerKg
        return (P8Questionnaire.proteinReferenceKg(plan) * perKg).rounded()
    }

    /// Hat die App das jetzige Ziel selbst erhöht? Dann der Wert davor, sonst `nil`.
    static func valueBeforeAutomaticRaise(_ plan: GainPlan) -> Double? {
        if let before = plan.proteinBeforeRaise, let raised = plan.proteinRaised {
            return abs(plan.proteinTarget - raised) < tolerance ? before : nil
        }
        guard plan.proteinFormula == nil, plan.isRecomp else { return nil }
        let raised: Double = RecompGoal.protein(current: 0, weightKg: plan.referenceWeightKg)
        if abs(plan.proteinTarget - raised) < tolerance { return min(cautious(plan), raised) }
        // Älterer Plan mit der Vorliebe „eher mehr“: beide Werte um dieselbe Stufe höher.
        let kg: Double = P8Questionnaire.proteinReferenceKg(plan)
        let more: Double = P8Questionnaire.ProteinPreference.more.deltaPerKg
        guard kg > 0, abs(plan.proteinTarget - P8Questionnaire.shiftedProtein(raised, delta: more, referenceKg: kg)) < tolerance
        else { return nil }
        return min(P8Questionnaire.shiftedProtein(cautious(plan), delta: more, referenceKg: kg), plan.proteinTarget)
    }

    /// Nimmt nur die eigene Erhöhung der App zurück.
    static func loweringAutomaticRaise(_ plan: GainPlan) -> GainPlan {
        guard let before = valueBeforeAutomaticRaise(plan), plan.proteinTarget > before + tolerance else { return plan }
        var p = plan
        if p.proteinFormula == nil { p.proteinFormula = before }
        if p.proteinRaised == nil {
            p.proteinBeforeRaise = before
            p.proteinRaised = plan.proteinTarget
        }
        return settingProtein(before, in: p)
    }

    /// Liegt ein eigenes Ziel (Grundziel oder Tage im eigenen Programm) über dem vorsichtigen Wert?
    static func ownIsHigher(_ plan: GainPlan) -> Bool {
        let limit: Double = cautious(plan)
        guard plan.style != .guided else { return plan.proteinTarget > limit + tolerance }
        let perKg: Double = cautiousPerKg(plan)
        return (1...7).contains { plan.dayTarget(weekday: $0).proteinPerKg > perKg + 0.001 }
    }

    /// Vorsichtiger Wert je kg im Raster der Regler, gerundet wie der Startwert eines Programms.
    private static func cautiousPerKg(_ plan: GainPlan) -> Double {
        let raw: Double = ProgramRules.clampProtein(cautious(plan) / max(plan.referenceWeightKg, 1))
        return (raw / ProgramRules.proteinStep).rounded() * ProgramRules.proteinStep
    }

    /// Antwort „übernehmen“ auf die Frage nach dem eigenen Ziel.
    static func acceptingCautious(_ plan: GainPlan) -> GainPlan {
        var p: GainPlan = settingProtein(min(plan.proteinTarget, cautious(plan)), in: plan)
        if plan.style != .guided {
            let perKg: Double = cautiousPerKg(plan)
            p.dayTargets = (1...7).map { weekday in
                var day: DayTarget = plan.dayTarget(weekday: weekday)
                day.proteinPerKg = min(day.proteinPerKg, perKg)
                return day
            }
        }
        return p
    }

    /// Höhere Stufe, die nach „Nichts davon“ angeboten wird; `nil`, wenn es nichts anzubieten gibt.
    static func offeredRaise(_ plan: GainPlan) -> Double? {
        guard plan.style == .guided, RecompGoal.isActive(plan),
              RecompGoal.raisesProtein(plan: plan, healthAnswer: LoseHealthCheck.none) else { return nil }
        // Neuere Pläne ohne Merker haben keine höhere Stufe (z. B. schon viel Eiweiß durch Trainingserfahrung).
        guard let raised = plan.proteinRaised
                ?? (plan.proteinFormula == nil ? RecompGoal.protein(current: 0, weightKg: plan.referenceWeightKg) : nil) else { return nil }
        return raised > plan.proteinTarget + tolerance ? raised : nil
    }

    static func acceptingRaise(_ plan: GainPlan) -> GainPlan {
        guard let raised = offeredRaise(plan) else { return plan }
        var p = plan
        p.proteinBeforeRaise = plan.proteinTarget
        p.proteinRaised = raised
        return settingProtein(raised, in: p)
    }

    /// Neue Angabe auf den Plan anwenden.
    static func change(_ plan: GainPlan, to answer: String) -> Change {
        if answer == LoseHealthCheck.applies {
            let next: GainPlan = loweringAutomaticRaise(plan)
            if ownIsHigher(next) { return Change(plan: next, pending: .ask) }
            return Change(plan: next, pending: next == plan ? nil : .lowered)
        }
        return Change(plan: plan, pending: offeredRaise(plan) == nil ? nil : .offer)
    }

    /// Gilt die gemerkte Frage noch? Plan oder Angabe können sich inzwischen geändert haben.
    static func open(_ raw: String, plan: GainPlan, answer: String?) -> Pending? {
        guard let pending = Pending(rawValue: raw) else { return nil }
        switch pending {
        case .lowered: return answer == LoseHealthCheck.applies ? pending : nil
        case .ask: return (answer == LoseHealthCheck.applies) && ownIsHigher(plan) ? pending : nil
        case .offer: return (answer == LoseHealthCheck.none) && (offeredRaise(plan) != nil) ? pending : nil
        }
    }

    /// Merker eines neu gerechneten Plans übernehmen (zusammen mit seinen Zielen).
    static func copyMarks(from made: GainPlan, to plan: inout GainPlan) {
        plan.proteinFormula = made.proteinFormula
        plan.proteinBeforeRaise = made.proteinBeforeRaise
        plan.proteinRaised = made.proteinRaised
    }

    /// Kalorien und Fett bleiben, die Kohlenhydrate gleichen aus.
    private static func settingProtein(_ value: Double, in plan: GainPlan) -> GainPlan {
        guard value != plan.proteinTarget else { return plan }
        var p = plan
        p.proteinTarget = value
        p.carbsTarget = GoalModes.carbs(kcal: p.kcalTarget, plan: p)
        return p
    }

    // MARK: Antwort speichern

    /// Der eine Weg für jede geänderte Gesundheits-Angabe: Angabe an beiden Orten (`HealthAnswer`) und Plan zusammen.
    @MainActor
    static func answer(_ value: String, planStore: PlanStore) {
        guard value != LoseHealthCheck.answer() else { return }
        HealthAnswer.write(value)
        guard let plan = planStore.plan else {
            UserDefaults.standard.removeObject(forKey: pendingKey)
            return
        }
        apply(change(plan, to: value), planStore: planStore)
    }

    /// Plan setzen und merken, was noch zu sagen oder zu fragen ist.
    @MainActor
    static func apply(_ change: Change, planStore: PlanStore) {
        if change.plan != planStore.plan { planStore.plan = change.plan }
        if let pending = change.pending {
            UserDefaults.standard.set(pending.rawValue, forKey: pendingKey)
        } else {
            UserDefaults.standard.removeObject(forKey: pendingKey)
        }
    }
}
