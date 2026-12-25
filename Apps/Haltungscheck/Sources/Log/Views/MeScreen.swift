import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Reiter „Ich“: groß, was insgesamt bewegt wurde, darunter drei Gruppen von Zeilen (Auswertung, Technik, Einstellungen).
/// Das Abo steht als ruhige Zeile darüber.
struct MeScreen: View {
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

    private var goal: Int { WeeklyGoal.value(plan: planStore.plan, stored: storedGoal) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    total
                    if !core.purchases.hasAccess { plusRow }
                    results
                    technique
                    options
                    Text(Features.aiPhotoCheck ? T("me.footer") : T("me.footer.video"))
                        .font(Brand.font(.footnote))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 20)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.me"))
            .navigationBarTitleDisplayMode(.inline)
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

    // MARK: Insgesamt bewegt

    private var total: some View {
        let volume = workouts.reduce(0.0) { $0 + $1.volume }
        return VStack(alignment: .leading, spacing: 2) {
            if workouts.isEmpty {
                LoadBar(plates: [], bend: 0, style: .large, colors: .app)
                    .frame(height: 120)
                Text(T("workout.empty.title"))
                    .font(Brand.heading(.title))
                    .foregroundStyle(Brand.ink)
            } else {
                Text(volume > 0 ? LogMath.volume(volume) : "\(workouts.count)")
                    .font(Brand.big(64))
                    .monospacedDigit()
                    .foregroundStyle(Brand.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                Text(totalText(volume))
                    .font(Brand.font(.body))
                    .foregroundStyle(Brand.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.top, 8)
        .padding(.bottom, 12)
        .accessibilityElement(children: .combine)
    }

    private func totalText(_ volume: Double) -> String {
        guard volume > 0 else { return T("history.workouts") }
        return workouts.count == 1 ? T("me.moved.one") : T("me.moved", workouts.count)
    }

    // MARK: Gruppen

    private func groupTitle(_ text: String) -> some View {
        Text(text)
            .font(Brand.heading(.title3))
            .foregroundStyle(Brand.ink)
            .accessibilityAddTraits(.isHeader)
            .padding(.top, 28)
            .padding(.bottom, 4)
    }

    private var results: some View {
        let used = Set(workouts.flatMap { $0.entries.map(\.liftID) }).count
        let weight = measures.first(where: { $0.measureKind == .weight })
        return VStack(alignment: .leading, spacing: 0) {
            groupTitle(T("me.group.results"))
            NavigationLink { StatsScreen() } label: { RegisterRow(title: T("me.stats")) }
            Divider().overlay(Brand.line)
            NavigationLink { LiftsListScreen() } label: { RegisterRow(title: T("me.lifts"), value: used > 0 ? "\(used)" : "") }
            Divider().overlay(Brand.line)
            NavigationLink { MeasuresScreen() } label: {
                RegisterRow(title: T("me.measures.short"), value: weight.map { WeightUnit.current.format($0.weightKg) } ?? "")
            }
            Divider().overlay(Brand.line)
            NavigationLink { CalendarScreen() } label: {
                RegisterRow(title: T("me.calendar"), value: Date.now.formatted(.dateTime.month(.wide).locale(AppLanguage.locale)))
            }
        }
        .buttonStyle(.plain)
    }

    private var technique: some View {
        let open = ProgressMath.openFaults(checks).count
        return VStack(alignment: .leading, spacing: 0) {
            groupTitle(T("me.technique"))
            Button { sheet = .faults } label: {
                RegisterRow(title: T("me.faults"), value: open > 0 ? T("me.tech.open", open) : "")
            }
            Divider().overlay(Brand.line)
            Button { sheet = .techniqueProgress } label: {
                RegisterRow(title: T("me.techprogress"), value: checks.isEmpty ? "" : T("me.tech.checks", checks.count))
            }
        }
        .buttonStyle(.plain)
    }

    private var options: some View {
        VStack(alignment: .leading, spacing: 0) {
            groupTitle(T("me.settings"))
            Menu {
                Picker(T("me.goal.change"), selection: Binding(get: { goal }, set: { setGoal($0) })) {
                    ForEach(1...7, id: \.self) { value in
                        Text(T("me.goal.option", value)).tag(value)
                    }
                }
            } label: {
                RegisterRow(title: T("me.goal"), value: T("me.goal.option", goal))
            }
            Divider().overlay(Brand.line)
            unitRow
            Divider().overlay(Brand.line)
            NavigationLink { LanguageScreen() } label: { RegisterRow(title: T("me.language"), value: languageName) }
            Divider().overlay(Brand.line)
            NavigationLink { BackupScreen() } label: { RegisterRow(title: T("backup.title")) }
            Divider().overlay(Brand.line)
            Button { sheet = .settings } label: { RegisterRow(title: T("me.settings.more")) }
        }
        .buttonStyle(.plain)
    }

    private var languageName: String {
        AppLanguage.all.first { $0.code == AppLanguage.effective }?.name ?? ""
    }

    /// „Einheit: kg / lb“ mit zwei Feldern zum Antippen; wirkt sofort auf alle Gewichte (gespeichert bleibt kg).
    private var unitRow: some View {
        HStack(spacing: 12) {
            Text(T("me.unit"))
                .font(Brand.font(.body))
                .foregroundStyle(Brand.ink)
            Spacer(minLength: 4)
            Picker(T("me.unit"), selection: $unitRaw) {
                ForEach(WeightUnit.allCases) { unit in
                    Text(unit.symbol).tag(unit.rawValue)
                }
            }
            .pickerStyle(.segmented)
            .frame(width: 120)
        }
        .frame(minHeight: 54)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    /// Abo: eine Zeile, kein Kasten.
    private var plusRow: some View {
        Button {
            core.isPaywallPresented = true
        } label: {
            HStack(spacing: 8) {
                Text(Features.aiPhotoCheck ? T("me.plus.line") : T("me.plus.line.diary"))
                    .font(Brand.font(.body, weight: .medium))
                    .foregroundStyle(Brand.accentText)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 4)
                Image(systemName: "chevron.right").font(.footnote).foregroundStyle(.tertiary).accessibilityHidden(true)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("me.plus"))
    }
}

/// Zeile auf „Ich“: Name links, Wert rechts in Grau, Pfeil.
struct RegisterRow: View {
    let title: String
    var value: String = ""

    var body: some View {
        HStack(spacing: 10) {
            AdaptiveStack(spacing: 4, vertical: .firstTextBaseline) {
                Text(title)
                    .font(Brand.font(.body))
                    .foregroundStyle(Brand.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if !value.isEmpty {
                    Text(value)
                        .font(Brand.font(.body))
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "chevron.right")
                .font(.footnote)
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 6)
        .frame(minHeight: 54)
        .contentShape(Rectangle())
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .accessibilityElement(children: .combine)
    }
}

/// Statistik (Entwurf Statistik-2, „Drei Diagramme untereinander“): Zeitraum 4 Wo. · 3 Mon. · Jahr · Alles; Wochen-Diagramm
/// mit Kennzahl Volumen · Dauer · Wiederholungen · Trainings (Soll 6b), Achse und Veränderung in Prozent, Sätze je Muskel
/// mit Prozent, Rekorde mit Datum. Ganzer Zeitraum gratis.
struct StatsScreen: View {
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
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Karte „je Woche“: Umschalter für die Kennzahl, Säulen mit y-Achse (Volumen in Tonnen bzw. Tausend lb, Dauer in Minuten,
/// Wiederholungen, Trainings), aktuelle Woche in Akzentfarbe, Chip mit Veränderung zum Zeitraum davor.
struct VolumeCard: View {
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
        let all = LogMath.weeklyMetric(workouts, metric: metric, custom: custom, weeks: comparable ? weeks * 2 + 1 : weeks)
        let visible = Array(all.suffix(weeks))
        let points: [VolumePoint] = visible.enumerated().map { index, item in
            VolumePoint(week: item.week, value: shown(item.value), current: index == visible.count - 1)
        }
        let change: Int? = comparable ? LogMath.fullWeeksChange(all, weeks: weeks, firstWorkout: workouts.last?.start) : nil
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Picker(T("stats.metric"), selection: $metric) {
                    ForEach(LogMath.WeeklyMetric.allCases) { item in
                        Text(label(item)).tag(item)
                    }
                }
                .pickerStyle(.segmented)
                HStack(alignment: .firstTextBaseline) {
                    Text(title).font(Brand.heading(.title3)).foregroundStyle(Brand.ink)
                    Spacer(minLength: 4)
                    if let change {
                        Text(T("stats.change", change > 0 ? "+\(change)" : "\(change)"))
                            .font(Brand.number(.title2))
                            .monospacedDigit()
                            .foregroundStyle(change > 0 ? Brand.accentText : Brand.ink)
                    }
                }
                Chart(points) { point in
                    BarMark(x: .value(T("stats.week"), point.week, unit: .weekOfYear),
                            y: .value(title, point.value))
                        .foregroundStyle(point.current ? Brand.accent : Brand.ink)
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
    let workouts: [Workout]
    let custom: [CustomLift]
    let days: Int

    var body: some View {
        let muscles = LogMath.muscleSets(workouts, custom: custom, days: days)
        let totalSets = max(muscles.reduce(0) { $0 + $1.sets }, 1)
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("stats.muscles")).font(Brand.heading(.title3)).foregroundStyle(Brand.ink)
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
                    .font(Brand.font(.subheadline))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2, style: .continuous).fill(Brand.surface2)
                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .fill(Brand.ink)
                        .frame(width: max(geo.size.width * share, 3))
                }
            }
            .frame(height: 8)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Rekorde: Stange, Übung, Datum, Gewicht; Tipp öffnet die Übungs-Seite.
struct RecordsCard: View {
    let workouts: [Workout]
    let custom: [CustomLift]

    var body: some View {
        let liftIDs = Array(Set(workouts.flatMap { $0.entries.map(\.liftID) }))
        let bests = liftIDs.map { (id: $0, records: LogMath.records(liftID: $0, in: workouts)) }
            .filter { $0.records.heaviest > 0 }
            .sorted { ($0.records.heaviestDate ?? .distantPast) > ($1.records.heaviestDate ?? .distantPast) }
        Card {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("stats.records")).font(Brand.heading(.title3)).foregroundStyle(Brand.ink)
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
            LiftBar(kg: kg, equipment: LiftLibrary.lift(liftID, custom: custom).equipment)
                .frame(width: 74, height: 34)
            VStack(alignment: .leading, spacing: 2) {
                Text(LiftLibrary.lift(liftID, custom: custom).name)
                    .font(Brand.font(.body, weight: .medium))
                    .foregroundStyle(Brand.ink)
                    .multilineTextAlignment(.leading)
                if let date {
                    Text(date.text(date: .abbreviated, time: .omitted)).font(.caption).foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 4)
            Text(WeightUnit.current.format(kg))
                .font(Brand.number(.title3))
                .monospacedDigit()
                .foregroundStyle(Brand.ink)
                .lineLimit(1)
                .fixedSize()
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Alle Übungen mit Suche; Tipp öffnet die Übungs-Seite.
struct LiftsListScreen: View {
    @Environment(WorkoutSession.self) private var session
    @Environment(\.modelContext) private var context
    @Query(sort: \CustomLift.created) private var custom: [CustomLift]
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    @State private var search = ""
    @State private var deleting: CustomLift?

    var body: some View {
        let used = Set(workouts.flatMap { $0.entries.map(\.liftID) })
        let heaviest = heaviestKg
        let lifts = LiftLibrary.allLifts(custom: custom).filter { search.isEmpty || ExerciseLibrary.normalize($0.name).contains(ExerciseLibrary.normalize(search)) }
        List {
            ForEach(lifts) { lift in
                NavigationLink(value: LiftRoute(id: lift.id)) {
                    HStack {
                        Text(lift.name)
                        Spacer()
                        if let kg = heaviest[lift.id] {
                            Text(WeightUnit.current.format(kg)).monospacedDigit().foregroundStyle(.secondary)
                        } else if used.contains(lift.id) {
                            Text(T("lifts.used")).font(Brand.font(.subheadline)).foregroundStyle(.secondary)
                        }
                    }
                }
                .swipeActions {
                    if lift.isCustom, let own = custom.first(where: { $0.liftID == lift.id }) {
                        Button(T("routine.delete")) { deleting = own }.tint(.red)
                    }
                }
            }
        }
        .searchable(text: $search, prompt: T("picker.search"))
        .navigationTitle(T("me.lifts"))
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog(T("routine.delete.q", deleting?.name ?? ""), isPresented: Binding(
            get: { deleting != nil }, set: { if !$0 { deleting = nil } }
        ), titleVisibility: .visible) {
            Button(T("routine.delete"), role: .destructive) {
                if let deleting {
                    remove(deleting)
                }
                deleting = nil
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("lift.delete.msg"))
        }
    }

    /// Schwerster erledigter Arbeitssatz je Übung (kg).
    private var heaviestKg: [String: Double] {
        var result: [String: Double] = [:]
        for list in LiftLoad.byWorkout(workouts).values {
            for item in list {
                if let kg = item.kg { result[item.liftID] = max(result[item.liftID] ?? 0, kg) }
            }
        }
        return result
    }

    /// Kommt die Übung in einem Training oder einer Routine vor, wird sie nur ausgeblendet, damit ihr Name dort bleibt.
    private func remove(_ lift: CustomLift) {
        let routines = (try? context.fetch(FetchDescriptor<Routine>())) ?? []
        let id = lift.liftID
        let inHistory = workouts.contains { workout in workout.entries.contains { $0.liftID == id } }
        let inRoutine = routines.contains { routine in routine.items.contains { $0.liftID == id } }
        let inCurrent = (session.current?.entries ?? []).contains { $0.liftID == id }
        if inHistory || inRoutine || inCurrent { lift.hidden = true } else { context.delete(lift) }
        try? context.save()
    }
}

/// Monatskalender mit Trainingstagen und Liste darunter.
struct CalendarScreen: View {
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    @Query private var custom: [CustomLift]
    @State private var month = Calendar.current.dateInterval(of: .month, for: .now)?.start ?? .now

    var body: some View {
        let calendar = Calendar.current
        let inMonth = workouts.filter { calendar.isDate($0.start, equalTo: month, toGranularity: .month) }
        let lifted = LiftLoad.byWorkout(workouts)
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Button { shift(-1) } label: { Image(systemName: "chevron.left").frame(width: 44, height: 44) }
                        .accessibilityLabel(T("calendar.prev"))
                    Spacer()
                    Text(month.formatted(.dateTime.month(.wide).year().locale(AppLanguage.locale))).font(Brand.heading(.title3))
                    Spacer()
                    Button { shift(1) } label: { Image(systemName: "chevron.right").frame(width: 44, height: 44) }
                        .accessibilityLabel(T("calendar.next"))
                }
                MonthGrid(month: month, trainedDays: Set(inMonth.map { calendar.startOfDay(for: $0.start) }))
                Text(T("calendar.count", inMonth.count)).font(Brand.font(.subheadline)).foregroundStyle(.secondary)
                ForEach(inMonth) { workout in
                    NavigationLink {
                        WorkoutDetailView(workout: workout)
                    } label: {
                        TimelineRow(workout: workout, lifted: lifted[workout.id] ?? [], custom: custom)
                    }
                    .buttonStyle(.plain)
                    Divider().overlay(Brand.line)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .screenBackground()
        .navigationTitle(T("me.calendar"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func shift(_ months: Int) {
        if let next = Calendar.current.date(byAdding: .month, value: months, to: month) { month = next }
    }
}

struct MonthGrid: View {
    let month: Date
    let trainedDays: Set<Date>

    var body: some View {
        let calendar = Calendar.current
        let days = calendar.range(of: .day, in: .month, for: month)?.count ?? 30
        let weekday = calendar.component(.weekday, from: month)
        let leading = (weekday - calendar.firstWeekday + 7) % 7
        let names = AppLanguage.calendar.veryShortStandaloneWeekdaySymbols
        let symbols = Array(names[(calendar.firstWeekday - 1)...]) + Array(names[..<(calendar.firstWeekday - 1)])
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
                        .foregroundStyle(trained ? Brand.page : Brand.ink)
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background(trained ? Brand.ink : Color.clear, in: Circle())
                        .accessibilityLabel(date.text(date: .long, time: .omitted) + (trained ? ", " + T("streak.day.yes") : ""))
                }
            }
        }
    }
}

/// Körpermaße eintragen (nur auf dem iPhone): Körpergewicht wie bisher, dazu freiwillig Körperfett und Umfänge (Soll 6b).
/// Liste je Art mit kleinem Verlaufs-Diagramm. Gewicht in kg/lb, Umfänge in cm bzw. bei lb in Zoll; gespeichert in kg, %, cm.
struct MeasuresScreen: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \BodyMeasure.date, order: .reverse) private var measures: [BodyMeasure]
    @State private var input = ""
    @State private var kind: BodyMeasureKind = .weight
    @State private var day = Date.now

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
                DatePicker(T("detail.date"), selection: $day, in: ...Date.now, displayedComponents: .date)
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
        .navigationBarTitleDisplayMode(.inline)
    }

    /// Heute gilt die aktuelle Uhrzeit, ein nachgetragener Tag zählt ab Mittag.
    static func stamp(_ day: Date, now: Date = .now, calendar: Calendar = .current) -> Date {
        if calendar.isDate(day, inSameDayAs: now) { return now }
        return calendar.date(bySettingHour: 12, minute: 0, second: 0, of: day) ?? day
    }

    private func add() {
        // Eingabe in der gewählten Einheit, gespeichert in kg, % oder cm.
        guard let value = parsed else { return }
        context.insert(BodyMeasure(date: Self.stamp(day), kind: kind, value: value))
        try? context.save()
        input = ""
    }

    private func section(_ item: BodyMeasureKind, entries: [BodyMeasure]) -> some View {
        Section {
            if entries.count > 1 {
                Chart(entries) { m in
                    LineMark(x: .value(T("detail.date"), m.date),
                             y: .value(item.title, item.value(m.weightKg, unit: unit)))
                        .foregroundStyle(Brand.ink)
                }
                .chartYScale(domain: .automatic(includesZero: false))
                .frame(height: 140)
                .accessibilityLabel(T("measures.chart.a11y", item.title))
            }
            ForEach(entries) { m in
                LabeledContent(m.date.text(date: .abbreviated, time: .omitted), value: item.format(m.weightKg, unit: unit))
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
