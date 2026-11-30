import Foundation

// Pflichtpunkt G-29: Ziel sperren, Halten (Übergang zum Erhalt) und Pause, dazu Trainingstag-Zuschlag und
// Umverteilung der Woche als zwei getrennte Regler. Reine Regeln ohne Ansicht, damit Tests sie festhalten.
//
// - Pause (gab es schon, `WeeklyCheckSettings.pausedUntil`): eine Zeit lang kein Vorschlag, Ziele bleiben.
// - Ziel sperren: unbefristet kein Vorschlag; der Wochen-Abgleich ändert nie ein Ziel, bis die Sperre gelöst ist.
// - Halten: Ziele beim geschätzten Verbrauch (kein Überschuss); der Wochen-Abgleich misst gegen 0 kg je Woche und
//   schlägt nur vor, was das Gewicht stabil hält.

/// Phase des Plans.
enum GoalPhase: String, Codable, CaseIterable, Identifiable {
    case gain, maintain
    var id: String { rawValue }
}

extension GainPlan {
    var currentPhase: GoalPhase {
        get { GoalPhase(rawValue: phase ?? "") ?? .gain }
        set { phase = newValue == .gain ? nil : newValue.rawValue }
    }

    var isMaintaining: Bool { currentPhase == .maintain }
    var isGoalLocked: Bool { goalLocked ?? false }

    /// Tempo, gegen das der Wochen-Abgleich misst: beim Halten 0 kg je Woche.
    var checkedPacePerWeek: Double { isMaintaining ? 0 : weeklyGainKg }
}

extension Protection {
    /// Halten heißt: kein Überschuss mehr. In einem Schutzfall (niedriger BMI, Essstörung) bietet GainPlate das nicht an,
    /// damit die Ziele nie ohne Begleitung sinken; die Pause bleibt, sie ändert nichts an den Zielen.
    static func allowsMaintainPhase(plan: GainPlan?) -> Bool { !Protection(plan: plan).isActive }
}

enum GoalModes {
    /// Erhaltungsbedarf in kcal: Mitte des geschätzten Verbrauchs (Waage und Tagebuch), sonst Grundumsatz × Aktivität
    /// beim aktuellen Gewicht. Auf 10 kcal gerundet und in den Grenzen des Programms.
    static func maintenanceKcal(plan: GainPlan, currentKg: Double, expenditureMid: Double? = nil) -> Double {
        let formula = GainPlan.bmr(sex: plan.sex, weight: currentKg > 0 ? currentKg : plan.startWeight,
                                   heightCm: plan.heightCm, age: plan.age) * plan.activityFactor
        let raw: Double
        if let mid = expenditureMid, mid > 0, mid.isFinite { raw = mid } else { raw = formula }
        let rounded = (raw / 10).rounded() * 10
        return min(max(rounded, ProgramRules.kcalRange.lowerBound), ProgramRules.kcalRange.upperBound)
    }

    /// Kohlenhydrate zu einem kcal-Ziel bei gleichem Eiweiß und Fett.
    static func carbs(kcal: Double, plan: GainPlan) -> Double {
        max(((kcal - plan.proteinTarget * 4 - plan.fatTarget * 9) / 4).rounded(), 0)
    }

    /// Setzt GainPlate die kcal? Im manuellen Programm und im Schutzfall nicht.
    static func adjustsKcal(_ plan: GainPlan) -> Bool {
        plan.style != .manual && Protection.goalChangeAdjustsKcal(plan: plan)
    }

    /// Halten: Grundziel auf den Erhaltungsbedarf (kein Überschuss). Ziel und Tempo bleiben gespeichert, damit
    /// „Weiter zunehmen“ dorthin zurückkehrt. Im Schutzfall unverändert.
    static func startMaintaining(_ plan: GainPlan, maintenanceKcal: Double, now: Date = .now) -> GainPlan {
        guard !plan.isMaintaining, Protection.allowsMaintainPhase(plan: plan) else { return plan }
        var p = plan
        p.currentPhase = .maintain
        p.phaseSince = now
        p.gainKcalTarget = plan.kcalTarget
        p.gainCarbsTarget = plan.carbsTarget
        if adjustsKcal(plan) {
            p.kcalTarget = maintenanceKcal
            p.carbsTarget = carbs(kcal: maintenanceKcal, plan: plan)
        }
        p.maintainStartKcal = p.kcalTarget
        return p
    }

    /// Weiter zunehmen: zurück zum Grundziel vor dem Halten, sonst Erhalt plus Überschuss fürs Tempo.
    static func resumeGaining(_ plan: GainPlan, now: Date = .now) -> GainPlan {
        guard plan.isMaintaining else { return plan }
        var p = plan
        p.currentPhase = .gain
        p.phaseSince = now
        if adjustsKcal(plan) {
            let kcal: Double
            if let gain = plan.gainKcalTarget, let start = plan.maintainStartKcal, abs(plan.kcalTarget - start) >= 1 {
                // Beim Halten hat sich der Erhalt verschoben: derselbe Überschuss wie vorher, vom neuen Erhalt aus.
                kcal = plan.kcalTarget + max(gain - start, 0)
            } else if let gain = plan.gainKcalTarget {
                kcal = gain
            } else {
                kcal = plan.kcalTarget + GoalChange.kcalDelta(fromPace: 0, toPace: plan.weeklyGainKg)
            }
            let bounded = min(max(kcal, ProgramRules.kcalRange.lowerBound), ProgramRules.kcalRange.upperBound)
            p.kcalTarget = bounded
            if let gain = plan.gainKcalTarget, let carbs = plan.gainCarbsTarget, bounded == gain {
                p.carbsTarget = carbs
            } else {
                p.carbsTarget = self.carbs(kcal: bounded, plan: plan)
            }
        }
        p.gainKcalTarget = nil
        p.gainCarbsTarget = nil
        p.maintainStartKcal = nil
        return p
    }

    /// Ziel sperren oder lösen.
    static func setLocked(_ locked: Bool, _ plan: GainPlan, now: Date = .now) -> GainPlan {
        var p = plan
        p.goalLocked = locked ? true : nil
        p.goalLockedSince = locked ? now : nil
        return p
    }

    /// Kurzer Stand für Zeilen und den Wochen-Abgleich: „Halten · gesperrt“, „gesperrt“, „Halten“ oder nil.
    enum Status: Equatable { case none, locked, maintaining, maintainingLocked }

    static func status(_ plan: GainPlan?) -> Status {
        guard let plan else { return .none }
        switch (plan.isMaintaining, plan.isGoalLocked) {
        case (true, true): return .maintainingLocked
        case (true, false): return .maintaining
        case (false, true): return .locked
        default: return .none
        }
    }
}

extension WeekBudget {
    /// Vorlagen für die Umverteilung. Beim Zunehmen gibt es keine Vorlage „Trainingstage“: Ein Trainingstag nimmt
    /// nie anderen Tagen etwas weg, dafür ist der Zuschlag da (kommt oben drauf, eigener Regler unter „Trainingstage“).
    /// Beim Halten darf die Woche auch für Trainingstage umverteilt werden (Summe bleibt beim Erhalt).
    static func availablePresets(plan: GainPlan) -> [Preset] {
        let training = plan.trainingWeekdays ?? []
        if plan.isMaintaining, !training.isEmpty, training.count < 7 { return [.weekend, .training, .even] }
        return [.weekend, .even]
    }
}

/// Trainingstag-Zuschlag und Umverteilung der Woche schließen sich aus (G-29, Fassung 2): nie beide zugleich.
/// Der Zuschlag („oben drauf“) ist der Standard. Wer die Woche umverteilt, schaltet den Zuschlag aus, und umgekehrt;
/// die Ansicht sagt dann in einem Satz, was ausgeschaltet wurde.
enum TrainingBudget {
    /// Zuschlag an Trainingstagen wirkt (Tage gewählt, Betrag über 0).
    static func extraActive(_ plan: GainPlan) -> Bool {
        !(plan.trainingWeekdays ?? []).isEmpty && (plan.trainingExtraKcal ?? 0) > 0
    }

    /// Umverteilung eingeschaltet (auch wenn noch alles bei ±0 steht).
    static func shiftActive(_ plan: GainPlan) -> Bool { plan.weekShift != nil }

    /// Umverteilung setzen (`nil` = aus). Schaltet sie ein, geht der Zuschlag auf 0; `turnedOffExtra` sagt, ob das passiert ist.
    static func settingShift(_ shifts: [Double]?, on plan: GainPlan, now: Date = .now,
                             calendar: Calendar = .current) -> (plan: GainPlan, turnedOffExtra: Bool) {
        var p = plan
        p.weekShift = shifts
        p.weekShiftSince = calendar.startOfDay(for: now)
        var off = false
        if shifts != nil, extraActive(plan) {
            p.trainingExtraKcal = 0
            p.trainingSince = now
            off = true
        }
        return (p, off)
    }

    /// Zuschlag setzen. Über 0 (mit Trainingstagen) schaltet er die Umverteilung aus; `turnedOffShift` sagt, ob das passiert ist.
    static func settingExtra(_ kcal: Double, on plan: GainPlan, now: Date = .now) -> (plan: GainPlan, turnedOffShift: Bool) {
        var p = plan
        p.trainingExtraKcal = max(kcal, 0)
        p.trainingSince = now
        return dropShiftIfNeeded(p, before: plan, now: now)
    }

    /// Trainingstage setzen; mit Zuschlag über 0 schaltet das die Umverteilung aus.
    static func settingWeekdays(_ days: [Int], on plan: GainPlan, now: Date = .now) -> (plan: GainPlan, turnedOffShift: Bool) {
        var p = plan
        p.trainingWeekdays = days.sorted()
        p.trainingSince = now
        return dropShiftIfNeeded(p, before: plan, now: now)
    }

    private static func dropShiftIfNeeded(_ p: GainPlan, before: GainPlan, now: Date) -> (plan: GainPlan, turnedOffShift: Bool) {
        guard extraActive(p), shiftActive(p) else { return (p, false) }
        var out = p
        out.weekShift = nil
        out.weekShiftSince = Calendar.current.startOfDay(for: now)
        return (out, true)
    }
}

/// Zustand des Kopfs „Mein Ziel“ auf Plan (Navigationskarte 4.1, B5) mit seiner einen Hauptaktion.
/// Vorrang: Schutzfall vor Pause vor Sperre vor Halten (die strengere Einschränkung gilt, V3).
enum PlanHeadState: Equatable {
    case gaining, maintaining, paused, locked, protection

    static func make(protection: Bool, paused: Bool, locked: Bool, maintaining: Bool) -> PlanHeadState {
        if protection { return .protection }
        if paused { return .paused }
        if locked { return .locked }
        return maintaining ? .maintaining : .gaining
    }

    /// Text der Hauptaktion.
    var actionKey: String {
        switch self {
        case .gaining, .maintaining: return "plan3.head.change"
        case .paused: return "prot4.plan.endPause"
        case .locked: return "prot4.plan.viewLock"
        case .protection: return "prot4.plan.help"
        }
    }
}
