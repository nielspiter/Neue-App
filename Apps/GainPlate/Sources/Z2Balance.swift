import Foundation

/// GP-0291 (Soll-Video 9.12.2026, Paket 3): „Heute“ als Kalorien-Bilanz. Oben steht nicht mehr ein Ring, sondern die
/// Bilanz des Tages: Soll, zugeführt (mit Eiweiß, Kohlenhydraten, Fett), verbraucht (Schritte, Bewegung, verbrannt) und
/// der Abstand zum Soll in Farbe und Wort. Drei Formen hinter einem Test-Schalter, Standard A:
/// - A „Alles auf einen Blick“: eine Karte mit drei Spalten und einer Abstand-Leiste.
/// - B „Zwei Seiten“: Seite 1 zugeführt, Seite 2 verbraucht (wischen).
/// - C „Waage“: eine Leiste Zufuhr gegen Soll mit Markierung, Verbrauch daneben.
/// Wasser, Ballaststoffe, Zucker und Natrium stehen in der Bilanz nicht (Schalter `hidesExtras`, ab Werk an); die Werte
/// selbst bleiben gespeichert und in der Tagesübersicht.
///
/// Regel aus dem Masterplan (E10, `Z2Activity.addsToGoal = false`): Verbrauchtes wird angezeigt, aber nicht aufs Soll
/// gerechnet. Der Abstand ist darum immer Soll minus zugeführt. Im Schutzfall und bei „wenige Zahlen“ gibt es keine
/// Bilanz (dort bleibt die ruhige Karte ohne Zahlen).
enum Z2Balance {
    enum Variant: String, CaseIterable {
        /// a „Alles auf einen Blick“, b „Zwei Seiten“, c „Waage“, d „Ein Tagesbalken“ (GP-0328, Platz 2 der Auswahl),
        /// e „Zonen um den Tagesbedarf“ (GP-0330, Platz 3), f „Bilanz als Rechenzeile“ (GP-0331, Platz 4).
        case a, b, c, d, e, f
    }

    /// Test-Schalter (Einstellungen für Tests und Bildschirmfotos, z. B. `-gp.balanceVariant b`).
    static let variantKey = "gp.balanceVariant"
    /// Schalter: Wasser, Ballaststoffe, Zucker und Natrium auf „Heute“ ausblenden (ab Werk an).
    static let hidesExtrasKey = "gp.balanceHidesExtras"

    /// Neue Oberfläche mit Stufe 2 (nie den Schlüssel roh lesen, Test D237).
    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Gewählte Form; ohne oder mit unbekanntem Wert A.
    static func variant(defaults: UserDefaults = .standard) -> Variant {
        defaults.string(forKey: variantKey).flatMap(Variant.init(rawValue:)) ?? .a
    }

    static func hidesExtras(defaults: UserDefaults = .standard) -> Bool {
        defaults.object(forKey: hidesExtrasKey) == nil ? true : defaults.bool(forKey: hidesExtrasKey)
    }

    /// Lage zum Soll. „Im Ziel“ nach denselben Grenzen wie bisher: ab 95 % des Solls erreicht (`NewDayStatus`), darüber
    /// bis 115 % beim Zunehmen und bis 105 % bei einem Budget-Ziel (`NewDayScore`).
    enum State: Equatable {
        case under, inTarget, over

        var symbol: String {
            switch self {
            case .under: return "arrow.down.right"
            case .inTarget: return "checkmark"
            case .over: return "arrow.up.right"
            }
        }
    }

    static func state(eaten: Double, goal: Double, isBudget: Bool) -> State {
        guard goal > 0 else { return .under }
        let share: Double = eaten / goal
        let upper: Double = isBudget ? NewDayScore.budgetFullUntil : NewDayScore.gainFullUntil
        if share < NewDayStatus.reachedShare { return .under }
        if share > upper { return .over }
        return .inTarget
    }

    /// Eine Bewegung des Tages für die Liste „Verbraucht“.
    struct Activity: Equatable {
        var title: String
        var symbol: String
        var minutes: Int
        var kcal: Int?
    }

    /// Alle Werte der Bilanz, ohne SwiftUI, damit ohne Bildschirm testbar.
    struct Values: Equatable {
        var goal: Double
        var eaten: Double
        var protein: Double
        var carbs: Double
        var fat: Double
        var proteinGoal: Double?
        var carbsGoal: Double?
        var fatGoal: Double?
        /// Verbrannt laut Apple Health (aktive Energie); sonst die Summe der eingetragenen Bewegung; nil = nichts bekannt.
        var burned: Double?
        var steps: Int?
        var activities: [Activity]
        var isBudget: Bool
        var hasEstimates: Bool

        /// Soll minus zugeführt; positiv = noch offen, negativ = über dem Soll.
        var delta: Double { goal - eaten }
        var state: State { Z2Balance.state(eaten: eaten, goal: goal, isBudget: isBudget) }
        /// Anteil für Leisten, 0…1.5 (über dem Soll sichtbar, aber begrenzt).
        var share: Double { goal > 0 ? min(max(eaten / goal, 0), 1.5) : 0 }
    }

    /// `healthBurned`: aktive Energie aus Apple Health für den Tag (enthält dort erfasste Trainings schon). Ohne sie zählt
    /// die Summe der eingetragenen Bewegung, damit nichts doppelt zählt.
    static func values(summary: NewTodaySummary, exercises: [ExerciseEntry], healthBurned: Double?, steps: Double?,
                       showsKcal: Bool) -> Values {
        let activities: [Activity] = exercises.map { entry in
            Activity(title: entry.kindValue.title, symbol: entry.kindValue.symbol,
                     minutes: Int(entry.minutes.rounded()),
                     kcal: showsKcal && entry.kcal > 0 ? Int(entry.kcal.rounded()) : nil)
        }
        let exerciseKcal: Double = exercises.reduce(0) { $0 + max($1.kcal, 0) }
        let burned: Double?
        if !showsKcal {
            burned = nil
        } else if let health = healthBurned, health.isFinite, health > 0 {
            burned = health
        } else {
            burned = exerciseKcal > 0 ? exerciseKcal : nil
        }
        // GP-0350: dieselbe Rundung wie die Zählung (`Z2OneCount.shownKcal`).
        let eaten: Double = Z2OneCount.shownKcal(summary.eaten.kcal, hasEstimates: summary.hasEstimates)
        return Values(goal: summary.targets.kcal, eaten: eaten,
                      protein: summary.eaten.protein, carbs: summary.eaten.carbs, fat: summary.eaten.fat,
                      proteinGoal: summary.targetAmount(.protein), carbsGoal: summary.targetAmount(.carbs),
                      fatGoal: summary.targetAmount(.fat),
                      burned: burned, steps: steps.flatMap { $0.isFinite && $0 > 0 ? Int($0.rounded()) : nil },
                      activities: activities, isBudget: summary.isBudget, hasEstimates: summary.hasEstimates)
    }

    /// GP-0330: Zone „im Ziel“ in kcal nach derselben Regel wie `state` (95 % bis 115 % bzw. 105 % des Solls).
    static func targetZone(_ values: Values) -> (low: Double, high: Double)? {
        guard values.goal > 0 else { return nil }
        let upper: Double = values.isBudget ? NewDayScore.budgetFullUntil : NewDayScore.gainFullUntil
        return (values.goal * NewDayStatus.reachedShare, values.goal * upper)
    }

    /// GP-0330: noch bis in die Zone (von/bis); nil, wenn schon drin oder darüber.
    static func toZone(_ values: Values) -> (low: Double, high: Double)? {
        guard let zone = targetZone(values), values.eaten < zone.low else { return nil }
        return (zone.low - values.eaten, zone.high - values.eaten)
    }

    /// GP-0328: kcal-Anteile der drei Nährwerte am Tagesziel (4/4/9 kcal je g), zusammen höchstens 1.
    static func macroShares(_ values: Values) -> [(SurfaceMacro, Double)] {
        guard values.goal > 0 else { return [] }
        let raw: [(SurfaceMacro, Double)] = [(.protein, values.protein * 4), (.carbs, values.carbs * 4), (.fat, values.fat * 9)]
        var left: Double = 1
        return raw.map { macro, kcal in
            let share: Double = min(max(kcal / values.goal, 0), left)
            left -= share
            return (macro, share)
        }
    }

    /// Energie als Zahl in der gewählten Einheit (kcal oder kJ, `Z2Units`). GP-0348: schon umgerechnet; in Sätzen darum
    /// nur über `Z2Units.sentence`, nie über `T()` (Regel an `Z2Units.energyNumber`).
    static func energy(_ kcal: Double) -> String { Z2Units.energyNumber(kcal) }

    /// Satz unter der Bilanz, immer mit Wort (nicht nur Farbe). „kcal“ folgt der gewählten Einheit.
    static func deltaText(_ values: Values) -> String {
        let amount: String = energy(abs(values.delta))
        // GP-0348: `amount` ist schon in der gewählten Einheit, darum `Z2Units.sentence` statt `T()`.
        switch values.state {
        case .inTarget: return Z2Units.sentence("gp291.delta.in")
        case .under:
            return Z2Units.sentence(values.hasEstimates ? "gp291.delta.under.ca" : "gp291.delta.under", amount)
        case .over:
            return Z2Units.sentence(values.hasEstimates ? "gp291.delta.over.ca" : "gp291.delta.over", amount)
        }
    }

    /// Vorlesetext der ganzen Bilanz.
    /// GP-0351: `includesMacros` false, wenn die Nährwerte im eigenen Feld 2 stehen (sonst würden sie zweimal vorgelesen).
    static func accessibilityText(_ values: Values, includesMacros: Bool = true) -> String {
        var parts: [String] = [
            // GP-0348: Zahlen aus `energy` sind schon umgerechnet, darum `Z2Units.sentence` statt `T()`.
            Z2Units.sentence("gp291.ax.goal", energy(values.goal)),
            // GP-0313: „ca.“ auch beim Vorlesen, wenn Schätzungen dabei sind.
            Z2Units.sentence("gp291.ax.eaten",
                             values.hasEstimates ? T("gp291.approx", energy(values.eaten)) : energy(values.eaten))
        ]
        // GP-0313: Nährwerte werden mit vorgelesen (sie stehen sichtbar in jeder Fassung der Karte).
        let macros: [(key: String, eaten: Double, goal: Double?)] = [
            ("gp291.macro.protein", values.protein, values.proteinGoal),
            ("gp291.macro.carbs", values.carbs, values.carbsGoal),
            ("gp291.macro.fat", values.fat, values.fatGoal),
        ]
        for macro in macros where includesMacros {
            let amount: String = macro.goal.map { T("gp291.gramsOf", Int(macro.eaten.rounded()), Int($0.rounded())) }
                ?? T("gp291.grams", Int(macro.eaten.rounded()))
            parts.append(T(macro.key) + " " + amount)
        }
        if let burned = values.burned { parts.append(Z2Units.sentence("gp291.ax.burned", energy(burned))) }
        if let steps = values.steps { parts.append(T("gp291.ax.steps", steps)) }
        for activity in values.activities {
            parts.append(T("gp313.ax.activity", activity.title, activity.minutes))
        }
        parts.append(deltaText(values))
        return Z2Units.relabel(parts.joined(separator: ", "))
    }
}

/// GP-0298 (Rückmeldung Niels 9.12., Teil 1): neuer Kopf auf „Heute“ (Wortmarke mit Kalender-Symbol, darunter zuerst die
/// Wochenleiste). Gleiche Bedingung wie die Bilanz: neue Oberfläche mit Stufe 2.
enum Z2TodayHead {
    static func isOn(defaults: UserDefaults = .standard) -> Bool { Z2Balance.isOn(defaults: defaults) }
}
