import SwiftUI
import SwiftData
import PhotoCore

/// Verlauf: vier Wochenteller nebeneinander, der dauerhaft leere Platz ist umrandet. Darunter alle Teller nach Tagen,
/// der Weg zur vollen Woche und die Abzeichen.
struct JourneyView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(TargetsStore.self) private var targetsStore
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Plate.date, order: .reverse) private var plates: [Plate]
    @Query(sort: \SupplementLog.date) private var logs: [SupplementLog]
    @Query private var shopping: [ShoppingItem]
    @AppStorage("gruen.bloodCheckDone") private var bloodCheckDone = false

    let onScan: () -> Void
    let onOpenShopping: () -> Void

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var targets: NutrientTargets { targetsStore.current }

    /// Die letzten vier Kalenderwochen, älteste zuerst.
    private var weekPlates: [WeekPlate] {
        (0..<4).reversed().compactMap { back in
            Calendar.current.date(byAdding: .weekOfYear, value: -back, to: AppClock.now).map {
                WeekPlate(plates: plates, logs: logs, targets: targets, weekOf: $0)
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
        let four = weekPlates
        let weeks = four.map(\.week)
        NavigationStack {
            ScrollViewReader { scroller in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        header(weeks)
                        if plates.isEmpty {
                            empty
                        } else {
                            plateGrid(four, marked: PlateStory.emptyForWeeks(weeks))
                            SmallPrint(T("journey.blood")).padding(.top, 18)
                        }
                        dayList
                        path(weeks)
                        SmallPrint(T("disclaimer")).padding(.top, 24)
                    }
                    .padding(.horizontal, Gruen.margin)
                    .padding(.top, 4)
                    .padding(.bottom, 28)
                }
                .task {
                    // Nur für Bildschirmfotos: nach dem Aufbau weiter unten beginnen.
                    guard let target = UserDefaults.standard.string(forKey: "scrollTo") else { return }
                    try? await Task.sleep(for: .milliseconds(400))
                    scroller.scrollTo(target, anchor: .top)
                }
            }
            .background(Gruen.page.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    // MARK: Vier Wochen

    private func header(_ weeks: [WeekStatus]) -> some View {
        HStack(alignment: .top, spacing: 12) {
            PageTitle(PlateStory.journey(weeks))
            if !plates.isEmpty {
                Menu {
                    ShareLink(item: exportText(weeks)) { Label(T("journey.share.text"), systemImage: "text.alignleft") }
                    ShareLink(item: csvFile()) { Label(T("journey.share.csv"), systemImage: "tablecells") }
                } label: {
                    RoundSymbol(systemImage: "square.and.arrow.up")
                }
                .accessibilityLabel(T("journey.share"))
            }
        }
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(T("journey.empty.body")).foregroundStyle(Gruen.ink).fixedSize(horizontal: false, vertical: true).padding(.top, 8)
            PlateView(radius: 110, words: Dictionary(uniqueKeysWithValues: Nutrient.allCases.map { ($0, Light.empty.label) }))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
            Button(T("next.scan"), action: onScan).buttonStyle(PlateButtonStyle())
        }
    }

    private func plateGrid(_ four: [WeekPlate], marked: Nutrient?) -> some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: 12, alignment: .top), count: isLarge ? 1 : 2)
        return LazyVGrid(columns: columns, spacing: 24) {
            ForEach(Array(four.enumerated()), id: \.offset) { index, item in
                VStack(spacing: 12) {
                    item.view(radius: isLarge ? 120 : 76, gap: 3.5, marked: marked)
                    Text(index == four.count - 1 ? T("journey.thisWeek") : WeekLabel.range(from: item.week.weekStart))
                        .font(.subheadline.weight(index == four.count - 1 ? .semibold : .medium))
                        .foregroundStyle(Gruen.ink)
                        .multilineTextAlignment(.center)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .padding(.top, 20)
    }

    // MARK: Alle Teller

    @ViewBuilder
    private var dayList: some View {
        ForEach(days) { entry in
            PartTitle(AppClock.isToday(entry.day) ? T("week.today") : entry.day.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                .padding(.top, 24)
                .id(entry.id == days.first?.id ? "plates" : entry.day.formatted(.iso8601))
            ForEach(entry.plates) { plate in
                NavigationLink { PlateDetailView(plate: plate) } label: { PlateRow(plate: plate) }
                    .buttonStyle(.plain)
                if plate.id != entry.plates.last?.id { Rule() }
            }
        }
    }

    // MARK: Weg und Abzeichen

    private func path(_ weeks: [WeekStatus]) -> some View {
        let streak = Streaks.compute(dates: plates.map(\.date), now: AppClock.now).current
        return VStack(alignment: .leading, spacing: 12) {
            PartTitle(T("journey.road")).id("road")
            if streak > 1 { SmallPrint(T("week.streak", streak)) }
            RoadmapView(steps: roadmapSteps(weeks))
            PartTitle(T("journey.badges", badges.unlocked.count, badges.all.count)).padding(.top, 16)
            BadgeGrid(store: badges)
        }
        .padding(.top, 36)
    }

    private func roadmapSteps(_ weeks: [WeekStatus]) -> [RoadmapStep] {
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

    // MARK: Teilen

    private var exportRows: [HistoryExport.Row] {
        plates.map { HistoryExport.Row(date: $0.date, name: $0.name, source: $0.source, amounts: $0.amounts,
                                       confidence: $0.confidence, veganStatus: $0.veganStatus, plants: $0.plantNames) }
    }

    /// Verlauf als Text zum Teilen (Export immer frei, auch ohne Abo).
    private func exportText(_ weeks: [WeekStatus]) -> String {
        var lines = [T("journey.export.title")]
        for week in weeks where week.loggedDays > 0 {
            let parts = week.coverage.map { "\($0.nutrient.title): \($0.light.label)" }.joined(separator: ", ")
            lines.append(T("journey.export.week", week.weekStart.formatted(date: .abbreviated, time: .omitted), parts))
            if week.uncertainCount > 0 { lines.append(T("week.uncertain", week.uncertainCount, week.plateCount)) }
        }
        lines.append("")
        lines += exportRows.prefix(60).map(HistoryExport.textLine)
        lines.append("")
        lines.append(T("disclaimer"))
        return lines.joined(separator: "\n")
    }

    /// Alle Teller als Tabelle (CSV) zum Öffnen in Numbers oder Excel. Export immer frei.
    private func csvFile() -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("gruenteller.csv")
        try? HistoryExport.csv(exportRows, targets: targets).write(to: url, atomically: true, encoding: .utf8)
        return url
    }
}
