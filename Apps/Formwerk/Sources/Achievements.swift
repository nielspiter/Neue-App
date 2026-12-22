import Foundation
import SwiftData
import PhotoCore

/// Prüft nach jeder Änderung, ob neue Abzeichen verdient sind.
@MainActor
enum Achievements {
    static func evaluate(context: ModelContext, badges: BadgeStore, plan: BodyPlan?) {
        let checkIns = (try? context.fetch(FetchDescriptor<CheckIn>(sortBy: [SortDescriptor(\.date)]))) ?? []
        let workouts = (try? context.fetch(FetchDescriptor<Workout>())) ?? []

        badges.evaluate("first_checkin", when: !checkIns.isEmpty)
        badges.evaluate("compare_ready", when: checkIns.count >= 2)
        badges.evaluate("checkins_4", when: checkIns.count >= 4)
        badges.evaluate("workouts_10", when: workouts.count >= 10)
        badges.evaluate("workouts_50", when: workouts.count >= 50)
        if let plan {
            badges.evaluate("week_goal", when: workouts.inWeek(of: .now).count >= plan.trainingDays)
            let weeks = Calendar.current.dateComponents([.weekOfYear], from: plan.startDate, to: .now).weekOfYear ?? 0
            badges.evaluate("block_done", when: weeks >= BodyPlan.blockWeeks && checkIns.count >= 4)
        }
        let assessed = checkIns.compactMap(\.analysis)
        if assessed.count >= 2, let first = assessed.first, let last = assessed.last {
            let improved = CheckInMath.regionDeltas(from: first, to: last).contains { $0.after - $0.before >= 1 }
            badges.evaluate("focus_up", when: improved)
        }
    }
}
