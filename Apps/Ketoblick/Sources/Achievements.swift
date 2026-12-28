import Foundation
import SwiftData
import PhotoCore

/// Prüft nach jeder Änderung, ob neue Abzeichen verdient sind.
@MainActor
enum Achievements {
    static func evaluate(context: ModelContext, badges: BadgeStore, planStore: PlanStore) {
        // Bei Essstörung und ohne Grenze gibt es keine Belohnungen.
        guard planStore.showsRewards else { return }
        let limits = planStore.limits
        let meals = (try? context.fetch(FetchDescriptor<KetoMeal>())) ?? []
        let greenDays = KetoStats.greenDays(meals, limits: limits)
        let streak = KetoStats.greenStreak(meals, limits: limits)
        let saved = meals.reduce(0.0) { $0 + $1.carbsSaved }
        let week = KetoStats.days(meals, limits: limits, count: 7)

        badges.evaluate("first_scan", when: meals.contains { $0.confidence != "manual" })
        badges.evaluate("first_swap", when: meals.contains { $0.swapsUsed > 0 })
        badges.evaluate("green_day", when: greenDays >= 1)
        badges.evaluate("green_3", when: streak >= 3)
        badges.evaluate("green_7", when: streak >= 7)
        badges.evaluate("green_30", when: greenDays >= 30)
        badges.evaluate("meals_25", when: meals.count >= 25)
        badges.evaluate("saved_100", when: saved >= 100)
        badges.evaluate("week_full", when: week.allSatisfy(\.hasMeals))
    }
}
