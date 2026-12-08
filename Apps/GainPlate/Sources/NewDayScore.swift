import Foundation

/// GP-0118: Tageswertung 1 bis 10 auf der Tagesübersicht (nur neue Oberfläche, Stufe 2). Reine Regel ohne Ansicht.
///
/// Regel: Je Wert (Kalorien, Eiweiß, Kohlenhydrate, Fett) zählt der Anteil am Tagesziel, höchstens 1. Beim Zunehmen
/// zählt ein Wert bis 115 % des Ziels voll (ein Plus gehört zum Ziel), bei Halten, Körperumbau, Definieren und Abnehmen
/// bis 105 %; darüber sinkt er langsam, nie unter die Hälfte. Gewichtet werden Kalorien 40 %, Eiweiß 30 %,
/// Kohlenhydrate und Fett je 15 %; ein Wert ohne Ziel fällt weg, die übrigen werden neu verteilt.
/// Wertung = 1 + 9 × gewichteter Anteil, gerundet. Keine Zahl ohne Plan (sonst wären es Ersatz-Ziele), ohne Einträge,
/// ohne Kalorien- oder Eiweißziel und ohne gegessene Kalorien. Im Schutzfall und in der zahlenarmen Ansicht nie.
enum NewDayScore {
    enum Part: String, CaseIterable {
        case kcal, protein, carbs, fat
    }

    static let weights: [Part: Double] = [.kcal: 0.40, .protein: 0.30, .carbs: 0.15, .fat: 0.15]
    /// Bis zu diesem Anteil des Ziels zählt ein Wert voll: Zunehmen.
    static let gainFullUntil: Double = 1.15
    /// Dasselbe bei einem Budget-Ziel (Halten, Körperumbau, Definieren, Abnehmen).
    static let budgetFullUntil: Double = 1.05
    /// Über der Grenze sinkt der Anteil um so viel je 100 % mehr, aber nie unter `overFloor`.
    static let overSlope: Double = 1.0
    static let overFloor: Double = 0.5
    static let lowest: Int = 1
    static let highest: Int = 10

    /// Eingaben, nur vorhandene Werte. Ein Ziel `nil` oder ≤ 0 heißt: kein Ziel für diesen Wert.
    struct Input: Equatable {
        var eaten: Nutrients
        var kcalTarget: Double?
        var proteinTarget: Double?
        var carbsTarget: Double?
        var fatTarget: Double?
        var mealCount: Int
        var isBudget: Bool
        var hasPlan: Bool
    }

    /// Anteil eines Werts (0…1). `nil`, wenn es kein Ziel gibt.
    static func share(eaten: Double, target: Double?, isBudget: Bool) -> Double? {
        guard let target, target > 0, target.isFinite, eaten.isFinite else { return nil }
        let ratio: Double = max(eaten, 0) / target
        if ratio <= 1 { return ratio }
        let fullUntil: Double = isBudget ? budgetFullUntil : gainFullUntil
        if ratio <= fullUntil { return 1 }
        return max(overFloor, 1 - (ratio - fullUntil) * overSlope)
    }

    /// Wertung 1 bis 10, oder `nil` bei zu wenig Daten (dann zeigt die Übersicht keine Zahl).
    static func score(_ input: Input) -> Int? {
        guard input.hasPlan, input.mealCount > 0, input.eaten.kcal > 0 else { return nil }
        // Kalorien und Eiweiß müssen ein Ziel haben; Kohlenhydrate und Fett dürfen fehlen.
        guard share(eaten: input.eaten.kcal, target: input.kcalTarget, isBudget: input.isBudget) != nil,
              share(eaten: input.eaten.protein, target: input.proteinTarget, isBudget: input.isBudget) != nil
        else { return nil }
        var sum: Double = 0
        var weightSum: Double = 0
        for part in Part.allCases {
            guard let value = share(eaten: eaten(part, input.eaten), target: target(part, input),
                                    isBudget: input.isBudget) else { continue }
            let weight: Double = weights[part] ?? 0
            sum += value * weight
            weightSum += weight
        }
        guard weightSum > 0 else { return nil }
        let mean: Double = sum / weightSum
        let raw: Int = Int((Double(lowest) + Double(highest - lowest) * mean).rounded())
        return min(max(raw, lowest), highest)
    }

    /// Aus der Tagesübersicht der neuen Oberfläche.
    static func score(summary: NewTodaySummary, hasPlan: Bool) -> Int? {
        score(Input(eaten: summary.eaten, kcalTarget: summary.targets.kcal, proteinTarget: summary.targets.protein,
                    carbsTarget: summary.targets.carbs, fatTarget: summary.targets.fat,
                    mealCount: summary.mealCount, isBudget: summary.isBudget, hasPlan: hasPlan))
    }

    /// Darf die Wertung erscheinen? Nur Stufe 2 der neuen Oberfläche und nur, wenn die Tageskarte volle Zahlen zeigt:
    /// nie im Schutzfall, nie zahlenarm, nicht bei wenig Appetit (sanfte Ansicht, kein Druck). Dort bleibt
    /// „erreicht/noch offen“ (D220).
    /// GP-0177 (GainPlate · Masterplan Nr. 1, E10): Tageswertung 1 bis 10 bleibt weg („später neu entscheiden“).
    /// Die Regel bleibt im Code und in den Tests, sichtbar wird sie nur, wenn ein späterer Masterplan das beschließt.
    static let enabled = false

    static func isShown(stage2: Bool, gate: GateState, enabled: Bool = NewDayScore.enabled) -> Bool {
        enabled && stage2 && !gate.protection && !gate.numberFree
            && ProtectionGate.display(.todayDayCard, gate) == .full
    }

    /// Stufe 2 der neuen Oberfläche nur über die gemeinsamen Abfragen, nie über den Schlüssel selbst.
    static func isStage2(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Vorlesetext, z. B. „Tageswertung 7 von 10“.
    static func spoken(_ score: Int) -> String { T("ns.day.score.a11y", score) }

    private static func eaten(_ part: Part, _ n: Nutrients) -> Double {
        switch part {
        case .kcal: return n.kcal
        case .protein: return n.protein
        case .carbs: return n.carbs
        case .fat: return n.fat
        }
    }

    private static func target(_ part: Part, _ input: Input) -> Double? {
        switch part {
        case .kcal: return input.kcalTarget
        case .protein: return input.proteinTarget
        case .carbs: return input.carbsTarget
        case .fat: return input.fatTarget
        }
    }
}
