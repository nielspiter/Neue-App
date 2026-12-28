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
    /// Schalter: Sollbereich statt der Prozentregel (95 %…115 %/105 %) auf „Heute“ und im Fortschritt. Ohne gespeicherten
    /// Wert aus; seit GP-0358 setzt `seedFactoryOn` ihn beim ersten Start auf an (vorher: aus bis zu Niels' Bestätigung, 9.12.).
    static let switchKey = "gp.targetRangeOn"

    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        Z2Balance.isOn(defaults: defaults) && defaults.bool(forKey: switchKey)
    }

    /// GP-0358 (Annahme 14.12.2026, koordination/start/gainplate.md: „ab Werk an“, Empfehlung, solange Niels nichts anderes
    /// sagt): Beim Start der App wird der Sollbereich eingeschaltet, wenn noch nie jemand den Schalter gestellt hat. Eine
    /// eigene Wahl im Vorschau-Bereich bleibt. Nicht im Test-Wirt (Logik-Tests rechnen mit dem gespeicherten Wert).
    static func seedFactoryOn(defaults: UserDefaults = .standard,
                              testHost: Bool = ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil) {
        guard !testHost, defaults.object(forKey: switchKey) == nil else { return }
        defaults.set(true, forKey: switchKey)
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
    /// die nächste Stufe gilt. Bis 100 hellgrün, bis 200 neutral, danach Stufen bis 400, 600, 800 und darüber. Die Namen
    /// `yellow` … `red` sind nur Fall-Namen; die Farben stehen in `SurfaceStyle.levelColors` (ab Werk ruhige Pastelltöne,
    /// GP-0371). „Eng im Bereich“ = mittlere Hälfte des Bereichs.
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

// MARK: GP-0343 (Ablauf-Runde H2): eine Gewichtsquelle für den Bereich

extension Z2TargetRange {
    /// Zeitpunkt der letzten Neu-Berechnung (gehört zu `referenceKgKey`). Ältere Fassungen hatten kein Datum: dann zählt
    /// das Rechen-Gewicht nicht als Quelle für den Bereich (nur noch für die Erinnerung, wie bisher).
    static let referenceDateKey = "gp.recalcReferenceDate"

    /// Rechen-Gewicht der letzten Neu-Berechnung mit Datum; `nil` ohne Gewicht oder ohne Datum. Keine Wiegung.
    static func reference(defaults: UserDefaults = .standard) -> (kg: Double, date: Date)? {
        let kg: Double = defaults.double(forKey: referenceKgKey)
        let stamp: Double = defaults.double(forKey: referenceDateKey)
        guard kg > 0, stamp > 0 else { return nil }
        return (kg: kg, date: Date(timeIntervalSince1970: stamp))
    }

    /// Letzte Wiegung als Paar (für `effectiveKg`).
    static func weighing(_ entry: WeightEntry?) -> (kg: Double, date: Date)? {
        guard let entry, entry.kg > 0 else { return nil }
        return (kg: entry.kg, date: entry.date)
    }

    /// Gewicht für Bedarf und Bereich: das NEUERE von letzter Wiegung und Rechen-Gewicht („Ziel neu berechnen“), ohne
    /// beides das Startgewicht. So zeigen Heute, Profil, Mahlzeiten und Fortschritt nach dem Speichern dasselbe wie das
    /// Ergebnis, und eine spätere Wiegung gilt wieder.
    static func effectiveKg(latest: (kg: Double, date: Date)?, reference: (kg: Double, date: Date)?,
                            startKg: Double) -> Double {
        var weighing: (kg: Double, date: Date)? = nil
        if let latest, latest.kg > 0 { weighing = latest }
        var calculated: (kg: Double, date: Date)? = nil
        if let reference, reference.kg > 0 { calculated = reference }
        if let weighing, let calculated { return calculated.date > weighing.date ? calculated.kg : weighing.kg }
        if let weighing { return weighing.kg }
        if let calculated { return calculated.kg }
        return startKg
    }

    /// Bereich wie `current(plan:latestKg:)`, mit dem Gewicht aus `effectiveKg` (eine Quelle für alle Seiten).
    static func current(plan: GainPlan?, latest: (kg: Double, date: Date)?, protection: Bool,
                        defaults: UserDefaults = .standard) -> Range? {
        guard let plan else { return nil }
        let kg: Double = effectiveKg(latest: latest, reference: reference(for: plan, defaults: defaults), startKg: plan.startWeight)
        return current(plan: plan, latestKg: kg, protection: protection, defaults: defaults)
    }

    /// Gewicht für den Bereich zum Plan (für Seiten, die den Bedarf selbst rechnen).
    static func effectiveKg(plan: GainPlan?, latest: (kg: Double, date: Date)?, defaults: UserDefaults = .standard) -> Double {
        effectiveKg(latest: latest, reference: reference(for: plan, defaults: defaults), startKg: plan?.startWeight ?? 0)
    }

    /// Rechen-Gewicht nur für den Plan, zu dem es gehört: älter als der Starttag des Plans (neuer Fragebogen) zählt nicht.
    static func reference(for plan: GainPlan?, defaults: UserDefaults = .standard) -> (kg: Double, date: Date)? {
        guard let ref = reference(defaults: defaults) else { return nil }
        if let plan, ref.date < plan.startDate { return nil }
        return ref
    }

    /// Erinnerung an „Ziel neu berechnen“: nur mit einer Wiegung, die NEUER ist als die letzte Neu-Berechnung (sonst würde
    /// eine alte Wiegung gleich nach dem Speichern mit dem neuen Rechen-Gewicht verglichen).
    static func reminderDue(plan: GainPlan?, latest: (kg: Double, date: Date)?, defaults: UserDefaults = .standard) -> Bool {
        guard reminderOn(defaults: defaults), let latest,
              countsForReminder(latest: latest, reference: reference(for: plan, defaults: defaults)) else { return false }
        return needsRecalculation(latestKg: latest.kg, referenceKg: referenceKg(plan: plan, defaults: defaults))
    }

    /// Zählt diese Wiegung für die Erinnerung? Nur, wenn sie nach der letzten Neu-Berechnung liegt (ohne Datum: ja).
    static func countsForReminder(latest: (kg: Double, date: Date), reference: (kg: Double, date: Date)?) -> Bool {
        guard let reference else { return true }
        return latest.date > reference.date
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
        guard !protection, plan.style != .manual, !plan.isGoalLocked, plan.currentPhase == .gain else {
            return lifted(plan: plan, range: range, protection: protection)
        }
        // N8: Ein selbst gesetztes Kalorienziel rückt nie von selbst; zu niedrige Werte regelt `EffectProtection.handAdjusted`.
        guard !plan.own.contains(.kcal), plan.kcalTarget < range.low || plan.kcalTarget > range.high else { return nil }
        var next: GainPlan = plan
        next.kcalTarget = (((range.low + range.high) / 2) / 10).rounded() * 10
        next.carbsTarget = GoalModes.carbs(kcal: next.kcalTarget, plan: plan)
        // GP-0343 (H3): das Tempo folgt dem neuen Tagesziel (sonst passen kcal und „Ziel erreicht in …“ nicht zusammen).
        next.weeklyGainKg = pace(forKcal: next.kcalTarget, plan: plan)
        return next
    }

    /// GP-0371 (P16): Tagesziel unter dem Sollbereich (z. B. weil Untergrenze oder Bedarf mit dem Gewicht gestiegen sind):
    /// auf die untere Grenze anheben, beim Zunehmen und beim Halten. Nie senken; manuell, gesperrt, Schutzfall, Abnehmen
    /// und Definieren bleiben unberührt. `nil` = nichts zu tun.
    static func lifted(plan: GainPlan, range: Range, protection: Bool) -> GainPlan? {
        guard !protection, plan.style != .manual, !plan.isGoalLocked, !plan.own.contains(.kcal),
              plan.currentPhase == .gain || plan.currentPhase == .maintain, plan.kcalTarget < range.low else { return nil }
        var next: GainPlan = plan
        next.kcalTarget = range.low
        next.carbsTarget = GoalModes.carbs(kcal: next.kcalTarget, plan: plan)
        if plan.currentPhase == .gain {
            next.weeklyGainKg = pace(forKcal: next.kcalTarget, plan: plan)
        } else if let start = plan.maintainStartKcal {
            // Das Anheben ist keine Beobachtung des Wochen-Abgleichs: „Weiter zunehmen“ rechnet danach nicht mit ihm.
            next.maintainStartKcal = start + next.kcalTarget - plan.kcalTarget
        }
        return next
    }

    /// GP-0371 (P16): Tagesziel aus dem Fragebogen und aus „Ziel neu berechnen“ gegen denselben Bereich, den die App danach
    /// zeigt (Bedarf in den Programm-Grenzen, Untergrenze wie `KcalFloor`). Ohne Sollbereich gilt nur die Untergrenze.
    static func fittedStartTarget(_ kcal: Double, goal: Goal, maintenance: Double, bmr: Double, sex: GainPlan.Sex,
                                  protection: Bool, rangeOn: Bool) -> Double {
        let floor: Double = max((bmr * KcalFloor.standard.factor / 10).rounded() * 10, LoseRules.absoluteFloor(sex))
        guard rangeOn else { return max(kcal, floor) }
        let limits: ClosedRange<Double> = ProgramRules.kcalRange
        let need: Double = min(max((maintenance / 10).rounded() * 10, limits.lowerBound), limits.upperBound)
        guard let band = Self.range(goal: goal, needKcal: need, floorKcal: floor, protection: protection) else { return max(kcal, floor) }
        return min(max(kcal, band.low), band.high)
    }

    /// GP-0343 (H3): Meldung „Tagesziel an den Sollbereich angepasst“ steht an (bis „Verstanden“).
    static let syncNoteKey = "gp.rangeTargetSyncNote"

    /// Tempo, das zu einem anderen Tagesziel passt (Faustwert 7.700 kcal je kg, wie `GoalChange.kcalDelta`), im Raster des
    /// Tempo-Schiebers und in seinen Grenzen.
    static func pace(forKcal kcal: Double, plan: GainPlan) -> Double {
        let raw: Double = plan.weeklyGainKg + (kcal - plan.kcalTarget) * 7 / WeeklyCheck.kcalPerKg
        let stepped: Double = ((raw / GoalLimits.paceStep).rounded() * GoalLimits.paceStep * 100).rounded() / 100
        return GoalLimits.clamp(stepped, to: GoalLimits.paceRange(plan: plan))
    }

    /// GP-0343 (H3): Tempo-Schieber mit Sollbereich: nur Tempi, deren Tagesziel (dieselbe Rechnung wie
    /// `GoalChange.preview`) im Bereich bleibt. Ohne Bereich, ohne kcal-Folge (Schutzfall, manuell, Halten, Definieren,
    /// Abnehmen) der bisherige Bereich. Liegt kein Tempo im Bereich, bleibt nur das jetzige Tempo (keine Änderung).
    static func paceRange(plan: GainPlan, within range: Range?) -> ClosedRange<Double> {
        let base: ClosedRange<Double> = GoalLimits.paceRange(plan: plan)
        guard let range, plan.currentPhase == .gain, plan.style != .manual,
              Protection.goalChangeAdjustsKcal(plan: plan) else { return base }
        var allowed: [Double] = []
        var step: Double = base.lowerBound
        while step <= base.upperBound + 0.0001 {
            let pace: Double = (step * 100).rounded() / 100
            let kcal: Double = plan.kcalTarget + GoalChange.kcalDelta(fromPace: plan.weeklyGainKg, toPace: pace)
            if kcal >= range.low && kcal <= range.high { allowed.append(pace) }
            step += GoalLimits.paceStep
        }
        // Prüfbefund 10.12.: das jetzige Tempo bleibt immer wählbar (sonst würde der Schieber nach einer Schutz-Bremse
        // über dem Bereich das Ziel still zurück in den Bereich drücken und das Tempo ändern).
        let keep: Double = GoalLimits.clamp(plan.weeklyGainKg, to: base)
        guard let low = allowed.first, let high = allowed.last else { return keep...keep }
        return min(low, keep)...max(high, keep)
    }

    /// Lässt sich der Schieber bewegen (mehr als ein Tempo)?
    static func sliderMovable(_ limits: ClosedRange<Double>) -> Bool { limits.upperBound > limits.lowerBound }

    /// Bereich für den Schieber selbst: ohne Spannweite der bisherige Bereich (der Schieber ist dann gesperrt, der Wert
    /// steht über die Vorschau fest), damit nie ein Schieber ohne Spannweite entsteht.
    static func sliderRange(_ limits: ClosedRange<Double>, plan: GainPlan) -> ClosedRange<Double> {
        sliderMovable(limits) ? limits : GoalLimits.paceRange(plan: plan)
    }
}

// MARK: GP-0314: Schutz-Bremse über dem Bereich neutral zeigen

extension Z2TargetRange {
    /// Das Tagesziel liegt über dem Bereich, und der Tag liegt über dem Bereich, aber nicht über diesem Ziel: kein
    /// „über dem Sollbereich“ als Tadel (GP-0343: unabhängig vom Grund; der Grund steht in `raisedForSafety`).
    static func targetAbove(eaten: Double, target: Double?, in range: Range) -> Bool {
        guard let target, target > range.high else { return false }
        return eaten > range.high && eaten <= target
    }

    /// Wie `targetAbove`, aber nur, wenn das Ziel wirklich zum Schutz angehoben wurde (`braked`: der zuletzt übernommene
    /// Wochen-Abgleich hat mit der Bremse angehoben, `brakeRaised`). Sonst ist „zum Schutz“ falsch (GP-0343, H4).
    static func raisedForSafety(eaten: Double, target: Double?, in range: Range, braked: Bool) -> Bool {
        braked && targetAbove(eaten: eaten, target: target, in: range)
    }

    /// GP-0343 (H4): Tagesziel, das die Schutz-Bremse zuletzt gesetzt hat. Gilt nur, solange das Grundziel des Plans noch
    /// genau diesen Wert hat; jede andere Änderung (neu berechnen, Ziel und Tempo, eigene Ziele) macht den Merker ungültig,
    /// „Ziel neu berechnen“ löscht ihn zusätzlich.
    static let brakeTargetKey = "gp.rangeBrakeTarget"

    /// GP-0350: vorher halten die Tage vor heute ihr Tagesziel und ihre bisherige Bremse fest (`Z2DayTargets`), damit
    /// Setzen oder Löschen keine Wertung eines vergangenen Tages ändert.
    static func noteBrake(target: Double, defaults: UserDefaults = .standard) {
        Z2DayTargets.freezeStored(defaults: defaults)
        defaults.set(target, forKey: brakeTargetKey)
    }

    static func clearBrake(defaults: UserDefaults = .standard) {
        Z2DayTargets.freezeStored(defaults: defaults)
        defaults.removeObject(forKey: brakeTargetKey)
    }

    static func brakeRaised(plan: GainPlan?, defaults: UserDefaults = .standard) -> Bool {
        guard let plan else { return false }
        let stored: Double = defaults.double(forKey: brakeTargetKey)
        return stored > 0 && abs(stored - plan.kcalTarget) < 0.5
    }

    /// Merker nach einem übernommenen Wochen-Ergebnis: mit Bremse (Gewicht fällt) setzen, sonst löschen.
    static func noteWeeklyResult(braking: Bool, newTarget: Double, defaults: UserDefaults = .standard) {
        if braking { noteBrake(target: newTarget, defaults: defaults) } else { clearBrake(defaults: defaults) }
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

    /// GP-0347 (Paket-D-Wortlaut): Ein Senken (`proposed` unter dem bisherigen Ziel) entfiel durch `weeklyLimited` ganz.
    static func weeklyHeldAtLimit(proposed: Double, limited: Double, oldTarget: Double) -> Bool {
        proposed < oldTarget && limited >= oldTarget
    }
}

// MARK: GP-0344 (Bündel 3 „Daten vollständig“): gespeicherte Werte des Sollbereichs, Angleichung nie still

extension Z2TargetRange {
    /// Persönliche Werte des Sollbereichs und der Neu-Berechnung: Rechen-Gewicht mit Datum, Schutz-Bremse, „einmalige
    /// Angleichung erledigt“, Bereichs-Verlauf, Tagesziel je Tag (GP-0350, `Z2DayTargets`) und eigene Grenzen je Ziel. „Alle Daten löschen“ entfernt sie (sonst
    /// rechnet ein neuer Plan mit dem alten Gewicht), die Sicherung nimmt sie mit (`BackupSettings.extraKeys`).
    /// Nicht dabei: die einmalige Meldung `syncNoteKey` (gehört nicht auf ein anderes Gerät) und Vorschau-Schalter.
    static var userKeys: [String] {
        [referenceKgKey, referenceDateKey, brakeTargetKey, syncedKey, Z2RangeHistory.storageKey, Z2DayTargets.storageKey]
            + Goal.allCases.flatMap { [lowerKey($0), upperKey($0)] }
    }

    /// Ergebnis der einmaligen Angleichung (`synced`) für „Heute“.
    struct SyncStep {
        /// Neuer Plan, oder `nil`: Ziel liegt schon im Bereich (bzw. Schutzfall, manuell, gesperrt) – nichts ändern.
        var plan: GainPlan?
        /// Die Meldung „Tagesziel an den Sollbereich angepasst“ kommt genau dann, wenn sich das Tagesziel ändert.
        var showsNote: Bool { plan != nil }
    }

    /// Einmalige Angleichung, ausdrücklich: `nil` = jetzt nichts tun (schon erledigt, anderer Tag als heute, kein Plan).
    /// Sonst wird „erledigt“ gemerkt; ändert sie das Tagesziel, steht die Meldung an (nie still). Ein wiederhergestellter
    /// Plan bringt seinen Merker `syncedKey` aus der Sicherung mit und wird darum nicht erneut angeglichen; fehlt der Merker
    /// (ältere Sicherung), räumt das Einlesen auch den Merker des Geräts ab, die Angleichung läuft und die Meldung kommt.
    static func syncStep(plan: GainPlan?, range: Range, protection: Bool, alreadySynced: Bool, isToday: Bool) -> SyncStep? {
        guard isToday, let plan else { return nil }
        // GP-0371 (P16): Nach der einmaligen Angleichung nur noch anheben, wenn das Ziel unter den Bereich geraten ist.
        if alreadySynced { return lifted(plan: plan, range: range, protection: protection).map { SyncStep(plan: $0) } }
        return SyncStep(plan: synced(plan: plan, range: range, protection: protection))
    }
}

