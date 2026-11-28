import Foundation
import SwiftData
import PhotoCore

/// Prüft nach jeder Änderung, ob neue Abzeichen verdient sind.
@MainActor
enum Achievements {
    static func evaluate(context: ModelContext, badges: BadgeStore, budget: Double) {
        let meals = (try? context.fetch(FetchDescriptor<KetoMeal>())) ?? []
        let greenDays = KetoStats.greenDays(meals, budget: budget)
        let streak = KetoStats.greenStreak(meals, budget: budget)
        let saved = meals.reduce(0.0) { $0 + $1.carbsSaved }
        let week = KetoStats.days(meals, budget: budget, count: 7)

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
