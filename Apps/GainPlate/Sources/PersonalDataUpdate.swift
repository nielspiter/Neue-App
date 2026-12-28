import Foundation
import PhotoCore

/// Neue Oberfläche, Auflage Prüfer „Angaben“: Geschlecht, Geburtsjahr und Größe nachträglich ändern.
/// Reine Regeln ohne Ansicht (testbar). Die Rechnung ist dieselbe wie nach dem Fragebogen: `GainPlan.make` mit
/// `NewQuestionnaire.planAnswers`, danach `P8Questionnaire.adjust` und die Schutzprüfung (`TargetWeightGuard`,
/// `LoseRules` und die Regeln des Schutzfalls über `GainPlan.make`). Ziel, Tempo und Zielgewicht bleiben, wie sie sind.
/// Das aktuelle Gewicht gehört nicht hierher (Gewichts-Blatt); es geht nur als Zahl in die Rechnung ein.
enum PersonalDataUpdate {
    /// Mindestalter wie im Fragebogen (`Recipe.config.minimumAge`, Kern: `AgeGate.isOldEnough`).
    static let minimumAge = 18
    /// Bereich der Größe wie im Fragebogen (`NewQuestionnaire`, Frage „height“).
    static let heightRange: ClosedRange<Double> = 140...220
    /// GP-0346b: ältestes Geburtsjahr im Rad (wie bisher 100 Jahre zurück).
    static let oldestAge = 100

    /// GP-0346b: Geburtsjahre, die das Rad anbietet (aufsteigend). Nur Jahre, die `AgeGate.isOldEnough` mit
    /// `minimumAge` bestehen; wer im laufenden Jahr 18 wird, ist dabei (Selbstauskunft wie im Fragebogen).
    /// Die Prüfung beim Speichern (`rejection`) bleibt als zweites Schloss.
    static func allowedBirthYears(now: Date = .now) -> [Int] {
        let year: Int = Calendar.current.component(.year, from: now)
        return ((year - oldestAge)...year).filter { AgeGate.isOldEnough(birthYear: $0, minimumAge: minimumAge, now: now) }
    }

    /// GP-0346b: gespeichertes Jahr in den Bereich des Rads holen (sonst stünde das Rad auf keinem Eintrag).
    static func clampedBirthYear(_ year: Int, now: Date = .now) -> Int {
        let allowed: [Int] = allowedBirthYears(now: now)
        guard let oldest = allowed.first, let youngest = allowed.last else { return year }
        return min(max(year, oldest), youngest)
    }

    /// GP-0346b: gespeichertes Jahr ergibt weniger als das Mindestalter (normal unmöglich). Die Seite sagt es dann,
    /// statt das Jahr still zu verschieben.
    static func isTooYoung(_ year: Int, now: Date = .now) -> Bool {
        !AgeGate.isOldEnough(birthYear: year, minimumAge: minimumAge, now: now)
    }

    struct Input: Equatable {
        var sex: GainPlan.Sex
        var birthYear: Int
        var heightCm: Double
    }

    enum Rejection: Equatable {
        /// Geburtsjahr ergibt weniger als 18 Jahre (oder liegt in der Zukunft).
        case underAge
        /// Größe außerhalb des Bereichs des Fragebogens.
        case heightOutOfRange
    }

    struct Result: Equatable {
        /// Neuer Plan; `nil`, wenn abgelehnt.
        let plan: GainPlan?
        /// Neue Antworten des Fragebogens (für die Ablage); bei Ablehnung die alten.
        let answers: OnboardingAnswers
        /// Ruhige Meldung der Schutzregeln, wenn sie etwas geändert haben (`SafetyNoticeCard`).
        let notice: SafetyNotice.Reason?
        let rejection: Rejection?
        /// Dieselben Angaben wie vorher: nichts gerechnet, nichts geändert (N8).
        var unchanged = false

        var isSaved: Bool { plan != nil }
    }

    /// Angaben, wie sie jetzt gelten: Antworten aus dem Fragebogen, sonst aus dem Plan (Geburtsjahr aus dem Alter).
    static func current(plan: GainPlan, answers: OnboardingAnswers, now: Date = .now) -> Input {
        let year: Int = answers.int("birthYear") ?? (Calendar.current.component(.year, from: now) - plan.age)
        return Input(sex: plan.sex, birthYear: year, heightCm: plan.heightCm)
    }

    /// Prüft die Eingabe wie der Fragebogen.
    static func rejection(for input: Input, now: Date = .now) -> Rejection? {
        if !AgeGate.isOldEnough(birthYear: input.birthYear, minimumAge: minimumAge, now: now) { return .underAge }
        if !heightRange.contains(input.heightCm) { return .heightOutOfRange }
        return nil
    }

    /// Rechnet den Plan mit den neuen Angaben neu. `currentKg`: letztes Gewicht (ohne Wiegung das Startgewicht).
    static func apply(_ input: Input, plan old: GainPlan, answers stored: OnboardingAnswers, currentKg: Double?,
                      now: Date = .now) -> Result {
        if let reason = rejection(for: input, now: now) {
            return Result(plan: nil, answers: stored, notice: nil, rejection: reason)
        }
        if input == current(plan: old, answers: stored, now: now) {
            return Result(plan: old, answers: stored, notice: nil, rejection: nil, unchanged: true)
        }
        let weight: Double = (currentKg ?? 0) > 0 ? (currentKg ?? 0) : old.startWeight

        // Neue Antworten: Angaben ersetzen, Ziel und Zielgewicht aus dem Plan (nicht aus alten Antworten).
        var answers: OnboardingAnswers = stored
        answers["sex"] = input.sex.rawValue
        answers["birthYear"] = String(input.birthYear)
        answers["height"] = String(Int(input.heightCm.rounded()))

        let made: GainPlan = remade(plan: old, answers: answers, weight: weight)

        var plan: GainPlan = old
        plan.sex = made.sex
        plan.age = made.age
        plan.heightCm = made.heightCm
        plan.lowBMI = old.lowBMI || made.lowBMI
        plan.edCaution = old.edCaution || made.edCaution

        if made.goal != old.goal {
            // Eine Schutzregel hat das Ziel geändert (z. B. Abnehmen nicht erlaubt): Halten, wie im Fragebogen.
            plan.goal = made.goal
            plan.phase = made.phase
            plan.phaseSince = made.phaseSince
            plan.maintainStartKcal = made.maintainStartKcal
            plan.goalFocus = made.goalFocus
            plan.weeklyGainKg = made.weeklyGainKg
            plan.targetWeight = made.targetWeight
            applyTargets(from: made, to: &plan)
        } else if usesBaseTargets(old) {
            applyTargets(from: keepingPace(of: old, in: made), to: &plan)
        } else if old.style != .manual {
            // Eigene Einstellungen (Halten nach Aufbau, Definieren, Wochen-Abgleich): kcal um den Unterschied im
            // Verbrauch verschieben, Tempo und Ziele bleiben.
            let before: Double = GainPlan.bmr(sex: old.sex, weight: weight, heightCm: old.heightCm, age: old.age) * old.activityFactor
            let after: Double = GainPlan.bmr(sex: plan.sex, weight: weight, heightCm: plan.heightCm, age: plan.age) * old.activityFactor
            let kcal: Double = ((old.kcalTarget + (after - before)) / 10).rounded() * 10
            plan.kcalTarget = min(max(kcal, ProgramRules.kcalRange.lowerBound), ProgramRules.kcalRange.upperBound)
            plan.carbsTarget = GoalModes.carbs(kcal: plan.kcalTarget, plan: plan)
        }

        // N8: Selbst gesetzte Ziele bleiben; weicht die Rechnung ab, steht ihr Vorschlag zur Wahl.
        plan = OwnTargets.merged(plan, old: old)

        // Schutz: neue Größe prüfen (BMI unter 17,5 = Schutzfall, Definieren endet, Zielgewicht nie unter BMI 18,5).
        let checked: (plan: GainPlan, reason: SafetyNotice.Reason?) =
            TargetWeightGuard.changingHeight(plan, to: plan.heightCm, currentKg: weight)
        plan = checked.plan
        // N10: Der Schutz geht vor dem eigenen Ziel, mit Meldung.
        let raised = TargetPriority.protected(plan, currentKg: weight)
        if let raised { plan = raised.plan }
        plan = TargetPriority.withSafeSuggestion(plan, currentKg: weight)
        let notice: SafetyNotice.Reason? = raised?.reason ?? EffectProtection.adjustNotice(old: old, new: plan) ?? checked.reason
        return Result(plan: plan, answers: answers, notice: notice, rejection: nil)
    }

    /// Plan in dem Zustand, in dem `GainPlan.make` dieselben Ziele liefert: geführt, Phase passend zum Ziel.
    private static func usesBaseTargets(_ plan: GainPlan) -> Bool {
        let expected: GoalPhase = plan.goal.isGain ? .gain : (plan.goal == .lose ? .lose : .maintain)
        return plan.style != .manual && plan.currentPhase == expected
    }

    private static func applyTargets(from made: GainPlan, to plan: inout GainPlan) {
        plan.kcalTarget = made.kcalTarget
        plan.proteinTarget = made.proteinTarget
        plan.carbsTarget = made.carbsTarget
        plan.fatTarget = made.fatTarget
        HealthProtein.copyMarks(from: made, to: &plan)
    }

    /// Dieselbe Rechnung wie nach dem Fragebogen (`GainPlateApp`): Ziel, Zielgewicht und Starttag aus dem Plan, Rest aus den Antworten.
    private static func remade(plan old: GainPlan, answers: OnboardingAnswers, weight: Double) -> GainPlan {
        var forPlan: OnboardingAnswers = answers
        forPlan["weight"] = String(weight)
        forPlan["goal"] = old.goalFocus == RecompGoal.raw ? RecompGoal.raw : old.goal.rawValue
        // GP-0342: ohne Freigabe rechnet „Angaben ändern“ nie einen Abnehm-Plan neu.
        if forPlan["goal"] == GainPlan.Goal.lose.rawValue, !LoseRules.offered { forPlan["goal"] = GainPlan.Goal.maintain.rawValue }
        forPlan["target"] = String(old.targetWeight)
        if forPlan["edHistory"] == nil, old.edCaution { forPlan["edHistory"] = "skip" }
        if let experience = old.trainingExperience { forPlan["trainingExperience"] = experience }

        return P8Questionnaire.adjust(
            GainPlan.make(from: NewQuestionnaire.planAnswers(forPlan), now: old.startDate), answers: forPlan)
    }

    /// Tempo bleibt wie eingestellt; der Unterschied zum Standard-Tempo geht in die kcal (wie `GoalChange`).
    static func keepingPace(of old: GainPlan, in made: GainPlan) -> GainPlan {
        guard old.goal.isGain, abs(old.weeklyGainKg - made.weeklyGainKg) > 0.001 else { return made }
        var next: GainPlan = made
        let delta: Double = GoalChange.kcalDelta(fromPace: made.weeklyGainKg, toPace: old.weeklyGainKg)
        next.kcalTarget = max(made.kcalTarget + delta, ProgramRules.kcalRange.lowerBound)
        next.carbsTarget = GoalModes.carbs(kcal: next.kcalTarget, plan: made)
        return next
    }

    /// Ziele, wie die Rechnung sie zum heutigen Plan ergäbe (zum Erkennen selbst gesetzter Werte in älteren Plänen).
    static func rebuilt(plan: GainPlan, answers stored: OnboardingAnswers, now: Date = .now) -> GainPlan {
        var answers: OnboardingAnswers = stored
        let input: Input = current(plan: plan, answers: stored, now: now)
        answers["sex"] = input.sex.rawValue
        answers["birthYear"] = String(input.birthYear)
        answers["height"] = String(Int(input.heightCm.rounded()))
        return keepingPace(of: plan, in: remade(plan: plan, answers: answers, weight: plan.startWeight))
    }

    // MARK: Ablage

    /// Rechnet neu und legt das Ergebnis ab: Antworten des Fragebogens (Kern) und Plan. Die Meldung der Schutzregeln
    /// kommt wie bei jeder Schutzänderung in `SafetyNotice`.
    @MainActor
    static func save(_ input: Input, planStore: PlanStore, currentKg: Double?) -> Result {
        guard let plan = planStore.plan else {
            return Result(plan: nil, answers: HealthAnswer.answers(), notice: nil, rejection: nil)
        }
        let result: Result = apply(input, plan: plan, answers: HealthAnswer.answers(), currentKg: currentKg)
        guard let next = result.plan, !result.unchanged else { return result }
        OnboardingStore.save(result.answers)
        planStore.plan = next
        if let reason = result.notice { SafetyNotice.save(reason) }
        return result
    }
}
