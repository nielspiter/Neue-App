import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Reiter „Ich“ (Entwurf Ich-B1): Kopf mit Zahl der Trainings und 12-Wochen-Diagramm, darunter eine klare Liste.
/// Das Abo steht nur als kleine Zeile am Ende.
struct MeScreen: View {
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Environment(TechniqueLauncher.self) private var launcher
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    @Query private var custom: [CustomLift]

    enum Sheet: String, Identifiable {
        case faults, techniqueProgress, settings
        var id: String { rawValue }
    }
    @State private var sheet: Sheet?
    @State private var pendingCheck: Exercise??
    @State private var exportURL: URL?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    header
                }
                Section {
                    NavigationLink { StatsScreen() } label: { row(T("me.stats"), "chart.bar.fill") }
                    NavigationLink { LiftsListScreen() } label: { row(T("me.lifts"), "dumbbell.fill") }
                    NavigationLink { CalendarScreen() } label: { row(T("me.calendar"), "calendar") }
                    NavigationLink { MeasuresScreen() } label: { row(T("me.measures"), "scalemass.fill") }
                }
                Section {
                    Button { sheet = .faults } label: { row(T("me.faults"), "list.bullet.clipboard") }
                    Button { sheet = .techniqueProgress } label: { row(T("me.techprogress"), "chart.line.uptrend.xyaxis") }
                } header: {
                    Text(T("me.technique"))
                }
                Section {
                    if let exportURL {
                        ShareLink(item: exportURL) { row(T("me.export"), "tablecells") }
                    }
                    NavigationLink { LanguageScreen() } label: { row(T("me.language"), "globe") }
                    Button { sheet = .settings } label: { row(T("me.settings"), "gearshape.fill") }
                    if !core.purchases.hasAccess {
                        Button { core.isPaywallPresented = true } label: { row(T("me.plus"), "sparkles") }
                    }
                } footer: {
                    Text(T("me.footer"))
                }
            }
            .navigationTitle(T("tab.me"))
            .task(id: workouts.count) { exportURL = LogExport.writeCSV(workouts, custom: custom) }
            .navigationDestination(for: LiftRoute.self) { LiftDetailView(liftID: $0.id) }
            .sheet(item: $sheet, onDismiss: {
                if let pending = pendingCheck {
                    pendingCheck = nil
                    launcher.check(pending)
                }
            }) { which in
                switch which {
                case .faults:
                    FaultsView(onCheck: closeAndCheck)
                case .techniqueProgress:
                    ProgressScreen(onCheck: closeAndCheck)
                case .settings:
                    ProfileScreen()
                }
            }
        }
    }

    private func closeAndCheck(_ exercise: Exercise?) {
        pendingCheck = .some(exercise)
        sheet = nil
    }

    private var header: some View {
        let weeks = LogMath.weeklyVolume(workouts, weeks: 12)
        let total = workouts.reduce(0) { $0 + $1.duration }
        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline, spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(workouts.count)").font(theme.heading(.largeTitle)).monospacedDigit()
                    Text(T("me.workouts")).font(.caption).foregroundStyle(.secondary)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(LogMath.duration(total)).font(theme.heading(.title2)).monospacedDigit()
                    Text(T("me.time")).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
            }
            Chart(Array(weeks.enumerated()), id: \.offset) { _, week in
                BarMark(x: .value(T("stats.week"), week.week, unit: .weekOfYear), y: .value(T("me.workouts"), week.count))
                    .foregroundStyle(theme.accent)
            }
            .chartYAxis { AxisMarks(values: .automatic(desiredCount: 3)) }
            .frame(height: 110)
            .accessibilityLabel(T("me.chart.a11y"))
            Text(T("me.chart")).font(.caption).foregroundStyle(.secondary)
        }
        .padding(.vertical, 6)
    }

    private func row(_ title: String, _ symbol: String) -> some View {
        Label {
            Text(title).foregroundStyle(.primary)
        } icon: {
            Image(systemName: symbol).foregroundStyle(theme.accent)
        }
    }
}

/// Statistik (Entwurf Statistik-B1): Volumen je Woche mit Achse, Muskel-Verteilung mit Prozent, Rekorde mit Datum.
/// Ganzer Zeitraum gratis.
struct StatsScreen: View {
    @Environment(\.theme) private var theme
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    @Query private var custom: [CustomLift]

    var body: some View {
        let weeks = LogMath.weeklyVolume(workouts, weeks: 12)
        let muscles = LogMath.muscleSets(workouts, custom: custom, days: 30)
        let totalSets = max(muscles.reduce(0) { $0 + $1.sets }, 1)
        let liftIDs = Array(Set(workouts.flatMap { $0.entries.map(\.liftID) }))
        let bests = liftIDs.map { (id: $0, records: LogMath.records(liftID: $0, in: workouts)) }
            .filter { $0.records.heaviest > 0 }
            .sorted { ($0.records.heaviestDate ?? .distantPast) > ($1.records.heaviestDate ?? .distantPast) }
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(T("stats.volume"), trailing: T("stats.12weeks"))
                Card {
                    Chart(Array(weeks.enumerated()), id: \.offset) { _, week in
                        BarMark(x: .value(T("stats.week"), week.week, unit: .weekOfYear), y: .value(T("stats.volume"), week.volume))
                            .foregroundStyle(theme.accent)
                    }
                    .frame(height: 200)
                    .accessibilityLabel(T("stats.volume.a11y"))
                }

                SectionHeader(T("stats.muscles"), trailing: T("stats.30days"))
                Card {
                    if muscles.isEmpty {
                        Text(T("liftpage.empty.msg")).foregroundStyle(.secondary)
                    } else {
                        VStack(spacing: 10) {
                            ForEach(muscles, id: \.muscle) { item in
                                let share = Double(item.sets) / Double(totalSets)
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(item.muscle.title).font(theme.font(.subheadline))
                                        Spacer()
                                        Text(T("stats.sets.share", item.sets, Int((share * 100).rounded())))
                                            .font(theme.font(.subheadline)).foregroundStyle(.secondary).monospacedDigit()
                                    }
                                    GeometryReader { geo in
                                        Capsule().fill(Color.secondary.opacity(0.15))
                                            .overlay(alignment: .leading) {
                                                Capsule().fill(theme.accent).frame(width: geo.size.width * share)
                                            }
                                    }
                                    .frame(height: 8)
                                }
                                .accessibilityElement(children: .combine)
                            }
                        }
                    }
                }

                SectionHeader(T("stats.records"))
                if bests.isEmpty {
                    Text(T("liftpage.empty.msg")).foregroundStyle(.secondary)
                }
                ForEach(bests, id: \.id) { item in
                    NavigationLink(value: LiftRoute(id: item.id)) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(LiftLibrary.lift(item.id, custom: custom).name).font(theme.font(.headline)).foregroundStyle(.primary)
                                if let date = item.records.heaviestDate {
                                    Text(date.formatted(date: .abbreviated, time: .omitted)).font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                            Text(T("volume.kg", LogMath.kg(item.records.heaviest))).font(theme.font(.headline)).monospacedDigit()
                                .foregroundStyle(theme.accent)
                        }
                        .padding(14)
                        .cardSurface()
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .screenBackground()
        .navigationTitle(T("me.stats"))
    }
}

/// Alle Übungen mit Suche; Tipp öffnet die Übungs-Seite.
struct LiftsListScreen: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Query(sort: \CustomLift.created) private var custom: [CustomLift]
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    @State private var search = ""

    var body: some View {
        let used = Set(workouts.flatMap { $0.entries.map(\.liftID) })
        let lifts = LiftLibrary.allLifts(custom: custom).filter { search.isEmpty || $0.name.localizedCaseInsensitiveContains(search) }
        List {
            ForEach(lifts) { lift in
                NavigationLink(value: LiftRoute(id: lift.id)) {
                    HStack {
                        Label(lift.name, systemImage: lift.symbol)
                        Spacer()
                        if used.contains(lift.id) {
                            Image(systemName: "checkmark.circle.fill").foregroundStyle(theme.accent)
                                .accessibilityLabel(T("lifts.used"))
                        }
                    }
                }
                .swipeActions {
                    if lift.isCustom, let own = custom.first(where: { $0.liftID == lift.id }) {
                        Button(T("routine.delete"), role: .destructive) {
                            context.delete(own)
                            try? context.save()
                        }
                    }
                }
            }
        }
        .searchable(text: $search, prompt: T("picker.search"))
        .navigationTitle(T("me.lifts"))
    }
}

/// Monatskalender mit Trainingstagen und Liste darunter.
struct CalendarScreen: View {
    @Environment(\.theme) private var theme
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    @Query private var custom: [CustomLift]
    @State private var month = Calendar.current.dateInterval(of: .month, for: .now)?.start ?? .now

    var body: some View {
        let calendar = Calendar.current
        let inMonth = workouts.filter { calendar.isDate($0.start, equalTo: month, toGranularity: .month) }
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Button { shift(-1) } label: { Image(systemName: "chevron.left") }
                        .accessibilityLabel(T("calendar.prev"))
                    Spacer()
                    Text(month.formatted(.dateTime.month(.wide).year())).font(theme.heading(.title3))
                    Spacer()
                    Button { shift(1) } label: { Image(systemName: "chevron.right") }
                        .accessibilityLabel(T("calendar.next"))
                }
                Card { MonthGrid(month: month, trainedDays: Set(inMonth.map { calendar.startOfDay(for: $0.start) })) }
                Text(T("calendar.count", inMonth.count)).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                ForEach(inMonth) { workout in
                    WorkoutCard(workout: workout, custom: custom)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .screenBackground()
        .navigationTitle(T("me.calendar"))
    }

    private func shift(_ months: Int) {
        if let next = Calendar.current.date(byAdding: .month, value: months, to: month) { month = next }
    }
}

struct MonthGrid: View {
    @Environment(\.theme) private var theme
    let month: Date
    let trainedDays: Set<Date>

    var body: some View {
        let calendar = Calendar.current
        let days = calendar.range(of: .day, in: .month, for: month)?.count ?? 30
        let weekday = calendar.component(.weekday, from: month)
        let leading = (weekday - calendar.firstWeekday + 7) % 7
        let symbols = Array(calendar.veryShortStandaloneWeekdaySymbols[(calendar.firstWeekday - 1)...] + calendar.veryShortStandaloneWeekdaySymbols[..<(calendar.firstWeekday - 1)])
        let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
        LazyVGrid(columns: columns, spacing: 6) {
            ForEach(Array(symbols.enumerated()), id: \.offset) { _, symbol in
                Text(symbol).font(.caption).foregroundStyle(.secondary)
            }
            ForEach(0..<(leading + days), id: \.self) { cell in
                if cell < leading {
                    Color.clear.frame(height: 32)
                } else {
                    let date = calendar.date(byAdding: .day, value: cell - leading, to: month) ?? month
                    let trained = trainedDays.contains(calendar.startOfDay(for: date))
                    Text("\(cell - leading + 1)")
                        .font(theme.font(.subheadline, weight: trained ? .bold : .regular))
                        .foregroundStyle(trained ? theme.onAccent : Color.primary)
                        .frame(maxWidth: .infinity, minHeight: 32)
                        .background(trained ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Color.clear), in: Circle())
                        .accessibilityLabel(date.formatted(date: .long, time: .omitted) + (trained ? ", " + T("streak.day.yes") : ""))
                }
            }
        }
    }
}

/// Körpergewicht eintragen (nur auf dem iPhone).
struct MeasuresScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(\.theme) private var theme
    @Query(sort: \BodyMeasure.date, order: .reverse) private var measures: [BodyMeasure]
    @State private var input = ""

    var body: some View {
        List {
            Section {
                HStack {
                    TextField(T("measures.weight"), text: $input).keyboardType(.decimalPad)
                    Button(T("measures.add")) {
                        guard let value = NumberCell.parse(input), value > 20, value < 400 else { return }
                        context.insert(BodyMeasure(weightKg: value))
                        try? context.save()
                        input = ""
                    }
                    .disabled(NumberCell.parse(input) == nil)
                }
            } footer: {
                Text(T("measures.footer"))
            }
            if measures.count > 1 {
                Section {
                    Chart(measures) { m in
                        LineMark(x: .value(T("detail.date"), m.date), y: .value(T("measures.weight"), m.weightKg))
                            .foregroundStyle(theme.accent)
                    }
                    .chartYScale(domain: .automatic(includesZero: false))
                    .frame(height: 160)
                }
            }
            Section {
                ForEach(measures) { m in
                    LabeledContent(m.date.formatted(date: .abbreviated, time: .omitted), value: T("volume.kg", LogMath.kg(m.weightKg)))
                }
                .onDelete { offsets in
                    for index in offsets { context.delete(measures[index]) }
                    try? context.save()
                }
            }
        }
        .navigationTitle(T("me.measures"))
    }
}
