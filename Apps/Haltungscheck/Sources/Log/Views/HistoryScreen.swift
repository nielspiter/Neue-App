import SwiftUI
import SwiftData
import PhotoCore

/// Reiter „Verlauf“: oben das Wochenziel als Stange, darunter die Zeitleiste je Monat. Jede Zeile zeigt die Stangen des
/// Trainings, orange was mehr war als je zuvor. Über das Plus lässt sich ein vergessenes Training nachtragen.
struct HistoryScreen: View {
    @Environment(WorkoutSession.self) private var session
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    @Query private var custom: [CustomLift]
    @AppStorage(WeeklyGoal.storageKey) private var storedGoal = 3
    @State private var adding = false

    let onStart: () -> Void

    var body: some View {
        let recordCounts = LogMath.recordCounts(workouts, custom: custom)
        let months = HistoryMonth.group(workouts)
        let lifted = LiftLoad.byWorkout(workouts)
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if session.current != nil {
                        ResumeCard()
                    }
                    if workouts.isEmpty {
                        if session.current == nil { empty }
                    } else {
                        StreakBand(workouts: workouts, goal: WeeklyGoal.value(plan: planStore.plan, stored: storedGoal))
                        ForEach(months) { month in
                            AdaptiveStack(spacing: 4, vertical: .firstTextBaseline) {
                                Text(month.title)
                                    .font(Brand.heading(.title3))
                                    .foregroundStyle(Brand.ink)
                                    .accessibilityAddTraits(.isHeader)
                                Spacer(minLength: 0)
                                Text(T("history.count.month", month.workouts.count))
                                    .font(Brand.font(.subheadline))
                                    .foregroundStyle(.secondary)
                            }
                            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                            .padding(.top, 8)
                            VStack(spacing: 0) {
                                ForEach(month.workouts) { workout in
                                    NavigationLink(value: workout.id) {
                                        TimelineRow(workout: workout, records: recordCounts[workout.id] ?? 0,
                                                    lifted: lifted[workout.id] ?? [], custom: custom)
                                    }
                                    .buttonStyle(.plain)
                                    Divider().overlay(Brand.line)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.history"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { adding = true } label: { Image(systemName: "plus") }
                        .accessibilityLabel(T("edit.add.title"))
                }
            }
            .sheet(isPresented: $adding) { WorkoutEditor(workout: nil) }
            .navigationDestination(for: UUID.self) { id in
                if let workout = workouts.first(where: { $0.id == id }) {
                    WorkoutDetailView(workout: workout)
                }
            }
        }
    }
}

extension HistoryScreen {
    /// Noch kein Training: die leere Stange, was hier entsteht, ein Knopf.
    fileprivate var empty: some View {
        VStack(alignment: .leading, spacing: 8) {
            LoadBar(plates: [], bend: 0, style: .large, colors: .app)
                .frame(height: 150)
            Text(T("workout.empty.title"))
                .font(Brand.heading(.title))
                .foregroundStyle(Brand.ink)
            Text(T("history.empty.msg"))
                .font(Brand.font(.body))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("history.empty.cta"), action: onStart)
                .buttonStyle(AccentButtonStyle(fullWidth: true))
                .padding(.top, 16)
        }
        .padding(.top, 40)
    }
}

/// Trainings eines Kalendermonats für die Zeitleiste (neueste zuerst).
struct HistoryMonth: Identifiable {
    let id: Date
    let workouts: [Workout]

    var title: String { id.formatted(.dateTime.month(.wide).year().locale(AppLanguage.locale)) }

    static func group(_ workouts: [Workout], calendar: Calendar = .current) -> [HistoryMonth] {
        let grouped = Dictionary(grouping: workouts) { workout -> Date in
            calendar.dateInterval(of: .month, for: workout.start)?.start ?? calendar.startOfDay(for: workout.start)
        }
        return grouped
            .map { entry in HistoryMonth(id: entry.key, workouts: entry.value.sorted { $0.start > $1.start }) }
            .sorted { $0.id > $1.id }
    }
}

/// Kopf des Verlaufs: „1 von 3 Trainings diese Woche“ und das Wochenziel als Stange, je Training eine Scheibe.
struct StreakBand: View {
    let workouts: [Workout]
    let goal: Int

    var body: some View {
        let streak = LogMath.weekStreak(workouts)
        let thisWeek = WeeklyGoal.doneThisWeek(workouts)
        AdaptiveStack(spacing: 12, vertical: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("band.of", thisWeek, goal))
                    .font(Brand.heading(.title))
                    .monospacedDigit()
                    .foregroundStyle(Brand.ink)
                Text(T("band.thisweek"))
                    .font(Brand.font(.subheadline))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                if streak > 1 {
                    Text(T("streak.many", streak))
                        .font(Brand.font(.subheadline))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .accessibilityElement(children: .combine)
            Spacer(minLength: 4)
            BarbellGoal(done: thisWeek, goal: goal)
                .frame(width: 172, height: 74)
        }
        .padding(.top, 8)
    }
}

/// Zeile der Zeitleiste: Tag groß, Titel, Zahlen-Zeile und die Stangen des Trainings (orange = mehr als je zuvor).
struct TimelineRow: View {
    @Environment(\.theme) private var theme
    let workout: Workout
    var records: Int = 0
    var lifted: [LiftLoad.Lifted] = []
    var custom: [CustomLift] = []

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(alignment: .leading, spacing: 0) {
                Text(workout.start.formatted(.dateTime.day().locale(AppLanguage.locale)))
                    .font(theme.number(.title))
                    .monospacedDigit()
                    .foregroundStyle(Brand.ink)
                Text(workout.start.formatted(.dateTime.weekday(.abbreviated).locale(AppLanguage.locale)))
                    .font(Brand.font(.footnote))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            .fixedSize()
            .frame(minWidth: 40, alignment: .leading)
            VStack(alignment: .leading, spacing: 4) {
                AdaptiveStack(spacing: 4, vertical: .firstTextBaseline) {
                    Text(workout.title)
                        .font(Brand.font(.body, weight: .medium))
                        .foregroundStyle(Brand.ink)
                        .lineLimit(2)
                    Spacer(minLength: 0)
                    if records > 0 {
                        Text(records == 1 ? T("history.records.one") : T("history.records", records))
                            .font(Brand.font(.subheadline, weight: .medium))
                            .foregroundStyle(Brand.accentText)
                            .lineLimit(1)
                            .fixedSize()
                    }
                }
                Text(T("history.line", LogMath.duration(workout.duration), LogMath.volume(workout.volume), workout.doneSetCount))
                    .font(Brand.font(.subheadline))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
                    .fixedSize(horizontal: false, vertical: true)
                if !lifted.isEmpty { bars }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 14)
        .contentShape(Rectangle())
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .accessibilityElement(children: .combine)
    }

    private var bars: some View {
        HStack(spacing: 8) {
            ForEach(lifted.prefix(3)) { item in
                LiftBar(kg: item.kg, previous: item.before, equipment: LiftLibrary.lift(item.liftID, custom: custom).equipment)
                    .frame(maxWidth: 84)
                    .frame(height: 36)
            }
        }
        .padding(.top, 6)
    }
}

/// Laufendes Training mit Fortsetzen; in der Pause zählt hier die Pausen-Uhr weiter, auch wenn das Training verkleinert ist.
struct ResumeCard: View {
    @Environment(WorkoutSession.self) private var session

    var body: some View {
        if let current = session.current {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(session.restEnd == nil ? T("resume.title") : T("rest.title"))
                        .font(Brand.font(.subheadline))
                        .foregroundStyle(.secondary)
                    Text(current.title)
                        .font(Brand.heading(.title))
                        .foregroundStyle(Brand.ink)
                        .lineLimit(2)
                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        let left = session.restRemaining(at: context.date)
                        Text(LogMath.clock(left.map { TimeInterval($0) } ?? context.date.timeIntervalSince(current.start)))
                            .font(Brand.big(56))
                            .monospacedDigit()
                            .foregroundStyle(Brand.ink)
                    }
                    if !session.nextText.isEmpty {
                        Text(session.nextText)
                            .font(Brand.font(.body))
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .accessibilityElement(children: .combine)
                Button(T("resume.cta")) { session.isPresented = true }
                    .buttonStyle(AccentButtonStyle(fullWidth: true))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, 8)
        }
    }
}

/// Übungen eines gespeicherten Trainings als Zeilen: Stange, Name, bester Satz.
struct WorkoutLifts: View {
    let workout: Workout
    let lifted: [LiftLoad.Lifted]
    let custom: [CustomLift]

    var body: some View {
        let entries = workout.entries
        VStack(alignment: .leading, spacing: 0) {
            ForEach(lifted) { item in
                let lift = LiftLibrary.lift(item.liftID, custom: custom)
                let best = LogMath.bestSet(LogMath.doneSets(of: item.liftID, in: entries))
                PlannedRow(item: PlannedLift(id: UUID(), name: lift.name, equipment: lift.equipment, lastKg: item.before, todayKg: item.kg,
                                             value: best.map { SetText.short($0, measure: lift.measure) } ?? "",
                                             plus: plus(item)))
                Divider().overlay(Brand.line)
            }
        }
    }

    private func plus(_ item: LiftLoad.Lifted) -> String? {
        guard item.isMore, let kg = item.kg, let before = item.before else { return nil }
        return LoadText.plus(from: before, to: kg)
    }
}

/// Text für einen Satz in der gewählten Einheit: „60 kg × 8“ / „135 lb × 8“, „12 Wdh.“, „45 s“.
enum SetText {
    /// Dauer: bis zwei Minuten in Sekunden, darüber als „30:00 min“ bzw. „1:05:00 h“.
    static func time(_ seconds: Int) -> String {
        if seconds < 120 { return T("set.text.time", seconds) }
        return LogMath.clock(TimeInterval(seconds)) + (seconds < 3_600 ? " min" : " h")
    }

    static func short(_ set: LoggedSet, measure: Measure) -> String {
        let reps = set.reps ?? 0
        switch measure {
        case .time:
            return time(reps)
        case .reps where (set.kg ?? 0) == 0:
            return T("set.text.reps", reps)
        default:
            return T("set.text.kgreps", WeightUnit.current.format(set.kg ?? 0), reps)
        }
    }
}

/// Einzelnes gespeichertes Training mit allen Sätzen; löschen möglich.
struct WorkoutDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var custom: [CustomLift]
    let workout: Workout
    @State private var confirmDelete = false
    @State private var editing = false
    /// Nach dem Löschen nichts mehr aus dem gelöschten Training lesen, solange die Seite noch zufährt.
    @State private var removed = false

    var body: some View {
        if removed {
            Color.clear
        } else {
            details
        }
    }

    private var details: some View {
        List {
            Section {
                LabeledContent(T("detail.date"), value: workout.start.text(date: .complete, time: .shortened))
                LabeledContent(T("detail.duration"), value: LogMath.duration(workout.duration))
                LabeledContent(T("detail.volume"), value: LogMath.volume(workout.volume))
                LabeledContent(T("detail.sets"), value: "\(workout.doneSetCount)")
                if workout.feeling > 0 {
                    LabeledContent(T("detail.feeling"), value: Feeling.label(workout.feeling))
                }
                if !workout.note.isEmpty {
                    Text(workout.note).foregroundStyle(.secondary)
                }
            }
            ForEach(workout.entries) { entry in
                let lift = LiftLibrary.lift(entry.liftID, custom: custom)
                Section {
                    ForEach(Array(entry.sets.enumerated()), id: \.element.id) { index, set in
                        HStack {
                            Text(set.kind.short ?? "\(index + 1)")
                                .font(Brand.font(.subheadline, weight: .semibold))
                                .foregroundStyle(set.kind == .normal ? Color.secondary : Brand.accentText)
                                .frame(width: 28, alignment: .leading)
                            Text(SetText.short(set, measure: lift.measure)).monospacedDigit()
                            if let rpe = set.rpe {
                                Text(RPE.label(rpe))
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.secondary)
                                    .monospacedDigit()
                            }
                            Spacer()
                            if !set.done {
                                Text(T("detail.notdone")).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                    if !entry.note.isEmpty {
                        Text(entry.note).font(.footnote).foregroundStyle(.secondary)
                    }
                } header: {
                    NavigationLink(value: LiftRoute(id: entry.liftID)) {
                        Text(lift.name)
                    }
                }
            }
            Section {
                Button(T("detail.delete"), role: .destructive) { confirmDelete = true }
            }
        }
        .navigationTitle(workout.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(T("edit.open")) { editing = true }
            }
        }
        .sheet(isPresented: $editing) { WorkoutEditor(workout: workout) }
        .navigationDestination(for: LiftRoute.self) { route in
            LiftDetailView(liftID: route.id)
        }
        .confirmationDialog(T("detail.delete.q", deleteName), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("detail.delete"), role: .destructive) {
                removed = true
                dismiss()
                context.delete(workout)
                try? context.save()
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
    }

    /// Name und Tag, damit klar ist, welches Training gelöscht wird. Nach dem Löschen nichts mehr lesen.
    private var deleteName: String {
        guard !removed else { return "" }
        return workout.title + ", " + workout.start.dayMonth
    }
}

/// Weg zur Übungs-Seite.
struct LiftRoute: Hashable {
    let id: String
}

/// Gefühl nach dem Training (1–5).
enum Feeling {
    static func label(_ value: Int) -> String { T("feeling.\(min(max(value, 1), 5))") }
}
