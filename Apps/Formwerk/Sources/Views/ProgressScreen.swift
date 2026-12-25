import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Fortschritt: Verlauf (Körperfett-Spanne, Stufen je Muskelgruppe, Gewicht), 12-Wochen-Fahrplan, Kennzahlen, Abzeichen.
struct ProgressScreen: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \CheckIn.date) private var checkIns: [CheckIn]
    @Query(sort: \Workout.date) private var workouts: [Workout]

    let onCheckIn: () -> Void

    enum Metric: String, CaseIterable, Identifiable {
        case bodyFat, form, weight
        var id: String { rawValue }
    }

    @State private var metric: Metric = .form

    private var plan: BodyPlan? { planStore.plan }
    private var metrics: [Metric] {
        Metric.allCases.filter { $0 != .bodyFat || plan?.hideBodyFat != true }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    chartCard
                    stats
                    if plan != nil {
                        SectionHeader(T("progress.roadmap"), trailing: T("progress.roadmap.weeks", BodyPlan.blockWeeks))
                        RoadmapView(steps: roadmapSteps)
                    }
                    SectionHeader(T("progress.badges"), trailing: "\(badges.unlocked.count)/\(badges.all.count)")
                    Card { BadgeGrid(store: badges) }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 100)
            }
            .screenBackground()
            .navigationTitle(T("tab.progress"))
            .onAppear {
                if plan?.hideBodyFat != true, checkIns.contains(where: { $0.bfHigh > 0 }) { metric = .bodyFat }
            }
        }
    }

    private func title(_ metric: Metric) -> String {
        switch metric {
        case .bodyFat: return T("progress.metric.bf")
        case .form: return T("progress.metric.form")
        case .weight: return T("progress.metric.weight")
        }
    }

    private var chartCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Picker(T("progress.metric"), selection: $metric) {
                    ForEach(metrics) { Text(title($0)).tag($0) }
                }
                .pickerStyle(.segmented)

                if checkIns.isEmpty {
                    EmptyStateView(systemImage: "chart.xyaxis.line", title: T("progress.empty.title"),
                                   message: T("progress.empty.body"), actionTitle: T("home.first.cta"), action: onCheckIn)
                } else {
                    chart.frame(height: 200)
                    Text(caption).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
    }

    @ViewBuilder
    private var chart: some View {
        switch metric {
        case .bodyFat:
            Chart {
                ForEach(checkIns.filter { $0.bfHigh > 0 }) { checkIn in
                    AreaMark(x: .value("Datum", checkIn.date), yStart: .value("von", checkIn.bfLow), yEnd: .value("bis", checkIn.bfHigh))
                        .foregroundStyle(theme.accent.opacity(0.18))
                        .interpolationMethod(.catmullRom)
                    LineMark(x: .value("Datum", checkIn.date), y: .value("%", checkIn.bodyFat.mid))
                        .foregroundStyle(theme.accent)
                        .interpolationMethod(.catmullRom)
                    PointMark(x: .value("Datum", checkIn.date), y: .value("%", checkIn.bodyFat.mid))
                        .foregroundStyle(theme.accent)
                }
            }
            .chartYScale(domain: .automatic(includesZero: false))
        case .form:
            // Stufen je Muskelgruppe über die Zeit, in Worten statt als Note.
            Chart {
                ForEach(levelPoints, id: \.id) { point in
                    LineMark(x: .value("Datum", point.date), y: .value("Stufe", point.level))
                        .foregroundStyle(by: .value("Bereich", point.region))
                        .interpolationMethod(.stepCenter)
                    PointMark(x: .value("Datum", point.date), y: .value("Stufe", point.level))
                        .foregroundStyle(by: .value("Bereich", point.region))
                }
            }
            .chartYScale(domain: 0.6...3.4)
            .chartYAxis {
                AxisMarks(values: [1, 2, 3]) { value in
                    AxisGridLine()
                    AxisValueLabel {
                        Text(RegionLevel(rawValue: value.as(Int.self) ?? 1)?.title ?? "").font(.caption2)
                    }
                }
            }
        case .weight:
            Chart {
                ForEach(checkIns.filter { $0.weightKg > 0 }) { checkIn in
                    LineMark(x: .value("Datum", checkIn.date), y: .value("kg", checkIn.weightKg))
                        .foregroundStyle(theme.accentSecondary)
                        .interpolationMethod(.catmullRom)
                    PointMark(x: .value("Datum", checkIn.date), y: .value("kg", checkIn.weightKg))
                        .foregroundStyle(theme.accentSecondary)
                }
            }
            .chartYScale(domain: .automatic(includesZero: false))
        }
    }

    private struct LevelPoint {
        let id: String
        let date: Date
        let region: String
        let level: Int
    }

    private var levelPoints: [LevelPoint] {
        checkIns.flatMap { checkIn -> [LevelPoint] in
            (checkIn.analysis?.visibleRegions ?? []).map { rating in
                LevelPoint(id: "\(checkIn.id)-\(rating.region)", date: checkIn.date,
                           region: BodyRegion.title(for: rating.region), level: RegionLevel(score: rating.score).rawValue)
            }
        }
    }

    private var caption: String {
        switch metric {
        case .bodyFat: return T("progress.caption.bf")
        case .form: return T("progress.caption.form")
        case .weight: return checkIns.contains { $0.weightKg > 0 } ? T("progress.caption.weight") : T("progress.caption.noWeight")
        }
    }

    private var stats: some View {
        let weeks = plan.map { max((Calendar.current.dateComponents([.weekOfYear], from: $0.startDate, to: .now).weekOfYear ?? 0) + 1, 1) } ?? 0
        return HStack(spacing: 10) {
            StatTile(value: "\(checkIns.count)", label: T("progress.checkins"), systemImage: "figure.stand")
            StatTile(value: "\(workouts.count)", label: T("progress.workouts"), systemImage: "dumbbell.fill")
            StatTile(value: "\(min(weeks, 99))", label: T("progress.week"), systemImage: "calendar")
        }
    }

    /// Check-in-Termine des 12-Wochen-Blocks wie eine Sendungsverfolgung.
    private var roadmapSteps: [RoadmapStep] {
        guard let plan else { return [] }
        let dates = plan.checkInDates
        var currentAssigned = false
        return dates.enumerated().map { index, date in
            // Ein Termin gilt als erledigt, wenn ein Check-in höchstens 3 Tage vorher oder danach (bis zum nächsten Termin) stattfand.
            let windowStart = Calendar.current.date(byAdding: .day, value: -3, to: date) ?? date
            let windowEnd = index + 1 < dates.count ? (Calendar.current.date(byAdding: .day, value: -3, to: dates[index + 1]) ?? date) : .distantFuture
            let done = checkIns.contains { $0.date >= windowStart && $0.date < windowEnd }
            let state: RoadmapStep.Status
            if done {
                state = .done
            } else if !currentAssigned {
                state = .current
                currentAssigned = true
            } else {
                state = .upcoming
            }
            let isLast = index == dates.count - 1
            let title: String
            if index == 0 {
                title = T("road.start")
            } else if isLast {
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
            let canAct = state == .current && date <= Calendar.current.date(byAdding: .day, value: 2, to: .now) ?? .now
            return RoadmapStep(id: "c\(index)", title: title, detail: detail, state: state,
                               actionTitle: canAct ? T("home.due.cta") : nil, action: canAct ? onCheckIn : nil)
        }
    }
}
