import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Fahrplan: Verlauf der Haardichte je Zone, Check-Termine über sechs Monate, Kennzahlen, Abzeichen.
struct PlanScreen: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \HairCheck.date) private var checks: [HairCheck]
    @Query(sort: \CareLog.date) private var logs: [CareLog]

    let onCheck: () -> Void

    private var plan: HairPlan? { planStore.plan }

    private struct Point: Identifiable {
        let id = UUID()
        let date: Date
        let zone: String
        let value: Double
    }

    private var points: [Point] {
        checks.flatMap { check in
            HairZone.allCases.compactMap { zone in
                check.density(zone).map { Point(date: check.date, zone: zone.title, value: $0) }
            }
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    chartCard
                    stats
                    if plan != nil {
                        SectionHeader(T("plan.road"), trailing: T("plan.road.months", HairPlan.blockWeeks / 4))
                        RoadmapView(steps: roadmapSteps)
                    }
                    SectionHeader(T("plan.badges"), trailing: "\(badges.unlocked.count)/\(badges.all.count)")
                    Card { BadgeGrid(store: badges) }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 110)
            }
            .screenBackground()
            .navigationTitle(T("tab.plan"))
        }
    }

    private var chartCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("plan.chart")).font(theme.heading(.headline))
                if checks.isEmpty {
                    EmptyStateView(systemImage: "chart.xyaxis.line", title: T("plan.empty.title"),
                                   message: T("plan.empty.body"), actionTitle: T("today.first.cta"), action: onCheck)
                } else {
                    Chart(points) { point in
                        LineMark(x: .value(T("plan.chart.date"), point.date), y: .value(T("plan.chart.density"), point.value))
                            .foregroundStyle(by: .value(T("plan.chart.zone"), point.zone))
                            .interpolationMethod(.monotone)
                        PointMark(x: .value(T("plan.chart.date"), point.date), y: .value(T("plan.chart.density"), point.value))
                            .foregroundStyle(by: .value(T("plan.chart.zone"), point.zone))
                    }
                    .chartForegroundStyleScale([
                        HairZone.hairline.title: theme.accent,
                        HairZone.top.title: theme.accentSecondary,
                        HairZone.crown.title: Color.gray
                    ])
                    .chartYScale(domain: 0...10)
                    .frame(height: 200)
                    Text(T("plan.chart.d")).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
    }

    private var stats: some View {
        let streak = Streaks.compute(dates: logs.map(\.date))
        let months = plan.map { max((Calendar.current.dateComponents([.month], from: $0.startDate, to: .now).month ?? 0), 0) } ?? 0
        return HStack(spacing: 10) {
            StatTile(value: "\(checks.count)", label: T("plan.stat.checks"), systemImage: "camera.aperture")
            StatTile(value: "\(streak.best)", label: T("plan.stat.streak"), systemImage: "flame.fill")
            StatTile(value: "\(months)", label: T("plan.stat.months"), systemImage: "calendar")
        }
    }

    /// Check-Termine als nummerierte Karten.
    private var roadmapSteps: [RoadmapStep] {
        guard let plan else { return [] }
        let dates = plan.checkDates
        var currentAssigned = false
        return dates.enumerated().map { index, date in
            // Ein Termin gilt als erledigt, wenn ein Check ab einer Woche vorher bis kurz vor dem nächsten Termin stattfand.
            let windowStart = Calendar.current.date(byAdding: .day, value: -7, to: date) ?? date
            let windowEnd = index + 1 < dates.count ? (Calendar.current.date(byAdding: .day, value: -7, to: dates[index + 1]) ?? date) : .distantFuture
            let done = checks.contains { $0.date >= windowStart && $0.date < windowEnd }
            let state: RoadmapStep.Status
            if done {
                state = .done
            } else if !currentAssigned {
                state = .current
                currentAssigned = true
            } else {
                state = .upcoming
            }
            let title: String
            if index == 0 {
                title = T("road.start")
            } else if index == dates.count - 1 {
                title = T("road.final")
            } else {
                title = T("road.week", index * plan.rhythmWeeks)
            }
            let detail: String
            switch state {
            case .done: detail = T("road.done")
            case .current: detail = date <= .now ? T("road.due") : T("road.on", date.formatted(.dateTime.weekday(.wide).day().month(.wide)))
            case .upcoming: detail = T("road.on", date.formatted(.dateTime.day().month(.wide)))
            }
            let canAct = state == .current && date <= (Calendar.current.date(byAdding: .day, value: 3, to: .now) ?? .now)
            return RoadmapStep(id: "h\(index)", title: title, detail: detail, state: state,
                               actionTitle: canAct ? T("today.due.cta") : nil, action: canAct ? onCheck : nil)
        }
    }
}
