import SwiftUI
import SwiftData
import PhotoCore

/// Etappen: Tage im Budget, zusammengezählt (1, 3, 7, 14, 30), ein Tipp zur aktuellen Phase und die Abzeichen.
struct JourneyView: View {
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \KetoMeal.date) private var meals: [KetoMeal]

    let onScan: () -> Void

    private var greenDays: Int { KetoStats.greenDays(meals, budget: planStore.budget) }
    private var streak: Int { KetoStats.greenStreak(meals, budget: planStore.budget) }
    private var daysSinceStart: Int {
        guard let start = planStore.plan?.startDate else { return 1 }
        let calendar = Calendar.current
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: start), to: calendar.startOfDay(for: .now)).day ?? 0
        return max(days, 0) + 1
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                summary
                RoadmapView(steps: steps)
                phaseTip
                VStack(alignment: .leading, spacing: 14) {
                    SectionTitle(T("journey.badges"))
                    Text(T("journey.badges.count", badges.unlocked.count, badges.all.count)).font(.body).foregroundStyle(Tone.mute)
                    BadgeGrid(store: badges)
                }
            }
            .padding(.horizontal, Metric.margin)
            .padding(.vertical, 12)
        }
        .background(Tone.ground.ignoresSafeArea())
        .navigationTitle(T("journey.road"))
        .navigationBarTitleDisplayMode(.large)
    }

    private var summary: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(greenDays == 1 ? T("journey.count.one") : T("journey.count", greenDays)).font(.title3.weight(.semibold))
            Text(streakText).foregroundStyle(Tone.mute)
            Text(T("journey.day", daysSinceStart)).foregroundStyle(Tone.mute)
        }
        .font(.body)
        .foregroundStyle(Tone.text)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var streakText: String {
        switch streak {
        case 0: return T("journey.streak.off")
        case 1: return T("journey.streak.one")
        default: return T("journey.streak.on", streak)
        }
    }

    private var steps: [RoadmapStep] {
        let current = Journey.currentIndex(greenDays: greenDays)
        return Journey.milestones.enumerated().map { index, goal in
            let state: RoadmapStep.Status
            if let current {
                state = index < current ? .done : index == current ? .current : .upcoming
            } else {
                state = .done
            }
            return RoadmapStep(
                id: "m\(goal)",
                title: T("journey.m\(goal)"),
                detail: detail(goal, state),
                state: state,
                actionTitle: state == .current ? T("scan.food") : nil,
                action: state == .current ? onScan : nil
            )
        }
    }

    private func detail(_ goal: Int, _ state: RoadmapStep.Status) -> String {
        switch state {
        case .done: return T("journey.reached")
        case .current:
            let left = goal - greenDays
            return left == 1 ? T("journey.left.one") : T("journey.left", left)
        case .upcoming: return T("journey.m\(goal).d")
        }
    }

    /// Tipp zur Phase, nach Tagen seit dem Start.
    private var phaseTip: some View {
        let key: String
        switch daysSinceStart {
        case ...3: key = "tip.start"
        case 4...10: key = "tip.adapt"
        case 11...30: key = "tip.routine"
        default: key = "tip.long"
        }
        return VStack(alignment: .leading, spacing: 6) {
            SectionTitle(T("\(key).title"))
            Text(T(key)).font(.body).foregroundStyle(Tone.text).fixedSize(horizontal: false, vertical: true)
        }
    }
}
