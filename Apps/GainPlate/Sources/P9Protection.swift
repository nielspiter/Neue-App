import Foundation

// Paket P9 „Schutz für alle Ziele“ (Messlatte Nr. 42, G-A9 bis G-A13). Reine Regeln ohne Ansicht, damit jeder Ort
// dieselbe Antwort bekommt und `P9ProtectionTests` sie festhält.
//
// - G-A9: Schutz nach Wirkung. Untergrenze, Tempo, Ende und Sperre im Schutzfall hängen daran, ob das Tagesziel unter dem
//   Verbrauch liegt oder das Gewicht fällt, nicht am Namen des Ziels (Abnehmen, Definieren, Halten).
// - G-A10: Bremse auch beim Halten. Fällt das Gewicht über mindestens 14 Tage schneller als 0,5 % des Körpergewichts je
//   Woche, obwohl Abnehmen nicht das Ziel ist, hebt GainPlate das Tagesziel selbst an und nennt den Grund.
// - G-A12: Zielgewicht bei jeder Änderung prüfen (nie unter BMI 18,5, im Schutzfall nie unter dem aktuellen Gewicht).
// - G-A13: Maße im Schutzfall ohne Aufforderung und ohne Veränderung als Erfolg.

// MARK: G-A9 Schutz nach Wirkung

enum EffectProtection {
    /// So weit unter dem Verbrauch gilt ein Tagesziel als „unter dem Verbrauch“ (Rundung und Schätzung).
    static let deficitTolerance = 50.0
    /// Bremse für jedes Ziel außer Abnehmen (G-A10): Abnahme schneller als 0,5 % des Körpergewichts je Woche.
    static let holdBrakeShare = 0.005
    /// So viele Tage muss der Gewichtstrend mindestens umfassen, bevor gebremst wird.
    static let brakeMinDays = 14.0
    /// Unter diesem BMI kommt der Schutzfall dazu (wie beim Abnehmen, `LoseRules.adjusted`).
    static let protectionBelowBMI = 17.5

    /// Tagesziel liegt unter dem Verbrauch.
    static func targetBelowExpenditure(kcal: Double, maintenanceKcal: Double) -> Bool {
        maintenanceKcal > 0 && kcal < maintenanceKcal - deficitTolerance
    }

    /// Gewicht fällt laut Trend (mehr als die Toleranz des Wochen-Abgleichs je Woche).
    static func weightFalling(perWeek: Double?) -> Bool {
        guard let perWeek else { return false }
        return perWeek <= -WeeklyCheck.tolerance
    }

    /// Wirkt wie Abnehmen: Plan will weniger Gewicht, Tagesziel unter dem Verbrauch oder das Gewicht fällt.
    /// Der Name des Ziels spielt keine Rolle.
    static func actsLikeLosing(plan: GainPlan, maintenanceKcal: Double?, perWeek: Double? = nil) -> Bool {
        if plan.checkedPacePerWeek < 0 { return true }
        if let maintenanceKcal, targetBelowExpenditure(kcal: plan.kcalTarget, maintenanceKcal: maintenanceKcal) { return true }
        return weightFalling(perWeek: perWeek)
    }

    // Untergrenze

    /// Untergrenze für jedes Ziel gleich: Grundumsatz × Stufe, feste Grenze je Geschlecht und Programm-Minimum.
    static func lowestKcal(plan: GainPlan, currentKg: Double) -> Double {
        max(KcalFloor.kcal(plan: plan, currentKg: currentKg), ProgramRules.kcalRange.lowerBound)
    }

    // Sperre im Schutzfall

    /// Im Schutzfall nie ein Tagesziel unter dem Verbrauch, egal welches Ziel. Liegt das Ziel schon darunter, nie tiefer
    /// als jetzt. Ohne Schutzfall 0 (dann gilt nur die Untergrenze).
    static func lowestKcalInProtection(plan: GainPlan, currentKcal: Double, maintenanceKcal: Double) -> Double {
        guard Protection(plan: plan).isActive else { return 0 }
        return min(maintenanceKcal, currentKcal)
    }

    /// Darf ein Tagesziel so gesetzt werden? Nie unter der Untergrenze, im Schutzfall nie unter den Verbrauch.
    static func allowsKcal(_ kcal: Double, plan: GainPlan, currentKcal: Double, currentKg: Double,
                           maintenanceKcal: Double) -> Bool {
        kcal >= lowestKcal(plan: plan, currentKg: currentKg) - 0.5
            && kcal >= lowestKcalInProtection(plan: plan, currentKcal: currentKcal, maintenanceKcal: maintenanceKcal) - 0.5
    }

    /// Bereich für die kcal eines Tages im manuellen Programm: Untergrenze und Sperre im Schutzfall gelten auch dort.
    static func manualKcalRange(plan: GainPlan, dayKcal: Double, currentKg: Double) -> ClosedRange<Double> {
        let maintenance: Double = GoalModes.maintenanceKcal(plan: plan, currentKg: currentKg)
        let protectedLow: Double = lowestKcalInProtection(plan: plan, currentKcal: dayKcal, maintenanceKcal: maintenance)
        let raw: Double = max(lowestKcal(plan: plan, currentKg: currentKg), protectedLow)
        let high: Double = ProgramRules.kcalRange.upperBound
        let low: Double = min((raw / ProgramRules.kcalStep).rounded(.up) * ProgramRules.kcalStep, high)
        return low...high
    }

    // Tempo

    /// Ab diesem Anteil des Körpergewichts je Woche bremst GainPlate: beim gewählten Abnehmen 1 % (Auflage 2), bei
    /// jedem anderen Ziel schon 0,5 % (G-A10).
    static func brakeShare(_ plan: GainPlan) -> Double {
        plan.isLosing ? LoseRules.maxLossShare : holdBrakeShare
    }

    /// Bremst: Der Plan will nicht zunehmen (geplantes Tempo höchstens 0) und das Gewicht fällt über mindestens 14 Tage
    /// schneller als `brakeShare`. Unter BMI 18,5 bremst GainPlate bei jedem Ziel außer Abnehmen schon bei einem
    /// spürbaren Abwärtstrend (Schutzregel wie beim Abnehmen).
    static func brakes(plan: GainPlan, perWeek: Double, spanDays: Double, currentKg: Double) -> Bool {
        guard spanDays >= brakeMinDays, currentKg > 0, plan.checkedPacePerWeek <= 0 else { return false }
        let underweight: Bool = !plan.isLosing && GainPlan.bmi(weight: currentKg, heightCm: plan.heightCm) < LoseRules.minBMI
        let limit: Double = underweight ? WeeklyCheck.tolerance : max(brakeShare(plan) * currentKg, WeeklyCheck.tolerance)
        return perWeek <= -limit
    }

    /// Bremse bei jedem Ziel außer Abnehmen: Plan mit angehobenem Tagesziel (gilt auch bei gesperrtem Ziel, pausiertem
    /// Abgleich und manuellem Programm; im Schutzfall nie, dort ist `safetyRaiseKcal` 0). nil, wenn nichts anzuheben ist.
    /// Abnehmen hat seine eigene Regel (`LoseRules.fastLossRaised`).
    static func brakeRaised(_ plan: GainPlan, check: WeeklyCheck) -> GainPlan? {
        guard !plan.isLosing, check.fallingBrake, check.safetyRaiseKcal > 0,
              Protection.allowsGoalSuggestion(plan: plan) else { return nil }
        var p: GainPlan = plan
        p.kcalTarget = min(plan.kcalTarget + check.safetyRaiseKcal, ProgramRules.kcalRange.upperBound)
        guard p.kcalTarget > plan.kcalTarget else { return nil }
        p.carbsTarget = GoalModes.carbs(kcal: p.kcalTarget, plan: plan)
        let added: Double = p.kcalTarget - plan.kcalTarget
        // Manuelles Programm: die kcal stehen je Wochentag, dort kommt dieselbe Anhebung dazu.
        if plan.style == .manual, let days = plan.dayTargets {
            p.dayTargets = days.map { day in
                var next: DayTarget = day
                next.kcal = min(day.kcal + added, ProgramRules.kcalRange.upperBound)
                return next
            }
        }
        return p
    }

    // Ende

    /// Ende an der Untergrenze für jedes Ziel, das wie Abnehmen wirkt: Unter BMI 18,5 endet ein Definieren (zurück zum
    /// Aufbau), unter BMI 17,5 kommt bei jedem Ziel der Schutzfall dazu (dann gelten alle Schutzregeln, ein Definieren
    /// endet sofort). Abnehmen regelt `LoseRules.adjusted`. nil, wenn sich nichts ändert.
    static func adjusted(_ plan: GainPlan, trendKg: Double, now: Date = .now) -> GainPlan? {
        guard !plan.isLosing, trendKg > 0, plan.heightCm > 0 else { return nil }
        let bmi: Double = GainPlan.bmi(weight: trendKg, heightCm: plan.heightCm)
        var p: GainPlan = plan
        if bmi < LoseRules.minBMI, p.checkedPacePerWeek < 0 { p = GoalModes.endDefining(p, now: now) }
        if bmi < protectionBelowBMI, !p.lowBMI { p.lowBMI = true }
        if let left = GoalModes.leavingDefineIfProtected(p) { p = left }
        return p == plan ? nil : p
    }

    /// Warum `adjusted` etwas geändert hat (für die ruhige Meldung).
    static func adjustNotice(old: GainPlan, new: GainPlan) -> SafetyNotice.Reason? {
        if old.isDefining && !new.isDefining { return .defineEnded }
        if !old.lowBMI && new.lowBMI { return .lowBMI }
        return nil
    }
}

// MARK: G-A12 Zielgewicht bei jeder Änderung prüfen

/// Eine zentrale Prüfung für das Zielgewicht. Aufgerufen bei der Eingabe (Fragebogen, „Ziel und Tempo“), bei jeder
/// Zieländerung, nach dem Einlesen einer Sicherung und nach einer geänderten Größe; dazu prüft `P9SafetyAdjust` nach
/// jeder Änderung von Plan und Waage.
enum TargetWeightGuard {
    struct Result: Equatable {
        let kg: Double
        let reason: SafetyNotice.Reason?
    }

    /// Niedrigstes erlaubtes Zielgewicht: BMI 18,5 bei dieser Größe, im Schutzfall dazu das aktuelle Gewicht
    /// (auf 0,5 kg nach oben gerundet).
    static func lowest(heightCm: Double, currentKg: Double, protected: Bool) -> Double {
        var low: Double = heightCm > 0 ? LoseRules.minTarget(heightCm: heightCm) : 0
        if protected, currentKg > 0 { low = max(low, (currentKg / GoalLimits.targetStep).rounded(.up) * GoalLimits.targetStep) }
        return low
    }

    /// Prüft ein gewünschtes Zielgewicht. `reason` ist gesetzt, wenn es angehoben werden musste.
    static func check(_ wanted: Double, heightCm: Double, currentKg: Double, protected: Bool) -> Result {
        let bmiLow: Double = heightCm > 0 ? LoseRules.minTarget(heightCm: heightCm) : 0
        let low: Double = lowest(heightCm: heightCm, currentKg: currentKg, protected: protected)
        guard wanted < low - 0.001 else { return Result(kg: wanted, reason: nil) }
        let reason: SafetyNotice.Reason = wanted < bmiLow - 0.001 && bmiLow >= low - 0.001 ? .targetUnderBMI : .targetBelowCurrent
        return Result(kg: low, reason: reason)
    }

    /// Plan mit geprüftem Zielgewicht. Ohne aktuelles Gewicht zählt das Startgewicht.
    static func validated(_ plan: GainPlan, currentKg: Double?) -> (plan: GainPlan, reason: SafetyNotice.Reason?) {
        let current: Double = (currentKg ?? 0) > 0 ? (currentKg ?? 0) : plan.startWeight
        let result: Result = check(plan.targetWeight, heightCm: plan.heightCm, currentKg: current,
                                   protected: Protection(plan: plan).isActive)
        guard let reason = result.reason, abs(result.kg - plan.targetWeight) > 0.001 else { return (plan, nil) }
        var p: GainPlan = plan
        p.targetWeight = result.kg
        return (p, reason)
    }

    /// Größe geändert: neuer BMI, unter BMI 17,5 kommt der Schutzfall dazu, dann das Zielgewicht neu prüfen.
    static func changingHeight(_ plan: GainPlan, to heightCm: Double, currentKg: Double?) -> (plan: GainPlan, reason: SafetyNotice.Reason?) {
        guard heightCm > 0 else { return (plan, nil) }
        var p: GainPlan = plan
        p.heightCm = heightCm
        let current: Double = (currentKg ?? 0) > 0 ? (currentKg ?? 0) : plan.startWeight
        if GainPlan.bmi(weight: current, heightCm: heightCm) < EffectProtection.protectionBelowBMI { p.lowBMI = true }
        if let left = GoalModes.leavingDefineIfProtected(p) { p = left }
        return validated(p, currentKg: current)
    }
}

extension GoalLimits {
    /// Bereich für das Zielgewicht in „Ziel und Tempo“ nach der zentralen Prüfung (G-A12).
    static func guardedTargetRange(plan: GainPlan, currentKg: Double) -> ClosedRange<Double> {
        let range: ClosedRange<Double> = targetRange(plan: plan, currentKg: currentKg)
        let lowest: Double = TargetWeightGuard.lowest(heightCm: plan.heightCm, currentKg: currentKg,
                                                      protected: Protection(plan: plan).isActive)
        let low: Double = min(max(range.lowerBound, lowest), range.upperBound)
        return low...range.upperBound
    }
}

// MARK: Ruhige Meldung

/// Ruhige Meldung auf „Heute“, wenn eine Schutzregel etwas von selbst geändert hat (Zielgewicht angehoben, Definieren
/// beendet, Schutzfall dazugekommen). Liegt bis „Verstanden“ nur auf diesem iPhone.
enum SafetyNotice {
    static let storageKey = "gain.p9.notice"

    enum Reason: String, Codable {
        /// Zielgewicht lag unter BMI 18,5.
        case targetUnderBMI
        /// Schutzfall: Zielgewicht lag unter dem aktuellen Gewicht.
        case targetBelowCurrent
        /// Definieren endete, weil der BMI unter 18,5 fiel.
        case defineEnded
        /// BMI unter 17,5: Schutzfall dazugekommen.
        case lowBMI
    }

    static func save(_ reason: Reason, defaults: UserDefaults = .standard) {
        defaults.set(reason.rawValue, forKey: storageKey)
    }

    static func current(defaults: UserDefaults = .standard) -> Reason? {
        Reason(rawValue: defaults.string(forKey: storageKey) ?? "")
    }

    static func textKey(_ reason: Reason) -> String {
        switch reason {
        case .targetUnderBMI: return "p9.notice.underBMI"
        case .targetBelowCurrent: return "p9.notice.belowCurrent"
        case .defineEnded: return "p9.notice.defineEnded"
        case .lowBMI: return "p9.notice.lowBMI"
        }
    }
}

// MARK: G-A13 Maße im Schutzfall

extension Protection {
    /// Körpermaße und Körperfett: Veränderungen („+1,5 cm seit …“), Verlaufskurven und der Vergleich zweier Tage.
    /// In jedem Schutzfall nicht (G-A13): keine Veränderung als Erfolg. Eintragen und die einzelnen Werte bleiben.
    static func showsMeasureProgress(plan: GainPlan?) -> Bool {
        showsBodyChanges(plan: plan) && !Protection(plan: plan).isActive
    }

    /// Aufforderungen zum Messen („Miss einmal im Monat …“, „Zeigt, wo sich dein Körper verändert“). In jedem Schutzfall
    /// nicht (G-A13); dort steht ein neutraler Satz.
    static func promptsMeasuring(plan: GainPlan?) -> Bool { !Protection(plan: plan).isActive }
}
