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
    @Query(sort: \Treatment.start, order: .reverse) private var treatments: [Treatment]
    @Environment(\.modelContext) private var context
    @State private var showAddTreatment = false

    let onCheck: () -> Void

    private var plan: HairPlan? { planStore.plan }

    private struct Point: Identifiable {
        let id = UUID()
        let date: Date
        let zone: String
        let value: Double
        let counts: Bool
    }

    /// Stufen wie im Ergebnis (HairMath.chartPoints): Wechsel nur bei deutlichem, gemeldetem Unterschied.
    private var points: [Point] {
        HairMath.chartPoints(checks).map { point in
            let index = HairZone.allCases.firstIndex(of: point.zone) ?? 1
            // Leicht versetzt, damit sich gleiche Stufen nicht verdecken.
            return Point(date: point.date, zone: point.zone.title,
                         value: Double(point.level.rawValue) + Double(index - 1) * 0.08, counts: point.counts)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    chartCard
                    treatmentsCard
                    stats
                    if plan != nil {
                        SectionHeader(T("plan.road"), trailing: T("plan.road.months", HairPlan.blockWeeks / 4))
                        RoadmapView(steps: roadmapSteps)
                    }
                    SectionHeader(T("plan.badges"), trailing: "\(badges.unlocked.count)/\(badges.all.count)")
                    Card { BadgeGrid(store: badges) }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.plan"))
            .sheet(isPresented: $showAddTreatment) {
                AddTreatmentSheet { name, start in
                    context.insert(Treatment(name: name, start: start))
                    try? context.save()
                }
                .presentationDetents([.medium])
            }
        }
    }

    /// Behandlungen und Pflege-Wechsel mit Start: erscheinen als Linie im Verlauf.
    private var treatmentsCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(T("treat.title")).font(theme.heading(.headline))
                    Spacer()
                    Button {
                        showAddTreatment = true
                    } label: {
                        Image(systemName: "plus.circle.fill").font(.title3)
                    }
                    .accessibilityLabel(T("treat.add"))
                }
                if treatments.isEmpty {
                    Text(T("treat.empty")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                }
                ForEach(treatments) { item in
                    HStack(alignment: .firstTextBaseline) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.name).font(theme.font(.subheadline, weight: .semibold))
                            Text(item.end.map { T("treat.range", item.start.shortDay, $0.shortDay) }
                                 ?? T("treat.since", item.start.shortDay, HairMath.weeksBetween(item.start, .now)))
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Menu {
                            if item.isActive {
                                Button(T("treat.stop")) { item.end = .now; try? context.save() }
                            }
                            Button(T("common.delete"), role: .destructive) { context.delete(item); try? context.save() }
                        } label: {
                            Image(systemName: "ellipsis.circle").foregroundStyle(.secondary)
                        }
                        .accessibilityLabel(T("treat.more", item.name))
                    }
                }
                Text(T("treat.foot")).font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    private var chartCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("plan.chart")).font(theme.heading(.headline))
                if checks.isEmpty {
                    EmptyStateView(systemImage: "chart.xyaxis.line", title: T("plan.empty.title"),
                                   message: T("plan.empty.body"))
                } else {
                    Chart {
                        // Stufen statt weicher Bogen: zwischen zwei Checks ist nichts gemessen.
                        ForEach(points.filter(\.counts)) { point in
                            LineMark(x: .value(T("plan.chart.date"), point.date), y: .value(T("plan.chart.density"), point.value))
                                .foregroundStyle(by: .value(T("plan.chart.zone"), point.zone))
                                .interpolationMethod(.stepEnd)
                                .lineStyle(StrokeStyle(lineWidth: 1.5))
                            PointMark(x: .value(T("plan.chart.date"), point.date), y: .value(T("plan.chart.density"), point.value))
                                .foregroundStyle(by: .value(T("plan.chart.zone"), point.zone))
                        }
                        ForEach(points.filter { !$0.counts }) { point in
                            PointMark(x: .value(T("plan.chart.date"), point.date), y: .value(T("plan.chart.density"), point.value))
                                .symbol(.circle)
                                .foregroundStyle(Color.gray.opacity(0.45))
                        }
                        ForEach(treatments) { item in
                            RuleMark(x: .value(T("plan.chart.date"), item.start))
                                .foregroundStyle(theme.accentSecondary.opacity(0.6))
                                .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
                        }
                    }
                    .chartForegroundStyleScale([
                        HairZone.hairline.title: theme.accent,
                        HairZone.top.title: theme.accentSecondary,
                        HairZone.crown.title: Color.gray
                    ])
                    .chartYScale(domain: 0.5...4.5)
                    // Monate als Achse, Platz rechts: kein abgeschnittenes letztes Datum.
                    .chartXAxis {
                        AxisMarks(values: .stride(by: .month)) { _ in
                            AxisGridLine()
                            AxisValueLabel(format: .dateTime.month(.abbreviated), centered: false)
                        }
                    }
                    .chartPlotStyle { $0.padding(.trailing, 12) }
                    .chartYAxis {
                        AxisMarks(values: DensityLevel.allCases.map { Double($0.rawValue) }) { value in
                            AxisGridLine()
                            AxisValueLabel {
                                if let raw = value.as(Double.self), let level = DensityLevel(rawValue: Int(raw.rounded())) {
                                    Text(level.title)
                                }
                            }
                        }
                    }
                    .frame(height: 200)
                    Text(treatments.isEmpty ? T("plan.chart.d") : T("plan.chart.d.treat")).font(.caption).foregroundStyle(.secondary)
                    if points.contains(where: { !$0.counts }) {
                        Label(T("plan.chart.grey"), systemImage: "circle.fill")
                            .font(.caption).foregroundStyle(.secondary)
                    }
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
            StatTile(value: "\(months)", label: months == 1 ? T("plan.stat.month") : T("plan.stat.months"), systemImage: "calendar")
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

/// Neue Behandlung oder Pflege-Änderung festhalten.
struct AddTreatmentSheet: View {
    @Environment(\.dismiss) private var dismiss
    let onSave: (String, Date) -> Void
    @State private var name = ""
    @State private var start = Date.now

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("treat.name"), text: $name)
                    DatePicker(T("treat.start"), selection: $start, in: ...Date.now, displayedComponents: .date)
                } footer: {
                    Text(T("treat.sheet.foot"))
                }
            }
            .navigationTitle(T("treat.add"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("treat.save")) {
                        onSave(name.trimmingCharacters(in: .whitespacesAndNewlines), start)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}
