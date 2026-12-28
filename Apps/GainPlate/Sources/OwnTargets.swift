import Foundation
import PhotoCore

/// Selbst gesetzte Tagesziele (N8, 28.12.2026): Was jemand selbst eingestellt oder ausdrücklich behalten hat, ändert keine neue Rechnung.
/// Weicht ihr Vorschlag ab, steht er mit beiden Zahlen im Plan (`suggestedTargets`), bis jemand wählt. Ausnahme bleiben nur die
/// Schutzregeln (`EffectProtection`), die ein zu niedriges Kalorienziel mit Meldung anheben.
/// Gemerkt wird je Wert. Die Kohlenhydrate gleichen aus, außer sie sind selbst gesetzt; dann gleicht das Fett aus.
enum OwnTargets {
    typealias Field = NutritionGoalField

    /// Offene Vorschläge einer neuen Rechnung. Gelten nur in der Phase, für die gerechnet wurde.
    struct Suggestion: Codable, Equatable {
        var kcal: Double?
        var protein: Double?
        var fat: Double?
        var phase: String?

        func value(_ field: Field) -> Double? {
            switch field {
            case .kcal: return kcal
            case .protein: return protein
            case .fat: return fat
            case .carbs: return nil
            }
        }

        mutating func set(_ value: Double?, _ field: Field) {
            switch field {
            case .kcal: kcal = value
            case .protein: protein = value
            case .fat: fat = value
            case .carbs: break
            }
        }

        var isEmpty: Bool { kcal == nil && protein == nil && fat == nil }
    }

    /// Ein Wert, zu dem die Rechnung etwas anderes vorschlägt.
    struct Question: Equatable, Identifiable {
        let field: Field
        let own: Double
        let suggested: Double
        /// Übernehmen verschiebt selbst gesetzte Kohlenhydrate (N12).
        var carbs: TargetPriority.CarbsMove? = nil
        var id: String { field.rawValue }
    }

    private static let tolerance = 0.5
    /// Reihenfolge der Fragen. Kohlenhydrate folgen aus den anderen Werten und bekommen keine eigene Frage.
    static let asked: [Field] = [.kcal, .protein, .fat]

    /// Beim Eiweiß geht die Gesundheitsfrage vor: nie beide auf einer Seite (N11, N13).
    static func questions(_ plan: GainPlan, healthAnswer: String? = LoseHealthCheck.answer()) -> [Question] {
        guard let open = plan.suggestedTargets, open.phase == plan.currentPhase.rawValue else { return [] }
        let values = NutritionGoalEdit.values(plan)
        let healthFirst: Bool = TargetPriority.healthDecidesProtein(plan, answer: healthAnswer)
        return asked.compactMap { field in
            if field == .protein && healthFirst { return nil }
            guard let suggested = open.value(field), abs(suggested - values.value(field)) >= tolerance else { return nil }
            return Question(field: field, own: values.value(field), suggested: suggested,
                            carbs: TargetPriority.carbsMove(from: plan, to: setting(field, to: suggested, in: plan)))
        }
    }

    // MARK: Merken

    /// Welche Werte wurden bearbeitet? Kohlenhydrate wandern auch als Ausgleich mit; selbst gesetzt sind sie nur, wenn sie jemand selbst
    /// eingetragen hat (`carbsTyped`).
    static func edited(from old: NutritionGoalEdit.Values, to new: NutritionGoalEdit.Values, carbsTyped: Bool = false) -> Set<Field> {
        var fields: Set<Field> = []
        if new.kcal != old.kcal { fields.insert(.kcal) }
        if new.protein != old.protein { fields.insert(.protein) }
        if new.fat != old.fat { fields.insert(.fat) }
        if carbsTyped && new.carbs != old.carbs { fields.insert(.carbs) }
        return fields
    }

    static func marking(_ fields: Set<Field>, in plan: GainPlan) -> GainPlan {
        guard !fields.isEmpty else { return plan }
        var p = plan
        p.own = plan.own.union(fields)
        for field in fields { p.dropSuggestion(field) }
        return p
    }

    // MARK: Antworten auf die Frage

    /// „Meins behalten“: gilt auch bei jeder späteren Rechnung.
    static func keeping(_ field: Field, in plan: GainPlan) -> GainPlan { marking([field], in: plan) }

    /// „Vorschlag übernehmen“: Der Wert gehört wieder der Rechnung.
    static func accepting(_ field: Field, in plan: GainPlan) -> GainPlan {
        guard let value = questions(plan).first(where: { $0.field == field })?.suggested else { return plan }
        return setting(field, to: value, in: plan)
    }

    private static func setting(_ field: Field, to value: Double, in plan: GainPlan) -> GainPlan {
        var p = plan
        var v = NutritionGoalEdit.values(plan)
        switch field {
        case .kcal: v.kcal = value
        case .protein: v.protein = value
        case .fat: v.fat = value
        case .carbs: break
        }
        balanceCarbs(&v)
        p.set(v)
        p.own = plan.own.subtracting([field, .carbs])
        p.dropSuggestion(field)
        return p
    }

    // MARK: Neue Rechnung

    /// `made`: Plan mit den neu gerechneten Zielen. Eigene Werte aus `old` bleiben; `adopt`: Vorschläge, die schon gewählt sind.
    /// `keepsAll`: Es gab nichts Neues zu rechnen, darum bleibt jeder Wert.
    static func merged(_ made: GainPlan, old: GainPlan, adopt: Set<Field> = [], keepsAll: Bool = false) -> GainPlan {
        let own: Set<Field> = old.own.subtracting(adopt.isEmpty ? [] : adopt.union([.carbs]))
        var kept: Set<Field> = keepsAll ? Set(Field.allCases).subtracting(adopt.isEmpty ? [] : adopt.union([.carbs])) : own
        var p = made
        p.own = own
        p.suggestedTargets = nil
        guard !kept.isEmpty else { return p }

        let before = NutritionGoalEdit.values(old)
        let fresh = NutritionGoalEdit.values(made)
        var v = fresh
        if kept.contains(.kcal) { v.kcal = before.kcal }
        if kept.contains(.protein) { v.protein = before.protein }
        if kept.contains(.fat) { v.fat = before.fat }
        if kept.contains(.carbs) {
            v.carbs = before.carbs
            let fat: Double = ((v.kcal - v.protein * 4 - v.carbs * 4) / 9).rounded()
            if !kept.contains(.fat), Field.fat.range.contains(fat) {
                v.fat = fat
            } else if v != before {
                // Geht mit den eigenen Kohlenhydraten nicht auf: alles bleibt, die Vorschläge stehen zur Wahl.
                v = before
                kept = Set(Field.allCases)
            }
        } else {
            balanceCarbs(&v)
        }
        // Nichts anderes herausgekommen: auch die Rundung der Kohlenhydrate bleibt.
        if (v.kcal == before.kcal) && (v.protein == before.protein) && (v.fat == before.fat) { v.carbs = before.carbs }
        p.set(v)

        var open = Suggestion(phase: p.currentPhase.rawValue)
        for field in asked where kept.contains(field) && abs(fresh.value(field) - v.value(field)) >= tolerance {
            open.set(fresh.value(field), field)
        }
        if !open.isEmpty { p.suggestedTargets = open }
        return p
    }

    /// Neuer Plan aus dem Fragebogen: eigene Tagesziele und ein eigenes Programm je Wochentag bleiben.
    static func afterQuestionnaire(_ made: GainPlan, old: GainPlan?, healthAnswer: String? = LoseHealthCheck.answer()) -> GainPlan {
        guard let old else { return made }
        var p = merged(made, old: old)
        p.proteinHealthKept = healthAnswer == LoseHealthCheck.applies ? old.proteinHealthKept : nil
        p.proteinHealthKeptPerKg = healthAnswer == LoseHealthCheck.applies ? old.proteinHealthKeptPerKg : nil
        if old.style != .guided {
            p.programStyle = old.programStyle
            p.dayTargets = old.dayTargets
            p.sameTargetsEveryDay = old.sameTargetsEveryDay
            p.programWeightKg = old.programWeightKg
            p.programSince = old.programSince
        }
        return p
    }

    private static func balanceCarbs(_ v: inout NutritionGoalEdit.Values) {
        v.carbs = max(((v.kcal - v.protein * 4 - v.fat * 9) / 4).rounded(), 0)
    }

    // MARK: Ältere Pläne

    /// Pläne ohne Merker: Was von der eigenen Rechnung abweicht, gilt als selbst gesetzt. Im Zweifel fragt die App also einmal zu viel.
    /// Gerechnet wurde mit dem Gewicht der letzten Neu-Berechnung (`calculatedKg`, Antworten) oder mit dem Startgewicht (N11).
    static func migrated(_ plan: GainPlan, answers: OnboardingAnswers, calculatedKg: Double? = nil, now: Date = .now) -> GainPlan {
        guard plan.ownTargets == nil else { return plan }
        let preference = P8Questionnaire.ProteinPreference(rawValue: answers[P8Questionnaire.proteinPreferenceID] ?? "") ?? .standard
        let weights: [Double] = [calculatedKg, answers.double("weight"), plan.startWeight].compactMap { $0 }.filter { $0 > 0 }
        var own: Set<Field> = [.kcal, .protein, .fat]
        var marked: GainPlan?
        for kg in weights {
            var basis = plan
            basis.startWeight = kg
            let made: GainPlan = PersonalDataUpdate.rebuilt(plan: basis, answers: answers, now: now)
            if abs(made.kcalTarget - plan.kcalTarget) < tolerance { own.remove(.kcal) }
            if abs(made.fatTarget - plan.fatTarget) < tolerance { own.remove(.fat) }
            let marks: GainPlan = HealthProtein.withMarks(basis, preference: preference)
            let levels: [Double] = [marks.proteinFormula, marks.proteinBeforeRaise, marks.proteinRaised].compactMap { $0 }
            let fits: Bool = levels.contains { abs($0 - plan.proteinTarget) < tolerance }
            // Passt keines der Gewichte, gelten die Stufen zum neuesten.
            if (marked == nil) || (fits && own.contains(.protein)) { marked = marks }
            if fits { own.remove(.protein) }
        }
        var p = plan
        if let marked { HealthProtein.copyMarks(from: marked, to: &p) }
        p.own = own
        return p
    }

    @MainActor
    static func migrate(planStore: PlanStore) {
        guard let plan = planStore.plan, plan.ownTargets == nil else { return }
        planStore.plan = migrated(plan, answers: HealthAnswer.answers(), calculatedKg: Z2TargetRange.reference(for: plan)?.kg)
    }
}

extension GainPlan {
    /// Selbst gesetzte Werte; leer auch bei älteren Plänen, bis `OwnTargets.migrate` sie gelesen hat.
    var own: Set<NutritionGoalField> {
        get { Set((ownTargets ?? []).compactMap { NutritionGoalField(rawValue: $0) }) }
        set { ownTargets = newValue.map(\.rawValue).sorted() }
    }

    mutating func dropSuggestion(_ field: NutritionGoalField) {
        suggestedTargets?.set(nil, field)
        if suggestedTargets?.isEmpty ?? false { suggestedTargets = nil }
    }

    mutating func set(_ v: NutritionGoalEdit.Values) {
        kcalTarget = v.kcal
        proteinTarget = v.protein
        carbsTarget = v.carbs
        fatTarget = v.fat
    }
}
