import SwiftUI
import SwiftData
import PhotoCore

/// Bilanz: wie gut die Wahl zum Ziel passt, Verlauf der letzten Wahlen, Meilensteine und Abzeichen.
struct RecordView: View {
    @Environment(\.theme) private var theme
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Visit.date, order: .reverse) private var visits: [Visit]
    let onScan: () -> Void

    private var picks: [Visit] { MenuInsights.chosen(visits) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    fitCard
                    HStack(spacing: 10) {
                        StatTile(value: "\(MenuInsights.places(visits).count)", label: T("record.places"), systemImage: "mappin.and.ellipse")
                        StatTile(value: "\(MenuInsights.goodChoices(visits))", label: T("record.good"), systemImage: "target")
                        StatTile(value: (MenuInsights.topPickShare(visits)).formatted(.percent.precision(.fractionLength(0))),
                                 label: T("record.top"), systemImage: "1.circle.fill")
                    }
                    SectionHeader(T("record.path"))
                    RoadmapView(steps: milestones)
                    SectionHeader(T("record.badges"), trailing: "\(badges.unlocked.count)/\(badges.all.count)")
                    Card { BadgeGrid(store: badges) }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.record"))
        }
    }

    // MARK: Passung

    private var fitCard: some View {
        Card(padding: 20) {
            HStack(alignment: .bottom, spacing: 18) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("record.fit")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                    if let average = MenuInsights.averageFit(visits) {
                        Text(MenuInsights.fitWord(average))
                            .font(.system(size: 36, weight: .bold, design: theme.fontDesign))
                            .foregroundStyle(theme.accent)
                            .minimumScaleFactor(0.6)
                            .lineLimit(1)
                        Text(T("record.fit.good", MenuInsights.goodChoices(visits), MenuInsights.ratedChoices(visits).count))
                            .font(theme.font(.subheadline, weight: .semibold))
                        let unsure = MenuInsights.uncertainChoices(visits)
                        if unsure > 0 {
                            Text(T("record.fit.uncertain", unsure)).font(theme.font(.footnote)).foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    } else {
                        Text("–").font(.system(size: 54, weight: .bold, design: theme.fontDesign)).foregroundStyle(.secondary)
                        Text(T("record.fit.empty")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    }
                }
                Spacer(minLength: 0)
                let rated = MenuInsights.ratedChoices(visits)
                if !rated.isEmpty { FitBars(values: rated.prefix(8).reversed().map(\.chosenFit)) }
            }
        }
    }

    // MARK: Meilensteine

    private var milestones: [RoadmapStep] {
        let goals: [(String, Bool)] = [
            ("first", !visits.isEmpty),
            ("pick", !picks.isEmpty),
            ("waiter", visits.contains { $0.usedWaiterCard }),
            ("places", MenuInsights.places(visits).count >= 3),
            ("good", MenuInsights.goodChoices(visits) >= 10)
        ]
        let current = goals.firstIndex { !$0.1 }
        return goals.enumerated().map { index, goal in
            let state: RoadmapStep.Status = goal.1 ? .done : index == current ? .current : .upcoming
            let canScan = state == .current && (goal.0 == "first" || goal.0 == "places" || goal.0 == "good")
            return RoadmapStep(
                id: goal.0,
                title: T("path.\(goal.0)"),
                detail: T("path.\(goal.0).d"),
                state: state,
                actionTitle: canScan ? T("scan.button") : nil,
                action: canScan ? onScan : nil
            )
        }
    }
}

/// Kleine Säulen: Passung der letzten Wahlen (älteste links).
struct FitBars: View {
    @Environment(\.theme) private var theme
    let values: [Int]

    var body: some View {
        HStack(alignment: .bottom, spacing: 5) {
            ForEach(Array(values.enumerated()), id: \.offset) { index, value in
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(value >= MenuInsights.goodFit ? AnyShapeStyle(theme.gradient) : AnyShapeStyle(Color.secondary.opacity(0.3)))
                    .frame(width: 12, height: max(8, CGFloat(value) * 0.8))
                    .opacity(index == values.count - 1 ? 1 : 0.85)
            }
        }
        .frame(height: 80, alignment: .bottom)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("record.bars.a11y", values.count))
    }
}
