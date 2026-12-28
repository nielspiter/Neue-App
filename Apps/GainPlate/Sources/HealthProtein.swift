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

    /// Hat die App das jetzige Ziel selbst erhöht? Dann der Wert davor, sonst `nil`. Ein selbst gesetztes Ziel zählt nie dazu,
    /// auch nicht, wenn Kohlenhydrate und Fett selbst gesetzt sind (dann steht das Eiweiß damit fest).
    static func valueBeforeAutomaticRaise(_ plan: GainPlan) -> Double? {
        guard !plan.own.contains(.protein), !plan.own.isSuperset(of: [.carbs, .fat]),
              let before = plan.proteinBeforeRaise, let raised = plan.proteinRaised else { return nil }
        return abs(plan.proteinTarget - raised) < tolerance ? before : nil
    }

    /// Ältere Pläne kennen ihre Eiweiß-Stufen nicht (N9): aus den Angaben des Plans und der gespeicherten Vorliebe nachtragen.
    static func withMarks(_ plan: GainPlan, preference: P8Questionnaire.ProteinPreference) -> GainPlan {
        guard plan.proteinFormula == nil else { return plan }
        let kg: Double = P8Questionnaire.proteinReferenceKg(plan)
        guard kg > 0 else { return plan }
        func level(_ protein: Double) -> Double {
            preference == .standard ? protein : P8Questionnaire.shiftedProtein(protein, delta: preference.deltaPerKg, referenceKg: kg)
        }
        let plain: Double = cautious(plan)
        let formula: Double = level(plain)
        var p = plan
        p.proteinFormula = formula
        guard plan.isRecomp, RecompGoal.raisesProtein(plan: plan, healthAnswer: LoseHealthCheck.none) else { return p }
        // Aus dem Fragebogen verschiebt die Vorliebe beide Stufen; später in der App begonnen gilt der feste Wert.
        let asked: Double = level(max(plain, (kg * RecompGoal.proteinPerKg).rounded()))
        let started: Double = RecompGoal.protein(current: formula, weightKg: plan.referenceWeightKg)
        // Fällt der feste Wert mit dem vorsichtigen zusammen, sagt das Ziel nichts aus: dann gilt die Stufe aus dem Fragebogen.
        let fromStart: Bool = abs(plan.proteinTarget - started) < tolerance && started > formula + tolerance
        let raised: Double = (plan.goal == .maintain) && !fromStart ? asked
            : (abs(plan.proteinTarget - asked) < tolerance ? asked : started)
        if raised > formula {
            p.proteinBeforeRaise = formula
            p.proteinRaised = raised
        }
        return p
    }

    /// Nimmt nur die eigene Erhöhung der App zurück.
    static func loweringAutomaticRaise(_ plan: GainPlan) -> GainPlan {
        guard let before = valueBeforeAutomaticRaise(plan), plan.proteinTarget > before + tolerance else { return plan }
        var p = plan
        p.dropSuggestion(.protein)
        return settingProtein(before, in: p)
    }

    /// Liegt ein eigenes Ziel (Grundziel oder Tage im eigenen Programm) über dem vorsichtigen Wert?
    static func ownIsHigher(_ plan: GainPlan) -> Bool {
        let limit: Double = cautious(plan)
        guard plan.style != .guided else { return plan.proteinTarget > limit + tolerance }
        let perKg: Double = cautiousPerKg(plan)
        return (1...7).contains { plan.dayTarget(weekday: $0).proteinPerKg > perKg + 0.001 }
    }

    /// Höchstes geltendes Eiweißziel in g (Grundziel oder Tage im eigenen Programm).
    static func highest(_ plan: GainPlan) -> Double {
        guard plan.style != .guided else { return plan.proteinTarget }
        return highestPerKg(plan) * plan.referenceWeightKg
    }

    /// Höchstes Eiweiß der Wochentage in g je kg.
    static func highestPerKg(_ plan: GainPlan) -> Double { (1...7).map { plan.dayTarget(weekday: $0).proteinPerKg }.max() ?? 0 }

    /// Hat jemand das geltende Eiweiß sicher selbst eingetragen oder behalten? Im eigenen Programm können die Tage noch die Werte der
    /// App haben, darum dort der neutrale Satz (N15).
    static func askKey(_ plan: GainPlan) -> String {
        plan.style == .guided && plan.own.contains(.protein) ? "gp411.protein.ask" : "gp414.protein.ask"
    }

    /// Vorsichtiger Wert je kg im Raster der Regler, gerundet wie der Startwert eines Programms.
    private static func cautiousPerKg(_ plan: GainPlan) -> Double {
        let raw: Double = ProgramRules.clampProtein(cautious(plan) / max(plan.referenceWeightKg, 1))
        return (raw / ProgramRules.proteinStep).rounded() * ProgramRules.proteinStep
    }

    /// Antwort „übernehmen“ auf die Frage nach dem eigenen Ziel.
    static func acceptingCautious(_ plan: GainPlan) -> GainPlan {
        var p: GainPlan = settingProtein(min(plan.proteinTarget, cautious(plan)), in: plan)
        // Ausdrücklich übernommen: Der Wert gehört wieder der Rechnung.
        p.own.remove(.protein)
        p.dropSuggestion(.protein)
        p.proteinHealthKept = nil
        p.proteinHealthKeptPerKg = nil
        // Vor der Wahl schon mit beiden Zahlen angesagt.
        p.movedCarbs = plan.movedCarbs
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
        // Ohne Merker gibt es keine höhere Stufe (z. B. schon viel Eiweiß durch Trainingserfahrung).
        guard let raised = plan.proteinRaised else { return nil }
        return raised > plan.proteinTarget + tolerance ? raised : nil
    }

    static func acceptingRaise(_ plan: GainPlan) -> GainPlan {
        guard let raised = offeredRaise(plan) else { return plan }
        var p = plan
        p.proteinBeforeRaise = min(plan.proteinTarget, cautious(plan))
        p.proteinRaised = raised
        p.own.remove(.protein)
        p.dropSuggestion(.protein)
        p = settingProtein(raised, in: p)
        p.movedCarbs = plan.movedCarbs
        return p
    }

    /// „Mein Ziel behalten“ und „Nein, so lassen“ gelten auch bei jeder späteren Rechnung.
    /// Bei „trifft zu“ ist das eine bewusste Antwort auf die Gesundheitsfrage; ein noch höheres Ziel fragt wieder.
    static func keeping(_ plan: GainPlan, answer: String? = LoseHealthCheck.answer()) -> GainPlan {
        var p: GainPlan = OwnTargets.keeping(.protein, in: plan)
        if answer == LoseHealthCheck.applies {
            p.proteinHealthKept = highest(plan)
            p.proteinHealthKeptPerKg = plan.style == .guided ? nil : highestPerKg(plan)
        }
        return p
    }

    /// Neue Angabe auf den Plan anwenden.
    static func change(_ plan: GainPlan, to answer: String) -> Change {
        if answer == LoseHealthCheck.applies {
            var next: GainPlan = loweringAutomaticRaise(plan)
            // Ein offener Vorschlag aus einer früheren Rechnung darf nicht über dem vorsichtigen Wert liegen.
            if let open = next.suggestedTargets?.protein, open > cautious(plan) + tolerance {
                next.suggestedTargets?.set(cautious(plan), .protein)
            }
            if TargetPriority.asksHealth(next, answer: answer) { return Change(plan: next, pending: .ask) }
            return Change(plan: next, pending: next.proteinTarget == plan.proteinTarget ? nil : .lowered)
        }
        var next = plan
        next.proteinHealthKept = nil
        next.proteinHealthKeptPerKg = nil
        return Change(plan: next, pending: offeredRaise(plan) == nil ? nil : .offer)
    }

    /// Gilt die gemerkte Frage noch? Plan oder Angabe können sich inzwischen geändert haben. Die Gesundheitsfrage hängt nur an Plan und
    /// Angabe, damit sie auf jedem Weg kommt (Fragebogen, alter Plan, Sicherung, eigene Eingabe; N11).
    static func open(_ raw: String, plan: GainPlan, answer: String?) -> Pending? {
        if TargetPriority.asksHealth(plan, answer: answer) { return .ask }
        guard let pending = Pending(rawValue: raw) else { return nil }
        switch pending {
        case .lowered: return answer == LoseHealthCheck.applies ? pending : nil
        case .ask: return nil
        case .offer: return (answer == LoseHealthCheck.none) && (offeredRaise(plan) != nil) ? pending : nil
        }
    }

    /// Merker eines neu gerechneten Plans übernehmen (zusammen mit seinen Zielen).
    static func copyMarks(from made: GainPlan, to plan: inout GainPlan) {
        plan.proteinFormula = made.proteinFormula
        plan.proteinBeforeRaise = made.proteinBeforeRaise
        plan.proteinRaised = made.proteinRaised
    }

    /// Kalorien bleiben, Ausgleich wie überall (`TargetPriority.balanced`).
    private static func settingProtein(_ value: Double, in plan: GainPlan) -> GainPlan {
        guard value != plan.proteinTarget else { return plan }
        var p = plan
        p.proteinTarget = value
        return TargetPriority.balanced(p, from: plan)
    }

    // MARK: Antwort speichern

    /// Der eine Weg für jede geänderte Gesundheits-Angabe: Angabe an beiden Orten (`HealthAnswer`) und Plan zusammen.
    @MainActor
    static func answer(_ value: String, planStore: PlanStore) {
        guard value != LoseHealthCheck.answer() else { return }
        OwnTargets.migrate(planStore: planStore)
        HealthAnswer.write(value)
        guard let plan = planStore.plan else {
            UserDefaults.standard.removeObject(forKey: pendingKey)
            return
        }
        apply(change(plan, to: value), planStore: planStore)
    }

    /// Nach „Körperumbau beginnen“ in der App: Blieb ein selbst gesetztes Eiweiß stehen, die höhere Stufe anbieten.
    @MainActor
    static func noteRecompStart(planStore: PlanStore) {
        guard let plan = planStore.plan, LoseHealthCheck.answer() == LoseHealthCheck.none else { return }
        apply(change(plan, to: LoseHealthCheck.none), planStore: planStore)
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
