import Foundation
import PhotoCore

/// GP-0302 „Ziel neu berechnen“ (Entscheidung Niels 9.12.): vorausgefülltes Formular (Ziel, Geschlecht, Alter, Größe,
/// Gewicht, Aktivität), dieselbe Rechnung wie nach dem Fragebogen an EINER Stelle (`GainPlan.make`: Mifflin-St Jeor ×
/// Aktivität, Faktoren dort), Vorschau mit Bedarf, Ziel-kcal und Sollbereich. Reine Regeln ohne Ansicht (testbar).
///
/// Fallen (an den Koordinator gemeldet): alte Tage behalten ihren Bereich (`Z2RangeHistory`), eigene Einstellungen bleiben,
/// der Starttag bleibt, das Gewicht wird nicht als Wiegung eingetragen, der Wochen-Abgleich beginnt neu, die Meldung der
/// Schutzregeln kommt wie überall über `SafetyNotice`.
enum Z2Recalculate {
    /// Aktivität wie im Fragebogen (`NewQuestionnaire`, Frage „activity“). Die Faktoren stehen nur in `GainPlan.make`.
    static let activities: [String] = ["low", "medium", "high", "veryHigh"]
    /// Bereich des Gewichts wie im Fragebogen (Frage „weight“).
    static let weightRange: ClosedRange<Double> = 35...180

    struct Input: Equatable {
        var goal: Z2TargetRange.Goal
        var sex: GainPlan.Sex
        var birthYear: Int
        var heightCm: Double
        var weightKg: Double
        var activity: String
    }

    enum Rejection: Equatable {
        case underAge, heightOutOfRange, weightOutOfRange
    }

    struct Preview: Equatable {
        /// Plan, wie er nach dem Speichern aussähe; `nil` bei Ablehnung.
        let plan: GainPlan?
        let answers: OnboardingAnswers
        /// Tagesbedarf (Erhalt) mit den neuen Angaben.
        let needKcal: Double
        /// Grundumsatz (Mifflin-St Jeor über `GainPlan.bmr`, dieselbe Funktion) für „So wird gerechnet“.
        var bmrKcal: Double = 0
        let range: Z2TargetRange.Range?
        let notice: SafetyNotice.Reason?
        let rejection: Rejection?
        /// Gewünschtes Ziel war Abnehmen, gilt aber nicht (Freigabe, Schutzfall oder BMI unter 18,5).
        let loseBlocked: Bool
        /// Dieselben Angaben wie bei der letzten Rechnung (N8): Der Plan bleibt, Abweichungen stehen nur zur Wahl.
        var unchanged = false
        /// Selbst gesetzte Ziele, zu denen die Rechnung etwas anderes vorschlägt (vor der Wahl `adopt`).
        var questions: [OwnTargets.Question] = []
    }

    /// Angaben, wie sie jetzt gelten (vorausgefüllt). Gewicht: letzte Wiegung, sonst das Startgewicht.
    static func current(plan: GainPlan, answers: OnboardingAnswers, latestKg: Double?, now: Date = .now) -> Input {
        let personal = PersonalDataUpdate.current(plan: plan, answers: answers, now: now)
        let kg: Double = (latestKg ?? 0) > 0 ? (latestKg ?? 0) : plan.startWeight
        let stored: String = answers["activity"] ?? ""
        // GP-0342: ohne Freigabe steht ein (früher gespeicherter) Abnehm-Plan als Halten in der Auswahl.
        return Input(goal: Z2TargetRange.effectiveGoal(Z2TargetRange.goal(of: plan), protection: false),
                     sex: personal.sex, birthYear: personal.birthYear,
                     heightCm: personal.heightCm, weightKg: kg,
                     activity: activities.contains(stored) ? stored : "medium")
    }

    static func rejection(for input: Input, now: Date = .now) -> Rejection? {
        let personal = PersonalDataUpdate.Input(sex: input.sex, birthYear: input.birthYear, heightCm: input.heightCm)
        switch PersonalDataUpdate.rejection(for: personal, now: now) {
        case .underAge: return .underAge
        case .heightOutOfRange: return .heightOutOfRange
        case nil: break
        }
        return weightRange.contains(input.weightKg) ? nil : .weightOutOfRange
    }

    /// Ziel des Fragebogens zum gewählten Ziel. Zunehmen = Muskeln ohne Fett (`muscle`); war schon ein Aufbau-Ziel
    /// gewählt, bleibt es. Halten mit Körperumbau bleibt Körperumbau.
    /// GP-0342 (H1): „Abnehmen“ nur mit Freigabe (`LoseRules.offered`); sonst rechnet und speichert die Neu-Berechnung
    /// Halten, nie einen Abnehm-Plan.
    static func questionnaireGoal(_ goal: Z2TargetRange.Goal, old: GainPlan,
                                  loseOffered: Bool = LoseRules.offered) -> String {
        let hold: String = old.goalFocus == RecompGoal.raw ? RecompGoal.raw : GainPlan.Goal.maintain.rawValue
        switch goal {
        case .lose: return loseOffered ? GainPlan.Goal.lose.rawValue : hold
        case .hold: return hold
        case .gain: return old.goal.isGain ? old.goal.rawValue : GainPlan.Goal.muscle.rawValue
        }
    }

    /// Antworten für die Rechnung: gespeicherte Antworten, darin die neuen Angaben.
    static func answers(for input: Input, old: GainPlan, stored: OnboardingAnswers,
                        loseOffered: Bool = LoseRules.offered) -> OnboardingAnswers {
        var a: OnboardingAnswers = stored
        a["sex"] = input.sex.rawValue
        a["birthYear"] = String(input.birthYear)
        a["height"] = String(Int(input.heightCm.rounded()))
        a["weight"] = String(input.weightKg)
        a["activity"] = input.activity
        let goal: String = questionnaireGoal(input.goal, old: old, loseOffered: loseOffered)
        // Zielgewicht nur behalten, wenn die Richtung gleich bleibt; sonst setzt `GainPlan.make` den Standard.
        if goal == old.goal.rawValue || (goal == RecompGoal.raw && old.goal == .maintain) {
            a["target"] = String(old.targetWeight)
        } else {
            a["target"] = nil
        }
        a["goal"] = goal
        if a["edHistory"] == nil, old.edCaution { a["edHistory"] = "skip" }
        if let experience = old.trainingExperience { a["trainingExperience"] = experience }
        return a
    }

    /// Vorschau: dieselbe Rechnung wie nach dem Fragebogen, mit dem alten Starttag; Bereich mit eigenen Abständen je Ziel.
    static func preview(_ input: Input, plan old: GainPlan, answers stored: OnboardingAnswers, protection: Bool,
                        custom: Z2TargetRange.Offsets? = nil, loseOffered: Bool = LoseRules.offered,
                        adopt: Set<NutritionGoalField> = [], defaults: UserDefaults = .standard, now: Date = .now) -> Preview {
        if let reason = rejection(for: input, now: now) {
            return Preview(plan: nil, answers: stored, needKcal: 0, bmrKcal: 0, range: nil, notice: nil, rejection: reason,
                           loseBlocked: false)
        }
        let forPlan: OnboardingAnswers = answers(for: input, old: old, stored: stored, loseOffered: loseOffered)
        let made: GainPlan = P8Questionnaire.adjust(
            GainPlan.make(from: NewQuestionnaire.planAnswers(forPlan), now: old.startDate), answers: forPlan)
        let basisKg: Double = Z2TargetRange.reference(for: old, defaults: defaults)?.kg ?? old.startWeight
        let unchanged: Bool = input == current(plan: old, answers: stored, latestKg: basisKg, now: now)
        let fresh: GainPlan = unchanged
            ? (old.style == .manual ? old : withTargets(of: paced(made, old: old, weightKg: input.weightKg), in: old))
            : merged(made, into: old, weightKg: input.weightKg, now: now)
        // N8: Selbst gesetzte Ziele bleiben, bis jemand den Vorschlag wählt.
        let own: GainPlan = OwnTargets.merged(fresh, old: old, keepsAll: unchanged)
        let chosen: GainPlan = adopt.isEmpty ? own : OwnTargets.merged(fresh, old: old, adopt: adopt, keepsAll: unchanged)
        // Gefragt wird zu dem Wert, der nach dem Schutz gilt.
        let asked: GainPlan = TargetPriority.withSafeSuggestion(TargetPriority.protected(own, currentKg: input.weightKg)?.plan ?? own,
                                                                currentKg: input.weightKg)
        // GP-0342: auch eine laufende Abnehm-Phase aus einem älteren Plan bleibt ohne Freigabe nicht stehen.
        let plan: GainPlan = GoalModes.leavingLoseIfNotReleased(chosen,
                                                                released: loseOffered) ?? made
        let guarded: (plan: GainPlan, reason: SafetyNotice.Reason?) =
            TargetWeightGuard.changingHeight(plan, to: plan.heightCm, currentKg: input.weightKg)
        // N10: Der Schutz geht vor dem eigenen Ziel, mit Meldung.
        let raised = TargetPriority.protected(guarded.plan, currentKg: input.weightKg)
        let next: GainPlan = raised?.plan ?? guarded.plan
        let protects: Bool = protection || next.lowBMI || next.edCaution
        let need: Double = GoalModes.maintenanceKcal(plan: next, currentKg: input.weightKg, expenditureMid: nil)
        let range: Z2TargetRange.Range? = Z2TargetRange.range(plan: next, currentKg: input.weightKg, custom: custom,
                                                              protection: protects, loseOffered: loseOffered)
        let notice: SafetyNotice.Reason? = raised?.reason ?? EffectProtection.adjustNotice(old: old, new: next)
            ?? guarded.reason
        let bmr: Double = GainPlan.bmr(sex: next.sex, weight: input.weightKg, heightCm: next.heightCm, age: next.age)
        return Preview(plan: next, answers: forPlan, needKcal: need, bmrKcal: bmr, range: range, notice: notice, rejection: nil,
                       loseBlocked: input.goal == .lose && range?.goal != .lose, unchanged: unchanged, questions: OwnTargets.questions(asked))
    }

    /// Neuer Plan auf dem alten: Starttag, Startgewicht, Trainingstage, Wochenbudget und Programm bleiben. Bei eigenem
    /// Programm (manuell) bleiben auch kcal und Nährwerte; nur die Angaben ändern sich.
    static func merged(_ made: GainPlan, into old: GainPlan, weightKg: Double, now: Date) -> GainPlan {
        var plan: GainPlan = old
        plan.sex = made.sex
        plan.age = made.age
        plan.heightCm = made.heightCm
        plan.activityFactor = made.activityFactor
        plan.lowBMI = old.lowBMI || made.lowBMI
        plan.edCaution = old.edCaution || made.edCaution
        let goalChanged: Bool = made.goal != old.goal || made.goalFocus != old.goalFocus
        if goalChanged {
            plan.goal = made.goal
            plan.phase = made.phase
            plan.phaseSince = now
            plan.maintainStartKcal = made.maintainStartKcal
            plan.goalFocus = made.goalFocus
            plan.weeklyGainKg = made.weeklyGainKg
            plan.targetWeight = made.targetWeight
        }
        if goalChanged { return withTargets(of: made, in: plan) }
        guard old.style != .manual else { return plan }
        return withTargets(of: paced(made, old: plan, weightKg: weightKg), in: plan)
    }

    /// N8: Auch das eigene Tempo bleibt samt seinen kcal, im selben Bereich wie der Plan aus dem Fragebogen.
    private static func paced(_ made: GainPlan, old: GainPlan, weightKg: Double) -> GainPlan {
        guard made.goal == old.goal else { return made }
        var next: GainPlan = PersonalDataUpdate.keepingPace(of: old, in: made)
        guard next.kcalTarget != made.kcalTarget else { return made }
        let bmr: Double = GainPlan.bmr(sex: made.sex, weight: weightKg, heightCm: made.heightCm, age: made.age)
        next.kcalTarget = Z2TargetRange.fittedStartTarget(next.kcalTarget, goal: .gain, maintenance: bmr * made.activityFactor,
                                                          bmr: bmr, sex: made.sex, protection: old.lowBMI || old.edCaution,
                                                          rangeOn: Z2TargetRange.isOn())
        next.carbsTarget = GoalModes.carbs(kcal: next.kcalTarget, plan: made)
        return next
    }

    private static func withTargets(of made: GainPlan, in old: GainPlan) -> GainPlan {
        var plan: GainPlan = old
        plan.set(NutritionGoalEdit.values(made))
        HealthProtein.copyMarks(from: made, to: &plan)
        return plan
    }

    // MARK: GP-0315: Kapsel im Ergebnis

    enum Badge: Equatable {
        case recommended, atLimit

        var titleKey: String { self == .recommended ? "gp315.badge.recommended" : "gp315.badge.atLimit" }
    }

    /// An der harten Untergrenze (auf 10 kcal genau, wegen der Rundung des Bereichs).
    static func atHardLower(_ offsets: Z2TargetRange.Offsets, hardLower: Double) -> Bool {
        hardLower > -Z2TargetRange.maxOffset && offsets.lower <= hardLower + 10
    }

    /// „An der Grenze“ an der harten Untergrenze oder mit Hinweis nach oben; „Empfohlen“ beim Vorschlag; sonst keine.
    static func badge(offsets: Z2TargetRange.Offsets, suggestion: Z2TargetRange.Offsets, hardLower: Double,
                      upperWarning: Bool) -> Badge? {
        if upperWarning { return .atLimit }
        // GP-0342: Der Vorschlag bleibt „Empfohlen“, auch wenn er an der Grenze des Ziels liegt (Halten −200).
        if matchesSuggestion(offsets, suggestion) { return .recommended }
        return atHardLower(offsets, hardLower: hardLower) ? .atLimit : nil
    }

    static func matchesSuggestion(_ offsets: Z2TargetRange.Offsets, _ suggestion: Z2TargetRange.Offsets) -> Bool {
        abs(offsets.lower - suggestion.lower) <= 10 && abs(offsets.upper - suggestion.upper) <= 10
    }

    /// Fester Teil der Formel je Geschlecht (wie in `GainPlan.bmr`; nur für die Erklärung).
    static func sexTerm(_ sex: GainPlan.Sex) -> Int {
        let base: Double = GainPlan.bmr(sex: .male, weight: 0, heightCm: 0, age: 0) - 5
        return Int((GainPlan.bmr(sex: sex, weight: 0, heightCm: 0, age: 0) - base).rounded())
    }

    // MARK: Ablage

    /// Speichert: Antworten, Plan (Zielverlauf über `PlanStore`), Bereich mit Datum, Wochen-Abgleich neu, Schutz-Meldung.
    /// Das Gewicht wird NICHT als Wiegung eingetragen.
    @MainActor
    static func save(_ preview: Preview, planStore: PlanStore, oldRange: Z2TargetRange.Range?,
                     defaults: UserDefaults = .standard, now: Date = .now) -> Bool {
        // GP-0342 (H1): ein gesperrtes Abnehmen wird nie gespeichert (zweite Sperre neben Rechnung und Knopf).
        guard var next = preview.plan, !preview.loseBlocked else { return false }
        // Beide Zahlen standen auf der Seite: Was nicht übernommen wurde, bleibt ausdrücklich das eigene Ziel.
        for question in OwnTargets.questions(next) { next = OwnTargets.keeping(question.field, in: next) }
        OnboardingStore.save(preview.answers)
        planStore.pendingReason = .goal
        planStore.plan = next
        if let reason = preview.notice { SafetyNotice.save(reason) }
        defaults.set(now.timeIntervalSince1970, forKey: WeeklyCheck.storageKey)
        // GP-0305: Bezug für die 3-%-Erinnerung ist das Gewicht dieser Rechnung (keine Wiegung).
        // GP-0343 (H2): mit Datum, damit der Bereich überall das neuere von Wiegung und Rechen-Gewicht nimmt.
        if let kg = preview.answers.double("weight"), kg > 0 {
            defaults.set(kg, forKey: Z2TargetRange.referenceKgKey)
            defaults.set(now.timeIntervalSince1970, forKey: Z2TargetRange.referenceDateKey)
        }
        // GP-0343 (H4): ein neu berechnetes Ziel ist keine Schutz-Bremse mehr.
        Z2TargetRange.clearBrake(defaults: defaults)
        if let range = preview.range {
            Z2RangeHistory.record(range, since: now, previous: oldRange, defaults: defaults)
        }
        return true
    }
}

/// Sollbereich mit Datum (GP-0302): alte Tage behalten den Bereich, der damals galt, nach einer Neu-Berechnung.
enum Z2RangeHistory {
    static let storageKey = "gp.rangeHistory"
    static let maxEntries = 200

    struct Entry: Codable, Equatable {
        var since: Date
        var goal: String
        var need: Double
        var low: Double
        var high: Double

        var range: Z2TargetRange.Range {
            Z2TargetRange.Range(goal: Z2TargetRange.Goal(rawValue: goal) ?? .hold, need: need, low: low, high: high,
                                raisedByFloor: false)
        }
    }

    static func load(defaults: UserDefaults = .standard) -> [Entry] {
        guard let data = defaults.data(forKey: storageKey),
              let list = try? JSONDecoder().decode([Entry].self, from: data) else { return [] }
        return list.sorted { $0.since < $1.since }
    }

    /// Neuer Bereich ab dem Tag `since`. Beim ersten Mal wird der bisherige Bereich für alle früheren Tage festgehalten.
    /// Mehrere Änderungen am selben Tag: die letzte gilt.
    static func record(_ range: Z2TargetRange.Range, since: Date, previous: Z2TargetRange.Range?,
                       defaults: UserDefaults = .standard, calendar: Calendar = .current) {
        var list: [Entry] = load(defaults: defaults)
        if list.isEmpty, let previous {
            list.append(entry(previous, since: .distantPast))
        }
        let day: Date = calendar.startOfDay(for: since)
        list.removeAll { calendar.isDate($0.since, inSameDayAs: day) }
        list.append(entry(range, since: day))
        list.sort { $0.since < $1.since }
        if list.count > maxEntries { list.removeFirst(list.count - maxEntries) }
        if let data = try? JSONEncoder().encode(list) { defaults.set(data, forKey: storageKey) }
    }

    /// Bereich, der an `day` galt; `nil`, wenn nichts festgehalten ist (dann gilt der aktuelle).
    static func range(on day: Date, in list: [Entry], calendar: Calendar = .current) -> Z2TargetRange.Range? {
        let start: Date = calendar.startOfDay(for: day)
        return list.last { $0.since <= start }?.range
    }

    /// Bereich eines Tages VOR der letzten Neu-Berechnung (danach gilt der aktuelle, der mit dem Gewicht mitgeht).
    static func pastRange(on day: Date, in list: [Entry], calendar: Calendar = .current) -> Z2TargetRange.Range? {
        guard let latest = list.last, calendar.startOfDay(for: day) < latest.since else { return nil }
        return range(on: day, in: list, calendar: calendar)
    }

    private static func entry(_ range: Z2TargetRange.Range, since: Date) -> Entry {
        Entry(since: since, goal: range.goal.rawValue, need: range.need, low: range.low, high: range.high)
    }
}
