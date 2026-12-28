import Foundation
import SwiftData
import PhotoCore

/// Prüft nach jeder Änderung, ob neue Abzeichen verdient sind.
@MainActor
enum Achievements {
    /// Mindestens eine Zone beide Male im Bild und keine davon lichter geworden.
    nonisolated static func isSteady(from first: [HairZone: DensityLevel], to last: [HairZone: DensityLevel]) -> Bool {
        let shared = HairZone.allCases.filter { first[$0] != nil && last[$0] != nil }
        return !shared.isEmpty && shared.allSatisfy { zone in
            guard let old = first[zone], let new = last[zone] else { return false }
            return new >= old
        }
    }

    /// „Gleich geblieben“ sagt dasselbe wie das Urteil: mindestens sechs sichere Termine seit dem Startbild, nichts lichter
    /// und auch nichts offen, was noch lichter werden könnte. Weicht das Startbild ab, ist „gleich“ nicht belegt.
    nonisolated static func isSteady(_ checks: [HairCheck]) -> Bool {
        guard let last = checks.filter(\.isSure).max(by: { $0.date < $1.date }),
              let state = HairMath.state(of: last, in: checks), state.appointments >= 6,
              state.change.verdict == .unchanged || state.change.verdict == .denser,
              !state.tracks.values.contains(where: { $0.isPending || $0.isStartApart }),
              let start = HairMath.story(of: last, in: checks)?.startCheck else { return false }
        return isSteady(from: HairMath.heldLevels(of: start, in: checks), to: state.levels)
            && !state.tracks.values.contains { $0.trend == .down }
    }

    static func evaluate(context: ModelContext, badges: BadgeStore, plan: HairPlan?) {
        let checks = ((try? context.fetch(FetchDescriptor<HairCheck>(sortBy: [SortDescriptor(\.date)]))) ?? []).filter { !$0.isImported }
        let logs = (try? context.fetch(FetchDescriptor<CareLog>())) ?? []
        // Vergleich, Anzahl und „stabil“ nur aus Checks, die für den Verlauf zählen (Messlatte Nr. 37).
        let trend = checks.forTrend

        badges.evaluate("first_check", when: !checks.isEmpty)
        badges.evaluate("all_zones", when: checks.contains { ($0.analysis?.visibleZones.count ?? 0) >= 3 })
        badges.evaluate("compare_ready", when: trend.count >= 2)
        badges.evaluate("checks_4", when: trend.count >= 4)
        badges.evaluate("care_7", when: Streaks.compute(dates: logs.map { $0.localDay() }).current >= 7)
        badges.evaluate("care_50", when: logs.count >= 50)
        badges.evaluate("steady", when: isSteady(checks))
        if let plan {
            let weeks = HairMath.weeksBetween(plan.startDate, .now)
            badges.evaluate("half_year", when: weeks >= HairPlan.blockWeeks && trend.count >= 4)
        }
    }
}
