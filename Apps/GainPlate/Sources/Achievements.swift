import Foundation
import SwiftData
import PhotoCore

/// Prüft nach jeder Änderung, ob neue Abzeichen verdient sind.
@MainActor
enum Achievements {
    static func evaluate(context: ModelContext, badges: BadgeStore, plan: GainPlan?) {
        // F5: Abzeichen ab Werk an, selbst abschaltbar, im Schutzfall überall aus (keine neuen, keine Feier);
        // gesammelte bleiben gespeichert.
        let stored: Bool = ProtectionDefaults.bool(ProtectionDefaults.badgesKey, default: ProtectionDefaults.badges)
        guard ProtectionGate.badgesOn(stored: stored, GateState.current(plan: plan)) else { return }
        let meals = (try? context.fetch(FetchDescriptor<Meal>())) ?? []
        let weights = (try? context.fetch(FetchDescriptor<WeightEntry>(sortBy: [SortDescriptor(\.date)]))) ?? []
        // GP-0117: in Stufe 2 dieselbe Zahl wie der Serien-Zähler auf „Heute“ (mit Überbrückung), sonst wie bisher.
        // GP-0115 (G-A6): beim Abnehmen und nach seinem Ende keine Serien-Abzeichen (0 vergibt keines).
        let streakDays = streaksAllowed(plan: plan)
            ? Z2Streak.badgeCount(dates: meals.map(\.date), stage2: Z2Streak.isStage2()) : 0
        let scanned = meals.contains { $0.confidence != "manual" }
        // Ein Schutz-Zustand für alle Flächen (G-31): im Schutzfall und in der Pause keine Abzeichen für Folgen und Ziele.
        let state = CareState.current(plan: plan)
        let gate = CareBadges(store: badges, state: state)

        gate.evaluate("first_scan", when: scanned)
        gate.evaluate("meals_10", when: meals.count >= 10)
        gate.evaluate("meals_50", when: meals.count >= 50)
        gate.evaluate("streak_3", when: streakDays >= 3)
        gate.evaluate("streak_7", when: streakDays >= 7)
        gate.evaluate("streak_30", when: streakDays >= 30)
        gate.evaluate("weight_logged", when: !weights.isEmpty)

        if let plan {
            let today = meals.on(.now).totals
            gate.evaluate("kcal_goal", when: today.kcal >= plan.kcalTarget(on: .now))
            gate.evaluate("protein_goal", when: today.protein >= plan.proteinTarget(on: .now))
            if weightBadgesAllowed(plan: plan), let latest = weights.last?.kg {
                gate.evaluate("gained_1", when: latest - plan.startWeight >= 1)
                gate.evaluate("goal_reached", when: latest >= plan.targetWeight)
            }
        }
    }
}

extension Achievements {
    /// GP-0115 (G-A1, G-A6): Gewichts-Abzeichen („1 kg zugenommen“, „Zielgewicht erreicht“) nur beim Aufbau und Halten.
    /// Beim Abnehmen und nach seinem Ende gibt es kein Abzeichen und keine Feier rund ums Gewicht; sonst wäre
    /// „Zielgewicht erreicht“ schon am ersten Tag erfüllt (Gewicht über dem Ziel).
    nonisolated static func weightBadgesAllowed(plan: GainPlan) -> Bool {
        plan.goal != .lose && !plan.isLosing
    }

    /// GP-0115 (G-A6: nie Grün, Serie oder Abzeichen für Tage unter dem Ziel): Serien-Zähler, Serien-Blatt und
    /// Serien-Abzeichen beim Abnehmen und nach seinem Ende aus, wie die Gewichts-Abzeichen. Ohne Plan unverändert.
    nonisolated static func streaksAllowed(plan: GainPlan?) -> Bool {
        guard let plan else { return true }
        return weightBadgesAllowed(plan: plan)
    }
}

/// Vergibt nur, was `CareRules.allowsBadge` im aktuellen Zustand erlaubt.
@MainActor
struct CareBadges {
    let store: BadgeStore
    let state: CareState

    func evaluate(_ id: String, when condition: Bool) {
        store.evaluate(id, when: condition && CareRules.allowsBadge(id, state: state))
    }
}
