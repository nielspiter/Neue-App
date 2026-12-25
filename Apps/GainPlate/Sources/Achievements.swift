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
        // GP-0349: Schutztage merken (neue Oberfläche, Stufe 2), damit sie später in keiner Zählung auftauchen.
        Z2OneCount.noteProtectionDay(protection: GateState.current(plan: plan).protection)
        guard ProtectionGate.badgesOn(stored: stored, GateState.current(plan: plan)) else { return }
        let meals = (try? context.fetch(FetchDescriptor<Meal>())) ?? []
        let weights = (try? context.fetch(FetchDescriptor<WeightEntry>(sortBy: [SortDescriptor(\.date)]))) ?? []
        // GP-0117: in Stufe 2 dieselbe Zahl wie der Serien-Zähler auf „Heute“ (mit Überbrückung), sonst wie bisher.
        let streakDays = Z2Streak.badgeCount(dates: meals.map(\.date), stage2: Z2Streak.isStage2())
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
            gate.evaluate("kcal_goal", when: kcalGoalMet(plan: plan, meals: meals, weights: weights,
                                                         todayKcal: today.kcal))
            gate.evaluate("protein_goal", when: today.protein >= plan.proteinTarget(on: .now))
            if let latest = weights.last?.kg {
                gate.evaluate("gained_1", when: latest - plan.startWeight >= 1)
                gate.evaluate("goal_reached", when: latest >= plan.targetWeight)
            }
        }
    }
}

extension Achievements {
    /// Abzeichen „Tagesziel“: in der neuen Oberfläche mit Stufe 2 (GP-0349) nach derselben Zählung wie Fortschritt und
    /// Wochenbericht: mindestens ein gewerteter Tag der letzten sieben im Sollbereich (Schalter an) bzw. im Tagesziel
    /// (Schalter aus); der laufende Tag zählt erst, wenn er vorbei ist, unvollständige Tage und Schutztage nie. Nur für
    /// neue Vergaben; schon verdiente Abzeichen bleiben. Stufe 1 und alte Oberfläche wie bisher (ab 100 % heute).
    static func kcalGoalMet(plan: GainPlan, meals: [Meal], weights: [WeightEntry], todayKcal: Double,
                            defaults: UserDefaults = .standard, now: Date = .now) -> Bool {
        guard let mode = Z2OneCount.mode(defaults: defaults) else { return todayKcal >= plan.kcalTarget(on: now) }
        let range: Z2TargetRange.Range? = mode == .range
            ? Z2TargetRange.current(plan: plan, latest: Z2TargetRange.weighing(weights.max(by: { $0.date < $1.date })),
                                    protection: GateState.current(plan: plan, defaults: defaults, now: now).protection,
                                    defaults: defaults)
            : nil
        // GP-0350: jeder vergangene Tag gegen sein damaliges Tagesziel (`Z2DayTargets`).
        let week: [NewProgressSummary.DayBar] = Z2OneCount.bars(for: Z2OneCount.lastSevenDays(today: now), meals: meals,
                                                                plan: plan,
                                                                dayTargets: Z2DayTargets.load(defaults: defaults),
                                                                rangeOn: Z2TargetRange.isOn(defaults: defaults), today: now)
        let count = Z2OneCount.count(week, mode: mode, range: range, history: Z2RangeHistory.load(defaults: defaults),
                                     excluded: Z2OneCount.excludedDays(defaults: defaults),
                                     isBudget: Z2OneCount.isBudget(plan),
                                     neutralToday: Z2TargetRange.neutralToday(defaults: defaults), today: now)
        return (count?.inside ?? 0) > 0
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
