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
        let photoChecks = checks.filter { $0.source == "photo" }
        badges.evaluate("one_fault", when: photoChecks.contains { $0.faultCount <= 1 })
        badges.evaluate("no_fault", when: photoChecks.contains { $0.faultCount == 0 })
        badges.evaluate("fault_fixed", when: !ProgressMath.fixedFaults(checks).isEmpty)
        badges.evaluate("drills_10", when: drills.count >= 10)
        let improved = Set(checks.map(\.exercise)).contains { exercise in
            (ProgressMath.stats(for: exercise, in: photoChecks)?.fewerThanStart ?? 0) >= 2
        }
        badges.evaluate("two_fewer", when: improved)
        badges.evaluate("all_green", when: checks.contains { $0.anglesTotal >= 2 && $0.anglesInside == $0.anglesTotal })
    }
}
