import Foundation

/// GP-0066 (D236, Stufe 2 Inventar Nr. 30): Unter den Zielwerten auf „Dein Plan ist fertig“ steht eine kleine Karte
/// „Deine Angaben“. Sie zeigt nur, was der Plan schon gespeichert hat (Ziel, Startgewicht, Zielgewicht, Größe),
/// ohne neue Rechnung und ohne Wertung. Im Schutzfall gibt es keine Zeilen (keine Gewichts- und Zielzahlen), wie auf
/// der Plan-Ansicht im Schutzfall. Fehlt eine Angabe (0 oder nicht gesetzt), entfällt nur diese Zeile.
enum Z2PlanFacts {
    struct Row: Equatable {
        let labelKey: String
        let value: String
    }

    /// Nur Stufe 2 auf der neuen Oberfläche. Stufe 2 wie überall über `SurfaceStyle.current(defaults:)`, nie roh.
    static func isShown(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Schlüssel des Ziels; dieselben Wörter wie im Fragebogen.
    static func goalKey(_ goal: GainPlan.Goal, singleGain: Bool = Z2PreviewFlags.singleGain()) -> String {
        // GP-0341 (Vorschau): alle drei Aufbau-Wege heißen „Zunehmen“.
        if singleGain, goal.isGain { return "gp300.goal.gain" }
        switch goal {
        case .muscle: return "q.goal.muscle"
        case .gain: return "q.goal.gain"
        case .both: return "q.goal.both"
        case .maintain: return "all1.q.goal.maintain"
        case .lose: return "all1.q.goal.lose"
        }
    }

    /// Zeilen der Karte in fester Reihenfolge. Leer ohne Plan und im Schutzfall.
    static func rows(plan: GainPlan?) -> [Row] {
        guard let plan else { return [] }
        if Protection.showsSafetyNote(plan: plan) { return [] }
        var out: [Row] = [Row(labelKey: "s2.plan.facts.goal", value: T(goalKey(plan.goal)))]
        if plan.startWeight > 0 {
            out.append(Row(labelKey: "s2.plan.facts.start", value: Units.massText(plan.startWeight)))
        }
        if plan.targetWeight > 0 {
            out.append(Row(labelKey: "s2.plan.facts.target", value: Units.massText(plan.targetWeight)))
        }
        if plan.heightCm > 0 {
            out.append(Row(labelKey: "s2.plan.facts.height", value: Units.lengthText(plan.heightCm)))
        }
        return out
    }

    /// Alle Schlüssel dieser Karte (für Prüfungen).
    static let allKeys: [String] = ["s2.plan.facts.title", "s2.plan.facts.goal", "s2.plan.facts.start",
                                    "s2.plan.facts.target", "s2.plan.facts.height"]
}
