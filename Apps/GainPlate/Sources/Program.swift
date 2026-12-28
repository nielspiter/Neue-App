import Foundation

/// Programmstil (Vorbild MacroFactor „Strategie“, für Zunehmen angepasst).
/// - `guided`: GainPlate legt kcal und Nährwerte fest, der Wochen-Abgleich darf ein neues Ziel vorschlagen (wie bisher).
/// - `cooperative`: Eiweiß (g je kg) und das Verhältnis Kohlenhydrate zu Fett legt der Nutzer fest; GainPlate setzt die
///   kcal, und der Wochen-Abgleich ändert nur die kcal.
/// - `manual`: Der Nutzer legt alles je Wochentag fest; der Wochen-Abgleich zeigt nur, was die Waage sagt.
enum ProgramStyle: String, Codable, CaseIterable, Identifiable {
    case guided, cooperative, manual

    var id: String { rawValue }

    var title: String {
        switch self {
        case .guided: return T("program.style.guided")
        case .cooperative: return T("program.style.cooperative")
        case .manual: return T("program.style.manual")
        }
    }

    var detail: String {
        switch self {
        case .guided: return T("program.style.guided.d")
        case .cooperative: return T("program.style.cooperative.d")
        case .manual: return T("program.style.manual.d")
        }
    }

    var symbol: String {
        switch self {
        case .guided: return "list.bullet.clipboard"
        case .cooperative: return "person.2.fill"
        case .manual: return "slider.horizontal.3"
        }
    }

    /// Darf der Nutzer die kcal eines Tages selbst setzen? Nur im manuellen Programm.
    var userSetsKcal: Bool { self == .manual }
    /// Darf der Nutzer Eiweiß und das Verhältnis Kohlenhydrate zu Fett setzen? Kooperativ und manuell.
    var userSetsMacros: Bool { self != .guided }
}

/// Ziel eines Wochentags im kooperativen oder manuellen Programm.
struct DayTarget: Codable, Equatable {
    /// kcal des Tages (nur im manuellen Programm benutzt; kooperativ setzt GainPlate die kcal).
    var kcal: Double
    /// Eiweiß in g je kg Körpergewicht.
    var proteinPerKg: Double
    /// Anteil der Kohlenhydrate an den kcal, die nach dem Eiweiß übrig bleiben (0 bis 1); der Rest ist Fett.
    var carbShare: Double
    /// Gesperrt: „Alle Tage zurücksetzen“ lässt den Tag in Ruhe, die Regler sind aus.
    var locked: Bool

    init(kcal: Double, proteinPerKg: Double, carbShare: Double, locked: Bool = false) {
        self.kcal = kcal
        self.proteinPerKg = proteinPerKg
        self.carbShare = carbShare
        self.locked = locked
    }

    private enum CodingKeys: String, CodingKey { case kcal, proteinPerKg, carbShare, locked }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        kcal = try c.decodeIfPresent(Double.self, forKey: .kcal) ?? 0
        proteinPerKg = try c.decodeIfPresent(Double.self, forKey: .proteinPerKg) ?? ProgramRules.defaultProteinPerKg
        carbShare = try c.decodeIfPresent(Double.self, forKey: .carbShare) ?? 0.6
        locked = try c.decodeIfPresent(Bool.self, forKey: .locked) ?? false
    }
}

/// Tagesziele in kcal und Gramm.
struct DayMacros: Equatable {
    var kcal: Double
    var protein: Double
    var carbs: Double
    var fat: Double
}

/// Grenzen und Rechnung des Programms. Reine Regeln ohne Ansicht, damit Tests sie festhalten.
enum ProgramRules {
    /// Eiweiß-Regler in g je kg Körpergewicht.
    static let proteinRange: ClosedRange<Double> = 1.2...2.5
    static let proteinStep = 0.05
    /// Gleicher Wert wie `TrainingExperience.baseline` (Quelle dort, Messlatte Nr. 38: Jäger et al. 2017,
    /// doi:10.1186/s12970-017-0177-8; Morton et al. 2018, doi:10.1136/bjsports-2017-097608).
    static let defaultProteinPerKg = 1.8
    /// Fett nie unter 0,6 g je kg Körpergewicht.
    static let minFatPerKg = 0.6
    /// kcal je Tag im manuellen Programm (gleiche Grenzen wie im Profil).
    static let kcalRange: ClosedRange<Double> = 1500...6000
    static let kcalStep = 50.0

    static func clampProtein(_ value: Double) -> Double {
        min(max(value, proteinRange.lowerBound), proteinRange.upperBound)
    }

    /// Nährwerte aus kcal, Eiweiß je kg und dem Anteil der Kohlenhydrate an den übrigen kcal.
    /// Fett bleibt mindestens bei 0,6 g je kg, solange die kcal dafür reichen; der Rest geht in die Kohlenhydrate.
    static func macros(kcal: Double, proteinPerKg: Double, carbShare: Double, weightKg: Double) -> DayMacros {
        let weight = max(weightKg, 1)
        let protein = (clampProtein(proteinPerKg) * weight).rounded()
        let rest = max(kcal - protein * 4, 0)
        let fatFloorKcal = min(minFatPerKg * weight * 9, rest)
        let share = min(max(carbShare, 0), 1)
        let fatKcal = max(rest * (1 - share), fatFloorKcal)
        let fat = (fatKcal / 9).rounded()
        let carbs = max(((rest - fatKcal) / 4).rounded(), 0)
        return DayMacros(kcal: kcal, protein: protein, carbs: carbs, fat: fat)
    }

    /// Höchster Kohlenhydrat-Anteil, bei dem Fett noch 0,6 g je kg hat.
    static func maxCarbShare(kcal: Double, proteinPerKg: Double, weightKg: Double) -> Double {
        let weight = max(weightKg, 1)
        let rest = kcal - (clampProtein(proteinPerKg) * weight).rounded() * 4
        guard rest > 0 else { return 0 }
        return min(max(1 - minFatPerKg * weight * 9 / rest, 0), 1)
    }
}

extension GainPlan {
    /// Gewählter Programmstil; alte Pläne ohne Angabe sind geführt.
    var style: ProgramStyle {
        get { ProgramStyle(rawValue: programStyle ?? "") ?? .guided }
        set { programStyle = newValue.rawValue }
    }

    var usesSameTargetsEveryDay: Bool { sameTargetsEveryDay ?? true }

    /// Gewicht für „g je kg“: zuletzt beim Bearbeiten gesetzt, sonst das Startgewicht.
    var referenceWeightKg: Double {
        if let kg = programWeightKg, kg > 0 { return kg }
        return startWeight > 0 ? startWeight : 70
    }

    /// Stil, der an einem Tag gilt: vor dem Wechsel (`programSince`) die geführten Ziele.
    func activeStyle(on date: Date, calendar: Calendar = .current) -> ProgramStyle {
        let chosen = style
        guard chosen != .guided else { return .guided }
        if let since = programSince, date < calendar.startOfDay(for: since) { return .guided }
        return chosen
    }

    /// Verschiebung im Wochenbudget an diesem Tag (mit Vorzeichen), sonst 0. Gilt nur, wenn GainPlate die kcal setzt
    /// (geführt, kooperativ), ab `weekShiftSince` und nie in einem Schutzfall (keine Tage mit weniger, kein Druck).
    func budgetShift(on date: Date, calendar: Calendar = .current) -> Double {
        guard let shifts = weekShift, shifts.count == 7 else { return 0 }
        guard activeStyle(on: date, calendar: calendar) != .manual, Protection.allowsBudgetShift(plan: self) else { return 0 }
        // Die Verteilung ist eine eigene Wahl und hängt nicht am Training (Entscheidung 30.11.2026, Punkt 4): ein
        // Trainingstag-Zuschlag kommt getrennt oben drauf (`trainingExtra`), keines schaltet das andere aus.
        if let since = weekShiftSince, date < calendar.startOfDay(for: since) { return 0 }
        let index = calendar.component(.weekday, from: date) - 1
        return shifts.indices.contains(index) ? shifts[index] : 0
    }

    /// Verschiebt die Woche gerade kcal zwischen den Tagen?
    var usesWeekShift: Bool { (weekShift ?? []).contains { $0 != 0 } }

    /// Zuschlag an diesem Tag (Trainingstag), sonst 0.
    private func trainingExtra(on date: Date, calendar: Calendar) -> Double {
        isTrainingDay(date, calendar: calendar) ? max(trainingExtraKcal ?? 0, 0) : 0
    }

    /// Alle Tagesziele für ein Datum, je nach Programmstil.
    /// Geführt: Grundziele, an Trainingstagen gehen die zusätzlichen kcal in die Kohlenhydrate.
    /// Kooperativ: kcal von GainPlate (Grundziel plus Trainingstag), Eiweiß und Verhältnis vom Nutzer.
    /// Manuell: alles vom Nutzer, je Wochentag.
    /// Dazu ein eingeschalteter Übertrag nicht gegessener kcal vom Vortag (Paket P4, `Rollover`): nur oben drauf,
    /// höchstens 200 kcal, in die Kohlenhydrate; nie im Schutzfall und nie beim Abnehmen.
    /// `rangeOn` (GP-0314, `gp.targetRangeOn`): mit Sollbereich kommen Trainingstag-Zuschlag, Wochenbudget und Übertrag
    /// nicht auf das Ziel (Niels: Bewegung wird nur zusätzlich erfasst und verschiebt Bedarf und Bereich nicht); das
    /// Tagesziel bleibt so im Bereich. Ohne Schalter unverändert.
    func targets(on date: Date, calendar: Calendar = .current, rangeOn: Bool = Z2TargetRange.isOn()) -> DayMacros {
        var day: DayMacros = baseTargets(on: date, calendar: calendar, rangeOn: rangeOn)
        let rollover: Double = rangeOn ? 0 : Rollover.extra(on: date, plan: self, calendar: calendar)
        guard rollover > 0 else { return day }
        day.kcal = Rollover.applied(base: day.kcal, extra: rollover)
        day.carbs = max(day.carbs + (rollover / 4).rounded(), 0)
        return day
    }

    /// Tagesziele ohne Übertrag vom Vortag (Grundlage für den Übertrag selbst, damit er nie weiterzählt).
    func baseTargets(on date: Date, calendar: Calendar = .current, rangeOn: Bool = Z2TargetRange.isOn()) -> DayMacros {
        switch activeStyle(on: date, calendar: calendar) {
        case .guided:
            // Eigene Wochenverteilung (Summe der Woche bleibt gleich) plus Trainingstag-Zuschlag oben drauf.
            let extra: Double = rangeOn ? 0
                : trainingExtra(on: date, calendar: calendar) + budgetShift(on: date, calendar: calendar)
            let base: Double = kcalTarget
            let protein: Double = proteinTarget
            let carbs: Double = carbsTarget
            let fat: Double = fatTarget
            return DayMacros(kcal: base + extra, protein: protein, carbs: max(carbs + (extra / 4).rounded(), 0), fat: fat)
        case .cooperative:
            let day = dayTarget(weekday: calendar.component(.weekday, from: date))
            let base: Double = kcalTarget
            let extra: Double = rangeOn ? 0
                : trainingExtra(on: date, calendar: calendar) + budgetShift(on: date, calendar: calendar)
            return ProgramRules.macros(kcal: base + extra,
                                       proteinPerKg: day.proteinPerKg, carbShare: day.carbShare, weightKg: referenceWeightKg)
        case .manual:
            let day = dayTarget(weekday: calendar.component(.weekday, from: date))
            return ProgramRules.macros(kcal: day.kcal, proteinPerKg: day.proteinPerKg, carbShare: day.carbShare,
                                       weightKg: referenceWeightKg)
        }
    }

    func proteinTarget(on date: Date, calendar: Calendar = .current) -> Double { targets(on: date, calendar: calendar).protein }
    func carbsTarget(on date: Date, calendar: Calendar = .current) -> Double { targets(on: date, calendar: calendar).carbs }
    func fatTarget(on date: Date, calendar: Calendar = .current) -> Double { targets(on: date, calendar: calendar).fat }

    /// Gespeichertes Ziel eines Wochentags (1 = Sonntag … 7 = Samstag) oder der Vorschlag aus den geführten Zielen.
    func dayTarget(weekday: Int) -> DayTarget {
        let index = weekday - 1
        if let days = dayTargets, days.count == 7, days.indices.contains(index) { return days[index] }
        return defaultDayTarget(weekday: weekday)
    }

    /// Startwert eines Tages aus den geführten Zielen: kcal mit Trainingstag-Zuschlag, Eiweiß je kg und Verhältnis
    /// wie im Plan aus dem Fragebogen.
    func defaultDayTarget(weekday: Int) -> DayTarget {
        let training: Double = (trainingWeekdays ?? []).contains(weekday) ? max(trainingExtraKcal ?? 0, 0) : 0
        let base: Double = kcalTarget
        let protein: Double = proteinTarget
        let carbs: Double = carbsTarget
        let weight = referenceWeightKg
        let perKg = (ProgramRules.clampProtein(protein / weight) / ProgramRules.proteinStep).rounded() * ProgramRules.proteinStep
        let rest = base - protein * 4
        let share = rest > 0 ? min(max(carbs * 4 / rest, 0), 1) : 0.5
        let kcal = base + training
        return DayTarget(kcal: kcal, proteinPerKg: perKg, carbShare: (share * 100).rounded() / 100)
    }

    /// Stil wechseln. Beim ersten Wechsel weg von „Geführt“ starten die Tage bei den bisherigen Zielen.
    mutating func setStyle(_ new: ProgramStyle, now: Date = .now) {
        guard new != style else { return }
        if (dayTargets?.count ?? 0) != 7 {
            let days = (1...7).map { defaultDayTarget(weekday: $0) }
            dayTargets = days
            // Bewusst behaltenes Eiweiß gilt im Programm weiter, auch wenn das Raster der Regler aufrundet (N16).
            if style == .guided, let kept = proteinHealthKept, proteinTarget <= kept + 0.5 {
                proteinHealthKeptPerKg = days.map(\.proteinPerKg).max()
            }
            // Mit Trainingstagen sind die Tage schon verschieden: dann gleich „je Wochentag“.
            if sameTargetsEveryDay == nil { sameTargetsEveryDay = Set(days.map(\.kcal)).count <= 1 }
        }
        style = new
        programSince = now
    }

    /// Einen Tag ändern. Bei „gleiche Ziele jeden Tag“ gilt die Änderung für alle sieben Tage.
    /// Ein gesperrter Tag bleibt, wie er ist (auch beim Ändern aller Tage).
    mutating func updateDay(weekday: Int, _ change: (inout DayTarget) -> Void) {
        var days = (1...7).map { dayTarget(weekday: $0) }
        if usesSameTargetsEveryDay {
            for i in days.indices where !days[i].locked { change(&days[i]) }
        } else if days.indices.contains(weekday - 1), !days[weekday - 1].locked {
            change(&days[weekday - 1])
        }
        dayTargets = days
    }

    /// Sperre eines Tages an oder aus.
    mutating func setLocked(_ locked: Bool, weekday: Int) {
        var days = (1...7).map { dayTarget(weekday: $0) }
        guard days.indices.contains(weekday - 1) else { return }
        days[weekday - 1].locked = locked
        dayTargets = days
    }

    /// „Alle Tage zurücksetzen“: jeder nicht gesperrte Tag zurück auf die Ziele aus dem Plan.
    mutating func resetAllDays() {
        let days = (1...7).map { weekday -> DayTarget in
            let current = dayTarget(weekday: weekday)
            return current.locked ? current : defaultDayTarget(weekday: weekday)
        }
        dayTargets = days
    }

    /// Umschalten zwischen „gleiche Ziele jeden Tag“ und „je Wochentag“. Beim Wechsel auf gleiche Ziele bekommen
    /// alle Tage die Werte des gewählten Tages (`from`), die Sperren fallen weg.
    mutating func setSameTargetsEveryDay(_ same: Bool, from weekday: Int) {
        if same {
            var source = dayTarget(weekday: weekday)
            source.locked = false
            dayTargets = Array(repeating: source, count: 7)
        }
        sameTargetsEveryDay = same
    }
}
