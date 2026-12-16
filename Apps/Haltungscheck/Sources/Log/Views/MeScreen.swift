import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Reiter „Ich“ (Entwurf Ich-3, „Wochenziel und Kacheln“): Karte mit Fortschrittsring für das Wochenziel, Serie und Gesamtzahl,
/// darunter sechs große Kacheln, weitere Zeilen (Technik-Verlauf, Sprache, Export) und das Abo nur als kleine Zeile am Ende.
struct MeScreen: View {
    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(CoreServices.self) private var core
    @Environment(PlanStore.self) private var planStore
    @Environment(TechniqueLauncher.self) private var launcher
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    @Query private var custom: [CustomLift]
    @Query(sort: \BodyMeasure.date, order: .reverse) private var measures: [BodyMeasure]
    @Query(sort: \TechniqueCheck.date, order: .reverse) private var checks: [TechniqueCheck]
    @AppStorage(WeeklyGoal.storageKey) private var storedGoal = 3
    /// Gewichts-Einheit für Anzeige und Eingabe; die Daten bleiben in kg gespeichert.
    @AppStorage(WeightUnit.storageKey) private var unitRaw = WeightUnit.defaultUnit.rawValue

    enum Sheet: String, Identifiable {
        case faults, techniqueProgress, settings
        var id: String { rawValue }
    }
    @State private var sheet: Sheet?
    @State private var pendingCheck: Exercise??
    @State private var exportURL: URL?

    private var goal: Int { WeeklyGoal.value(plan: planStore.plan, stored: storedGoal) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    goalCard
                    tileGrid
                    moreRows
                    Text(Features.aiPhotoCheck ? T("me.footer") : T("me.footer.video"))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    if !core.purchases.hasAccess {
                        plusLine
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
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

    private func setGoal(_ value: Int) {
        storedGoal = value
        if planStore.plan != nil {
            planStore.plan?.sessionsPerWeek = value
        }
    }

    // MARK: Wochenziel

    private var goalCard: some View {
        let done = WeeklyGoal.doneThisWeek(workouts)
        let left = max(goal - done, 0)
        let streak = LogMath.weekStreak(workouts)
        return VStack(alignment: .leading, spacing: 12) {
            // Hantel-Wochenziel (Grundstil Wettkampfscheibe, SOLL.md 7b): je Training eine Scheibe, dazu die Tafel-Zahl.
            HStack(alignment: .center, spacing: 12) {
                BarbellGoal(done: done, goal: goal)
                    .frame(height: 58)
                    .frame(maxWidth: 240)
                VStack(alignment: .trailing, spacing: 0) {
                    Text(verbatim: "\(done)/\(goal)")
                        .font(Brand.number(.title))
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    Text(T("me.goal.week").uppercased())
                        .font(Brand.label())
                        .foregroundStyle(.secondary)
                }
                .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline) {
                    Text(T("me.goal")).font(Brand.heading(.headline))
                    Spacer(minLength: 4)
                    Menu {
                        Picker(T("me.goal.change"), selection: Binding(get: { goal }, set: { setGoal($0) })) {
                            ForEach(1...7, id: \.self) { value in
                                Text(T("me.goal.option", value)).tag(value)
                            }
                        }
                    } label: {
                        Image(systemName: "slider.horizontal.3")
                            .font(.body.weight(.bold))
                            .foregroundStyle(Brand.accentText)
                            .frame(minWidth: 36, minHeight: 32)
                    }
                    .accessibilityLabel(T("me.goal.change"))
                }
                Text(goalText(left: left))
                    .font(Brand.font(.subheadline))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                SmallChip(text: streak == 1 ? T("streak.one") : T("streak.many", streak), systemImage: "flame.fill")
                Text(T("me.total", workouts.count))
                    .font(Brand.font(.caption, weight: .semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }

    private func goalText(left: Int) -> String {
        if left == 0 { return T("me.goal.done") }
        return left == 1 ? T("me.goal.left.one") : T("me.goal.left", left)
    }

    // MARK: Zahlenregister (Entwurf Ich-3, Astra Runde 1: Kacheln → Liste mit rechtsbündigen Zahlen)

    private var tileGrid: some View {
        let open = ProgressMath.openFaults(checks).count
        let used = Set(workouts.flatMap { $0.entries.map(\.liftID) }).count
        let total = workouts.reduce(0.0) { $0 + $1.volume }
        return VStack(spacing: 0) {
            NavigationLink { StatsScreen() } label: {
                RegisterRow(title: T("me.stats"), value: LogMath.volume(total))
            }
            Divider().overlay(Brand.line)
            NavigationLink { LiftsListScreen() } label: {
                RegisterRow(title: T("me.lifts"), value: "\(used)")
            }
            Divider().overlay(Brand.line)
            NavigationLink { MeasuresScreen() } label: {
                RegisterRow(title: T("me.measures.short"),
                            value: measures.first(where: { $0.measureKind == .weight })
                                .map { WeightUnit.current.format($0.weightKg) } ?? "–")
            }
            Divider().overlay(Brand.line)
            NavigationLink { CalendarScreen() } label: {
                RegisterRow(title: T("me.calendar"), value: Date.now.formatted(.dateTime.month(.abbreviated)))
            }
            Divider().overlay(Brand.line)
            Button { sheet = .faults } label: {
                // Sachlich statt Alarm (Astra: kein rotes „2 OFFEN“): Anzahl Hinweise in normaler Farbe.
                RegisterRow(title: T("me.technique"),
                            value: open > 0 ? T("me.tech.open", open) : T("me.tech.checks", checks.count))
            }
            Divider().overlay(Brand.line)
            Button { sheet = .settings } label: {
                RegisterRow(title: T("me.settings"), value: "")
            }
        }
        .buttonStyle(.plain)
        .cardSurface()
    }

    // MARK: Weitere Zeilen

    private var moreRows: some View {
        VStack(spacing: 0) {
            Button { sheet = .techniqueProgress } label: { row(T("me.techprogress"), "chart.line.uptrend.xyaxis") }
                .buttonStyle(.plain)
            Divider().padding(.leading, 52)
            NavigationLink { LanguageScreen() } label: { row(T("me.language"), "globe") }
                .buttonStyle(.plain)
            Divider().padding(.leading, 52)
            unitRow
            if let exportURL {
                Divider().padding(.leading, 52)
                ShareLink(item: exportURL) { row(T("me.export"), "tablecells") }
                    .buttonStyle(.plain)
            }
        }
        .cardSurface()
    }

    private func row(_ title: String, _ symbol: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.body.weight(.bold))
                .foregroundStyle(Brand.accentText)
                .frame(width: 28)
            Text(title)
                .font(Brand.font(.body))
                .foregroundStyle(.primary)
                .multilineTextAlignment(.leading)
            Spacer(minLength: 4)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.bold))
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 12)
        .frame(minHeight: 50)
        .contentShape(Rectangle())
    }

    /// „Einheit: kg / lb“ mit zwei Feldern zum Antippen; wirkt sofort auf alle Gewichte (gespeichert bleibt kg).
    private var unitRow: some View {
        HStack(spacing: 12) {
            Image(systemName: "scalemass")
                .font(.body.weight(.bold))
                .foregroundStyle(Brand.accentText)
                .frame(width: 28)
                .accessibilityHidden(true)
            Text(T("me.unit"))
                .font(Brand.font(.body))
                .foregroundStyle(.primary)
            Spacer(minLength: 4)
            Picker(T("me.unit"), selection: $unitRaw) {
                ForEach(WeightUnit.allCases) { unit in
                    Text(unit.symbol).tag(unit.rawValue)
                }
            }
            .pickerStyle(.segmented)
            .frame(width: 120)
        }
        .padding(.horizontal, 12)
        .frame(minHeight: 50)
    }

    /// Kleine Abo-Zeile am Ende statt eines auffälligen Kastens.
    private var plusLine: some View {
        Button {
            core.isPaywallPresented = true
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "sparkles").foregroundStyle(Brand.accentText)
                Text(Features.aiPhotoCheck ? T("me.plus.line") : T("me.plus.line.diary"))
                    .font(Brand.font(.footnote, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 4)
                Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(.tertiary)
            }
            .padding(.vertical, 8)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("me.plus"))
    }
}

/// Zeile im Zahlenregister „Ich“: Name links, Tafel-Zahl rechtsbündig, Pfeil.
struct RegisterRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(title)
                .font(Brand.font(.body, weight: .semibold))
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            Text(value)
                .font(Brand.number(.title3))
                .monospacedDigit()
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.bold))
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 16)
        .frame(minHeight: 52)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Kachel im Raster „Ich“: Symbol in heller Akzent-Fläche, Name, kleine Zahl.
struct MeTile: View {
    @Environment(\.theme) private var theme
    let title: String
    let symbol: String
    let detail: String
    var highlighted = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: symbol)
                .font(.headline.weight(.bold))
                .foregroundStyle(Brand.accentText)
                .frame(width: 36, height: 36)
                .background(theme.accent.opacity(0.16), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
            Text(title)
                .font(Brand.font(.subheadline, weight: .bold))
                .foregroundStyle(.primary)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
            Text(detail)
                .font(Brand.font(.caption, weight: highlighted ? .bold : .regular))
                .foregroundStyle(highlighted ? Brand.accentText : Color.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 112, alignment: .topLeading)
        .cardSurface()
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Statistik (Entwurf Statistik-2, „Drei Diagramme untereinander“): Zeitraum 4 Wo. · 3 Mon. · Jahr · Alles; Wochen-Diagramm
/// mit Kennzahl Volumen · Dauer · Wiederholungen · Trainings (Soll 6b), Achse und Veränderung in Prozent, Sätze je Muskel
/// mit Prozent, Rekorde mit Datum. Ganzer Zeitraum gratis.
struct StatsScreen: View {
    @Environment(\.theme) private var theme
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    @Query private var custom: [CustomLift]

    enum Period: String, CaseIterable, Identifiable {
        case weeks4, months3, year, all
        var id: String { rawValue }
        var title: String { T("stats.span.\(rawValue)") }
    }

    @State private var period: Period = .weeks4
    @State private var metric: LogMath.WeeklyMetric = .volume

    /// Zahl der Wochen im gewählten Zeitraum (bei „Alles“ seit dem ersten Training, höchstens fünf Jahre).
    private func weekCount(_ period: Period) -> Int {
        switch period {
        case .weeks4: return 4
        case .months3: return 13
        case .year: return 52
        case .all:
            guard let first = workouts.last?.start else { return 4 }
            let days = Calendar.current.dateComponents([.day], from: first, to: .now).day ?? 0
            return min(max(days / 7 + 1, 4), 260)
        }
    }

    var body: some View {
        let weeks = weekCount(period)
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Picker(T("stats.span"), selection: $period) {
                    ForEach(Period.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)
                VolumeCard(workouts: workouts, custom: custom, weeks: weeks, comparable: period != .all, metric: $metric)
                MuscleCard(workouts: workouts, custom: custom, days: weeks * 7)
                RecordsCard(workouts: workouts, custom: custom)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .screenBackground()
        .navigationTitle(T("me.stats"))
    }
}

/// Karte „je Woche“: Umschalter für die Kennzahl, Säulen mit y-Achse (Volumen in Tonnen bzw. Tausend lb, Dauer in Minuten,
/// Wiederholungen, Trainings), aktuelle Woche in Akzentfarbe, Chip mit Veränderung zum Zeitraum davor.
struct VolumeCard: View {
    @Environment(\.theme) private var theme
    let workouts: [Workout]
    let custom: [CustomLift]
    let weeks: Int
    let comparable: Bool
    @Binding var metric: LogMath.WeeklyMetric

    private var unit: WeightUnit { WeightUnit.current }

    /// Überschrift und Achsen-Name der Kennzahl.
    private var title: String {
        switch metric {
        case .volume: return unit == .kg ? T("stats.volume.t") : T("stats.volume.klb")
        case .duration: return T("stats.duration")
        case .reps: return T("stats.reps")
        case .workouts: return T("stats.workouts")
        }
    }

    /// Kurzer Name im Umschalter.
    private func label(_ item: LogMath.WeeklyMetric) -> String {
        switch item {
        case .volume: return T("stats.metric.volume")
        case .duration: return T("stats.metric.duration")
        case .reps: return T("stats.metric.reps")
        case .workouts: return T("stats.metric.workouts")
        }
    }

    /// Nur das Volumen hängt an der Gewichts-Einheit; die anderen Kennzahlen bleiben, wie sie sind.
    private func shown(_ raw: Double) -> Double {
        metric == .volume ? unit.thousands(raw) : raw
    }

    var body: some View {
        let all = LogMath.weeklyMetric(workouts, metric: metric, custom: custom, weeks: comparable ? weeks * 2 : weeks)
        let visible = Array(all.suffix(weeks))
        let points: [VolumePoint] = visible.enumerated().map { index, item in
            VolumePoint(week: item.week, value: shown(item.value), current: index == visible.count - 1)
        }
        let change: Int? = comparable ? LogMath.percentChange(all.map { $0.value }, weeks: weeks) : nil
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Picker(T("stats.metric"), selection: $metric) {
                    ForEach(LogMath.WeeklyMetric.allCases) { item in
                        Text(label(item)).tag(item)
                    }
                }
                .pickerStyle(.segmented)
                HStack(alignment: .firstTextBaseline) {
                    Text(title).font(Brand.font(.headline))
                    Spacer(minLength: 4)
                    if let change {
                        SmallChip(text: T("stats.change", change > 0 ? "+\(change)" : "\(change)"), highlighted: change >= 0)
                    }
                }
                Chart(points) { point in
                    BarMark(x: .value(T("stats.week"), point.week, unit: .weekOfYear),
                            y: .value(title, point.value))
                        .foregroundStyle(point.current ? Brand.accentText : Color.gray.opacity(0.55))
                }
                .chartYAxis {
                    AxisMarks(position: .leading, values: .automatic(desiredCount: 3))
                }
                .frame(height: 190)
                .accessibilityLabel(T("stats.chart.a11y", title))
                if metric == .reps {
                    Text(T("stats.reps.d")).font(.caption).foregroundStyle(.secondary)
                }
                if change != nil {
                    Text(T("stats.change.d")).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
    }
}

/// Ein Balken im Wochen-Diagramm (Wert in der Einheit der gewählten Kennzahl).
struct VolumePoint: Identifiable {
    let week: Date
    let value: Double
    let current: Bool
    var id: Date { week }
}

/// Karte „Sätze je Muskel“: waagrechte Balken mit Prozent.
struct MuscleCard: View {
    @Environment(\.theme) private var theme
    let workouts: [Workout]
    let custom: [CustomLift]
    let days: Int

    var body: some View {
        let muscles = LogMath.muscleSets(workouts, custom: custom, days: days)
        let totalSets = max(muscles.reduce(0) { $0 + $1.sets }, 1)
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("stats.muscles")).font(Brand.font(.headline))
                if muscles.isEmpty {
                    Text(T("liftpage.empty.msg")).foregroundStyle(.secondary)
                } else {
                    ForEach(muscles, id: \.muscle) { item in
                        muscleRow(item.muscle, sets: item.sets, share: Double(item.sets) / Double(totalSets))
                    }
                }
            }
        }
    }

    private func muscleRow(_ muscle: MuscleGroup, sets: Int, share: Double) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(muscle.title).font(Brand.font(.subheadline))
                Spacer()
                Text(T("stats.sets.share", sets, Int((share * 100).rounded())))
                    .font(Brand.font(.subheadline, weight: .bold))
                    .monospacedDigit()
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2, style: .continuous).fill(Color.secondary.opacity(0.15))
                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .fill(theme.accent)
                        .frame(width: max(geo.size.width * share, 3))
                }
            }
            .frame(height: 8)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Karte „Rekorde“: Pokal, Übung, Wert, Datum; Tipp öffnet die Übungs-Seite.
struct RecordsCard: View {
    @Environment(\.theme) private var theme
    let workouts: [Workout]
    let custom: [CustomLift]

    var body: some View {
        let liftIDs = Array(Set(workouts.flatMap { $0.entries.map(\.liftID) }))
        let bests = liftIDs.map { (id: $0, records: LogMath.records(liftID: $0, in: workouts)) }
            .filter { $0.records.heaviest > 0 }
            .sorted { ($0.records.heaviestDate ?? .distantPast) > ($1.records.heaviestDate ?? .distantPast) }
        Card {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("stats.records")).font(Brand.font(.headline))
                if bests.isEmpty {
                    Text(T("liftpage.empty.msg")).foregroundStyle(.secondary).padding(.top, 6)
                }
                ForEach(Array(bests.prefix(8).enumerated()), id: \.element.id) { index, item in
                    if index > 0 { Divider() }
                    NavigationLink(value: LiftRoute(id: item.id)) {
                        recordRow(item.id, kg: item.records.heaviest, date: item.records.heaviestDate)
                    }
                    .buttonStyle(.plain)
                }
                Text(T("stats.free")).font(.caption).foregroundStyle(.secondary).padding(.top, 6)
            }
        }
    }

    private func recordRow(_ liftID: String, kg: Double, date: Date?) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "trophy.fill")
                .foregroundStyle(Brand.accentText)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(LiftLibrary.lift(liftID, custom: custom).name)
                    .font(Brand.font(.subheadline, weight: .semibold))
                    .foregroundStyle(.primary)
                if let date {
                    Text(date.formatted(date: .abbreviated, time: .omitted)).font(.caption).foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 4)
            Text(WeightUnit.current.format(kg))
                .font(theme.number(.title3))
                .monospacedDigit()
                .foregroundStyle(Brand.accentText)
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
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
                            Image(systemName: "checkmark.circle.fill").foregroundStyle(Brand.accentText)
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
                    Text(month.formatted(.dateTime.month(.wide).year())).font(Brand.heading(.title3))
                    Spacer()
                    Button { shift(1) } label: { Image(systemName: "chevron.right") }
                        .accessibilityLabel(T("calendar.next"))
                }
                Card { MonthGrid(month: month, trainedDays: Set(inMonth.map { calendar.startOfDay(for: $0.start) })) }
                Text(T("calendar.count", inMonth.count)).font(Brand.font(.subheadline)).foregroundStyle(.secondary)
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
                        .font(Brand.font(.subheadline, weight: trained ? .bold : .regular))
                        .foregroundStyle(trained ? theme.onAccent : Color.primary)
                        .frame(maxWidth: .infinity, minHeight: 32)
                        .background(trained ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Color.clear), in: Circle())
                        .accessibilityLabel(date.formatted(date: .long, time: .omitted) + (trained ? ", " + T("streak.day.yes") : ""))
                }
            }
        }
    }
}

/// Körpermaße eintragen (nur auf dem iPhone): Körpergewicht wie bisher, dazu freiwillig Körperfett und Umfänge (Soll 6b).
/// Liste je Art mit kleinem Verlaufs-Diagramm. Gewicht in kg/lb, Umfänge in cm bzw. bei lb in Zoll; gespeichert in kg, %, cm.
struct MeasuresScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(\.theme) private var theme
    @Query(sort: \BodyMeasure.date, order: .reverse) private var measures: [BodyMeasure]
    @State private var input = ""
    @State private var kind: BodyMeasureKind = .weight

    private var unit: WeightUnit { WeightUnit.current }
    /// Geprüfter Wert zum Speichern, `nil` bei leerer oder unplausibler Eingabe.
    private var parsed: Double? { kind.parse(NumberCell.parse(input), unit: unit) }

    var body: some View {
        List {
            Section {
                Picker(T("measures.kind"), selection: $kind) {
                    ForEach(BodyMeasureKind.allCases) { item in
                        Text(item.title).tag(item)
                    }
                }
                HStack {
                    TextField(T("measures.field", kind.title, kind.symbol(unit: unit)), text: $input)
                        .keyboardType(.decimalPad)
                    Button(T("measures.add")) { add() }
                        .disabled(parsed == nil)
                }
            } footer: {
                Text(T("measures.footer") + " " + T("measures.footer.units"))
            }
            ForEach(BodyMeasureKind.allCases) { item in
                let entries = measures.filter { $0.measureKind == item }
                if !entries.isEmpty {
                    section(item, entries: entries)
                }
            }
        }
        .navigationTitle(T("me.measures"))
    }

    private func add() {
        // Eingabe in der gewählten Einheit, gespeichert in kg, % oder cm.
        guard let value = parsed else { return }
        context.insert(BodyMeasure(kind: kind, value: value))
        try? context.save()
        input = ""
    }

    private func section(_ item: BodyMeasureKind, entries: [BodyMeasure]) -> some View {
        Section {
            if entries.count > 1 {
                Chart(entries) { m in
                    LineMark(x: .value(T("detail.date"), m.date),
                             y: .value(item.title, item.value(m.weightKg, unit: unit)))
                        .foregroundStyle(Brand.accentText)
                }
                .chartYScale(domain: .automatic(includesZero: false))
                .frame(height: 140)
                .accessibilityLabel(T("measures.chart.a11y", item.title))
            }
            ForEach(entries) { m in
                LabeledContent(m.date.formatted(date: .abbreviated, time: .omitted), value: item.format(m.weightKg, unit: unit))
            }
            .onDelete { offsets in
                for index in offsets where index < entries.count { context.delete(entries[index]) }
                try? context.save()
            }
        } header: {
            Text(item.title)
        }
    }
}
