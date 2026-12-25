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
    /// Abnehmen (seit 3.12.2026): unbefristet unter dem Erhalt, Tempo gedeckelt, Ziel nie unter BMI 18,5 (`LoseRules`).
    case lose
    var id: String { rawValue }
}

extension GainPlan {
    var currentPhase: GoalPhase {
        get { GoalPhase(rawValue: phase ?? "") ?? .gain }
        set { phase = newValue == .gain ? nil : newValue.rawValue }
    }

    var isMaintaining: Bool { currentPhase == .maintain }
    var isDefining: Bool { currentPhase == .define }
    var isLosing: Bool { currentPhase == .lose }
    /// Tempo mit Richtung für Anzeigen: beim Abnehmen negativ (−0,4 kg je Woche).
    var displayPace: Double { isLosing ? -weeklyGainKg : weeklyGainKg }
    var isGoalLocked: Bool { goalLocked ?? false }

    /// Tempo, gegen das der Wochen-Abgleich misst: beim Halten 0 kg je Woche, beim Definieren das kleine Minus aus dem
    /// gewählten Abstand (z. B. −0,23 kg bei 250 kcal).
    var checkedPacePerWeek: Double {
        switch currentPhase {
        case .gain: return weeklyGainKg
        case .maintain: return 0
        case .define: return DefineRules.pace(deficit: defineDeficit ?? DefineRules.defaultDeficit)
        case .lose: return -LoseRules.pace(weeklyGainKg)
        }
    }
}

extension Protection {
    /// Halten heißt: kein Überschuss mehr. In einem Schutzfall (niedriger BMI, Essstörung) bietet GainPlate das nicht an,
    /// damit die Ziele nie ohne Begleitung sinken; die Pause bleibt, sie ändert nichts an den Zielen.
    static func allowsMaintainPhase(plan: GainPlan?) -> Bool { !Protection(plan: plan).isActive }

    /// Definieren gibt es in keinem Schutzfall: weder angezeigt noch auslösbar (V3, `ProtectionGate` `.defineMode` und
    /// `.startDefine`). Ein früher begonnenes Definieren endet beim Laden (`GoalModes.leavingDefineIfProtected`).
    /// Prüfer 4.12.2026: unter BMI 18,5 (WHO Untergewicht, `LoseRules.minBMI`) in keinem Ziel ein Defizit, also auch kein
    /// Definieren. Gewicht: `currentKg`, sonst das Startgewicht des Plans.
    /// Prüfer 4.12.2026: Definieren hängt am selben Schalter wie Abnehmen (`LoseRules.offered`). Ist er aus, gibt es
    /// Definieren nicht (keine Karte, kein Start, ein laufendes endet ruhig). Die Regeln bleiben gebaut und getestet.
    static func allowsDefinePhase(plan: GainPlan?, currentKg: Double? = nil, released: Bool = LoseRules.offered) -> Bool {
        guard released else { return false }
        guard let plan, !Protection(plan: plan).isActive else { return false }
        let kg: Double = (currentKg ?? 0) > 0 ? currentKg! : plan.startWeight
        return GainPlan.bmi(weight: kg, heightCm: plan.heightCm) >= LoseRules.minBMI
    }

    /// Abnehmen: gleiche Sperre wie Definieren (in keinem Schutzfall), dazu muss das Ziel über BMI 18,5 bleiben können.
    static func allowsLosePhase(plan: GainPlan?, currentKg: Double? = nil, healthFlag: Bool = LoseHealthCheck.flagged()) -> Bool {
        guard let plan, !Protection(plan: plan).isActive else { return false }
        return LoseRules.allowed(weight: currentKg ?? plan.startWeight, heightCm: plan.heightCm,
                                 lowBMI: plan.lowBMI, edCaution: plan.edCaution, age: plan.age, healthFlag: healthFlag)
    }
}

/// Einmalige Abfrage vor dem Abnehmen (Prüfer 3.12.2026, Auflage 5): Schwangerschaft, Stillzeit, Diabetes mit
/// Medikamenten, Herz- oder Nierenerkrankung, nach einer Operation. „Trifft zu“ heißt: Halten mit Hinweis auf ärztliche
/// Begleitung. Gespeichert nur auf dem iPhone (Schlüssel unter „gain.“, kommt mit der Sicherung, „Alles löschen“ entfernt ihn).
enum LoseHealthCheck {
    static let storageKey = "gain.lose.health"
    static let none = "none"
    static let applies = "applies"

    static func answer(_ defaults: UserDefaults = .standard) -> String? { defaults.string(forKey: storageKey) }
    static func flagged(_ defaults: UserDefaults = .standard) -> Bool { answer(defaults) == applies }
    static func save(_ value: String?, _ defaults: UserDefaults = .standard) {
        guard let value, value == none || value == applies else { return }
        defaults.set(value, forKey: storageKey)
    }
}

/// Abnehmen (Entscheidung des Inhabers 3.12.2026: Kalorienzähler für alle drei Ziele). Schutzregeln, damit Abnehmen
/// nie zu Hungern oder Untergewicht führt:
/// - nur ab 18 (Altersgrenze des Fragebogens gilt für die ganze App), nie in einem Schutzfall (niedriger BMI,
///   Essstörung in der Vorgeschichte oder „möchte ich nicht sagen“),
/// - Zielgewicht nie unter BMI 18,5, Abnehmen nur, wenn das Ziel mindestens `minDistance` kg darunter liegen kann,
/// - Tempo höchstens `maxPace` kg je Woche (rund 550 kcal am Tag), Kalorienziel nie unter der Untergrenze (`KcalFloor`),
/// - der Wochen-Abgleich senkt nie unter die Untergrenze; keine Serie und kein Lob fürs Unterschreiten.
enum LoseRules {
    /// Abnehmen im Fragebogen anbieten. Bis Prüfer und Inhaber zugestimmt haben aus (3.12.2026); die Regeln und
    /// Ansichten sind gebaut und getestet, bestehende Pläne bleiben unberührt.
    static var offered: Bool {
        #if DEBUG
        // Nur für Bildschirmfotos (`-shotLoseOffer YES`), damit Abfrage und Start-Karte belegt werden können.
        if UserDefaults.standard.bool(forKey: "shotLoseOffer") { return true }
        #endif
        return released
    }
    /// Freigabe für alle. Der einzige Schalter für Abnehmen (Prüfer-Auflage e): `true` schaltet es ein.
    /// Aus (Inhaber 4.12.2026 11:48 UTC im Fragebogen): Abnehmen bleibt aus, bis jemand vom Fach es angesehen hat;
    /// Start mit Aufbauen, Halten, Körperumbau. Regeln und Ansichten bleiben gebaut und getestet.
    static let released = false
    /// Texte, die Definieren nennen und auch bei ausgeschaltetem Schalter sichtbar sind (Prüfer 4.12.2026).
    /// Ist der Schalter aus, zeigt die App die Fassung `<Schlüssel>.off` ohne Definieren.
    static let defineMentioningKeys = ["dec5.ahead.d", "dec5.ahead.inactive", "dec5.floor.d"]
    static func visibleKey(_ key: String, released: Bool = offered) -> String {
        released || !defineMentioningKeys.contains(key) ? key : key + ".off"
    }
    static let minBMI = 18.5
    /// Beginnen erst ab diesem BMI (Prüfer 3.12.2026, Auflage 4); darunter wird Halten angeboten.
    static let startMinBMI = 20.0
    /// Unter diesem BMI höchstens `slowMaxPace` (Auflage 3).
    static let slowBelowBMI = 22.0
    static let slowMaxPace = 0.25
    /// Ab diesem Alter nicht ohne ärztliche Begleitung (Auflage 5): Halten mit Hinweis.
    static let maxAge = 65
    /// Gemessene Abnahme über diesem Anteil des Körpergewichts je Woche gilt als zu schnell (Auflage 2).
    static let maxLossShare = 0.01
    static let minDistance = 1.0
    static let defaultPace = 0.4
    static let paceRange: ClosedRange<Double> = 0.1...0.5
    static let maxPace = 0.5

    /// Tempo in den Grenzen (kg je Woche, positiv).
    static func pace(_ wanted: Double) -> Double { min(max(wanted, paceRange.lowerBound), maxPace) }

    /// Höchstes Tempo bei diesem Gewicht: unter BMI 22 höchstens 0,25 kg je Woche.
    static func maxPace(weight: Double, heightCm: Double) -> Double {
        GainPlan.bmi(weight: weight, heightCm: heightCm) < slowBelowBMI ? slowMaxPace : maxPace
    }

    /// Feste Untergrenze je Geschlecht (Prüfer-Empfehlung 3.12.2026); „divers“ in der Mitte.
    static func absoluteFloor(_ sex: GainPlan.Sex) -> Double {
        switch sex {
        case .female: return 1200
        case .male: return 1500
        case .other: return 1350
        }
    }

    /// Abstand unter dem Erhalt in kcal am Tag für ein Tempo (7.700 kcal je kg), auf 10 gerundet.
    static func deficit(pace: Double) -> Double {
        (Self.pace(pace) * WeeklyCheck.kcalPerKg / 7 / 10).rounded() * 10
    }

    /// Niedrigstes Zielgewicht bei dieser Größe (BMI 18,5), auf 0,5 kg nach oben gerundet.
    static func minTarget(heightCm: Double) -> Double {
        (minBMI * pow(heightCm / 100, 2) / 0.5).rounded(.up) * 0.5
    }

    /// Abnehmen erlaubt: kein Schutzfall und genug Abstand zum niedrigsten Zielgewicht.
    static func allowed(weight: Double, heightCm: Double, lowBMI: Bool, edCaution: Bool, age: Int = 30,
                        healthFlag: Bool = false) -> Bool {
        guard !lowBMI, !edCaution, !healthFlag, age <= maxAge, weight > 0, heightCm > 0 else { return false }
        guard GainPlan.bmi(weight: weight, heightCm: heightCm) >= startMinBMI else { return false }
        return weight - minTarget(heightCm: heightCm) >= minDistance
    }

    /// Auflage 1: Abnehmen endet von selbst, wenn der Trend am Ziel ist oder der BMI aus den Wiegungen unter 18,5 fällt
    /// (zu Halten, ohne Feier). Unter BMI 17,5 kommt der Schutzfall dazu. Fällt der BMI unter 22, wird das Tempo
    /// auf 0,25 kg gedrosselt (Auflage 3). `nil`, wenn sich nichts ändert.
    static func adjusted(_ plan: GainPlan, trendKg: Double, now: Date = .now) -> GainPlan? {
        guard plan.isLosing, trendKg > 0 else { return nil }
        let bmi: Double = GainPlan.bmi(weight: trendKg, heightCm: plan.heightCm)
        if endReason(plan, trendKg: trendKg) != nil {
            var p: GainPlan = GoalModes.endLosing(plan, now: now)
            // BMI 17,5 = `EffectProtection.protectionBelowBMI` (Quelle dort, Messlatte Nr. 38: ICD-10 F50.0).
            if bmi < 17.5 { p.lowBMI = true }
            return p
        }
        let cap: Double = maxPace(weight: trendKg, heightCm: plan.heightCm)
        guard plan.weeklyGainKg > cap + 0.001 else { return nil }
        var p: GainPlan = plan
        if plan.style != .manual {
            let more: Double = deficit(pace: plan.weeklyGainKg) - deficit(pace: cap)
            p.kcalTarget = min(plan.kcalTarget + more, ProgramRules.kcalRange.upperBound)
            p.carbsTarget = GoalModes.carbs(kcal: p.kcalTarget, plan: plan)
        }
        p.weeklyGainKg = cap
        return p
    }

    /// Warum das Abnehmen von selbst endet (für die ruhige Meldung auf „Heute“): Untergrenze BMI 18,5 vor Zielgewicht.
    enum EndReason: String { case goal, floor }

    static func endReason(_ plan: GainPlan, trendKg: Double) -> EndReason? {
        guard plan.isLosing, trendKg > 0 else { return nil }
        if GainPlan.bmi(weight: trendKg, heightCm: plan.heightCm) < minBMI { return .floor }
        return trendKg <= plan.targetWeight + 0.05 ? .goal : nil
    }

    /// Zielgewicht zum Abnehmen: unter dem aktuellen Gewicht (mindestens 1 kg), nie unter BMI 18,5.
    static func clampTarget(_ wanted: Double, weight: Double, heightCm: Double) -> Double {
        let low: Double = minTarget(heightCm: heightCm)
        let high: Double = max(((weight - minDistance) / 0.5).rounded(.down) * 0.5, low)
        let value: Double = wanted >= weight ? weight - 3 : wanted
        return min(max(value, low), high)
    }

    /// Ziel beim Abnehmen: Erhalt minus Abstand, nie unter der Untergrenze und dem Programm-Minimum, nie über dem Erhalt.
    static func targetKcal(plan: GainPlan, maintenanceKcal: Double, pace: Double, currentKg: Double) -> Double {
        DefineRules.boundedBelowMaintenance(plan: plan, maintenanceKcal: maintenanceKcal,
                                            wanted: maintenanceKcal - deficit(pace: pace), currentKg: currentKg)
    }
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
        // Dazu eine feste Untergrenze je Geschlecht (Prüfer 3.12.2026): 1.200 kcal Frauen, 1.500 kcal Männer.
        return max((bmr * level(plan).factor / 10).rounded() * 10, LoseRules.absoluteFloor(plan.sex))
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
        boundedBelowMaintenance(plan: plan, maintenanceKcal: maintenanceKcal,
                                wanted: maintenanceKcal - DefineRules.deficit(deficit), currentKg: currentKg)
    }

    /// Gemeinsame Grenzen für Definieren und Abnehmen: nie unter Untergrenze und Programm-Minimum, nie über dem Erhalt.
    static func boundedBelowMaintenance(plan: GainPlan, maintenanceKcal: Double, wanted: Double, currentKg: Double) -> Double {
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
        // Einfach halten, ohne Fokus; Körperumbau setzt den Merker danach selbst (`RecompGoal.start`).
        p.goalFocus = nil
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
        p.goalFocus = nil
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
                              now: Date = .now, calendar: Calendar = .current,
                              released: Bool = LoseRules.offered) -> GainPlan {
        guard plan.currentPhase == .gain,
              Protection.allowsDefinePhase(plan: plan, currentKg: currentKg, released: released) else { return plan }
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

    /// Schutz schlägt frühere Einstellungen (V3), auch eingelesene: Ist ein Schutzfall aktiv, endet Definieren sofort,
    /// und Abnehmen wird zu Halten. Ist der Schalter aus (`released`, Prüfer 4.12.2026), endet ein laufendes Definieren
    /// ebenso: zurück zum Aufbau mit dem gespeicherten Tagesziel von vorher.
    static func leavingDefineIfProtected(_ plan: GainPlan?, released: Bool = LoseRules.offered) -> GainPlan? {
        guard let plan else { return nil }
        if plan.isLosing, Protection(plan: plan).isActive { return endLosing(plan) }
        guard plan.isDefining, !Protection.allowsDefinePhase(plan: plan, released: released) else { return plan }
        return endDefining(plan)
    }

    /// GP-0342: Ohne Freigabe kein Abnehmen, auch nicht aus einem früher gespeicherten Plan (Lücke über „Ziel neu
    /// berechnen“ bis 10.12.2026): Ein Abnehm-Plan wird zu Halten (Tagesziel zurück zum Erhalt wie bei `endLosing`), das
    /// Ziel „lose“ wird „maintain“. Mit Freigabe bleibt alles, wie es ist.
    static func leavingLoseIfNotReleased(_ plan: GainPlan?, released: Bool = LoseRules.offered) -> GainPlan? {
        guard let plan, !released, plan.isLosing || plan.goal == .lose else { return plan }
        var p: GainPlan = endLosing(plan)
        if p.goal == .lose { p.goal = .maintain }
        return p
    }

    /// Ruhige Meldung, wenn ein Definieren nur wegen des Schalters endete (`SafetyNotice.Reason.defineOff`). Endete es
    /// wegen eines Schutzfalls oder des BMI, bleibt es bei den bisherigen Wegen (beim Laden still, sonst `defineEnded`).
    static func defineOffNotice(old: GainPlan?, new: GainPlan?, released: Bool = LoseRules.offered) -> SafetyNotice.Reason? {
        guard !released, let old, old.isDefining, new?.isDefining != true,
              Protection.allowsDefinePhase(plan: old, released: true) else { return nil }
        return .defineOff
    }

    /// Abnehmen beginnen (aus Zunehmen oder Halten; beim Definieren erst zurück). Nie in einem Schutzfall und nur, wenn
    /// das Ziel über BMI 18,5 bleiben kann. Zählt ab heute neu (Start = aktuelles Gewicht), Ziel darunter. Das Grundziel
    /// des Aufbaus bleibt gespeichert, damit „Muskeln aufbauen“ dorthin zurückführt.
    static func startLosing(_ plan: GainPlan, maintenanceKcal: Double, currentKg: Double, targetKg: Double? = nil,
                            pace: Double = LoseRules.defaultPace, now: Date = .now) -> GainPlan {
        guard plan.currentPhase == .gain || plan.currentPhase == .maintain,
              Protection.allowsLosePhase(plan: plan, currentKg: currentKg) else { return plan }
        var p = plan
        if plan.currentPhase == .gain {
            p.gainKcalTarget = plan.kcalTarget
            p.gainCarbsTarget = plan.carbsTarget
        }
        p.currentPhase = .lose
        p.phaseSince = now
        p.goalFocus = nil
        p.maintainStartKcal = nil
        p.weeklyGainKg = min(LoseRules.pace(pace), LoseRules.maxPace(weight: currentKg, heightCm: plan.heightCm))
        p.startWeight = currentKg
        p.startDate = now
        p.targetWeight = LoseRules.clampTarget(targetKg ?? currentKg - 3, weight: currentKg, heightCm: plan.heightCm)
        if adjustsKcal(plan) {
            let kcal: Double = LoseRules.targetKcal(plan: plan, maintenanceKcal: maintenanceKcal, pace: p.weeklyGainKg,
                                                    currentKg: currentKg)
            p.kcalTarget = kcal
            p.carbsTarget = carbs(kcal: kcal, plan: plan)
        }
        return p
    }

    /// Abnehmen beenden und das Gewicht halten: Ziel beim Erhalt (ohne Wert: Ziel plus Abstand fürs Tempo). Geht immer,
    /// auch im Schutzfall (zurück ist nie gesperrt).
    static func endLosing(_ plan: GainPlan, maintenanceKcal: Double? = nil, now: Date = .now) -> GainPlan {
        guard plan.isLosing else { return plan }
        var p = plan
        p.currentPhase = .maintain
        p.phaseSince = now
        p.goalFocus = nil
        if adjustsKcal(plan) || Protection(plan: plan).isActive, plan.style != .manual {
            let back: Double = maintenanceKcal ?? plan.kcalTarget + LoseRules.deficit(pace: plan.weeklyGainKg)
            let bounded: Double = min(max((back / 10).rounded() * 10, ProgramRules.kcalRange.lowerBound),
                                      ProgramRules.kcalRange.upperBound)
            p.kcalTarget = max(bounded, plan.kcalTarget)
            p.carbsTarget = carbs(kcal: p.kcalTarget, plan: plan)
        }
        p.maintainStartKcal = p.kcalTarget
        p.weeklyGainKg = 0.25
        return p
    }

    /// Ziel sperren oder lösen.
    static func setLocked(_ locked: Bool, _ plan: GainPlan, now: Date = .now) -> GainPlan {
        var p = plan
        p.goalLocked = locked ? true : nil
        p.goalLockedSince = locked ? now : nil
        return p
    }

    /// Kurzer Stand für Zeilen und den Wochen-Abgleich: „Halten · gesperrt“, „gesperrt“, „Halten“, „Definieren“ oder nil.
    enum Status: Equatable { case none, locked, maintaining, maintainingLocked, defining, definingLocked, losing, losingLocked }

    static func status(_ plan: GainPlan?) -> Status {
        guard let plan else { return .none }
        if plan.isDefining { return plan.isGoalLocked ? .definingLocked : .defining }
        if plan.isLosing { return plan.isGoalLocked ? .losingLocked : .losing }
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
    case gaining, maintaining, defining, losing, paused, locked, protection

    static func make(protection: Bool, paused: Bool, locked: Bool, maintaining: Bool,
                     defining: Bool = false, losing: Bool = false) -> PlanHeadState {
        if protection { return .protection }
        if paused { return .paused }
        if locked { return .locked }
        if defining { return .defining }
        if losing { return .losing }
        return maintaining ? .maintaining : .gaining
    }

    /// Text der Hauptaktion.
    var actionKey: String {
        switch self {
        case .gaining, .maintaining, .losing: return "plan3.head.change"
        case .defining: return "dec5.head.define"
        case .paused: return "prot4.plan.endPause"
        case .locked: return "prot4.plan.viewLock"
        case .protection: return "prot4.plan.help"
        }
    }
}
