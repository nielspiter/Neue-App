import Foundation
import SwiftData
import PhotoCore

/// Prüft nach jeder Änderung, ob neue Abzeichen verdient sind.
@MainActor
enum Achievements {
    static func evaluate(context: ModelContext, badges: BadgeStore) {
        let checks = (try? context.fetch(FetchDescriptor<TechniqueCheck>(sortBy: [SortDescriptor(\.date)]))) ?? []
        let drills = (try? context.fetch(FetchDescriptor<DrillLog>())) ?? []

        badges.evaluate("first_check", when: !checks.isEmpty)
        badges.evaluate("three_exercises", when: Set(checks.map(\.exercise)).count >= 3)
        badges.evaluate("score_80", when: checks.contains { $0.score >= 80 })
        badges.evaluate("score_90", when: checks.contains { $0.score >= 90 })
        badges.evaluate("fault_fixed", when: !ProgressMath.fixedFaults(checks).isEmpty)
        badges.evaluate("drills_10", when: drills.count >= 10)
        let improved = Set(checks.map(\.exercise)).contains { exercise in
            (ProgressMath.stats(for: exercise, in: checks)?.delta ?? 0) >= 15
        }
        badges.evaluate("plus_15", when: improved)
        badges.evaluate("all_green", when: checks.contains { $0.anglesTotal >= 2 && $0.anglesInside == $0.anglesTotal })
    }
}
