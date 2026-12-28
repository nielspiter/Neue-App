import Foundation

/// Grenzen für „Ziel und Tempo“ (Abgleich MacroFactor Nr. 10, 131, 132): Zielgewicht und Tempo ändern, ohne den
/// Fragebogen neu zu machen. Gleiche Schutzregeln wie `GainPlan.make`: kein Ziel über BMI 27, Schutzfälle bleiben.
/// Reine Regeln ohne Ansicht, damit Tests sie festhalten.
enum GoalLimits {
    /// Tempo-Regler in kg je Woche.
    static let paceRange: ClosedRange<Double> = 0.1...0.6
    static let paceStep = 0.05
    /// Höchstes Tempo in einem Schutzfall (ruhig, wie das Startziel „Muskeln“).
    static let calmMaxPace = 0.3
    /// Zielgewicht in Schritten von 0,5 kg.
    static let targetStep = 0.5
    /// Obergrenze wie im Fragebogen: kein Ziel über BMI 27.
    static let maxBMI = 27.0

    /// Empfohlener Bereich je Ziel aus dem Fragebogen (die Startwerte von `GainPlan.make` liegen darin).
    static func recommendedPace(_ goal: GainPlan.Goal) -> ClosedRange<Double> {
        switch goal {
        case .muscle: return 0.15...0.3
        case .both: return 0.2...0.4
        case .gain: return 0.3...0.5
        case .maintain: return 0.15...0.3
        case .lose: return 0.25...0.5
        }
    }

    /// Empfohlener Bereich für den Plan: beim Abnehmen der Bereich fürs Abnehmen, sonst je Ziel.
    static func recommendedPace(plan: GainPlan) -> ClosedRange<Double> {
        plan.isLosing ? recommendedPace(.lose) : recommendedPace(plan.goal)
    }

    /// Tempo-Regler für diesen Plan (im Schutzfall gekappt).
    static func paceRange(plan: GainPlan) -> ClosedRange<Double> {
        if plan.isLosing { return LoseRules.paceRange }
        return paceRange.lowerBound...max(Protection.maxPace(plan: plan), paceRange.lowerBound)
    }

    /// Höchstes Zielgewicht bei dieser Größe (BMI 27), mindestens 1 kg über dem aktuellen Gewicht wie in `make`.
    static func maxTarget(heightCm: Double, currentKg: Double) -> Double {
        let cap = maxBMI * pow(heightCm / 100, 2)
        return (max(cap, currentKg + 1) / targetStep).rounded(.down) * targetStep
    }

    /// Erlaubtes Zielgewicht: über dem höheren Wert aus Start und aktuellem Gewicht, bis BMI 27.
    static func targetRange(plan: GainPlan, currentKg: Double) -> ClosedRange<Double> {
        if plan.isLosing {
            // Abnehmen: unter dem aktuellen Gewicht, nie unter BMI 18,5.
            let low: Double = LoseRules.minTarget(heightCm: plan.heightCm)
            let high: Double = max(((currentKg - LoseRules.minDistance) / targetStep).rounded(.down) * targetStep, low)
            return low...high
        }
        let floor = ((max(plan.startWeight, currentKg) + targetStep) / targetStep).rounded(.up) * targetStep
        let ceiling = maxTarget(heightCm: plan.heightCm, currentKg: currentKg)
        return min(floor, ceiling)...max(floor, ceiling)
    }

    static func clamp(_ value: Double, to range: ClosedRange<Double>) -> Double {
        min(max(value, range.lowerBound), range.upperBound)
    }
}

/// Ziel oder Tempo ändern. Ohne Schutzfall folgt das kcal-Ziel dem Tempo (0,1 kg je Woche ≈ 110 kcal am Tag,
/// Faustwert 7.700 kcal je kg); Eiweiß und Fett bleiben, der Unterschied geht in die Kohlenhydrate.
enum GoalChange {
    /// Neues Ziel mit Vorschau; `apply` schreibt es in den Plan.
    struct Preview: Equatable {
        var targetWeight: Double
        var pace: Double
        /// Neues Grundziel in kcal (gleich dem alten, wenn sich die kcal nicht ändern dürfen).
        var kcalTarget: Double
        /// Änderung in kcal am Tag (mit Vorzeichen).
        var deltaKcal: Double
        /// Wochen bis zum Ziel ab heute.
        var weeks: Int
        var goalDate: Date
        /// Tempo liegt im empfohlenen Bereich.
        var paceRecommended: Bool
        /// Ziel wurde an BMI 27 gekappt.
        var targetCapped: Bool
        /// Paket P9 (G-A12): Das gewünschte Zielgewicht lag unter BMI 18,5 oder im Schutzfall unter dem aktuellen Gewicht
        /// und wurde angehoben (ruhiger Satz unter dem Zielgewicht).
        var guardReason: SafetyNotice.Reason? = nil
    }

    /// kcal-Unterschied am Tag für einen Tempo-Unterschied in kg je Woche (auf 10 gerundet).
    static func kcalDelta(fromPace old: Double, toPace new: Double) -> Double {
        ((new - old) * WeeklyCheck.kcalPerKg / 7 / 10).rounded() * 10
    }

    /// `targetRange`: mit Sollbereich (GP-0343, H3) nur Tempi, deren Tagesziel im Bereich bleibt; `nil` = wie bisher.
    /// `protectionKg`: Gewicht, mit dem der Schutz danach prüft (`TargetPriority.weightKg`), sonst `currentKg`.
    static func preview(plan: GainPlan, targetWeight: Double, pace: Double, currentKg: Double,
                        now: Date = .now, calendar: Calendar = .current,
                        targetRange: Z2TargetRange.Range? = nil, protectionKg: Double? = nil) -> Preview {
        // Paket P9 (G-A12): Bereich nach der zentralen Prüfung (nie unter BMI 18,5, im Schutzfall nie unter dem Gewicht).
        let targets = GoalLimits.guardedTargetRange(plan: plan, currentKg: currentKg)
        let target = GoalLimits.clamp(targetWeight, to: targets)
        let guardReason: SafetyNotice.Reason? = TargetWeightGuard.check(
            targetWeight, heightCm: plan.heightCm, currentKg: currentKg, protected: Protection(plan: plan).isActive).reason
        let steppedPace = (pace / GoalLimits.paceStep).rounded() * GoalLimits.paceStep
        let newPace = GoalLimits.clamp((steppedPace * 100).rounded() / 100,
                                       to: Z2TargetRange.paceRange(plan: plan, within: targetRange))
        var delta = 0.0
        // Beim Halten (G-29) und beim Definieren bleibt das kcal-Ziel; das neue Tempo gilt ab der Rückkehr zum Aufbau.
        if Protection.goalChangeAdjustsKcal(plan: plan), plan.style != .manual,
           plan.currentPhase == .gain || plan.isLosing {
            // Beim Abnehmen zeigt das Tempo nach unten: schneller heißt weniger kcal.
            let sign: Double = plan.isLosing ? -1 : 1
            delta = kcalDelta(fromPace: sign * plan.weeklyGainKg, toPace: sign * newPace)
            // Untergrenze wie im Wochen-Abgleich (Stufe wählbar): nie unter Grundumsatz × Faktor beim aktuellen Gewicht.
            let floor = KcalFloor.kcal(plan: plan, currentKg: currentKg)
            let newKcal = GoalLimits.clamp(max(plan.kcalTarget + delta, floor), to: ProgramRules.kcalRange)
            // N14: nie ein Tagesziel zeigen, das der Schutz nach dem Speichern anhebt.
            var next: GainPlan = plan
            next.kcalTarget = newKcal
            next = TargetPriority.offered(next, from: plan, currentKg: protectionKg ?? currentKg)
            delta = next.kcalTarget - plan.kcalTarget
        }
        let gain = plan.isLosing ? max(currentKg - target, 0) : max(target - currentKg, 0)
        // Kleiner Abzug gegen Rundungsfehler (6 / 0,4 soll 15 Wochen ergeben, nicht 16).
        let weeks = newPace > 0 ? Int((gain / newPace - 1e-9).rounded(.up)) : 0
        let date = calendar.date(byAdding: .weekOfYear, value: weeks, to: now) ?? now
        return Preview(targetWeight: target, pace: newPace, kcalTarget: plan.kcalTarget + delta, deltaKcal: delta,
                       weeks: weeks, goalDate: date,
                       paceRecommended: GoalLimits.recommendedPace(plan: plan).contains(newPace),
                       targetCapped: plan.isLosing ? targetWeight < targets.lowerBound - 0.01
                                                   : targetWeight > targets.upperBound + 0.01,
                       guardReason: guardReason)
    }

    /// Plan mit neuem Ziel und Tempo. `restart`: ab heute neu zählen (Startgewicht = aktuelles Gewicht, Woche 1).
    /// Ein Schutzfall bleibt immer bestehen; bei niedrigem BMI zum neuen Start kommt er dazu.
    static func apply(_ preview: Preview, to plan: GainPlan, currentKg: Double, restart: Bool, now: Date = .now) -> GainPlan {
        var p = plan
        p.targetWeight = preview.targetWeight
        p.weeklyGainKg = preview.pace
        if preview.deltaKcal != 0, Protection.goalChangeAdjustsKcal(plan: plan), plan.style != .manual {
            p.kcalTarget = preview.kcalTarget
            p.carbsTarget = max(((preview.kcalTarget - p.proteinTarget * 4 - p.fatTarget * 9) / 4).rounded(), 0)
        }
        if restart {
            p.startWeight = currentKg
            p.startDate = now
            // BMI 17,5 = `EffectProtection.protectionBelowBMI` (Quelle dort, Messlatte Nr. 38: ICD-10 F50.0).
            p.lowBMI = plan.lowBMI || GainPlan.bmi(weight: currentKg, heightCm: plan.heightCm) < 17.5
            // Neues Ziel muss über dem neuen Start liegen.
            if p.isLosing {
                if p.targetWeight >= currentKg { p.targetWeight = GoalLimits.targetRange(plan: p, currentKg: currentKg).upperBound }
            } else if p.targetWeight <= currentKg {
                p.targetWeight = GoalLimits.targetRange(plan: p, currentKg: currentKg).lowerBound
            }
        }
        // Paket P9 (G-A12): bei jeder Zieländerung dieselbe zentrale Prüfung.
        return TargetWeightGuard.validated(p, currentKg: currentKg).plan
    }
}
