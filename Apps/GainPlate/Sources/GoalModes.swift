import Foundation

// Pflichtpunkt G-29: Ziel sperren, Halten (Übergang zum Erhalt) und Pause, dazu der Trainingstag-Zuschlag.
// Reine Regeln ohne Ansicht, damit Tests sie festhalten.
//
// - Pause (gab es schon, `WeeklyCheckSettings.pausedUntil`): eine Zeit lang kein Vorschlag, Ziele bleiben.
// - Ziel sperren: unbefristet kein Vorschlag; der Wochen-Abgleich ändert nie ein Ziel, bis die Sperre gelöst ist.
// - Halten: Ziele beim geschätzten Verbrauch (kein Überschuss); der Wochen-Abgleich misst gegen 0 kg je Woche und
//   schlägt nur vor, was das Gewicht stabil hält.
// - Definieren (Entscheidung des Inhabers 30.11.2026, Punkt 9): kurze, begrenzte Zeit leicht unter dem Erhalt
//   („Mini-Cut“), mit Obergrenze für den Abstand, nie in einem Schutzfall, danach klar zurück zum Aufbau.
// - Trainingstag (Entscheidung 30.11.2026, Punkt 4): NUR Zuschlag oben drauf. Training verteilt die Woche nie um.

/// Phase des Plans.
enum GoalPhase: String, Codable, CaseIterable, Identifiable {
    case gain, maintain
    /// Definieren: begrenzte Zeit leicht unter dem Erhalt (`DefineRules`).
    case define
    var id: String { rawValue }
}

extension GainPlan {
    var currentPhase: GoalPhase {
        get { GoalPhase(rawValue: phase ?? "") ?? .gain }
        set { phase = newValue == .gain ? nil : newValue.rawValue }
    }

    var isMaintaining: Bool { currentPhase == .maintain }
    var isDefining: Bool { currentPhase == .define }
    var isGoalLocked: Bool { goalLocked ?? false }

    /// Tempo, gegen das der Wochen-Abgleich misst: beim Halten 0 kg je Woche, beim Definieren das kleine Minus aus dem
    /// gewählten Abstand (z. B. −0,23 kg bei 250 kcal).
    var checkedPacePerWeek: Double {
        switch currentPhase {
        case .gain: return weeklyGainKg
        case .maintain: return 0
        case .define: return DefineRules.pace(deficit: defineDeficit ?? DefineRules.defaultDeficit)
        }
    }
}

extension Protection {
    /// Halten heißt: kein Überschuss mehr. In einem Schutzfall (niedriger BMI, Essstörung) bietet GainPlate das nicht an,
    /// damit die Ziele nie ohne Begleitung sinken; die Pause bleibt, sie ändert nichts an den Zielen.
    static func allowsMaintainPhase(plan: GainPlan?) -> Bool { !Protection(plan: plan).isActive }

    /// Definieren gibt es in keinem Schutzfall: weder angezeigt noch auslösbar (V3, `ProtectionGate` `.defineMode` und
    /// `.startDefine`). Ein früher begonnenes Definieren endet beim Laden (`GoalModes.leavingDefineIfProtected`).
    static func allowsDefinePhase(plan: GainPlan?) -> Bool { plan != nil && !Protection(plan: plan).isActive }
}

/// Untergrenze für das Kalorienziel (MacroFactor Nr. 12, Entscheidung 30.11.2026: bleibt, Stufe wählbar, nie „keine“).
/// Gilt für den Wochen-Abgleich, „Ziel und Tempo“ und Definieren: das Ziel geht nie unter Grundumsatz × Faktor.
enum KcalFloor: String, CaseIterable, Identifiable {
    case standard, higher, highest
    var id: String { rawValue }

    /// Faktor auf den Grundumsatz beim aktuellen Gewicht.
    var factor: Double {
        switch self {
        case .standard: return 1.2
        case .higher: return 1.35
        case .highest: return 1.5
        }
    }

    static func level(_ plan: GainPlan) -> KcalFloor { KcalFloor(rawValue: plan.kcalFloorLevel ?? "") ?? .standard }

    /// Untergrenze in kcal, auf 10 gerundet.
    static func kcal(plan: GainPlan, currentKg: Double) -> Double {
        let kg: Double = currentKg > 0 ? currentKg : plan.startWeight
        let bmr: Double = GainPlan.bmr(sex: plan.sex, weight: kg, heightCm: plan.heightCm, age: plan.age)
        return (bmr * level(plan).factor / 10).rounded() * 10
    }
}

/// Definieren (Mini-Cut) als dritte Phase neben Zunehmen und Halten: kurz, begrenzt, mit gedeckeltem Abstand zum Erhalt.
enum DefineRules {
    /// Wählbare Dauer in Wochen; länger geht nicht.
    static let weekChoices: [Int] = [2, 3, 4, 6]
    static let defaultWeeks = 4
    static let maxWeeks = 6
    /// Abstand unter dem Erhalt in kcal am Tag: Standard und Obergrenze (moderat, kein Hungern).
    static let defaultDeficit = 250.0
    static let maxDeficit = 300.0
    static let minDeficit = 100.0

    static func deficit(_ wanted: Double) -> Double { min(max(wanted, minDeficit), maxDeficit) }

    /// Erwartetes Tempo in kg je Woche (negativ), auf 0,01 gerundet: 250 kcal → −0,23 kg.
    static func pace(deficit: Double) -> Double {
        let kg: Double = DefineRules.deficit(deficit) * 7 / WeeklyCheck.kcalPerKg
        return -(kg * 100).rounded() / 100
    }

    static func weeks(_ wanted: Int) -> Int { min(max(wanted, 1), maxWeeks) }

    /// Ende: Beginn plus Wochen (der Tag davor ist der letzte Tag).
    static func endDate(start: Date, weeks: Int, calendar: Calendar = .current) -> Date {
        let day: Date = calendar.startOfDay(for: start)
        return calendar.date(byAdding: .day, value: 7 * DefineRules.weeks(weeks), to: day) ?? day
    }

    /// Ist die Zeit um? Ohne Enddatum (alte Daten) gilt sie als um: zurück zum Aufbau.
    static func isOver(_ plan: GainPlan, now: Date = .now) -> Bool {
        guard plan.isDefining else { return false }
        guard let until = plan.defineUntil else { return true }
        return now >= until
    }

    /// Volle Tage bis zum Ende (0 am letzten Tag oder danach).
    static func daysLeft(_ plan: GainPlan, now: Date = .now, calendar: Calendar = .current) -> Int {
        guard let until = plan.defineUntil else { return 0 }
        let days: Int = calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: until).day ?? 0
        return max(days, 0)
    }

    /// Ziel beim Definieren: Erhalt minus Abstand, nie unter der Untergrenze und nie unter dem Programm-Minimum,
    /// nie über dem Erhalt.
    static func targetKcal(plan: GainPlan, maintenanceKcal: Double, deficit: Double, currentKg: Double) -> Double {
        let wanted: Double = maintenanceKcal - DefineRules.deficit(deficit)
        let floor: Double = KcalFloor.kcal(plan: plan, currentKg: currentKg)
        let lowest: Double = max(floor, ProgramRules.kcalRange.lowerBound)
        let raw: Double = max(wanted, lowest)
        let rounded: Double = (raw / 10).rounded() * 10
        let ceiling: Double = min(max(maintenanceKcal, ProgramRules.kcalRange.lowerBound), ProgramRules.kcalRange.upperBound)
        return min(rounded, ceiling)
    }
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
    /// „Weiter zunehmen“ dorthin zurückkehrt. Im Schutzfall unverändert. Nur aus „Zunehmen“ (beim Definieren erst
    /// zurück zum Aufbau).
    static func startMaintaining(_ plan: GainPlan, maintenanceKcal: Double, now: Date = .now) -> GainPlan {
        guard plan.currentPhase == .gain, Protection.allowsMaintainPhase(plan: plan) else { return plan }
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

    /// Definieren beginnen: begrenzte Zeit (`weeks`), Ziel = Erhalt minus Abstand (gedeckelt). Nur aus „Zunehmen“ und
    /// nie in einem Schutzfall (`ProtectionGate.mayTrigger(.startDefine)` prüft dasselbe vor der Taste). Das Grundziel
    /// des Aufbaus bleibt gespeichert, damit „Zurück zum Aufbau“ genau dorthin führt.
    static func startDefining(_ plan: GainPlan, maintenanceKcal: Double, weeks: Int = DefineRules.defaultWeeks,
                              deficit: Double = DefineRules.defaultDeficit, currentKg: Double = 0,
                              now: Date = .now, calendar: Calendar = .current) -> GainPlan {
        guard plan.currentPhase == .gain, Protection.allowsDefinePhase(plan: plan) else { return plan }
        var p = plan
        p.currentPhase = .define
        p.phaseSince = now
        p.gainKcalTarget = plan.kcalTarget
        p.gainCarbsTarget = plan.carbsTarget
        p.defineDeficit = DefineRules.deficit(deficit)
        p.defineUntil = DefineRules.endDate(start: now, weeks: weeks, calendar: calendar)
        if adjustsKcal(plan) {
            let kcal: Double = DefineRules.targetKcal(plan: plan, maintenanceKcal: maintenanceKcal,
                                                      deficit: deficit, currentKg: currentKg)
            p.kcalTarget = kcal
            p.carbsTarget = carbs(kcal: kcal, plan: plan)
        }
        p.maintainStartKcal = nil
        return p
    }

    /// Zurück zum Aufbau: das Grundziel von vorher (oder Erhalt plus Überschuss fürs Tempo), Definieren-Angaben weg.
    /// Geht immer, auch im Schutzfall (zurück ist nie gesperrt).
    static func endDefining(_ plan: GainPlan, now: Date = .now) -> GainPlan {
        guard plan.isDefining else { return plan }
        var p = plan
        p.currentPhase = .gain
        p.phaseSince = now
        if let gain = plan.gainKcalTarget {
            p.kcalTarget = gain
            p.carbsTarget = plan.gainCarbsTarget ?? carbs(kcal: gain, plan: plan)
        } else if adjustsKcal(plan) {
            let deficit: Double = DefineRules.deficit(plan.defineDeficit ?? DefineRules.defaultDeficit)
            let surplus: Double = GoalChange.kcalDelta(fromPace: 0, toPace: plan.weeklyGainKg)
            let back: Double = plan.kcalTarget + deficit + surplus
            let bounded: Double = min(max(back, ProgramRules.kcalRange.lowerBound), ProgramRules.kcalRange.upperBound)
            p.kcalTarget = bounded
            p.carbsTarget = carbs(kcal: bounded, plan: plan)
        }
        p.gainKcalTarget = nil
        p.gainCarbsTarget = nil
        p.defineUntil = nil
        p.defineDeficit = nil
        return p
    }

    /// Schutz schlägt frühere Einstellungen (V3), auch eingelesene: Ist ein Schutzfall aktiv, endet Definieren sofort.
    static func leavingDefineIfProtected(_ plan: GainPlan?) -> GainPlan? {
        guard let plan, plan.isDefining, !Protection.allowsDefinePhase(plan: plan) else { return plan }
        return endDefining(plan)
    }

    /// Ziel sperren oder lösen.
    static func setLocked(_ locked: Bool, _ plan: GainPlan, now: Date = .now) -> GainPlan {
        var p = plan
        p.goalLocked = locked ? true : nil
        p.goalLockedSince = locked ? now : nil
        return p
    }

    /// Kurzer Stand für Zeilen und den Wochen-Abgleich: „Halten · gesperrt“, „gesperrt“, „Halten“, „Definieren“ oder nil.
    enum Status: Equatable { case none, locked, maintaining, maintainingLocked, defining, definingLocked }

    static func status(_ plan: GainPlan?) -> Status {
        guard let plan else { return .none }
        if plan.isDefining { return plan.isGoalLocked ? .definingLocked : .defining }
        switch (plan.isMaintaining, plan.isGoalLocked) {
        case (true, true): return .maintainingLocked
        case (true, false): return .maintaining
        case (false, true): return .locked
        default: return .none
        }
    }
}

/// Trainingstag (Entscheidung des Inhabers 30.11.2026, Punkt 4): nur ein Zuschlag oben auf das Tagesziel. Training
/// verteilt die Woche nie um und nimmt keinem anderen Tag etwas weg. Die Wochenverteilung (`WeekBudget`) ist davon
/// getrennt: eine eigene Wahl der Person (z. B. mehr am Wochenende), ohne Vorlage „Trainingstage“. Beides darf zugleich
/// gelten; keines schaltet das andere aus. Der Zuschlag kommt dann auf den Tag oben drauf, wie er verteilt ist.
enum TrainingBudget {
    /// Zuschlag an Trainingstagen wirkt (Tage gewählt, Betrag über 0).
    static func extraActive(_ plan: GainPlan) -> Bool {
        !(plan.trainingWeekdays ?? []).isEmpty && (plan.trainingExtraKcal ?? 0) > 0
    }

    /// Wochenverteilung eingeschaltet (auch wenn noch alles bei ±0 steht).
    static func shiftActive(_ plan: GainPlan) -> Bool { plan.weekShift != nil }

    /// Wochenverteilung setzen (`nil` = aus). Der Trainingstag-Zuschlag bleibt, wie er ist.
    static func settingShift(_ shifts: [Double]?, on plan: GainPlan, now: Date = .now,
                             calendar: Calendar = .current) -> GainPlan {
        var p = plan
        p.weekShift = shifts
        p.weekShiftSince = calendar.startOfDay(for: now)
        return p
    }

    /// Zuschlag setzen (oben drauf). Die Wochenverteilung bleibt, wie sie ist.
    static func settingExtra(_ kcal: Double, on plan: GainPlan, now: Date = .now) -> GainPlan {
        var p = plan
        p.trainingExtraKcal = max(kcal, 0)
        p.trainingSince = now
        return p
    }

    /// Trainingstage setzen. Die Wochenverteilung bleibt, wie sie ist.
    static func settingWeekdays(_ days: [Int], on plan: GainPlan, now: Date = .now) -> GainPlan {
        var p = plan
        p.trainingWeekdays = days.sorted()
        p.trainingSince = now
        return p
    }
}

/// Zustand des Kopfs „Mein Ziel“ auf Plan (Navigationskarte 4.1, B5) mit seiner einen Hauptaktion.
/// Vorrang: Schutzfall vor Pause vor Sperre vor Definieren vor Halten (die strengere Einschränkung gilt, V3).
enum PlanHeadState: Equatable {
    case gaining, maintaining, defining, paused, locked, protection

    static func make(protection: Bool, paused: Bool, locked: Bool, maintaining: Bool,
                     defining: Bool = false) -> PlanHeadState {
        if protection { return .protection }
        if paused { return .paused }
        if locked { return .locked }
        if defining { return .defining }
        return maintaining ? .maintaining : .gaining
    }

    /// Text der Hauptaktion.
    var actionKey: String {
        switch self {
        case .gaining, .maintaining: return "plan3.head.change"
        case .defining: return "dec5.head.define"
        case .paused: return "prot4.plan.endPause"
        case .locked: return "prot4.plan.viewLock"
        case .protection: return "prot4.plan.help"
        }
    }
}
