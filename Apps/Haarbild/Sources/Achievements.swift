import Foundation
import SwiftData
import PhotoCore

/// Prüft nach jeder Änderung, ob neue Abzeichen verdient sind.
@MainActor
enum Achievements {
    static func evaluate(context: ModelContext, badges: BadgeStore, plan: HairPlan?) {
        let checks = ((try? context.fetch(FetchDescriptor<HairCheck>(sortBy: [SortDescriptor(\.date)]))) ?? []).filter { !$0.isImported }
        let logs = (try? context.fetch(FetchDescriptor<CareLog>())) ?? []
        // Vergleich, Anzahl und „stabil“ nur aus Checks, die für den Verlauf zählen (Messlatte Nr. 37).
        let trend = checks.forTrend

        badges.evaluate("first_check", when: !checks.isEmpty)
        badges.evaluate("all_zones", when: checks.contains { ($0.analysis?.visibleZones.count ?? 0) >= 3 })
        badges.evaluate("compare_ready", when: trend.count >= 2)
        badges.evaluate("checks_4", when: trend.count >= 4)
        badges.evaluate("care_7", when: Streaks.compute(dates: logs.map(\.date)).current >= 7)
        badges.evaluate("care_50", when: logs.count >= 50)
        if trend.count >= 3, let first = trend.first, let last = trend.last {
            badges.evaluate("steady", when: last.densityIndex - first.densityIndex > -1)
        }
        if let plan {
            let weeks = Calendar.current.dateComponents([.weekOfYear], from: plan.startDate, to: .now).weekOfYear ?? 0
            badges.evaluate("half_year", when: weeks >= HairPlan.blockWeeks && trend.count >= 4)
        }
    }
}
