import Foundation

/// GP-0038 (D209, Stufe 2 Nr. 15): Auf „Dein Plan ist fertig“ steht ein kurzer Satz mit Tagesziel, Eiweiß und Richtung,
/// die Zahlen darunter bleiben. Reine Auswahl des Satzes ohne SwiftUI. Nur Anzeige aus vorhandenen Werten; der Ablauf
/// vor dem Angebot (Knopf, Reihenfolge) wird nicht berührt.
enum Z2PlanSentence {
    enum Kind: Equatable {
        case build, hold, recomp, lose
        /// Schutzfall: keine Richtung und kein Wort zum Gewicht; seit GP-0057 wird dann gar kein Satz gezeigt (`text`).
        case neutral
    }

    /// Satz nur in Stufe 2 und auf der neuen Oberfläche. Stufe 2 wie überall über `SurfaceStyle.current(defaults:)`
    /// (kennt den Ab-Werk-Wert der TestFlight-Fassung, D202), nie über `bool(forKey:)`.
    static func isShown(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.current(defaults: defaults) == SurfaceStyle.stage2
    }

    /// Art des Satzes. Schutzfall zuerst: dort nie eine Richtung. Ohne Plan: `nil`.
    static func kind(plan: GainPlan?) -> Kind? {
        guard let plan else { return nil }
        if Protection.showsSafetyNote(plan: plan) { return .neutral }
        if plan.isLosing { return .lose }
        switch NewSurfaceWording.goalKind(plan: plan) {
        case .build: return .build
        case .maintain: return .hold
        case .recomp: return .recomp
        }
    }

    static func key(plan: GainPlan?) -> String? {
        guard let kind = kind(plan: plan) else { return nil }
        switch kind {
        case .build: return "s2.plan.sentence.build"
        case .hold: return "s2.plan.sentence.hold"
        case .recomp: return "s2.plan.sentence.recomp"
        case .lose: return "s2.plan.sentence.lose"
        case .neutral: return "s2.plan.sentence.neutral"
        }
    }

    /// Alle Schlüssel (für die Prüfung der „ca.“-Zahl).
    static let allKeys: [String] = ["s2.plan.sentence.build", "s2.plan.sentence.hold", "s2.plan.sentence.recomp",
                                    "s2.plan.sentence.lose", "s2.plan.sentence.neutral"]

    /// Fertiger Satz; `nil` ohne Plan. GP-0057 (D227): im Schutzfall gar kein Satz, denn er wiederholte das Tagesziel
    /// (Zielwert) als Stufe-2-Neuerung; die Plan-Seite selbst bleibt wie in Stufe 1.
    static func text(plan: GainPlan?) -> String? {
        guard let plan, let key = key(plan: plan), kind(plan: plan) != .neutral else { return nil }
        return T(key, plan.kcalTarget.whole, plan.proteinTarget.whole)
    }
}
