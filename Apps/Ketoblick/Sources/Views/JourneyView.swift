import SwiftUI
import SwiftData
import PhotoCore

/// Dein Weg: grüne Tage als Etappen (1, 3, 7, 14, 30), Tipp zur aktuellen Phase, Abzeichen.
struct JourneyView: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \KetoMeal.date) private var meals: [KetoMeal]

    let onScan: () -> Void

    private var budget: Double { planStore.budget }
    private var greenDays: Int { KetoStats.greenDays(meals, budget: budget) }
    private var streak: Int { KetoStats.greenStreak(meals, budget: budget) }
    private var daysSinceStart: Int {
        guard let start = planStore.plan?.startDate else { return 0 }
        return max(Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: start),
                                                   to: Calendar.current.startOfDay(for: .now)).day ?? 0, 0) + 1
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    hero
                    SectionHeader(T("journey.road"), trailing: T("journey.greenCount", greenDays))
                    RoadmapView(steps: steps)
                    phaseTip
                    SectionHeader(T("journey.badges"), trailing: "\(badges.unlocked.count)/\(badges.all.count)")
                    Card { BadgeGrid(store: badges) }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.journey"))
        }
    }

    private var hero: some View {
        Card(padding: 20) {
            HStack(spacing: 18) {
                ZStack {
                    ProgressRing(progress: Double(min(streak, 7)) / 7, lineWidth: 12, color: CarbLight.green.color)
                    VStack(spacing: 0) {
                        Text("\(streak)").font(.system(size: 38, weight: .heavy, design: theme.fontDesign)).monospacedDigit()
                        Image(systemName: "flame.fill").foregroundStyle(theme.accentSecondary)
                    }
                }
                .frame(width: 110, height: 110)
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("journey.streak")).font(theme.heading(.headline))
                    Text(streak > 0 ? T("journey.streak.on", streak) : T("journey.streak.off"))
                        .font(theme.font(.subheadline))
                        .foregroundStyle(.secondary)
                    Text(T("journey.day", daysSinceStart)).font(.caption.weight(.semibold)).foregroundStyle(theme.accent)
                }
                Spacer(minLength: 0)
            }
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
                detail: state == .done ? T("journey.reached")
                    : state == .current ? T("journey.toGo", goal - greenDays) : T("journey.m\(goal).d"),
                state: state,
                actionTitle: state == .current ? T("today.scan") : nil,
                action: state == .current ? onScan : nil
            )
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
        return Card {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "lightbulb.fill")
                    .foregroundStyle(theme.onAccent)
                    .frame(width: 36, height: 36)
                    .background(theme.gradient, in: Circle())
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("\(key).title")).font(theme.heading(.subheadline))
                    Text(T(key)).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}
