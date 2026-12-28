import Foundation
import PhotoCore

// GP-0133 (Zwischenziel Stufe 2): Einstieg und fertiger Plan. Reine Regeln ohne Ansicht, damit Tests sie
// prüfen. Alles nur auf der neuen Oberfläche in Stufe 2 (`SurfaceStyle.isStage2(defaults:)`, nie den Schlüssel roh);
// Stufe 1 und die alte Oberfläche bleiben unverändert. Der Kern bleibt unverändert: Die Seiten zeigt GainPlate selbst,
// vor dem Fragebogen des Kerns (`FirstStartGate`) bzw. im Plan-Schritt des Kerns (`Z2StartSteps`).

enum Z2Start {
    /// Neue Oberfläche und Stufe 2.
    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Bildschirmfotos mit `-shotStage` zeigen wie bisher gleich Fragebogen und Plan (keine neuen Seiten dazwischen).
    static var screenshotRun: Bool { UserDefaults.standard.string(forKey: "shotStage") != nil }
}

// MARK: - Inventar Nr. 3: Vorname

/// Seite „Vorname“ direkt nach „Willkommen“ (der Fragebogen des Kerns kennt kein Textfeld). Der Name liegt nur auf
/// diesem iPhone in der vorhandenen Ablage `ProfileName` (Profil › Meine Angaben › Dein Name). Er steht in keiner
/// Antwort des Fragebogens und in keinem Kontext an den Vermittler (Test `Z2Gp0133StartPlanTests`).
enum Z2StartName {
    /// Seite gezeigt (Weiter oder Überspringen). Nicht unter „gain.“: gehört nicht in die Sicherung.
    static let askedKey = "gainplate.z2.startNameAsked"

    /// Nur ganz am Anfang: „Neu starten“ gewählt, Fragebogen nicht begonnen, Seite noch nicht gezeigt.
    static func shows(on: Bool, stage: Int, chosen: Bool, asked: Bool, onboardingIndex: Int,
                      screenshotRun: Bool = false) -> Bool {
        on && !screenshotRun && stage == 0 && chosen && !asked && onboardingIndex == 0
    }

    /// FM1: vor dem ersten Ergebnis keine Seite ohne Wirkung auf den Plan; der Name bleibt im Profil eintragbar.
    static func inFirstStart(on: Bool, stage: Int, chosen: Bool, asked: Bool, onboardingIndex: Int,
                             screenshotRun: Bool = false) -> Bool {
        !Z2StartTrim.hides(stage2: on)
            && shows(on: on, stage: stage, chosen: chosen, asked: asked, onboardingIndex: onboardingIndex,
                     screenshotRun: screenshotRun)
    }

    /// „Weiter“: bereinigten Namen in der vorhandenen Ablage speichern (leer = nichts speichern) und Seite merken.
    static func finish(name raw: String, defaults: UserDefaults = .standard) {
        let clean: String = ProfileName.clean(raw)
        if !clean.isEmpty { defaults.set(clean, forKey: ProfileName.storageKey) }
        defaults.set(true, forKey: askedKey)
    }

    /// „Überspringen“: kein Name, Seite gemerkt.
    static func skip(defaults: UserDefaults = .standard) {
        defaults.set(true, forKey: askedKey)
    }

    /// Titel des fertigen Plans, mit Namen nur in Stufe 2 und nur, wenn einer gespeichert ist.
    static func planTitle(name: String, on: Bool) -> String {
        let clean: String = ProfileName.clean(name)
        return on && !clean.isEmpty ? T("z2s.plan.title.name", clean) : T("plan.title")
    }
}

// MARK: - Inventar Nr. 16: Tempo als Schieber mit „Ziel erreicht in …“

/// Ersetzt in Stufe 2 die Frage mit drei Stufen (Langsam, Empfohlen, Zügig) durch eine eigene Seite mit Schieber.
/// Rechnung und Grenzen sind die vorhandenen von „Ziel und Tempo“: `GoalLimits.paceRange(plan:)` (im Schutzfall
/// gedeckelt), `GoalChange.preview` (Untergrenze `KcalFloor`, Wochen bis zum Ziel) und `GoalChange.apply`.
/// Beim Abnehmen zusätzlich Messlatte Nr. 42 (G-A3): unter BMI 22 höchstens 0,25 kg je Woche (`LoseRules.maxPace`).
/// Im Schutzfall und in der zahlenarmen Ansicht keine Seite: Der Plan behält das ruhige Tempo aus `GainPlan.make`,
/// es gibt kein Datum und keine Zahl.
enum Z2StartPace {
    /// Für welchen Plan (Startzeitpunkt) die Seite schon bestätigt wurde. „Fragen neu beantworten“ macht einen neuen Plan,
    /// dann kommt die Seite wieder (sonst bliebe nach dem Neubeantworten nur das Standard-Tempo).
    static let doneKey = "gainplate.z2.startPacePlan"

    /// Die Frage mit drei Stufen im Fragebogen entfällt, wenn die Seite sie ersetzt.
    static func replacesQuestion(defaults: UserDefaults = .standard) -> Bool { Z2Start.isOn(defaults: defaults) }

    static func planMark(_ plan: GainPlan) -> Double { plan.startDate.timeIntervalSince1970 }

    /// Seite zeigen? Nur Aufbauen (oder Abnehmen, falls je freigegeben), geführt, ohne Schutzfall, mit Zahlen.
    static func shows(plan: GainPlan?, state: GateState, on: Bool, doneMark: Double) -> Bool {
        guard on, let plan else { return false }
        guard abs(doneMark - planMark(plan)) > 0.5 else { return false }
        if state.protection || Protection(plan: plan).isActive { return false }
        guard ProtectionGate.showsNumbers(.goalSlider, state), !state.goalLocked, !plan.isGoalLocked else { return false }
        guard plan.style == .guided else { return false }
        if plan.isLosing { return true }
        return plan.currentPhase == .gain && plan.goal.isGain
    }

    /// Bereich des Schiebers: der vorhandene Bereich; beim Abnehmen zusätzlich G-A3 nach Größe und Gewicht.
    /// GP-0343 (H3): `targetRange` = Sollbereich (nur mit Schalter): dann nur Tempi, deren Tagesziel im Bereich bleibt.
    static func range(plan: GainPlan, targetRange: Z2TargetRange.Range? = nil) -> ClosedRange<Double> {
        let base: ClosedRange<Double> = Z2TargetRange.paceRange(plan: plan, within: targetRange)
        guard plan.isLosing else { return base }
        let cap: Double = min(base.upperBound, LoseRules.maxPace(weight: plan.startWeight, heightCm: plan.heightCm))
        return base.lowerBound...max(cap, base.lowerBound)
    }

    /// Sollbereich für die Tempo-Seite (`nil` ohne Schalter). Ohne Wiegung: Rechen-Gewicht oder Startgewicht.
    static func targetRange(plan: GainPlan, defaults: UserDefaults = .standard) -> Z2TargetRange.Range? {
        guard Z2TargetRange.isOn(defaults: defaults) else { return nil }
        return Z2TargetRange.current(plan: plan, latest: nil,
                                     protection: GateState.current(plan: plan, defaults: defaults).protection,
                                     defaults: defaults)
    }

    /// Startwert des Schiebers: das Tempo des Plans, im Bereich.
    static func initialPace(plan: GainPlan, targetRange: Z2TargetRange.Range? = nil) -> Double {
        GoalLimits.clamp(plan.weeklyGainKg, to: range(plan: plan, targetRange: targetRange))
    }

    /// Vorschau mit der vorhandenen Rechnung (Zielgewicht bleibt, aktuelles Gewicht = Startgewicht).
    static func preview(plan: GainPlan, pace: Double, now: Date = .now,
                        targetRange: Z2TargetRange.Range? = nil) -> GoalChange.Preview {
        GoalChange.preview(plan: plan, targetWeight: plan.targetWeight,
                           pace: GoalLimits.clamp(pace, to: range(plan: plan, targetRange: targetRange)),
                           currentKg: plan.startWeight, now: now, targetRange: targetRange)
    }

    /// Plan mit dem gewählten Tempo (ohne Neustart; Schutzprüfung in `GoalChange.apply`).
    static func apply(plan: GainPlan, pace: Double, now: Date = .now,
                      targetRange: Z2TargetRange.Range? = nil) -> GainPlan {
        GoalChange.apply(preview(plan: plan, pace: pace, now: now, targetRange: targetRange), to: plan,
                         currentKg: plan.startWeight, restart: false, now: now)
    }

    /// Wochen bis zum Ziel als Text („1 Woche“, „12 Wochen“); `nil` ohne sinnvolle Rechnung.
    static func weeksText(_ preview: GoalChange.Preview) -> String? {
        guard preview.weeks > 0 else { return nil }
        return preview.weeks == 1 ? T("z2s.pace.week1") : T("z2s.pace.weeks", preview.weeks)
    }
}

// MARK: - Inventar Nr. 25: Mitteilungs-Vorschau im Einstieg

/// Seite „Erinnerungen“ nach dem Fragebogen: zeigt nur ein Beispiel (`ReminderPreviewCard`). Das iPhone fragt erst nach
/// der Erlaubnis, wenn jemand auf „Erinnern“ tippt. Beide Knöpfe merken die Frage in derselben Ablage wie die Frage nach
/// dem ersten Foto (D48), damit niemand zweimal gefragt wird. Im Schutzfall keine Seite (G-A18, wie bisher).
enum Z2StartReminders {
    /// Dieselbe Ablage wie im Foto-Ergebnis (`MealResultView`).
    static let askedKey = "gain.reminders.asked"

    static func shows(on: Bool, asked: Bool, plan: GainPlan?) -> Bool {
        on && !asked && plan != nil && Protection.offersReminders(plan: plan)
    }

    /// Wer die erste Mahlzeit ohne Foto einträgt, sieht die Frage als Zeile auf „Heute“ (`RemindersAfterMealRow`).
    static func offersOnToday(on: Bool, asked: Bool, remindersOn: Bool, plan: GainPlan?, hasMeal: Bool) -> Bool {
        hasMeal && !remindersOn && shows(on: on, asked: asked, plan: plan)
    }

    /// FM1: nicht mehr im Einstieg. Dieselbe Frage kommt nach der ersten Mahlzeit (`MealResultView`, D48).
    static func inFirstStart(on: Bool, asked: Bool, plan: GainPlan?) -> Bool {
        !Z2StartTrim.hides(stage2: on) && shows(on: on, asked: asked, plan: plan)
    }
}

// MARK: - Inventar Nr. 30: fertiger Plan mit änderbaren Werten und Mikronährstoffen

enum Z2PlanEdit {
    /// Werte direkt antippen zum Ändern: Stufe 2, geführt, ohne Schutzfall, Ziel nicht gesperrt. Die Rechnung ist die
    /// der Tagesziel-Seite (`NutritionGoalEdit`, Grenzen wie im Profil, Werte gehen immer auf).
    static func isEditable(plan: GainPlan?, on: Bool) -> Bool {
        guard on, let plan else { return false }
        return !Protection.showsSafetyNote(plan: plan) && !plan.isGoalLocked && plan.style == .guided
    }

    /// Ein Wert geändert, die anderen passen sich an (gleiche Rechnung wie Profil › Tagesziele).
    static func applying(_ field: NutritionGoalField, _ value: Double, to plan: GainPlan) -> GainPlan {
        let next: NutritionGoalEdit.Values = NutritionGoalEdit.applying(field, value, to: NutritionGoalEdit.values(plan))
        return NutritionGoalEdit.apply(next, to: plan, carbsTyped: field == .carbs)
    }
}

/// Aufklappbare Zeilen „Mikronährstoffe“ unter den Zielwerten: die vorhandenen Richtwerte (`NutrientTargets`, DGE
/// D-A-CH, eigene Änderungen gehen vor). Keine neue Zahl. Im Schutzfall und in der zahlenarmen Ansicht keine Karte.
enum Z2PlanMicros {
    static let keys: [String] = ["fiber", "salt", "calcium", "magnesium", "iron", "vitamin-d"]

    struct Row: Equatable {
        let key: String
        let title: String
        let value: String
    }

    static func shows(plan: GainPlan?, on: Bool, defaults: UserDefaults = .standard) -> Bool {
        guard on, let plan else { return false }
        if Protection(plan: plan).isActive { return false }
        return ProtectionGate.showsNumbers(.nutrients, GateState.current(plan: plan, defaults: defaults))
    }

    static func rows(plan: GainPlan?, overridesRaw: String) -> [Row] {
        let overrides: [String: NutrientTarget] = NutrientTargets.overrides(overridesRaw)
        return keys.compactMap { key in
            guard let spec = NutrientCatalog.spec(key),
                  let target = NutrientTargets.effective(key, overrides: overrides, plan: plan) else { return nil }
            return Row(key: key, title: NutrientCatalog.title(spec), value: NutrientTargets.text(target, unit: spec.unit))
        }
    }
}
