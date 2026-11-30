import Foundation
import SwiftData
import PhotoCore

/// Prüft nach jeder Änderung, ob neue Abzeichen verdient sind.
@MainActor
enum Achievements {
    static func evaluate(context: ModelContext, badges: BadgeStore, plan: GainPlan?) {
        let meals = (try? context.fetch(FetchDescriptor<Meal>())) ?? []
        let weights = (try? context.fetch(FetchDescriptor<WeightEntry>(sortBy: [SortDescriptor(\.date)]))) ?? []
        let streak = Streaks.compute(dates: meals.map(\.date))
        let scanned = meals.contains { $0.confidence != "manual" }

        badges.evaluate("first_scan", when: scanned)
        badges.evaluate("meals_10", when: meals.count >= 10)
        badges.evaluate("meals_50", when: meals.count >= 50)
        badges.evaluate("streak_3", when: streak.current >= 3)
        badges.evaluate("streak_7", when: streak.current >= 7)
        badges.evaluate("streak_30", when: streak.current >= 30)
        badges.evaluate("weight_logged", when: !weights.isEmpty)

        if let plan {
            let today = meals.on(.now).totals
            badges.evaluate("kcal_goal", when: today.kcal >= plan.kcalTarget(on: .now))
            badges.evaluate("protein_goal", when: today.protein >= plan.proteinTarget(on: .now))
            if let latest = weights.last?.kg {
                badges.evaluate("gained_1", when: latest - plan.startWeight >= 1)
                badges.evaluate("goal_reached", when: latest >= plan.targetWeight)
            }
        }
    }
}
