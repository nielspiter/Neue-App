import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Verlauf: grüne Lichter je Woche, Weg zur ausgewogenen Woche (Fahrplan), Abzeichen, alle Teller nach Tagen.
struct JourneyView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(TargetsStore.self) private var targetsStore
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Plate.date, order: .reverse) private var plates: [Plate]
    @Query(sort: \SupplementLog.date) private var logs: [SupplementLog]
    @Query private var shopping: [ShoppingItem]
    @AppStorage("gruen.bloodCheckDone") private var bloodCheckDone = false

    let onScan: () -> Void
    let onOpenShopping: () -> Void

    private var targets: NutrientTargets { targetsStore.current }

    /// Die letzten vier Kalenderwochen, älteste zuerst.
    private var weeks: [WeekStatus] {
        let calendar = Calendar.current
        return (0..<4).reversed().compactMap { back in
            calendar.date(byAdding: .weekOfYear, value: -back, to: .now).map {
                WeekStatus.compute(entries: plates.entries, supplements: logs.taken, targets: targets, weekOf: $0)
            }
        }
    }

    private struct DayGroup: Identifiable {
        var day: Date
        var plates: [Plate]
        var id: Date { day }
    }

    private var days: [DayGroup] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: plates) { calendar.startOfDay(for: $0.date) }
        return grouped.keys.sorted(by: >).prefix(14).map { DayGroup(day: $0, plates: grouped[$0] ?? []) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    chartCard
                    SectionHeader(T("journey.road"))
                    RoadmapView(steps: roadmapSteps)
                    SectionHeader(T("journey.badges"), trailing: "\(badges.unlocked.count)/\(badges.all.count)")
                    Card { BadgeGrid(store: badges) }
                    SectionHeader(T("journey.plates"))
                    if days.isEmpty {
                        Card {
                            EmptyStateView(systemImage: "leaf", title: T("journey.empty.title"), message: T("journey.empty.body"),
                                           actionTitle: T("next.scan"), action: onScan)
                        }
                    }
                    ForEach(days) { entry in
                        Text(entry.day.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                            .font(theme.font(.caption, weight: .semibold))
                            .foregroundStyle(.secondary)
                            .padding(.top, 4)
                        ForEach(entry.plates) { plate in
                            NavigationLink {
                                PlateDetailView(plate: plate)
                            } label: {
                                PlateRow(plate: plate)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 28)
            }
            .screenBackground()
            .navigationTitle(T("tab.journey"))
            .toolbar {
                if !plates.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            ShareLink(item: exportText) {
                                Label(T("journey.share.text"), systemImage: "text.alignleft")
                            }
                            ShareLink(item: csvFile()) {
                                Label(T("journey.share.csv"), systemImage: "tablecells")
                            }
                        } label: {
                            Image(systemName: "square.and.arrow.up")
                        }
                        .accessibilityLabel(T("journey.share"))
                    }
                }
            }
        }
    }

    /// Verlauf als Text zum Teilen (Export immer frei, auch ohne Abo).
    private var exportText: String {
        var lines = [T("journey.export.title")]
        for week in weeks where week.loggedDays > 0 {
            let parts = week.coverage.map { "\($0.nutrient.title): \($0.light.label)" }.joined(separator: ", ")
            lines.append(T("journey.export.week", week.weekStart.formatted(date: .abbreviated, time: .omitted), parts))
        }
        lines.append("")
        for plate in plates.prefix(60) {
            let values = Nutrient.allCases.filter(\.photoEstimable).map { "\($0.title) \($0.estimate(plate.amounts[$0]))" }.joined(separator: ", ")
            lines.append("\(plate.date.formatted(date: .abbreviated, time: .shortened)) · \(plate.name): \(values)")
        }
        lines.append("")
        lines.append(T("disclaimer"))
        return lines.joined(separator: "\n")
    }

    /// Alle Teller als Tabelle (CSV) zum Öffnen in Numbers oder Excel. Export immer frei.
    /// Zahlen nur für Eiweiß und Eisen; die übrigen Nährstoffe als Stufe in Worten (wie in der App).
    private func csvFile() -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("gruenteller.csv")
        func cell(_ text: String) -> String { "\"" + text.replacingOccurrences(of: "\"", with: "\"\"") + "\"" }
        let wordNutrients = Nutrient.allCases.filter { !$0.photoEstimable }
        var rows = [(["date", "meal", "source", "protein_g", "iron_mg"] + wordNutrients.map(\.rawValue) + ["plants"]).joined(separator: ",")]
        for plate in plates {
            let levels = wordNutrients.map { nutrient in
                T("level.\(NutrientInsight.level(for: plate.amounts[nutrient] / max(targets.daily[nutrient], 0.0001)).rawValue)")
            }
            var row = [plate.date.formatted(.iso8601), cell(plate.name), plate.source,
                       String(Int(plate.protein.rounded())), String(format: "%.1f", plate.iron)]
            row += levels.map(cell)
            row.append(cell(plate.plantNames.joined(separator: "; ")))
            rows.append(row.joined(separator: ","))
        }
        try? rows.joined(separator: "\n").write(to: url, atomically: true, encoding: .utf8)
        return url
    }

    private var chartCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("journey.chart")).font(theme.font(.subheadline, weight: .semibold))
                Chart {
                    ForEach(weeks, id: \.weekStart) { week in
                        BarMark(
                            x: .value(T("journey.week"), week.weekStart.formatted(.dateTime.day().month(.abbreviated))),
                            y: .value(T("journey.greenAxis"), week.greenCount)
                        )
                        .foregroundStyle(theme.gradient)
                        .cornerRadius(8)
                        .annotation(position: .top) {
                            Text(week.loggedDays == 0 ? "–" : "\(week.greenCount)").font(.caption2.weight(.bold))
                        }
                    }
                    RuleMark(y: .value(T("journey.goal"), 6))
                        .foregroundStyle(Color.secondary.opacity(0.5))
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 3]))
                }
                .chartYScale(domain: 0...6)
                .chartYAxis { AxisMarks(values: [0, 2, 4, 6]) }
                .frame(height: 170)
                Text(T("journey.chart.hint")).font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    private var roadmapSteps: [RoadmapStep] {
        let loggedDays = Set(plates.map { Calendar.current.startOfDay(for: $0.date) }).count
        let bestGreen = weeks.filter { $0.loggedDays >= 3 }.map(\.greenCount).max() ?? 0
        let b12Safe = targets.supplements.contains(.b12) || logs.contains { $0.supplement == .b12 }
        let closedGap = shopping.contains(where: \.done)
        let milestones: [(id: String, done: Bool, action: (String, () -> Void)?)] = [
            ("first", !plates.isEmpty, (T("next.scan"), onScan)),
            ("b12", b12Safe, nil),
            ("days3", loggedDays >= 3, (T("next.scan"), onScan)),
            ("gap", closedGap, (T("next.openList"), onOpenShopping)),
            ("green4", bestGreen >= 4, (T("next.scan"), onScan)),
            ("green6", bestGreen >= 6, (T("next.scan"), onScan)),
            ("blood", bloodCheckDone, (T("road.blood.done"), { bloodCheckDone = true }))
        ]
        var currentAssigned = false
        return milestones.map { milestone in
            let state: RoadmapStep.Status
            if milestone.done {
                state = .done
            } else if !currentAssigned {
                state = .current
                currentAssigned = true
            } else {
                state = .upcoming
            }
            return RoadmapStep(
                id: milestone.id,
                title: T("road.\(milestone.id)"),
                detail: T("road.\(milestone.id).d"),
                state: state,
                actionTitle: state == .current ? milestone.action?.0 : nil,
                action: state == .current ? milestone.action?.1 : nil
            )
        }
    }
}
