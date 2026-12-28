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
    /// Quelle (Messlatte Nr. 38, `NumberSources.bmi`): Gewichtskriterium für Anorexia nervosa (F50.0) in WHO, The ICD-10
    /// Classification of Mental and Behavioural Disorders: Diagnostic criteria for research (1993),
    /// https://www.who.int/publications/i/item/9241544554 — „Quetelet's body-mass index is 17.5 or less“ (gelesen in
    /// NICE CG9, 2004, https://www.ncbi.nlm.nih.gov/books/NBK49317, und Uher R, Rutter M. World Psychiatry.
    /// 2012;11(2):80–92, doi:10.1016/j.wpsyc.2012.05.005). Untergewicht nach WHO beginnt schon unter 18,5
    /// (https://www.who.int/data/nutrition/nlis/info/malnutrition-in-women, „BMI <18.5: underweight“); diese Grenze gilt
    /// hier für Zielgewichte (`TargetWeightGuard`, `LoseRules.minBMI`), Ende des Definierens und die Bremse.
    /// Hinweis für den Prüfer: ICD-11 nennt für Anorexia nervosa meist BMI < 18,5 (Claudino AM et al. BMC Med.
    /// 2019;17:93, doi:10.1186/s12916-019-1327-4). Wert bewusst nicht geändert; Entscheidung beim Prüfer.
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
        // Von Hand gesetzte Tagesziele (manuell je Wochentag, kooperativ) zählen erst jenseits des Spielraums
        // (`handLeeway`) als Abnehmen, alle anderen schon unter dem Verbrauch.
        if let maintenanceKcal, !setsKcalByHand(plan),
           targetBelowExpenditure(kcal: plan.kcalTarget, maintenanceKcal: maintenanceKcal) { return true }
        if let maintenanceKcal,
           handKcal(plan).contains(where: { $0 < leewayKcal(maintenanceKcal: maintenanceKcal) - 0.5 }) {
            return true
        }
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
    static func manualKcalRange(plan: GainPlan, dayKcal: Double, currentKg: Double,
                                healthAnswer: String? = LoseHealthCheck.answer(),
                                released: Bool = handLossReleased) -> ClosedRange<Double> {
        let maintenance: Double = GoalModes.maintenanceKcal(plan: plan, currentKg: currentKg)
        let protectedLow: Double = lowestKcalInProtection(plan: plan, currentKcal: dayKcal, maintenanceKcal: maintenance)
        var raw: Double = max(lowestKcal(plan: plan, currentKg: currentKg), protectedLow)
        // Von Hand gesetzt: Spielraum bis 10 % unter dem Verbrauch; weiter nur mit Freigabe und den Grenzen des Abnehmens.
        if setsKcalByHand(plan) {
            raw = max(raw, lowestHandKcal(plan: plan, currentKg: currentKg, maintenanceKcal: maintenance,
                                          healthAnswer: healthAnswer, released: released))
        }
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
        guard spanDays >= brakeMinDays, currentKg > 0 else { return false }
        // Plan will nicht zunehmen, oder ein von Hand gesetztes Tagesziel liegt unter dem Verbrauch (auch im Spielraum).
        guard plan.checkedPacePerWeek <= 0 || handBelowExpenditure(plan, currentKg: currentKg) else { return false }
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
        p = TargetPriority.balanced(p, from: plan)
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

    // Von Hand gesetztes Tagesziel (Paket P9, Nachtrag zu G-A9; Entscheid des Prüfers zum Spielraum)

    /// Spielraum: Ein von Hand gesetztes Tagesziel bis zu diesem Anteil unter dem Verbrauch (Formel) zählt nicht als
    /// Abnehmen und wird nicht angehoben. Bremse (`brakes`) und Untergrenze (`lowestKcal`) gelten trotzdem.
    static let handLeeway = 0.10

    /// Abnehmen freigegeben (`LoseRules.offered`: `released`, im DEBUG auch für Tests und Bildschirmfotos). Erst dann
    /// darf ein von Hand gesetztes Ziel weiter als `handLeeway` unter dem Verbrauch liegen, mit Gesundheitsfrage und den
    /// Grenzen des Abnehmens.
    static var handLossReleased: Bool { LoseRules.offered }

    /// Setzt der Nutzer das Tagesziel selbst? Manuelles oder kooperatives Programm beim Aufbau oder Halten. Abnehmen hat
    /// eigene Regeln (`LoseRules`), Definieren bleibt bei seinen eigenen Grenzen.
    static func setsKcalByHand(_ plan: GainPlan) -> Bool {
        guard plan.currentPhase == .gain || plan.currentPhase == .maintain else { return false }
        switch plan.style {
        case .manual, .cooperative: return true
        case .guided: return false
        }
    }

    /// Geführtes Programm mit selbst gesetzten Kalorien (`OwnTargets`): dieselbe Untergrenze und Bremse wie von Hand (N10).
    static func ownKcalInGuided(_ plan: GainPlan) -> Bool {
        guard plan.currentPhase == .gain || plan.currentPhase == .maintain else { return false }
        return plan.style == .guided && plan.own.contains(.kcal)
    }

    /// Von Hand gesetzte Tagesziele in kcal (manuell: je Wochentag); leer, wenn GainPlate das Ziel setzt.
    static func handKcal(_ plan: GainPlan) -> [Double] {
        guard setsKcalByHand(plan) || ownKcalInGuided(plan) else { return [] }
        if plan.style == .manual { return (1...7).map { plan.dayTarget(weekday: $0).kcal } }
        return [plan.kcalTarget]
    }

    /// Grenze des Spielraums: Verbrauch × (1 − `handLeeway`).
    static func leewayKcal(maintenanceKcal: Double) -> Double {
        maintenanceKcal * (1 - handLeeway)
    }

    /// Ein von Hand gesetztes Tagesziel liegt unter dem Verbrauch (auch im Spielraum): Dafür gilt die Bremse.
    static func handBelowExpenditure(_ plan: GainPlan, currentKg: Double) -> Bool {
        let erhalt: Double = GoalModes.maintenanceKcal(plan: plan, currentKg: currentKg)
        return handKcal(plan).contains { targetBelowExpenditure(kcal: $0, maintenanceKcal: erhalt) }
    }

    /// Ein von Hand gesetztes Tagesziel liegt mehr als `handLeeway` unter dem Verbrauch: zählt nach Wirkung als Abnehmen.
    static func handDeficit(_ plan: GainPlan, currentKg: Double) -> Bool {
        let erhalt: Double = GoalModes.maintenanceKcal(plan: plan, currentKg: currentKg)
        let limit: Double = leewayKcal(maintenanceKcal: erhalt)
        return handKcal(plan).contains { $0 < limit - 0.5 }
    }

    /// Darf ein von Hand gesetztes Tagesziel weiter als der Spielraum unter dem Verbrauch liegen? Nur wenn Abnehmen
    /// freigegeben ist und dieselben Bedingungen wie vor dem Abnehmen gelten (G-A5, `LoseRules.allowed`):
    /// Gesundheitsfrage beantwortet und ohne Befund (`LoseHealthCheck`), Alter bis `LoseRules.maxAge`, BMI ab
    /// `LoseRules.startMinBMI`, kein Schutzfall.
    static func allowsHandDeficit(plan: GainPlan, currentKg: Double, healthAnswer: String?,
                                  released: Bool = handLossReleased) -> Bool {
        guard released, healthAnswer == LoseHealthCheck.none, !Protection(plan: plan).isActive else { return false }
        let kg: Double = currentKg > 0 ? currentKg : plan.startWeight
        return LoseRules.allowed(weight: kg, heightCm: plan.heightCm, lowBMI: plan.lowBMI, edCaution: plan.edCaution,
                                 age: plan.age, healthFlag: healthAnswer == LoseHealthCheck.applies)
    }

    /// Niedrigstes von Hand gesetztes Tagesziel: im Schutzfall der Verbrauch; sonst der Spielraum (Verbrauch × 0,9);
    /// mit Freigabe und erlaubtem Abnehmen (`allowsHandDeficit`) die Grenzen des Abnehmens (unter BMI 22 höchstens der
    /// Abstand für 0,25 kg je Woche, sonst für 0,5 kg, `LoseRules.maxPace`). Nie unter der Untergrenze.
    static func lowestHandKcal(plan: GainPlan, currentKg: Double, maintenanceKcal: Double,
                               healthAnswer: String? = LoseHealthCheck.answer(),
                               released: Bool = handLossReleased) -> Double {
        let kg: Double = currentKg > 0 ? currentKg : plan.startWeight
        let floor: Double = lowestKcal(plan: plan, currentKg: kg)
        if Protection(plan: plan).isActive { return max(maintenanceKcal, floor) }
        // Prüfer 4.12.2026: unter BMI 18,5 (WHO Untergewicht) kein Defizit in keinem Ziel, also auch kein Spielraum.
        if GainPlan.bmi(weight: kg, heightCm: plan.heightCm) < LoseRules.minBMI { return max(maintenanceKcal, floor) }
        var wanted: Double = leewayKcal(maintenanceKcal: maintenanceKcal)
        if allowsHandDeficit(plan: plan, currentKg: kg, healthAnswer: healthAnswer, released: released) {
            let pace: Double = LoseRules.maxPace(weight: kg, heightCm: plan.heightCm)
            wanted = min(wanted, maintenanceKcal - LoseRules.deficit(pace: pace))
        }
        return max(wanted, floor)
    }

    /// `lowestHandKcal` als Tagesziel: auf 10 kcal aufgerundet. Auf diesen Wert hebt `handAdjusted` an.
    static func lowestHandTarget(plan: GainPlan, currentKg: Double, healthAnswer: String? = LoseHealthCheck.answer(),
                                 released: Bool = handLossReleased) -> Double {
        let raw: Double = lowestHandKcal(plan: plan, currentKg: currentKg,
                                         maintenanceKcal: GoalModes.maintenanceKcal(plan: plan, currentKg: currentKg),
                                         healthAnswer: healthAnswer, released: released)
        return min((raw / 10).rounded(.up) * 10, ProgramRules.kcalRange.upperBound)
    }

    /// Hebt von Hand gesetzte Tagesziele einmal auf diese Grenze an und nennt den Grund, nie still. Ohne Freigabe des
    /// Abnehmens ist das der Spielraum (`handLeeway`). nil, wenn alles in den Grenzen liegt.
    static func handAdjusted(_ plan: GainPlan, currentKg: Double,
                             healthAnswer: String? = LoseHealthCheck.answer(),
                             released: Bool = handLossReleased) -> (plan: GainPlan, reason: SafetyNotice.Reason)? {
        guard setsKcalByHand(plan) || ownKcalInGuided(plan), currentKg > 0 else { return nil }
        let low: Double = lowestHandTarget(plan: plan, currentKg: currentKg, healthAnswer: healthAnswer, released: released)
        var p: GainPlan = plan
        if plan.style == .manual {
            let days: [DayTarget] = (1...7).map { plan.dayTarget(weekday: $0) }
            guard days.contains(where: { $0.kcal < low - 0.5 }) else { return nil }
            p.dayTargets = days.map { day in
                var next: DayTarget = day
                if next.kcal < low - 0.5 { next.kcal = low }
                return next
            }
        } else {
            guard plan.kcalTarget < low - 0.5 else { return nil }
            p.kcalTarget = low
            p = TargetPriority.balanced(p, from: plan)
        }
        let bmi: Double = GainPlan.bmi(weight: currentKg, heightCm: plan.heightCm)
        let reason: SafetyNotice.Reason
        if Protection(plan: plan).isActive {
            reason = .handProtected
        } else if bmi < LoseRules.minBMI {
            reason = .handEnded
        } else if !released {
            reason = .handLeeway
        } else if bmi < LoseRules.startMinBMI {
            reason = .handNotAllowed
        } else if !allowsHandDeficit(plan: plan, currentKg: currentKg, healthAnswer: healthAnswer, released: released) {
            reason = .handHealth
        } else {
            reason = .handCapped
        }
        return (p, reason)
    }

    // Ende

    /// Ende an der Untergrenze für jedes Ziel, das wie Abnehmen wirkt: Unter BMI 18,5 endet ein Definieren (zurück zum
    /// Aufbau), unter BMI 17,5 kommt bei jedem Ziel der Schutzfall dazu (dann gelten alle Schutzregeln, ein Definieren
    /// endet sofort). Abnehmen regelt `LoseRules.adjusted`. nil, wenn sich nichts ändert.
    static func adjusted(_ plan: GainPlan, trendKg: Double, now: Date = .now,
                         released: Bool = LoseRules.offered) -> GainPlan? {
        guard !plan.isLosing, trendKg > 0, plan.heightCm > 0 else { return nil }
        let bmi: Double = GainPlan.bmi(weight: trendKg, heightCm: plan.heightCm)
        var p: GainPlan = plan
        if bmi < LoseRules.minBMI, p.checkedPacePerWeek < 0 { p = GoalModes.endDefining(p, now: now) }
        if bmi < protectionBelowBMI, !p.lowBMI { p.lowBMI = true }
        if let left = GoalModes.leavingDefineIfProtected(p, released: released) { p = left }
        return p == plan ? nil : p
    }

    /// Warum `adjusted` etwas geändert hat (für die ruhige Meldung). Ist der Schalter aus, endet Definieren deswegen
    /// (`defineOff`), auch wenn der BMI dazu käme.
    static func adjustNotice(old: GainPlan, new: GainPlan, released: Bool = LoseRules.offered) -> SafetyNotice.Reason? {
        if old.isDefining && !new.isDefining { return released ? .defineEnded : .defineOff }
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
        /// Von Hand gesetztes Tagesziel unter dem Verbrauch: unter BMI 18,5 endet das Minus …
        case handEnded
        /// … unter BMI 20 ist es nicht erlaubt …
        case handNotAllowed
        /// … sonst auf das Tempo des Abnehmens gedeckelt.
        case handCapped
        /// … im Schutzfall nie unter dem Verbrauch …
        case handProtected
        /// … und ohne beantwortete Gesundheitsfrage, mit Befund oder über 65 Jahren auch nicht.
        case handHealth
        /// Abnehmen noch nicht freigegeben: Ein von Hand gesetztes Ziel weiter als 10 % unter dem Verbrauch wurde einmal
        /// auf diese Grenze angehoben.
        case handLeeway
        /// Definieren ist ausgeschaltet (gleicher Schalter wie Abnehmen): Ein laufendes Definieren endete, der Plan ist
        /// zurück beim Aufbau mit dem früheren Tagesziel.
        case defineOff
    }

    /// Wann die Meldung „Zielgewicht nicht unter dem aktuellen Gewicht“ (Schutzfall) zuletzt gezeigt wurde.
    static let belowCurrentShownKey = "gain.p9.notice.belowCurrentShown"
    /// Im Schutzfall wird das Zielgewicht still angehoben; die Meldung kommt beim ersten Mal, dann höchstens alle 30 Tage.
    static let belowCurrentInterval: TimeInterval = 30 * 86_400

    static func save(_ reason: Reason, defaults: UserDefaults = .standard) {
        defaults.set(reason.rawValue, forKey: storageKey)
    }

    /// Meldung merken; für `targetBelowCurrent` nur beim ersten Mal und dann höchstens alle 30 Tage.
    /// `true`, wenn die Meldung gezeigt wird.
    @discardableResult
    static func note(_ reason: Reason, defaults: UserDefaults = .standard, now: Date = .now) -> Bool {
        if reason == .targetBelowCurrent {
            let last: Double = defaults.double(forKey: belowCurrentShownKey)
            if last > 0 && now.timeIntervalSince1970 - last < belowCurrentInterval { return false }
            defaults.set(now.timeIntervalSince1970, forKey: belowCurrentShownKey)
        }
        save(reason, defaults: defaults)
        return true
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
        case .handEnded: return "p9.notice.handEnded"
        case .handNotAllowed: return "p9.notice.handNotAllowed"
        case .handCapped: return "p9.notice.handCapped"
        case .handProtected: return "p9.notice.handProtected"
        case .handHealth: return "p9.notice.handHealth"
        case .handLeeway: return "p9.notice.handLeeway"
        case .defineOff: return "p9.notice.defineOff"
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
