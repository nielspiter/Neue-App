import Foundation
import Observation
import PhotoCore

/// Persönlicher Plan aus dem Fragebogen. Wird nur auf dem iPhone gespeichert.
struct GainPlan: Codable, Equatable {
    /// Ziel aus dem Fragebogen. Seit 3.12.2026 für alle drei Wege (Entscheidung des Inhabers): Muskeln aufbauen
    /// (`muscle`, `gain`, `both`), Gewicht halten (`maintain`) und abnehmen (`lose`).
    enum Goal: String, Codable {
        case muscle, gain, both, maintain, lose
        /// Muskeln sind Teil des Ziels (Trainingserfahrung ändert dann Überschuss und Tempo).
        var buildsMuscle: Bool { self == .muscle || self == .both }
        /// Ziel mit Überschuss (Aufbau).
        var isGain: Bool { self == .muscle || self == .gain || self == .both }
    }
    enum Sex: String, Codable { case male, female, other }

    var goal: Goal
    var sex: Sex
    var age: Int
    var heightCm: Double
    var startWeight: Double
    var targetWeight: Double
    var activityFactor: Double
    var kcalTarget: Double
    var proteinTarget: Double
    var carbsTarget: Double
    var fatTarget: Double
    var weeklyGainKg: Double
    var startDate: Date
    /// Niedriger BMI beim Start: Hinweis auf ärztliche Begleitung.
    var lowBMI: Bool
    /// Angabe "in Behandlung wegen Essstörung" oder "möchte ich nicht sagen".
    var edCaution: Bool
    /// Antwort auf „Wie leicht fällt dir Essen?“ ("hard", "sometimes", "easy"): steuert die Auffüll-Vorschläge.
    var appetite: String? = nil
    /// Trainingstage (Wochentag wie im Kalender: 1 = Sonntag … 7 = Samstag). Leer oder `nil`: jeder Tag hat dasselbe Ziel.
    var trainingWeekdays: [Int]? = nil
    /// Zusätzliche kcal an Trainingstagen (Vorbild MacroFactor: eigenes Ziel je Wochentag). Ruhetage bleiben beim Grundziel,
    /// nie darunter: GainPlate nimmt an keinem Tag etwas weg.
    var trainingExtraKcal: Double? = nil
    /// Ab wann die Trainingstage gelten. Frühere Tage bleiben beim Grundziel, damit eine spätere Änderung
    /// den Verlauf (Ziel erreicht, Woche und Monat) nicht rückwirkend umschreibt.
    var trainingSince: Date? = nil
    /// Programmstil (`ProgramStyle`, Vorbild MacroFactor „Strategie“) als Text, damit ein unbekannter Wert den Plan
    /// nicht unlesbar macht. `nil` bei alten Plänen: geführt wie bisher.
    var programStyle: String? = nil
    /// `nil` oder `true`: jeden Tag dieselben Ziele; `false`: je Wochentag eigene Ziele.
    var sameTargetsEveryDay: Bool? = nil
    /// Ziele je Wochentag für Kooperativ und Manuell (Index = Kalender-Wochentag − 1, also 0 = Sonntag).
    var dayTargets: [DayTarget]? = nil
    /// Körpergewicht, auf das sich „g Eiweiß je kg“ und die Fett-Untergrenze beziehen (beim Bearbeiten gesetzt).
    var programWeightKg: Double? = nil
    /// Ab wann der gewählte Stil gilt. Frühere Tage bleiben bei den geführten Zielen (Verlauf nicht umschreiben).
    var programSince: Date? = nil
    /// Wochenbudget: Verschiebung der kcal je Wochentag (Index = Kalender-Wochentag − 1), Summe immer 0, damit die
    /// Woche gleich viel bekommt. `nil`: jeder Tag gleich (nur Trainingstag-Zuschlag). Siehe `WeekBudget`.
    var weekShift: [Double]? = nil
    /// Ab wann die Verschiebung gilt (frühere Tage bleiben, wie sie waren: Verlauf nicht umschreiben).
    var weekShiftSince: Date? = nil
    /// „Ziel sperren“ (G-29): Der Wochen-Abgleich ändert die Ziele nie, solange gesperrt; er zeigt nur Tatsachen.
    /// Eigene Änderungen bleiben möglich. Siehe `GoalModes`.
    var goalLocked: Bool? = nil
    var goalLockedSince: Date? = nil
    /// Phase (`GoalPhase`): `nil` oder „gain“ = zunehmen, „maintain“ = halten (Ziele beim geschätzten Verbrauch).
    var phase: String? = nil
    var phaseSince: Date? = nil
    /// Grundziel und Kohlenhydrate vor dem Halten, damit „Weiter zunehmen“ dorthin zurückkehrt.
    var gainKcalTarget: Double? = nil
    var gainCarbsTarget: Double? = nil
    /// Grundziel zu Beginn des Haltens: Hat der Wochen-Abgleich es beim Halten verschoben, geht der Überschuss danach
    /// vom neuen Erhalt aus.
    var maintainStartKcal: Double? = nil
    /// Definieren (Entscheidung 30.11.2026, Punkt 9): Ende der begrenzten Zeit und Abstand unter dem Erhalt in kcal
    /// (höchstens `DefineRules.maxDeficit`). Beide `nil` außerhalb des Definierens.
    var defineUntil: Date? = nil
    var defineDeficit: Double? = nil
    /// Untergrenze (MacroFactor Nr. 12): Stufe (`KcalFloor`) als Text; `nil` = Standard (1,2 × Grundumsatz).
    var kcalFloorLevel: String? = nil
    /// Trainingserfahrung aus dem Fragebogen (Nr. 7, `TrainingExperience`); `nil` bei älteren Plänen.
    var trainingExperience: String? = nil
    /// Fokus innerhalb der Phase Halten (Paket Körperumbau, 4.12.2026): „recomp“ = Körperumbau, `nil` = einfach halten.
    /// Rechnet immer wie Halten (`RecompGoal`); fehlt bei älteren Plänen und Sicherungen.
    var goalFocus: String? = nil
    /// Eiweißziel nach den Angaben im Fragebogen, ohne die höhere Stufe des Körperumbaus: der vorsichtige Wert, wenn bei der
    /// Gesundheitsfrage etwas zutrifft (`HealthProtein`). `nil` bei älteren Plänen.
    var proteinFormula: Double? = nil
    /// Die zwei Eiweiß-Stufen beim Körperumbau: ohne und mit Erhöhung. Beide bleiben gemerkt, damit eine geänderte
    /// Gesundheits-Angabe zurückführt und die höhere Stufe wieder angeboten werden kann.
    var proteinBeforeRaise: Double? = nil
    var proteinRaised: Double? = nil
    /// Selbst gesetzte Tagesziele (`OwnTargets`): Eine neue Rechnung ändert sie nicht, sondern fragt. `nil` bei älteren Plänen.
    var ownTargets: [String]? = nil
    /// Offene Vorschläge zu selbst gesetzten Zielen, bis jemand wählt.
    var suggestedTargets: OwnTargets.Suggestion? = nil
    /// Eiweiß in g, das jemand trotz „trifft zu“ bewusst behalten hat (`TargetPriority.asksHealth`).
    var proteinHealthKept: Double? = nil
    /// Dasselbe je kg für ein eigenes Programm: Dort zählt g je kg, nicht das Gewicht (N16).
    var proteinHealthKeptPerKg: Double? = nil
    /// Selbst gesetzte Kohlenhydrate, die eine Schutzregel verschoben hat, bis es gelesen ist.
    var movedCarbs: TargetPriority.CarbsMove? = nil

    /// Tagesziel für ein Datum: je nach Programmstil, im geführten Stil Grundziel plus Trainingstag-Zuschlag.
    func kcalTarget(on date: Date, calendar: Calendar = .current) -> Double {
        targets(on: date, calendar: calendar).kcal
    }

    /// Trainingstag mit Zuschlag. Im manuellen Programm gibt es keinen Zuschlag: dort stehen die Ziele je Tag selbst fest.
    func isTrainingDay(_ date: Date, calendar: Calendar = .current) -> Bool {
        guard activeStyle(on: date, calendar: calendar) != .manual else { return false }
        guard let days = trainingWeekdays, !days.isEmpty, (trainingExtraKcal ?? 0) > 0 else { return false }
        if let since = trainingSince, date < calendar.startOfDay(for: since) { return false }
        return days.contains(calendar.component(.weekday, from: date))
    }

    /// Woche im Plan für ein Datum, gezählt ab dem Starttag (`startDate`): Starttag bis Tag 6 = Woche 1,
    /// nach 14 Tagen Woche 3. Tage vor dem Start haben keine Woche (`nil`).
    func week(on date: Date, calendar: Calendar = .current) -> Int? {
        GainPlan.week(of: date, since: startDate, calendar: calendar)
    }

    static func week(of date: Date, since start: Date, calendar: Calendar = .current) -> Int? {
        let from = calendar.startOfDay(for: start)
        let to = calendar.startOfDay(for: date)
        guard to >= from else { return nil }
        let days = calendar.dateComponents([.day], from: from, to: to).day ?? 0
        return max(days, 0) / 7 + 1
    }

    /// Abstand vom Start zum Zielgewicht in Richtung der Phase (beim Abnehmen nach unten), nie negativ.
    var totalGain: Double { isLosing ? max(startWeight - targetWeight, 0) : max(targetWeight - startWeight, 0) }
    var weeksToGoal: Int { weeklyGainKg > 0 ? Int((totalGain / weeklyGainKg).rounded(.up)) : 0 }
    var goalDate: Date { Calendar.current.date(byAdding: .weekOfYear, value: weeksToGoal, to: startDate) ?? startDate }
    var startBMI: Double { GainPlan.bmi(weight: startWeight, heightCm: heightCm) }

    static func bmi(weight: Double, heightCm: Double) -> Double {
        let m = heightCm / 100
        return m > 0 ? weight / (m * m) : 0
    }

    /// Grundumsatz nach Mifflin-St Jeor.
    static func bmr(sex: Sex, weight: Double, heightCm: Double, age: Int) -> Double {
        let base = 10 * weight + 6.25 * heightCm - 5 * Double(age)
        switch sex {
        case .male: return base + 5
        case .female: return base - 161
        case .other: return base - 78
        }
    }

    /// Gewicht, mit dem Eiweiß je kg gerechnet wird: beim Abnehmen höchstens bei BMI 25, sonst höchstens bei BMI 30.
    static func proteinReferenceKg(weight: Double, heightCm: Double, losing: Bool = false) -> Double {
        min(weight, (losing ? 25 : RecompGoal.raiseBelowBMI) * pow(heightCm / 100, 2))
    }

    /// Nachprüfung 28.12. (K6): Hebt eine Untergrenze das Tagesziel über die üblichen 5 bis 15 % Plus (Halten: 5 %)? Dann der
    /// gerechnete Bedarf, damit die Plan-Seite den Grund nennt. Sonst `nil`.
    func needBelowLowestTarget() -> Double? {
        guard !isLosing else { return nil }
        let raw: Double = GainPlan.bmr(sex: sex, weight: startWeight, heightCm: heightCm, age: age)
        let need: Double = raw * activityFactor
        let floor: Double = (raw * KcalFloor.standard.factor / 10).rounded() * 10
        let lowest: Double = max(floor, LoseRules.absoluteFloor(sex), ProgramRules.kcalRange.lowerBound)
        let usual: Double = isMaintaining ? 1.05 : 1.15
        let most: Double = (need * usual).rounded(.up) + 5
        // Jeder Vergleich für sich: „a < b, c > (…)“ in einer Zeile liest Swift als Typ-Klammer (Baufehler B1).
        guard need > 0 else { return nil }
        guard (need < lowest) && (kcalTarget > most) else { return nil }
        return need
    }

    /// `rangeSurplus` (GP-0312, hängt an `gp.targetRangeOn`): beim Zunehmen liegt das Tagesziel in der Mitte des
    /// Sollbereichs (`Z2TargetRange.planSurplus`), damit Plan und Bereich aus derselben Quelle kommen. Ohne Schalter
    /// ändert sich keine Zahl.
    static func make(from answers: OnboardingAnswers, now: Date = .now,
                     rangeSurplus: Bool = Z2TargetRange.isOn()) -> GainPlan {
        // Körperumbau (Paket Körperumbau): rechnet wie Halten, dazu Eiweiß auf der höheren Stufe (`RecompGoal`).
        let recomp: Bool = answers["goal"] == RecompGoal.raw
        let chosen = recomp ? Goal.maintain : Goal(rawValue: answers["goal"] ?? "") ?? .both
        let sex = Sex(rawValue: answers["sex"] ?? "") ?? .other
        let year = answers.int("birthYear") ?? Calendar.current.component(.year, from: now) - 25
        let age = max(18, AgeGate.age(birthYear: year, now: now))
        let height = answers.double("height") ?? 175
        let weight = answers.double("weight") ?? 70
        let bmi = GainPlan.bmi(weight: weight, heightCm: height)
        let ed = answers["edHistory"] == "yes" || answers["edHistory"] == "skip"
        // Abnehmen nur ohne Schutzfall und nur, wenn das Ziel über BMI 18,5 bleiben kann; sonst halten (V3).
        var goal: Goal = chosen
        // BMI 17,5 = `EffectProtection.protectionBelowBMI` (Quelle dort, Messlatte Nr. 38: ICD-10 F50.0).
        if goal == .lose, !LoseRules.allowed(weight: weight, heightCm: height, lowBMI: bmi < 17.5, edCaution: ed, age: age,
                                             healthFlag: answers["loseHealth"] == LoseHealthCheck.applies) {
            goal = .maintain
        }
        var target: Double
        switch goal {
        case .maintain:
            target = weight
        case .lose:
            target = LoseRules.clampTarget(answers.double("target") ?? weight - 5, weight: weight, heightCm: height)
        default:
            target = answers.double("target") ?? weight + 5
            if target <= weight { target = weight + 3 }
            // Ziel nicht über BMI 27 hinaus planen: Zunehmen soll gesund bleiben.
            let maxTarget = 27 * pow(height / 100, 2)
            target = min(target, max(maxTarget, weight + 1))
        }
        // Paket P9 (G-A12): Eingabe zentral prüfen (nie unter BMI 18,5, im Schutzfall nie unter dem aktuellen Gewicht).
        target = TargetWeightGuard.check(target, heightCm: height, currentKg: weight,
                                         protected: bmi < EffectProtection.protectionBelowBMI || ed).kg

        let activity: Double
        switch answers["activity"] {
        case "low": activity = 1.35
        case "high": activity = 1.7
        case "veryHigh": activity = 1.85
        default: activity = 1.5
        }
        let training = answers.int("trainingDays") ?? 3
        let factor = activity + (training >= 4 ? 0.05 : 0)

        let baseSurplus: Double
        let baseWeekly: Double
        switch goal {
        case .muscle: baseSurplus = 300; baseWeekly = 0.25
        case .gain: baseSurplus = 450; baseWeekly = 0.4
        case .both: baseSurplus = 375; baseWeekly = 0.3
        // Halten: kein Überschuss; das Tempo bleibt für einen späteren Aufbau gespeichert.
        case .maintain: baseSurplus = 0; baseWeekly = 0.25
        // Abnehmen: Abstand unter dem Erhalt fürs Tempo (gedeckelt), Untergrenze unten.
        case .lose:
            let pace: Double = min(LoseRules.defaultPace, LoseRules.maxPace(weight: weight, heightCm: height))
            baseSurplus = -LoseRules.deficit(pace: pace); baseWeekly = pace
        }
        // Trainingserfahrung (Nr. 7): ändert sichtbar Eiweiß je kg und, beim Muskelaufbau, Überschuss und Tempo.
        let experience: TrainingExperience? = TrainingExperience(rawValue: answers["trainingExperience"] ?? "")
        let effect: TrainingExperience.Effect = TrainingExperience.effect(experience, goal: goal)
        var surplus: Double = baseSurplus + effect.surplusDelta
        let weekly: Double = ((baseWeekly + effect.paceDelta) * 100).rounded() / 100
        let maintenance = bmr(sex: sex, weight: weight, heightCm: height, age: age) * factor
        if rangeSurplus, goal.isGain { surplus = Z2TargetRange.planSurplus(needKcal: maintenance) }
        var kcal = ((maintenance + surplus) / 10).rounded() * 10
        if goal == .lose {
            // Nie unter Grundumsatz × 1,2 (Standard-Untergrenze) und nie unter dem Programm-Minimum.
            let floor: Double = (bmr(sex: sex, weight: weight, heightCm: height, age: age) * KcalFloor.standard.factor / 10).rounded() * 10
            kcal = max(kcal, floor, LoseRules.absoluteFloor(sex), ProgramRules.kcalRange.lowerBound)
        } else {
            // GP-0371 (P16): Untergrenze auch beim Halten und Zunehmen, nach derselben Regel wie der Sollbereich.
            kcal = Z2TargetRange.fittedStartTarget(kcal, goal: goal.isGain ? .gain : .hold, maintenance: maintenance,
                                                   bmr: bmr(sex: sex, weight: weight, heightCm: height, age: age), sex: sex,
                                                   protection: bmi < EffectProtection.protectionBelowBMI || ed, rangeOn: rangeSurplus)
        }
        // Beim Abnehmen zählt Eiweiß je kg höchstens bis zum Gewicht bei BMI 25 (sonst unrealistisch hoch bei viel Gewicht).
        // Nachprüfung 28.12. (K7): sonst höchstens bis zum Gewicht bei BMI 30 (`RecompGoal.raiseBelowBMI`, Quelle dort): Die
        // Quellen nennen g je kg für Menschen mit üblichem Gewicht; 142 kg ergaben vorher 257 g am Tag.
        let proteinKg: Double = Self.proteinReferenceKg(weight: weight, heightCm: height, losing: goal == .lose)
        // Körperumbau: Eiweiß je kg auf der vorhandenen höheren Stufe nur ohne Schutzfall, mit „Nichts davon“ bei der
        // Gesundheitsfrage und unter BMI 30 (`RecompGoal.raisesProtein`); sonst wie Halten. kcal und Fett wie beim Halten.
        // BMI 17,5 unten = `EffectProtection.protectionBelowBMI` (Quelle dort, Messlatte Nr. 38: ICD-10 F50.0).
        func raises(_ healthAnswer: String?) -> Bool {
            recomp && goal == .maintain
                && RecompGoal.raisesProtein(weightKg: weight, heightCm: height, protected: bmi < 17.5 || ed, healthAnswer: healthAnswer)
        }
        let unraised: Double = (proteinKg * effect.proteinPerKg).rounded()
        let raised: Double = (proteinKg * max(effect.proteinPerKg, RecompGoal.proteinPerKg)).rounded()
        let protein: Double = raises(answers["loseHealth"]) ? raised : unraised
        // 28 % Fett = `P8Questionnaire.defaultFatShare` (Quelle dort, Messlatte Nr. 38: EFSA 2010 20–35 %,
        // doi:10.2903/j.efsa.2010.1461; DGE 2011 Richtwert 30 %; genauer Wert eigene Festlegung).
        let fat = (kcal * 0.28 / 9).rounded()
        let carbs = max(((kcal - protein * 4 - fat * 9) / 4).rounded(), 0)

        // BMI 17,5 unten = `EffectProtection.protectionBelowBMI` (Quelle dort, Messlatte Nr. 38: ICD-10 F50.0).
        var plan = GainPlan(
            goal: goal, sex: sex, age: age, heightCm: height, startWeight: weight, targetWeight: target,
            activityFactor: factor, kcalTarget: kcal, proteinTarget: protein, carbsTarget: carbs, fatTarget: fat,
            weeklyGainKg: weekly, startDate: now, lowBMI: bmi < 17.5, edCaution: ed,
            appetite: answers["appetite"]
        )
        plan.trainingExperience = experience?.rawValue
        plan.ownTargets = []
        plan.proteinFormula = unraised
        // Beide Werte auch dann merken, wenn die höhere Stufe jetzt nicht gilt: Nach „Nichts davon“ wird sie angeboten.
        if raises(LoseHealthCheck.none), raised > unraised {
            plan.proteinBeforeRaise = unraised
            plan.proteinRaised = raised
        }
        switch goal {
        case .maintain:
            plan.currentPhase = .maintain
            plan.phaseSince = now
            plan.maintainStartKcal = kcal
            if recomp { plan.goalFocus = RecompGoal.raw }
        case .lose:
            plan.currentPhase = .lose
            plan.phaseSince = now
        default:
            break
        }
        return plan
    }
}

/// Lädt und speichert den Plan.
@MainActor
@Observable
final class PlanStore {
    private static let key = "gain.plan"
    var plan: GainPlan? {
        didSet {
            save()
            // Zielverlauf: jede Änderung an Ziel, Tempo, kcal, Programm oder Wochenbudget mit Datum (nur auf dem iPhone).
            if ready { GoalHistory.note(old: previous, new: plan, reason: pendingReason) }
            // GP-0350: vergangene Tage behalten das Tagesziel des bisherigen Plans (Zählung misst jeden Tag an seinem Ziel).
            if ready { Z2DayTargets.noteChange(old: previous, new: plan) }
            previous = plan
            pendingReason = nil
        }
    }
    /// Stand vor der letzten Änderung (für den Zielverlauf).
    @ObservationIgnored private var previous: GainPlan?
    /// Erst nach dem Laden zählen Änderungen für den Verlauf (Laden ist keine Änderung).
    @ObservationIgnored private var ready = false
    /// Grund der nächsten Änderung, wenn er nicht aus den Werten folgt (z. B. Wochen-Abgleich übernommen).
    @ObservationIgnored var pendingReason: GoalRecord.Kind?

    init() {
        if let data = UserDefaults.standard.data(forKey: Self.key) {
            // Schutz schlägt frühere Einstellungen (V3): im Schutzfall endet ein Definieren schon beim Laden.
            let decoded: GainPlan? = try? JSONDecoder().decode(GainPlan.self, from: data)
            // GP-0342: ohne Freigabe auch kein früher gespeicherter Abnehm-Plan.
            plan = GoalModes.leavingLoseIfNotReleased(GoalModes.leavingDefineIfProtected(decoded))
            // Definieren ausgeschaltet (Prüfer 4.12.2026): einmal ruhig sagen, dass der Plan zurück beim Aufbau ist.
            if let reason = GoalModes.defineOffNotice(old: decoded, new: plan) { SafetyNotice.save(reason) }
        }
        previous = plan
        ready = true
    }

    /// Nach dem Einlesen einer Sicherung (G-28): Plan neu aus der Ablage lesen. Kein Eintrag im Zielverlauf, der
    /// Verlauf kommt mit der Sicherung.
    /// Paket P9 (G-A12): Das Zielgewicht aus der Sicherung wird zentral geprüft (`currentKg`: letzte eingelesene Wiegung,
    /// sonst das Startgewicht).
    func reloadFromStorage(currentKg: Double? = nil) {
        ready = false
        let loaded: GainPlan? = UserDefaults.standard.data(forKey: Self.key).flatMap { try? JSONDecoder().decode(GainPlan.self, from: $0) }
        // Auch eingelesene Einstellungen: im Schutzfall kein Definieren (V3).
        var next: GainPlan? = GoalModes.leavingLoseIfNotReleased(GoalModes.leavingDefineIfProtected(loaded))
        if let reason = GoalModes.defineOffNotice(old: loaded, new: next) { SafetyNotice.save(reason) }
        if let restored = next {
            let checked = TargetWeightGuard.validated(restored, currentKg: currentKg)
            if let reason = checked.reason { SafetyNotice.note(reason) }
            next = checked.plan
        }
        plan = next
        previous = plan
        ready = true
    }

    private func save() {
        if let plan, let data = try? JSONEncoder().encode(plan) {
            UserDefaults.standard.set(data, forKey: Self.key)
        } else {
            UserDefaults.standard.removeObject(forKey: Self.key)
        }
    }

    /// Wochen-Etappen auf dem Weg zum Zielgewicht.
    func milestones(currentWeight: Double) -> [(weight: Double, reached: Bool)] {
        guard let plan else { return [] }
        return plan.milestones(currentWeight: currentWeight)
    }
}

extension GainPlan {
    /// Etappen vom Start zum Zielgewicht (beim Abnehmen nach unten).
    func milestones(currentWeight: Double) -> [(weight: Double, reached: Bool)] {
        let plan: GainPlan = self
        guard plan.totalGain > 0 else { return [] }
        let count = plan.totalGain >= 6 ? 4 : plan.totalGain >= 3 ? 3 : 2
        // Beim Abnehmen führen die Etappen nach unten.
        let sign: Double = plan.isLosing ? -1 : 1
        return (1...count).map { index in
            let weight = plan.startWeight + sign * plan.totalGain * Double(index) / Double(count)
            let reached: Bool = plan.isLosing ? currentWeight <= weight + 0.05 : currentWeight >= weight - 0.05
            return (weight: (weight * 10).rounded() / 10, reached: reached)
        }
    }
}
