import Foundation
import SwiftData
import PhotoCore

/// Prüft nach jeder Änderung, ob neue Abzeichen verdient sind.
@MainActor
enum Achievements {
    static func evaluate(context: ModelContext, badges: BadgeStore, targets: NutrientTargets) {
        let plates = (try? context.fetch(FetchDescriptor<Plate>())) ?? []
        let logs = (try? context.fetch(FetchDescriptor<SupplementLog>())) ?? []
        let shopping = (try? context.fetch(FetchDescriptor<ShoppingItem>())) ?? []
        let streak = Streaks.compute(dates: plates.map(\.date), now: AppClock.now)
        let week = WeekStatus.compute(entries: plates.entries, supplements: logs.taken, targets: targets)

        badges.evaluate("first_plate", when: !plates.isEmpty)
        badges.evaluate("plates_10", when: plates.count >= 10)
        badges.evaluate("plates_50", when: plates.count >= 50)
        badges.evaluate("streak_3", when: streak.current >= 3)
        badges.evaluate("streak_7", when: streak.current >= 7)
        badges.evaluate("b12_safe", when: week.coverage(for: .b12)?.light == .green && week.loggedDays >= 3)
        badges.evaluate("green_4", when: week.greenCount >= 4 && week.loggedDays >= 3)
        badges.evaluate("green_6", when: week.greenCount == 6 && week.loggedDays >= 3)
        badges.evaluate("swap_saved", when: shopping.contains { $0.source == "swap" })
        badges.evaluate("shop_5", when: shopping.filter(\.done).count >= 5)
    }
}
