import SwiftUI
import SwiftData
import PhotoCore

/// Verlauf: vier Wochenteller nebeneinander, der dauerhaft leere Platz ist umrandet. Darunter alle Teller nach Tagen,
/// der Weg zur vollen Woche; Schritte und Abzeichen liegen eine Seite tiefer.
struct JourneyView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(TargetsStore.self) private var targetsStore
    @Environment(BadgeStore.self) private var badges
    @Environment(DayClock.self) private var clock
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: \Plate.date, order: .reverse) private var plates: [Plate]
    @Query(sort: \SupplementLog.date) private var logs: [SupplementLog]
    @Query private var shopping: [ShoppingItem]
    @AppStorage("gruen.bloodCheckDone") private var bloodCheckDone = false

    let onScan: () -> Void
    let onOpenShopping: () -> Void

    /// Unterkante der Seite: Auf hohen iPhones darf der Beispielteller größer sein.
    @State private var pageEnd: CGFloat = 0
    /// Zählt hoch, wenn die Tabelle noch einmal geschrieben werden soll.
    @State private var csvAttempt = 0

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var targets: NutrientTargets { targetsStore.current }

    /// Die letzten vier Kalenderwochen, älteste zuerst.
    private var weekPlates: [WeekPlate] {
        (0..<4).reversed().compactMap { back in
            TextLanguage.calendar.date(byAdding: .weekOfYear, value: -back, to: clock.now).map {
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
        let calendar = TextLanguage.calendar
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
                            SmallPrint(T("journey.blood")).padding(.top, 12)
                        }
                        // Nur der neueste Tag: So endet das erste Bild mit einer ganzen Zeile.
                        dayList(days.prefix(1), limit: 2)
                        if days.count > 1 || (days.first?.plates.count ?? 0) > 2 {
                            Rule()
                            PageLink(title: T("journey.allPlates")) { allPlates }
                        }
                        if plates.isEmpty {
                            // Der leere Teller oben sagt schon, was als Nächstes kommt.
                            PageLink(title: T("journey.steps")) { stepsPage(roadmapSteps(weeks)) }.padding(.top, 16)
                        } else {
                            road(four)
                        }
                        SmallPrint(T("disclaimer")).padding(.top, 24)
                    }
                    .padding(.horizontal, Gruen.margin)
                    .padding(.top, 4)
                    .padding(.bottom, 28)
                }
                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { pageEnd = $0 }
                .task {
                    // Nur für Bildschirmfotos: nach dem Aufbau weiter unten beginnen.
                    guard let target = UserDefaults.standard.string(forKey: "scrollTo") else { return }
                    try? await Task.sleep(for: .milliseconds(400))
                    scroller.scrollTo(target, anchor: .top)
                }
            }
            .background(Gruen.page.ignoresSafeArea())
            .safeAreaInset(edge: .bottom, spacing: 0) { UndoBar() }
            .coversStatusBar()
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
                    if let file = csvFile(attempt: csvAttempt) {
                        ShareLink(item: file) { Label(T("journey.share.csv"), systemImage: "tablecells") }
                    } else {
                        // Ließ sich nicht schreiben: Der Punkt bleibt stehen und sagt, was zu tun ist, statt still zu fehlen.
                        Button {
                            csvAttempt += 1
                            SaveNotice.shared.isShown = true
                        } label: { Label(T("journey.share.csv"), systemImage: "tablecells") }
                    }
                } label: {
                    RoundSymbol(systemImage: "square.and.arrow.up")
                }
                .accessibilityLabel(T("journey.share"))
                // Zurück aus den Einstellungen, vielleicht mit freiem Speicher: noch einmal versuchen.
                .onChange(of: scenePhase) { _, phase in if phase == .active { csvAttempt += 1 } }
            }
        }
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(T("journey.empty.body")).foregroundStyle(Gruen.ink).fixedSize(horizontal: false, vertical: true).padding(.top, 8)
            if isLarge {
                SamplePlate.pale(radius: 118).frame(maxWidth: .infinity).padding(.vertical, 20)
            } else {
                ExamplePlate(radius: pageEnd > 700 ? 160 : 118).padding(.vertical, 2)
            }
            Button(T("next.scan"), action: onScan).buttonStyle(PlateButtonStyle())
        }
    }

    private func plateGrid(_ four: [WeekPlate], marked: Nutrient?) -> some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: 12, alignment: .top), count: isLarge ? 1 : 2)
        return LazyVGrid(columns: columns, spacing: isLarge ? 24 : 16) {
            ForEach(Array(four.enumerated()), id: \.offset) { index, item in
                VStack(spacing: 12) {
                    item.view(radius: isLarge ? 120 : 68, gap: 3.5, marked: marked)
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

    private var allPlates: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(T("journey.allPlates"))
                dayList(days[...])
            }
            .padding(.horizontal, Gruen.margin)
            .padding(.bottom, 28)
        }
        .background(Gruen.page.ignoresSafeArea())
        .safeAreaInset(edge: .bottom, spacing: 0) { UndoBar() }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func dayList(_ shown: ArraySlice<DayGroup>, limit: Int = .max) -> some View {
        ForEach(shown) { entry in
            let rows = Array(entry.plates.prefix(limit))
            PartTitle(AppClock.isToday(entry.day) ? T("week.today") : entry.day.formatted(Date.FormatStyle.dateTime.weekday(.wide).day().month(.wide).gregorian))
                .padding(.top, limit == .max ? 24 : 18)
                .id(entry.id == days.first?.id ? "plates" : entry.day.formatted(.iso8601))
            ForEach(rows) { plate in
                NavigationLink { PlateDetailView(plate: plate) } label: { PlateRow(plate: plate, day: WeekPlate.day(plate.date, without: plate.id, plates: entry.plates, logs: logs, targets: targets)) }
                    .buttonStyle(.plain)
                if plate.id != rows.last?.id { Rule() }
            }
        }
    }

    // MARK: Weg und Abzeichen

    /// Eine Aussage, der Teller der besten Woche mit seinen Fotos, der nächste Schritt. Alles Weitere eine Seite tiefer.
    private func road(_ four: [WeekPlate]) -> some View {
        let weeks = four.map(\.week)
        let best = PlateStory.best(weeks)
        let steps = roadmapSteps(weeks)
        return VStack(alignment: .leading, spacing: 0) {
            Text(PlateStory.road(full: best.map { weeks[$0].greenCount }))
                .font(.title.weight(.semibold))
                .tracking(-0.5)
                .foregroundStyle(Gruen.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .id("road")
            if let best {
                Text(T("journey.best.range", WeekLabel.range(from: weeks[best].weekStart, wide: true)))
                    .font(.subheadline)
                    .foregroundStyle(Gruen.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)
            }
            if let shown = best.map({ four[$0] }) ?? four.last { places(shown).padding(.top, 14) }
            if let next = steps.first(where: { $0.state == .current }) {
                nextStep(next, gaps: best.map { missing(four[$0]) } ?? []).padding(.top, 24)
            }
            PageLink(title: T("journey.steps")) { stepsPage(steps) }.padding(.top, 6)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 40)
    }

    private func missing(_ plate: WeekPlate) -> [Nutrient] {
        Nutrient.plateOrder.filter { (plate.levels[$0] ?? 0) < 2 && plate.fields[$0]?.isUnclear != true }
    }

    @ViewBuilder
    private func places(_ plate: WeekPlate) -> some View {
        if isLarge {
            NutrientList(levels: plate.levels, words: plate.words, order: Nutrient.plateOrder)
        } else {
            NamedPlate(plate: plate.view(radius: 104), words: plate.words, nameFont: .subheadline.weight(.semibold))
        }
    }

    private func nextStep(_ step: RoadmapStep, gaps: [Nutrient]) -> some View {
        let names = gaps.map(\.inSentence).formatted(.list(type: .and))
        let detail = step.id == "green6" && !gaps.isEmpty ? T("room.for", names) : step.detail
        return VStack(alignment: .leading, spacing: 0) {
            Text(T("journey.next")).font(.footnote).foregroundStyle(Gruen.mute)
            RowText(title: step.title, detail: detail)
            if let title = step.actionTitle, let action = step.action {
                Button(title, action: action).buttonStyle(PlateButtonStyle()).padding(.top, 14)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Gruen.soft, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    // MARK: Schritte und Abzeichen

    private func stepsPage(_ steps: [RoadmapStep]) -> some View {
        let streak = Streaks.compute(dates: plates.map(\.date), now: AppClock.now).current
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(T("journey.road"))
                if streak > 1 { SmallPrint(T("week.streak", streak)).padding(.top, 6) }
                VStack(spacing: 0) {
                    ForEach(steps) { step in
                        checkRow(step.title, step.detail, done: step.state == .done)
                        if step.id != steps.last?.id { Rule() }
                    }
                }
                .padding(.top, 12)
                PartTitle(T("journey.badges", badges.unlocked.count, badges.all.count)).padding(.top, 32)
                VStack(spacing: 0) {
                    ForEach(badges.all) { badge in
                        checkRow(badge.title, badge.detail, done: badges.isUnlocked(badge.id))
                        if badge.id != badges.all.last?.id { Rule() }
                    }
                }
                .padding(.top, 4)
            }
            .padding(.horizontal, Gruen.margin)
            .padding(.bottom, 28)
        }
        .background(Gruen.page.ignoresSafeArea())
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func checkRow(_ title: String, _ detail: String, done: Bool) -> some View {
        HStack(alignment: .top, spacing: 12) {
            CheckDot(on: done)
            RowText(title: title, detail: detail)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(done ? .isSelected : [])
    }

    private func roadmapSteps(_ weeks: [WeekStatus]) -> [RoadmapStep] {
        let loggedDays = Set(plates.map { TextLanguage.calendar.startOfDay(for: $0.date) }).count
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
        let calendar = TextLanguage.calendar
        let meals = Dictionary(grouping: plates) { calendar.startOfDay(for: $0.date) }
        // Nur die Jod-Tablette ändert eine Stufe im Export, und sie gilt an genau einem Tag.
        let tablets = Dictionary(grouping: logs.taken.filter { $0.supplement == .iodine }) { calendar.startOfDay(for: $0.date) }
        return plates.map { plate in
            let start = calendar.startOfDay(for: plate.date)
            let others = (meals[start] ?? []).filter { $0.id != plate.id }
            let day = DayCover.on(plate.date, entries: others.entries, supplements: tablets[start] ?? [], targets: targets)
            return HistoryExport.Row(date: plate.date, name: plate.name, source: plate.source, amounts: plate.amounts, confidence: plate.confidence,
                                     veganStatus: plate.veganStatus, plants: plate.plantNames, seaweed: plate.seaweed, day: day)
        }
    }

    /// Verlauf als Text zum Teilen (Export immer frei, auch ohne Abo).
    private func exportText(_ weeks: [WeekStatus]) -> String {
        var lines = [T("journey.export.title")]
        for week in weeks where week.loggedDays > 0 {
            let parts = week.coverage.map { "\($0.nutrient.title): \($0.light.label)" }.joined(separator: ", ")
            lines.append(T("journey.export.week", week.weekStart.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).gregorian), parts))
            if week.uncertainCount > 0 { lines.append(T("week.uncertain", week.uncertainCount, week.plateCount)) }
        }
        lines.append("")
        lines += exportRows.prefix(60).map(HistoryExport.textLine)
        lines.append("")
        lines.append(T("disclaimer"))
        return lines.joined(separator: "\n")
    }

    /// Alle Teller als Tabelle (CSV) zum Öffnen in Numbers oder Excel. Export immer frei. nil = ließ sich nicht schreiben;
    /// eine ältere Datei von vorher wird dann nicht als die heutige geteilt.
    private func csvFile(attempt: Int) -> URL? {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("gruenteller.csv")
        do {
            try HistoryExport.csv(exportRows, targets: targets).write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            return nil
        }
    }
}

/// Zeile, die eine Unterseite öffnet.
private struct PageLink<Page: View>: View {
    let title: String
    @ViewBuilder var page: () -> Page

    var body: some View {
        NavigationLink {
            page()
        } label: {
            HStack(spacing: 12) {
                Text(title).foregroundStyle(Gruen.ink).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Gruen.mute).accessibilityHidden(true)
            }
            .padding(.vertical, 6)
            .frame(minHeight: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
