import Foundation

/// GP-0299 (Rückmeldung Niels 9.12., Teil 1, „Sollbereich“): Statt eines einzelnen Kalorienziels ein Bereich für die
/// Tageskalorien. Er entsteht aus dem Ziel (abnehmen, halten, zunehmen) und dem errechneten Tagesbedarf (Erhalt,
/// `GoalModes.maintenanceKcal`): untere und obere Grenze als Abstand zum Bedarf. Die App schlägt die Abstände vor, die
/// Person kann sie anpassen, höchstens −1.000 bis +1.000 kcal. Dazu die Lage des Tages (unter, im, über dem Bereich) und das
/// Minus bzw. Plus zum Bedarf.
///
/// Nur Rechenlogik, noch keine Ansicht (die zeichnet der Koordinator erst als Entwurf). Schutzregeln gehen vor:
/// - die untere Grenze geht nie unter die Kalorien-Untergrenze (`KcalFloor`);
/// - im Schutzfall (Alter, Essstörungs-Hilfe, niedriger BMI; `Protection`) gibt es keinen Abnehm-Bereich, dann gilt
///   der Halten-Bereich, und nichts geht unter den Bedarf;
/// - Abnehmen gibt es nur, wenn es freigegeben ist (`LoseRules.offered`), sonst ebenfalls Halten.
enum Z2TargetRange {
    enum Goal: String, CaseIterable {
        case lose, hold, gain
    }

    /// Abstand der Grenzen zum Tagesbedarf in kcal (negativ = darunter).
    struct Offsets: Equatable {
        var lower: Double
        var upper: Double
    }

    /// Zwei Sätze Vorschlagswerte (EINZIGE Stelle für diese Zahlen). Gewählt: `research` (Niels 9.12. abends).
    /// `owner`: Niels' Beispiele (halten ±300, abnehmen −800…−300, zunehmen +300…+800 kcal).
    /// `research`: Recherche Zweitmeinung (halten ±200, abnehmen −700…−400 kcal, zunehmen +5 %…+15 % des Bedarfs;
    /// Quellen in docs/auftraege/gainplate-sollbereich-zweitmeinung-recherche-2026-12-09.md auf cznay1).
    enum Preset: String, CaseIterable {
        case owner, research
    }

    /// Eine Regel je Ziel: Grenzen in kcal oder in Prozent des Bedarfs.
    struct Rule: Equatable {
        var lower: Double
        var upper: Double
        var percent: Bool = false
    }

    static let presets: [Preset: [Goal: Rule]] = [
        .owner: [
            .hold: Rule(lower: -300, upper: 300),
            .lose: Rule(lower: -800, upper: -300),
            .gain: Rule(lower: 300, upper: 800),
        ],
        .research: [
            .hold: Rule(lower: -200, upper: 200),
            .lose: Rule(lower: -700, upper: -400),
            .gain: Rule(lower: 5, upper: 15, percent: true),
        ],
    ]

    /// Hinweis nach oben ab (je Satz): Niels +800 kcal, Recherche +20 % des Bedarfs.
    static let upperWarnings: [Preset: (value: Double, percent: Bool)] = [
        .owner: (800, false),
        .research: (20, true),
    ]

    /// Schalter für den Satz. Ab Werk die Recherche-Werte (Entscheidung Niels 9.12.2026 abends: „mit den vorgeschlagenen
    /// Standardwerten einverstanden“); Niels' frühere Beispielzahlen bleiben als zweiter Satz.
    static let presetKey = "gp.rangePreset"

    static func preset(defaults: UserDefaults = .standard) -> Preset {
        Preset(rawValue: defaults.string(forKey: presetKey) ?? "") ?? .research
    }

    /// Prozent oder kcal in kcal umrechnen (Prozent auf 10 kcal gerundet).
    static func kcal(_ value: Double, percent: Bool, needKcal: Double) -> Double {
        percent ? (needKcal * value / 100 / 10).rounded() * 10 : value
    }

    /// Vorschlag in kcal für ein Ziel beim Bedarf.
    static func suggestion(for goal: Goal, needKcal: Double, preset: Preset = preset()) -> Offsets {
        guard let rule = presets[preset]?[goal] else { return Offsets(lower: 0, upper: 0) }
        return Offsets(lower: kcal(rule.lower, percent: rule.percent, needKcal: needKcal),
                       upper: kcal(rule.upper, percent: rule.percent, needKcal: needKcal))
    }

    /// Niels' Satz in kcal (für ältere Stellen und Tests; Werte kommen aus `presets`).
    static var suggestions: [Goal: Offsets] {
        var out: [Goal: Offsets] = [:]
        for goal in Goal.allCases { out[goal] = suggestion(for: goal, needKcal: 0, preset: .owner) }
        return out
    }

    /// Weiter als ±1.000 kcal zum Bedarf lässt sich keine Grenze schieben (Niels).
    static let maxOffset: Double = 1_000

    /// Eigene Abstände in die Grenzen bringen: je höchstens ±1.000, untere nie über der oberen.
    static func clamped(_ offsets: Offsets) -> Offsets {
        let lower: Double = min(max(offsets.lower, -maxOffset), maxOffset)
        let upper: Double = min(max(offsets.upper, -maxOffset), maxOffset)
        return Offsets(lower: min(lower, upper), upper: max(lower, upper))
    }

    /// Ziel aus dem Plan: Abnehmen und Definieren → abnehmen, Halten und Körperumbau → halten, sonst zunehmen.
    static func goal(of plan: GainPlan?) -> Goal {
        guard let plan else { return .gain }
        if RecompGoal.isActive(plan) { return .hold }
        switch plan.currentPhase {
        case .lose, .define: return .lose
        case .maintain: return .hold
        case .gain: return .gain
        }
    }

    /// Wirksames Ziel nach den Schutzregeln: Abnehmen nur freigegeben und nie im Schutzfall.
    static func effectiveGoal(_ goal: Goal, protection: Bool, loseOffered: Bool = LoseRules.offered) -> Goal {
        if goal == .lose, protection || !loseOffered { return .hold }
        return goal
    }

    struct Range: Equatable {
        var goal: Goal
        /// Errechneter Tagesbedarf (Erhalt).
        var need: Double
        var low: Double
        var high: Double
        /// Die Untergrenze hat die untere Grenze angehoben.
        var raisedByFloor: Bool
    }

    /// Bereich für einen Tag. `custom`: eigene Abstände (sonst der Vorschlag). `floorKcal`: Kalorien-Untergrenze.
    static func range(goal wanted: Goal, needKcal: Double, custom: Offsets? = nil, floorKcal: Double,
                      protection: Bool, loseOffered: Bool = LoseRules.offered,
                      preset: Preset = preset()) -> Range? {
        guard needKcal > 0, needKcal.isFinite else { return nil }
        let goal: Goal = effectiveGoal(wanted, protection: protection, loseOffered: loseOffered)
        // GP-0342: eigene Abstände nie weiter unter den Bedarf, als das Ziel erlaubt (Zunehmen 0, Halten −200).
        var offsets: Offsets = goalLimited(custom ?? suggestion(for: goal, needKcal: needKcal, preset: preset), goal: goal)
        if protection {
            // Im Schutzfall nichts unter dem Bedarf (kein Defizit als Ziel).
            offsets = Offsets(lower: max(offsets.lower, 0), upper: max(offsets.upper, 0))
        }
        let rawLow: Double = needKcal + offsets.lower
        let low: Double = max(rawLow, floorKcal)
        let high: Double = max(needKcal + offsets.upper, low)
        return Range(goal: goal, need: needKcal, low: (low / 10).rounded() * 10, high: (high / 10).rounded() * 10,
                     raisedByFloor: rawLow < floorKcal)
    }

    /// Bereich aus dem Plan: Bedarf und Untergrenze wie im Wochen-Abgleich (`GoalModes`, `KcalFloor`).
    static func range(plan: GainPlan?, currentKg: Double, expenditureMid: Double? = nil, custom: Offsets? = nil,
                      protection: Bool, loseOffered: Bool = LoseRules.offered) -> Range? {
        guard let plan else { return nil }
        let need: Double = GoalModes.maintenanceKcal(plan: plan, currentKg: currentKg, expenditureMid: expenditureMid)
        // GP-0301: kein Abnehm-Bereich unter BMI 18,5.
        let kg: Double = currentKg > 0 ? currentKg : plan.startWeight
        let wanted: Goal = effectiveGoal(goal(of: plan), protection: protection,
                                         bmi: GainPlan.bmi(weight: kg, heightCm: plan.heightCm), loseOffered: loseOffered)
        return range(goal: wanted, needKcal: need, custom: custom,
                     floorKcal: KcalFloor.kcal(plan: plan, currentKg: currentKg), protection: protection,
                     loseOffered: loseOffered)
    }

    enum Position: Equatable {
        case below, inside, above
    }

    /// Lage eines Tages zum Bereich (Grenzen gehören zum Bereich).
    static func position(eaten: Double, in range: Range) -> Position {
        if eaten < range.low { return .below }
        if eaten > range.high { return .above }
        return .inside
    }

    /// Minus bzw. Plus zum Tagesbedarf: positiv = Überschuss, negativ = Defizit.
    static func difference(eaten: Double, in range: Range) -> Double { eaten - range.need }

    // MARK: Eigene Abstände (nur auf dem iPhone, je Ziel)

    static func lowerKey(_ goal: Goal) -> String { "gp.range.\(goal.rawValue).lower" }
    static func upperKey(_ goal: Goal) -> String { "gp.range.\(goal.rawValue).upper" }

    /// Gespeicherte eigene Abstände; beim Laden auf die Grenze des Ziels begrenzt (GP-0342, auch für ältere Werte).
    static func customOffsets(for goal: Goal, defaults: UserDefaults = .standard) -> Offsets? {
        guard defaults.object(forKey: lowerKey(goal)) != nil, defaults.object(forKey: upperKey(goal)) != nil else { return nil }
        return goalLimited(Offsets(lower: defaults.double(forKey: lowerKey(goal)), upper: defaults.double(forKey: upperKey(goal))),
                           goal: goal)
    }

    static func saveCustom(_ offsets: Offsets?, for goal: Goal, defaults: UserDefaults = .standard) {
        guard let offsets else {
            defaults.removeObject(forKey: lowerKey(goal))
            defaults.removeObject(forKey: upperKey(goal))
            return
        }
        let value: Offsets = goalLimited(offsets, goal: goal)
        defaults.set(value.lower, forKey: lowerKey(goal))
        defaults.set(value.upper, forKey: upperKey(goal))
    }
}

// MARK: GP-0300 (Rückmeldung Niels 9.12., Teile 2 bis 4): Schalter, Hinweis-Grenzen, Monats-Stufen, Rest des Tages

extension Z2TargetRange {
    /// Schalter: Sollbereich statt der Prozentregel (95 %…115 %/105 %) auf „Heute“ und im Fortschritt. Ab Werk AUS, bis
    /// Niels die Grenzen bestätigt hat (Koordinator 9.12., Kollision a).
    static let switchKey = "gp.targetRangeOn"

    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        Z2Balance.isOn(defaults: defaults) && defaults.bool(forKey: switchKey)
    }

    /// Hinweis-Kasten auf dem Ziel-Bildschirm, wenn eine Grenze weiter vom Bedarf weg liegt als jeder Vorschlag (aus den
    /// Vorschlägen abgeleitet, keine eigene Zahl): unter −800 oder über +800 kcal. Einstellen bleibt erlaubt; die
    /// Untergrenze (`KcalFloor`) gilt trotzdem.
    static var warnBelow: Double { suggestions.values.map(\.lower).min() ?? -maxOffset }
    static var warnAbove: Double { suggestions.values.map(\.upper).max() ?? maxOffset }

    static func needsWarning(_ offsets: Offsets) -> Bool {
        offsets.lower < warnBelow || offsets.upper > warnAbove
    }

    /// Bereich für „Heute“ und Fortschritt aus dem Plan und der letzten Wiegung (Erhalt aus der Formel; dieselbe Quelle an
    /// beiden Stellen, damit die Zahlen übereinstimmen). Eigene Abstände je Ziel, falls gespeichert.
    static func current(plan: GainPlan?, latestKg: Double?, protection: Bool, defaults: UserDefaults = .standard) -> Range? {
        guard let plan else { return nil }
        let goal: Goal = effectiveGoal(goal(of: plan), protection: protection)
        return range(plan: plan, currentKg: latestKg ?? plan.startWeight, custom: customOffsets(for: goal, defaults: defaults),
                     protection: protection)
    }

    /// Was heute noch frei ist bis zur oberen Grenze (nie unter 0).
    static func roomLeft(eaten: Double, in range: Range) -> Double { max(range.high - eaten, 0) }

    /// Passt eine Mahlzeit noch in den Tag? Sie darf den Tag höchstens bis zur oberen Grenze bringen.
    static func fits(kcal: Double, eaten: Double, in range: Range) -> Bool {
        kcal > 0 && eaten + kcal <= range.high
    }

    // MARK: Monats-Stufen

    /// Acht Stufen der Zielerreichung (Niels, Teil 3): eng im Bereich dunkelgrün … weit außerhalb rot. Die Farbe allein
    /// reicht nicht; `direction` sagt zusätzlich darunter oder darüber.
    enum Level: Int, CaseIterable {
        case core, inside, near, neutral, yellow, orange, darkOrange, red
    }

    /// VORLÄUFIGE Stufen-Grenzen (noch nicht entschieden, einzige Stelle): Abstand außerhalb des Bereichs in kcal, ab dem
    /// die nächste Stufe gilt. Bis 100 hellgrün, bis 200 neutral, bis 400 gelb, bis 600 orange, bis 800 dunkelorange,
    /// darüber rot. „Eng im Bereich“ = mittlere Hälfte des Bereichs.
    static let levelSteps: [Double] = [100, 200, 400, 600, 800]
    static let coreShare: Double = 0.5

    static func level(eaten: Double, in range: Range) -> Level {
        if eaten >= range.low && eaten <= range.high {
            let mid: Double = (range.low + range.high) / 2
            let halfCore: Double = (range.high - range.low) * coreShare / 2
            return abs(eaten - mid) <= halfCore ? .core : .inside
        }
        let outside: Double = eaten < range.low ? range.low - eaten : eaten - range.high
        let ladder: [Level] = [.near, .neutral, .yellow, .orange, .darkOrange]
        for (index, step) in levelSteps.enumerated() where outside <= step { return ladder[index] }
        return .red
    }
}

// MARK: GP-0301 (Entscheidungen Niels 9.12. abends): harte Untergrenze, laufender Tag neutral, kein Abnehmen unter BMI 18,5

extension Z2TargetRange {
    /// Größter Abstand unter dem Bedarf, den die untere Grenze je haben darf (Platzhalter, bis die Recherche mit Quellen
    /// kommt; einzige Stelle). Dazu gelten immer `KcalFloor` und im Schutzfall: nichts unter dem Bedarf.
    static let maxDeficit: Double = 1_000

    /// GP-0342 (Koordination nach Vorgabe des Inhabers „man darf nicht zu wenig einstellen“): so weit darf die untere
    /// Grenze je Ziel höchstens unter dem Bedarf liegen. Zunehmen: nie unter dem Bedarf; Halten: höchstens 200 kcal
    /// darunter (wie der Vorschlag ±200); nur Abnehmen (wenn freigegeben) bis `maxDeficit`, dazu immer `KcalFloor`.
    static let holdMaxBelowNeed: Double = 200

    static func maxBelowNeed(_ goal: Goal) -> Double {
        switch goal {
        case .gain: return 0
        case .hold: return holdMaxBelowNeed
        case .lose: return maxDeficit
        }
    }

    /// Eigene Abstände mit der Grenze des Ziels (untere nie tiefer als erlaubt, obere nie unter der unteren).
    static func goalLimited(_ offsets: Offsets, goal: Goal) -> Offsets {
        let c: Offsets = clamped(offsets)
        let lower: Double = max(c.lower, -maxBelowNeed(goal))
        return Offsets(lower: lower, upper: max(c.upper, lower))
    }

    /// Harte untere Grenze für den Abstand zum Bedarf (Niels: zu wenig darf man nicht einstellen können). Der Griff stoppt
    /// hier; was darunter liegt, ist gesperrt. `goal`: das wirksame Ziel (GP-0342).
    static func hardLowerOffset(goal: Goal, needKcal: Double, floorKcal: Double, protection: Bool) -> Double {
        if protection { return 0 }
        return min(max(-maxBelowNeed(goal), floorKcal - needKcal), 0)
    }

    /// Eigene Abstände mit der harten Untergrenze (nach unten hart, nach oben nur ±1.000).
    static func limited(_ offsets: Offsets, hardLower: Double) -> Offsets {
        let c: Offsets = clamped(offsets)
        let lower: Double = max(c.lower, hardLower)
        return Offsets(lower: lower, upper: max(c.upper, lower))
    }

    /// Hinweis nur noch nach oben (zu viel); nach unten verhindert die harte Grenze zu wenig.
    static func needsUpperWarning(_ offsets: Offsets) -> Bool { offsets.upper > warnAbove }

    /// Hinweis nach oben nach dem gewählten Satz (Niels: über +800 kcal; Recherche: über +20 % des Bedarfs).
    static func needsUpperWarning(_ offsets: Offsets, needKcal: Double, preset: Preset = preset()) -> Bool {
        guard let warn = upperWarnings[preset] else { return needsUpperWarning(offsets) }
        return offsets.upper > kcal(warn.value, percent: warn.percent, needKcal: needKcal)
    }

    /// Kein Abnehm-Bereich unter BMI 18,5 (Zweitmeinung; zusätzlich zu Schutzfall und Freigabe).
    static let minBmiForLose: Double = 18.5

    static func effectiveGoal(_ goal: Goal, protection: Bool, bmi: Double?, loseOffered: Bool = LoseRules.offered) -> Goal {
        if goal == .lose, let bmi, bmi < minBmiForLose { return .hold }
        return effectiveGoal(goal, protection: protection, loseOffered: loseOffered)
    }

    // MARK: Laufender Tag (Vorschlag Zweitmeinung, noch nicht entschieden: hinter Schalter)

    /// Schalter: den laufenden Tag nicht werten, nur abgeschlossene Tage. Ab Werk an (vorbereitet, Koordinator).
    static let neutralTodayKey = "gp.rangeNeutralToday"

    static func neutralToday(defaults: UserDefaults = .standard) -> Bool {
        defaults.object(forKey: neutralTodayKey) == nil ? true : defaults.bool(forKey: neutralTodayKey)
    }

    /// Unter dem Bereich am laufenden Tag: noch so viel bis zur unteren bzw. oberen Grenze („noch x bis y kcal“).
    static func stillToGo(eaten: Double, in range: Range) -> (low: Double, high: Double)? {
        guard eaten < range.low else { return nil }
        return (range.low - eaten, range.high - eaten)
    }
}

// MARK: GP-0305 (Koordinator 9.12. abends): Hinweis nach unten vor der harten Grenze, Erinnerung bei 3 % Gewicht

extension Z2TargetRange {
    /// Hinweis nach unten (zusätzlicher Schutz VOR der harten Sperre): Untergrenze tiefer als −750 kcal zum Bedarf oder
    /// unter dem Grundumsatz (Recherche [5] [28]). Schalter ab Werk an.
    static let lowNoteKey = "gp.rangeLowNote"
    static let lowNoteBelow: Double = -750

    static func lowNoteOn(defaults: UserDefaults = .standard) -> Bool {
        defaults.object(forKey: lowNoteKey) == nil ? true : defaults.bool(forKey: lowNoteKey)
    }

    static func needsLowerNote(_ offsets: Offsets, needKcal: Double, bmrKcal: Double) -> Bool {
        offsets.lower < lowNoteBelow || (bmrKcal > 0 && needKcal + offsets.lower < bmrKcal)
    }

    /// Erinnerung an „Ziel neu berechnen“, wenn sich das Gewicht seit der letzten Rechnung um mehr als 3 % geändert hat
    /// (Schwelle angelehnt an die Recherche [23]). Schalter ab Werk aus (nicht entschieden).
    static let reminderKey = "gp.recalcReminder"
    static let reminderShare: Double = 0.03
    /// Gewicht bei der letzten Neu-Berechnung (sonst gilt das Startgewicht).
    static let referenceKgKey = "gp.recalcReferenceKg"

    static func reminderOn(defaults: UserDefaults = .standard) -> Bool {
        isOn(defaults: defaults) && defaults.bool(forKey: reminderKey)
    }

    static func referenceKg(plan: GainPlan?, defaults: UserDefaults = .standard) -> Double? {
        let stored: Double = defaults.double(forKey: referenceKgKey)
        if stored > 0 { return stored }
        return plan.map(\.startWeight).flatMap { $0 > 0 ? $0 : nil }
    }

    static func needsRecalculation(latestKg: Double?, referenceKg: Double?) -> Bool {
        guard let latestKg, let referenceKg, latestKg > 0, referenceKg > 0 else { return false }
        return abs(latestKg - referenceKg) / referenceKg > reminderShare
    }
}

// MARK: GP-0312 (Koordinator 9.12., Vorschlag b, an `gp.targetRangeOn`): Tagesziel aus dem Sollbereich

extension Z2TargetRange {
    /// Überschuss beim Zunehmen = Mitte des Vorschlags für „Zunehmen“ (Recherche: +5 % … +15 % → +10 % des Bedarfs),
    /// auf 10 kcal gerundet. Eine Stelle; die Zahlen kommen aus `presets`.
    static func planSurplus(needKcal: Double, preset: Preset = preset()) -> Double {
        let s: Offsets = suggestion(for: .gain, needKcal: needKcal, preset: preset)
        return ((s.lower + s.upper) / 2 / 10).rounded() * 10
    }

    /// Wochen-Abgleich mit Sollbereich: das neue Tagesziel bleibt im Bereich (nie unter der unteren, nie über der oberen
    /// Grenze). Die Schutz-Bremse (Gewicht fällt) darf weiter über den Bereich anheben.
    static func clampedTarget(_ target: Double, in range: Range, braking: Bool) -> Double {
        let lower: Double = max(target, range.low)
        return braking ? lower : min(lower, range.high)
    }

    /// Einmalige Angleichung beim ersten Sollbereich: liegt das Grundziel eines geführten Aufbau-Plans außerhalb des
    /// Bereichs, rückt es in dessen Mitte (Kohlenhydrate folgen). Manuell, gesperrt, Schutzfall: nichts. `nil` = nichts
    /// zu tun.
    static let syncedKey = "gp.rangeTargetSynced"

    static func synced(plan: GainPlan, range: Range, protection: Bool) -> GainPlan? {
        guard !protection, plan.style != .manual, !plan.isGoalLocked, plan.currentPhase == .gain else { return nil }
        guard plan.kcalTarget < range.low || plan.kcalTarget > range.high else { return nil }
        var next: GainPlan = plan
        next.kcalTarget = (((range.low + range.high) / 2) / 10).rounded() * 10
        next.carbsTarget = GoalModes.carbs(kcal: next.kcalTarget, plan: plan)
        return next
    }
}

// MARK: GP-0314: Schutz-Bremse über dem Bereich neutral zeigen

extension Z2TargetRange {
    /// Das Tagesziel liegt zum Schutz über dem Bereich (Bremse im Wochen-Abgleich), und der Tag liegt über dem Bereich,
    /// aber nicht über diesem Ziel: kein „über dem Sollbereich“ als Tadel.
    static func raisedForSafety(eaten: Double, target: Double?, in range: Range) -> Bool {
        guard let target, target > range.high else { return false }
        return eaten > range.high && eaten <= target
    }
}

// MARK: GP-0343 (Koordinator, Paket D): Wochen-Abgleich senkt nie unter den Bedarf, unabhängig vom Sollbereich-Schalter

extension Z2TargetRange {
    /// Tiefstes Tagesziel, auf das der Wochen-Abgleich ein Ziel senken darf: Zunehmen nie unter den Bedarf, Halten (auch
    /// Körperumbau) höchstens `holdMaxBelowNeed` darunter (dieselbe Grenze wie `maxBelowNeed`). Abnehmen und Definieren:
    /// `nil`, dort gelten ihre eigenen Regeln (`LoseRules`, `DefineRules`). Bedarf aus derselben Formel wie der Bereich.
    static func lowestWeeklyTarget(plan: GainPlan, currentKg: Double) -> Double? {
        let wanted: Goal = Self.goal(of: plan)
        guard wanted != .lose else { return nil }
        let need: Double = GoalModes.maintenanceKcal(plan: plan, currentKg: currentKg, expenditureMid: nil)
        return need - maxBelowNeed(wanted)
    }

    /// Ein gesenktes Ziel nie unter `lowestWeeklyTarget`; lag das Ziel schon darunter, senkt der Abgleich nicht weiter
    /// (er hebt deshalb aber auch nicht von selbst an). Anheben bleibt unverändert.
    static func weeklyLimited(_ target: Double, plan: GainPlan, currentKg: Double) -> Double {
        guard target < plan.kcalTarget, let lowest = lowestWeeklyTarget(plan: plan, currentKg: currentKg) else { return target }
        return max(target, min(plan.kcalTarget, lowest))
    }
}

