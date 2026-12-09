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

    /// VORLÄUFIGE Vorschlagswerte (Koordinator 9.12., aus Niels' Beispielen; von Niels noch nicht bestätigt). Einzige
    /// Stelle für diese Zahlen: halten −300 bis +300, abnehmen −800 bis −300, zunehmen +300 bis +800 kcal.
    static let suggestions: [Goal: Offsets] = [
        .hold: Offsets(lower: -300, upper: 300),
        .lose: Offsets(lower: -800, upper: -300),
        .gain: Offsets(lower: 300, upper: 800),
    ]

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
                      protection: Bool, loseOffered: Bool = LoseRules.offered) -> Range? {
        guard needKcal > 0, needKcal.isFinite else { return nil }
        let goal: Goal = effectiveGoal(wanted, protection: protection, loseOffered: loseOffered)
        var offsets: Offsets = clamped(custom ?? suggestions[goal] ?? Offsets(lower: 0, upper: 0))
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
        return range(goal: goal(of: plan), needKcal: need, custom: custom,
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

    static func customOffsets(for goal: Goal, defaults: UserDefaults = .standard) -> Offsets? {
        guard defaults.object(forKey: lowerKey(goal)) != nil, defaults.object(forKey: upperKey(goal)) != nil else { return nil }
        return clamped(Offsets(lower: defaults.double(forKey: lowerKey(goal)), upper: defaults.double(forKey: upperKey(goal))))
    }

    static func saveCustom(_ offsets: Offsets?, for goal: Goal, defaults: UserDefaults = .standard) {
        guard let offsets else {
            defaults.removeObject(forKey: lowerKey(goal))
            defaults.removeObject(forKey: upperKey(goal))
            return
        }
        let value: Offsets = clamped(offsets)
        defaults.set(value.lower, forKey: lowerKey(goal))
        defaults.set(value.upper, forKey: upperKey(goal))
    }
}
