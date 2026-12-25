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
            badges.evaluate("block_done", when: weeks >= BodyPlan.blockWeeks && checkIns.filter { $0.date >= plan.startDate.addingTimeInterval(-3 * 86_400) }.count >= 4)
        }
        let assessed = checkIns.filter { $0.analysisData != nil }
        // Nur behaupten, was die Fotos hergeben: Beide müssen gleich aufgenommen sein.
        if assessed.count >= 2, let start = assessed.first, let end = assessed.last,
           CheckInMath.areComparable(start.outline, end.outline), let first = start.analysis, let last = end.analysis {
            let improved = CheckInMath.regionDeltas(from: first, to: last).contains { $0.after - $0.before >= 1 }
            badges.evaluate("focus_up", when: improved)
        }
    }
}
