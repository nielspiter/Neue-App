import Foundation

/// GP-0134 (Inventar Nr. 43, Stufe 2): Seite „So rechnet GainPlate“: in kurzen Karten, nach welchen Regeln die Zahlen
/// entstehen. Jede Aussage steht so im Code (Grundumsatz `GainPlan.bmr` nach Mifflin-St Jeor, Faktor und Aufteilung in
/// `GainPlan.make`, Richtwerte `Z2MicroRings.reference` / `NutrientTargets`, BMI `GainPlan.bmi` und
/// `NewProgressSummary.bmiBand`). Keine neue Rechnung, keine Studien, die nicht schon in `NumberSources` stehen.
/// Die ausführliche Liste mit allen Quellen bleibt „Quellen und Methoden“ (`SourcesMethodsView`), die Seite verlinkt sie.
/// Schutzfall und zahlenarme Ansicht: ohne Zahlen zu Zielen und Richtwerten, ohne BMI.
enum Z2Science {
    enum Topic: String, CaseIterable, Identifiable {
        case energy, macros, micros, estimate, bmi
        var id: String { rawValue }
    }

    /// Nur neue Oberfläche und Stufe 2 (über `SurfaceStyle.isStage2`, nie den Schlüssel roh).
    static func isOn(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults, fallback: fallback)
    }

    /// Zahlen zu Zielen, Richtwerten und BMI nur ohne Schutzfall und nur, wo die App Ziel und Verlauf mit Zahlen zeigt.
    static func showsNumbers(_ gate: GateState) -> Bool {
        !gate.protection && ProtectionGate.showsNumbers(.planHeader, gate) && ProtectionGate.showsNumbers(.progressTrend, gate)
    }

    /// Karten in fester Reihenfolge; ohne Zahlen fällt der BMI weg.
    static func topics(showsNumbers: Bool) -> [Topic] {
        showsNumbers ? Topic.allCases : Topic.allCases.filter { $0 != .bmi }
    }

    static func titleKey(_ topic: Topic) -> String { "z2.science.\(topic.rawValue).title" }

    /// Text der Karte (Lesetext unter `ns.help3.`, höchstens 4 Sätze wie die Hilfe-Artikel); ohne Zahlen die vorsichtige Fassung (`.protected`), außer bei der Schätzung, die keine Zahlen nennt.
    static func textKey(_ topic: Topic, showsNumbers: Bool) -> String {
        showsNumbers || topic == .estimate ? "ns.help3.science.\(topic.rawValue)" : "ns.help3.science.\(topic.rawValue).protected"
    }

    static func symbol(_ topic: Topic) -> String {
        switch topic {
        case .energy: return "flame"
        case .macros: return "chart.pie"
        case .micros: return "leaf"
        case .estimate: return "camera"
        case .bmi: return "ruler"
        }
    }

    /// Kurzangabe der Quelle unter der Karte (in beiden Sprachen gleich, wie `NumberSources`); nur mit Zahlen.
    static func source(_ topic: Topic, showsNumbers: Bool) -> String? {
        guard showsNumbers else { return nil }
        switch topic {
        case .energy: return "Mifflin-St Jeor"
        case .macros: return NumberSources.protein + " · " + NumberSources.fat
        case .micros: return "DGE (D-A-CH)"
        case .estimate: return nil
        case .bmi: return "WHO"
        }
    }

    /// Alle Text-Schlüssel der Seite (Test: DE und EN vorhanden).
    static var textKeys: [String] {
        var keys: [String] = ["z2.science.title", "ns.help3.science.intro", "z2.science.limits.title", "ns.help3.science.limits",
                              "z2.science.sources", "z2.science.row", "z2.science.row.hint", "z2.science.source.a11y"]
        for topic in Topic.allCases {
            keys.append(titleKey(topic))
            keys.append(textKey(topic, showsNumbers: true))
            keys.append(textKey(topic, showsNumbers: false))
        }
        return Array(Set(keys)).sorted()
    }
}
