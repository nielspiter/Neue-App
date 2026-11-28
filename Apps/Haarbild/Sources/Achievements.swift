import Foundation
import SwiftData
import PhotoCore

/// Prüft nach jeder Änderung, ob neue Abzeichen verdient sind.
@MainActor
enum Achievements {
    static func evaluate(context: ModelContext, badges: BadgeStore, plan: HairPlan?) {
        let checks = ((try? context.fetch(FetchDescriptor<HairCheck>(sortBy: [SortDescriptor(\.date)]))) ?? []).filter { !$0.isImported }
        let logs = (try? context.fetch(FetchDescriptor<CareLog>())) ?? []

        badges.evaluate("first_check", when: !checks.isEmpty)
        badges.evaluate("all_zones", when: checks.contains { ($0.analysis?.visibleZones.count ?? 0) >= 3 })
        badges.evaluate("compare_ready", when: checks.count >= 2)
        badges.evaluate("checks_4", when: checks.count >= 4)
        badges.evaluate("care_7", when: Streaks.compute(dates: logs.map(\.date)).current >= 7)
        badges.evaluate("care_50", when: logs.count >= 50)
        if checks.count >= 3, let first = checks.first, let last = checks.last {
            badges.evaluate("steady", when: last.densityIndex - first.densityIndex > -1)
        }
        if let plan {
            let weeks = Calendar.current.dateComponents([.weekOfYear], from: plan.startDate, to: .now).weekOfYear ?? 0
            badges.evaluate("half_year", when: weeks >= HairPlan.blockWeeks && checks.count >= 4)
        }
    }
}
