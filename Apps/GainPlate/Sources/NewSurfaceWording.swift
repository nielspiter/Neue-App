import Foundation

/// Paket P8 des Neuaufbaus: Texte der neuen Oberfläche für alle drei Ziele (Aufbauen, Halten, Körperumbau).
/// Reine Auswahl von Schlüsseln und Regeln ohne SwiftUI, damit ohne Bildschirm testbar. Die alte Oberfläche bleibt
/// unverändert: ohne `NewSurface.isOn` liefert `key(_:)` immer den alten Schlüssel.
enum NewSurfaceWording {
    /// Die drei Ziele der neuen Oberfläche.
    enum GoalKind: Equatable {
        case build, maintain, recomp
    }

    /// Ziel des Plans. Ohne Plan: Aufbauen (wie überall in der App der Ausgangswert).
    static func goalKind(plan: GainPlan?) -> GoalKind {
        guard let plan else { return .build }
        if plan.isRecomp { return .recomp }
        return plan.currentPhase == .gain && plan.goal.isGain ? .build : .maintain
    }

    /// Auffüll-Ideen (Shake, „noch bis zum Ziel“, Aufbau-Phase, „Tipp für mehr“, „Teller aufwerten“): nur beim Aufbauen.
    /// Beim Halten und beim Körperumbau schiebt die neue Oberfläche nie zum Mehr-Essen. Ohne Plan keine Ideen.
    static func showsFillUpIdeas(plan: GainPlan?) -> Bool {
        guard plan != nil else { return false }
        return goalKind(plan: plan) == .build
    }

    /// Mehr-Essen-Hinweise (Tipp, Teller aufwerten) im Foto-Ergebnis: die bisherige Regel, auf der neuen Oberfläche
    /// zusätzlich nur beim Aufbauen.
    static func allowsEatMoreNudges(plan: GainPlan?, newSurface: Bool) -> Bool {
        guard Protection.allowsEatMoreNudges(plan: plan) else { return false }
        return !newSurface || showsFillUpIdeas(plan: plan)
    }

    /// Zielgewicht und Tempo („Ziel und Tempo“) gibt es auf der neuen Oberfläche nur beim Aufbauen; beim Halten und
    /// beim Körperumbau bleibt das Gewicht etwa gleich (Prüfliste P16: keine Zunehm-Reste). Alte Oberfläche: wie bisher.
    static func showsGoalAndPace(plan: GainPlan?, newSurface: Bool = NewSurface.isOn) -> Bool {
        !newSurface || goalKind(plan: plan) == .build
    }

    /// Phasen-Etikett („Aufbau · Woche 1“) gehört nur zum Aufbauen.
    static func showsBuildPhaseLabel(plan: GainPlan?) -> Bool { showsFillUpIdeas(plan: plan) }

    // MARK: Schlüssel

    /// Schlüssel, für die es auf der neuen Oberfläche eine eigene Fassung `<Schlüssel>.ns` gibt.
    static let switched: [String] = ["one.hint", "one.hint.small", "one.text.hint", "one.text.hint.small", "one.today.note"]

    static func key(_ base: String, on: Bool = NewSurface.isOn) -> String {
        on && switched.contains(base) ? base + ".ns" : base
    }

    /// Zeile „gegessen“ auf Heute: bei Schätzungen mit dem einen „ca.“ des Bildschirms (nur neue Oberfläche).
    static func eatenKey(estimate: Bool) -> String { estimate ? "nt8.eaten.est" : "nt3.eaten" }

    /// Beschriftung unter der großen Zahl: Aufbauen „noch offen“, sonst „übrig“.
    static func leftKey(plan: GainPlan?, budget: Bool) -> String {
        if budget || goalKind(plan: plan) != .build { return "nt3.left.budget" }
        return "nt8.left.build"
    }

    /// Quelle des Tagesziels im Plan: Überschuss nur beim Aufbauen.
    static func planSourceKey(plan: GainPlan?) -> String {
        goalKind(plan: plan) == .build ? "plan.source" : "nt8.plan.source.hold"
    }

    // MARK: Schlüssel je Bildschirm (für die Prüfung der „ca.“-Zahl)

    /// Heute, ungünstigster Fall: Schätzungen am Tag.
    static let todayKeys: [String] = ["nt3.goal", "nt8.eaten.est", "nt3.left.budget", "nt8.left.build", "dash.likely",
                                      "dash.reached", "all1.dash.likelyFull", "all1.dash.full", "one.today.note.ns",
                                      "nt3.tile.of", "nt3.tile.only", "nt3.row.kcal", "nt3.list.title", "nt3.empty"]
    /// Blatt „Eintragen“.
    static let entrySheetKeys: [String] = ["np45.sheet.title"] + NewEntryChoice.allCases.flatMap { [$0.titleKey, $0.detailKey] }
    /// Ergebnis eines Fotos: die große Zahl mit „ca.“ (`one.kcal`), Kacheln ohne „ca.“, Hinweiszeile (eine der vier).
    static let resultKeys: [String] = ["one.kcal", "one.hint.ns", "nt3.tile.only"]
    static let resultHintKeys: [String] = ["one.hint.ns", "one.hint.small.ns", "one.text.hint.ns", "one.text.hint.small.ns"]
    /// Plan nach dem Fragebogen (Untertitel und Quelle je nach Ziel, hier alle).
    static let planRevealKeys: [String] = ["plan.title", "all1.plan.subtitle.hold", "plan.subtitle", "plan.daily",
                                           "plan.source", "nt8.plan.source.hold", "recomp.line", "recomp.plan.subtitle"]

    /// Wörter, die eine Unsicherheit ausdrücken und je Bildschirm höchstens einmal vorkommen sollen.
    static func approxCount(_ text: String) -> Int {
        let lower: String = text.lowercased()
        var count = 0
        for marker in ["ca.", "approx.", "circa"] {
            count += lower.components(separatedBy: marker).count - 1
        }
        return count
    }
}
