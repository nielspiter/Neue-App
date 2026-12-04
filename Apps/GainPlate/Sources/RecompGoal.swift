import Foundation

// Paket Körperumbau (Entscheidung des Inhabers 4.12.2026): viertes sichtbares Ziel neben Aufbauen, Halten, Abnehmen.
//
// Körperumbau rechnet genau wie Halten: Phase `maintain`, Tempo 0 kg je Woche, Tagesziel beim Erhalt, kein verstecktes
// Minus, Wochen-Abgleich wie beim Halten. Gespeichert wird nur ein Merker am Plan (`GainPlan.goalFocus == "recomp"`),
// damit jede Rechnung und jede Schutzregel (P9, `EffectProtection`, `Protection`, `ProtectionGate`, `SafetyNotice`)
// Körperumbau von selbst wie Halten behandelt. Ältere Sicherungen ohne Merker lesen sich unverändert.
//
// Anders ist nur, was im Vordergrund steht: Eiweiß zuerst, Maße und Fotos im Fortschritt sichtbar. Keine Versprechen:
// nie „Fett verlieren“ oder „Muskeln aufbauen“, keine Erfolgs- oder Gesundheitsaussage.

extension GainPlan {
    /// Körperumbau gewählt (Merker am Plan, nur zusammen mit der Phase Halten wirksam).
    var isRecomp: Bool { isMaintaining && goalFocus == RecompGoal.raw }
}

enum RecompGoal {
    /// Gespeicherter Wert in `GainPlan.goalFocus` und Antwort im Fragebogen (`answers["goal"]`).
    static let raw = "recomp"

    /// Eiweiß je kg beim Körperumbau: die höhere Stufe, die GainPlate schon hat (Trainingserfahrung „mehr als zwei
    /// Jahre“, `TrainingExperience.experienced`). Keine neue Zahl; im Profil frei änderbar („Ziele anpassen“).
    static var proteinPerKg: Double { TrainingExperience.effect(.experienced, goal: .maintain).proteinPerKg }

    /// Wird Körperumbau als eigenes Ziel angezeigt? Nur beim Halten und ohne Schutzfall; im Schutzfall sieht und rechnet
    /// alles wie Halten (keine Betonung von Maßen oder Körper-Veränderungen).
    static func isActive(_ plan: GainPlan?) -> Bool {
        guard let plan, plan.isRecomp else { return false }
        return !Protection(plan: plan).isActive
    }

    /// Angeboten, wo Halten angeboten wird: aus Aufbauen oder Halten, nie in einem Schutzfall (gleiche Regel wie
    /// `Protection.allowsMaintainPhase`). Unabhängig von `LoseRules.released`: Körperumbau ist kein Abnehmen.
    static func offered(plan: GainPlan?) -> Bool {
        guard let plan else { return true }
        guard plan.currentPhase == .gain || plan.isMaintaining else { return false }
        return Protection.allowsMaintainPhase(plan: plan)
    }

    /// Eiweiß in g für ein Gewicht: höhere Stufe, nie weniger als vorher.
    static func protein(current: Double, weightKg: Double) -> Double {
        max(current, (max(weightKg, 1) * proteinPerKg).rounded())
    }

    /// Körperumbau beginnen. Aus Aufbauen genau wie `GoalModes.startMaintaining` (Tagesziel beim Erhalt), aus Halten
    /// ändert sich am Tagesziel nichts. Im geführten Programm ohne Schutzfall geht Eiweiß auf die höhere Stufe; die kcal
    /// bleiben, die Kohlenhydrate rechnen sich nach. Im Schutzfall unverändert (wie Halten).
    static func start(_ plan: GainPlan, maintenanceKcal: Double, now: Date = .now) -> GainPlan {
        guard offered(plan: plan) else { return plan }
        var p: GainPlan = plan.currentPhase == .gain
            ? GoalModes.startMaintaining(plan, maintenanceKcal: maintenanceKcal, now: now)
            : plan
        guard p.isMaintaining else { return plan }
        p.goalFocus = raw
        if p.style == .guided, GoalModes.adjustsKcal(p) {
            p.proteinTarget = protein(current: p.proteinTarget, weightKg: p.referenceWeightKg)
            p.carbsTarget = GoalModes.carbs(kcal: p.kcalTarget, plan: p)
        }
        return p
    }

    /// Zurück zu „Halten“ ohne Fokus. Ziele bleiben, wie sie sind (auch das Eiweiß: eigene Wahl im Profil).
    static func end(_ plan: GainPlan) -> GainPlan {
        guard plan.goalFocus != nil else { return plan }
        var p = plan
        p.goalFocus = nil
        return p
    }

    /// Phasen-Pille auf „Heute“: „Körperumbau · Woche 3“. `nil`, wenn Körperumbau nicht aktiv ist (dann gilt
    /// `Protection.phaseLabel` wie bisher, im Schutzfall neutral „Dein Plan“).
    static func phaseLabel(plan: GainPlan?, on date: Date, calendar: Calendar = .current) -> String? {
        guard let plan, isActive(plan), let week = plan.week(on: date, calendar: calendar) else { return nil }
        return T("recomp.phase", week)
    }

    /// Alle Texte des Pakets (für die Prüfung auf Versprechen in den Tests).
    static let textKeys: [String] = [
        "recomp.q.title", "recomp.q.sub", "recomp.line", "recomp.fact", "recomp.phase", "recomp.status",
        "recomp.status.locked", "recomp.badge", "recomp.now", "recomp.card.title", "recomp.card.d", "recomp.start",
        "recomp.switch", "recomp.end", "recomp.end.d", "recomp.protein", "recomp.history", "recomp.progress.title",
        "recomp.progress.open", "recomp.plan.subtitle"
    ]
}
