import SwiftUI
import SwiftData
import PhotoCore

/// Reiter „Verlauf“: oben die Wochen-Serie mit dem Wochenziel, darunter die Zeitleiste je Monat. Über das Plus lässt sich
/// ein vergessenes Training nachtragen.
struct HistoryScreen: View {
    @Environment(\.theme) private var theme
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
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if session.current != nil {
                        ResumeCard()
                    }
                    StreakBand(workouts: workouts, goal: WeeklyGoal.value(plan: planStore.plan, stored: storedGoal))
                    if workouts.isEmpty {
                        EmptyStateView(systemImage: "list.bullet.rectangle.portrait", title: T("history.empty.title"),
                                       message: T("history.empty.msg"), actionTitle: T("history.empty.cta"), action: onStart)
                    } else {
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
                                        TimelineRow(workout: workout, records: recordCounts[workout.id] ?? 0)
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

/// Kopf des Verlaufs: große Serien-Zahl, Trainings dieser Woche und das Wochenziel als Reihe von Bögen.
struct StreakBand: View {
    let workouts: [Workout]
    let goal: Int

    var body: some View {
        let streak = LogMath.weekStreak(workouts)
        let thisWeek = WeeklyGoal.doneThisWeek(workouts)
        AdaptiveStack(spacing: 12, vertical: .bottom) {
            VStack(alignment: .leading, spacing: 0) {
                Text("\(streak)")
                    .font(Brand.big(64))
                    .monospacedDigit()
                    .foregroundStyle(Brand.ink)
                Text(streak == 1 ? T("band.weeks.one") : T("band.weeks"))
                    .font(Brand.font(.body))
                    .foregroundStyle(Brand.ink)
                Text(T("band.week", thisWeek, goal))
                    .font(Brand.font(.subheadline))
                    .foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .combine)
            Spacer(minLength: 8)
            BarbellGoal(done: thisWeek, goal: goal)
                .frame(width: 150, height: 52)
        }
        .padding(.top, 8)
    }
}

/// Zeile der Zeitleiste: Datumsspalte (Wochentag klein, Tag groß), Titel, Zahlen-Zeile, Rekord-Chip, Pfeil.
struct TimelineRow: View {
    @Environment(\.theme) private var theme
    let workout: Workout
    var records: Int = 0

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
            .frame(minWidth: 44, alignment: .leading)
            VStack(alignment: .leading, spacing: 4) {
                Text(workout.title)
                    .font(Brand.font(.body, weight: .medium))
                    .foregroundStyle(Brand.ink)
                    .lineLimit(2)
                Text(T("history.line", LogMath.duration(workout.duration), LogMath.volume(workout.volume), workout.doneSetCount))
                    .font(Brand.font(.subheadline))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
                if records > 0 {
                    Text(records == 1 ? T("history.records.one") : T("history.records", records))
                        .font(Brand.font(.subheadline, weight: .medium))
                        .foregroundStyle(Brand.record)
                }
                if let first = workout.entries.first(where: { !$0.doneSets.isEmpty }) {
                    SetArcs(sets: first.doneSets.filter { $0.kind.isWorking })
                        .frame(height: 30)
                        .frame(maxWidth: 260, alignment: .leading)
                        .padding(.top, 4)
                }
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.footnote)
                .foregroundStyle(.tertiary)
                .padding(.top, 8)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .accessibilityElement(children: .combine)
    }
}

/// Laufendes Training mit Fortsetzen; in der Pause zählt hier die Pausen-Uhr weiter, auch wenn das Training verkleinert ist.
struct ResumeCard: View {
    @Environment(WorkoutSession.self) private var session

    var body: some View {
        if let current = session.current {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(session.restEnd == nil ? T("resume.title") : T("rest.title"))
                        .font(Brand.font(.footnote))
                        .foregroundStyle(.secondary)
                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        let left = session.restRemaining(at: context.date)
                        Text(LogMath.clock(left.map { TimeInterval($0) } ?? context.date.timeIntervalSince(current.start)))
                            .font(Brand.big(44))
                            .monospacedDigit()
                            .foregroundStyle(Brand.ink)
                    }
                    Text(current.title)
                        .font(Brand.font(.body, weight: .medium))
                        .foregroundStyle(Brand.ink)
                        .lineLimit(1)
                }
                .accessibilityElement(children: .combine)
                Button(T("resume.cta")) { session.isPresented = true }
                    .buttonStyle(AccentButtonStyle(fullWidth: true))
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Brand.surface2, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        }
    }
}

/// Karte eines gespeicherten Trainings: Titel, Datum, Dauer, Volumen, Rekorde, Übungen.
struct WorkoutCard: View {
    @Environment(\.theme) private var theme
    let workout: Workout
    let custom: [CustomLift]
    var records: Int = 0

    var body: some View {
        let entries = workout.entries
        VStack(alignment: .leading, spacing: 10) {
            AdaptiveStack(spacing: 4, vertical: .firstTextBaseline) {
                Text(workout.title).font(Brand.font(.headline)).foregroundStyle(.primary)
                Spacer(minLength: 0)
                Text(workout.start.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).locale(AppLanguage.locale)))
                    .font(Brand.font(.subheadline))
                    .foregroundStyle(.secondary)
            }
            AdaptiveStack(spacing: 14) {
                Label(LogMath.duration(workout.duration), systemImage: "clock")
                Label(LogMath.volume(workout.volume), systemImage: "scalemass")
                if records > 0 {
                    Label(records == 1 ? T("history.records.one") : T("history.records", records), systemImage: "trophy").foregroundStyle(Brand.record)
                }
            }
            .font(Brand.font(.subheadline))
            .foregroundStyle(.secondary)
            .labelStyle(.titleAndIcon)
            Divider()
            VStack(alignment: .leading, spacing: 5) {
                ForEach(entries.prefix(4)) { entry in
                    let lift = LiftLibrary.lift(entry.liftID, custom: custom)
                    AdaptiveStack(spacing: 2) {
                        Text(T("history.sets", entry.doneSets.count, lift.name))
                            .font(Brand.font(.subheadline))
                            .foregroundStyle(.primary)
                            .lineLimit(2)
                        Spacer(minLength: 0)
                        if let best = entry.doneSets.max(by: { ($0.kg ?? 0) < ($1.kg ?? 0) }) {
                            Text(SetText.short(best, measure: lift.measure))
                                .font(Brand.font(.subheadline))
                                .foregroundStyle(.secondary)
                                .monospacedDigit()
                        }
                    }
                }
                if entries.count > 4 {
                    Text(T("history.more", entries.count - 4)).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .accessibilityElement(children: .combine)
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
    @Environment(\.theme) private var theme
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
        .confirmationDialog(T("detail.delete.q"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("detail.delete"), role: .destructive) {
                removed = true
                dismiss()
                context.delete(workout)
                try? context.save()
            }
        }
    }
}

/// Weg zur Übungs-Seite.
struct LiftRoute: Hashable {
    let id: String
}

/// Gefühl nach dem Training (1–5).
enum Feeling {
    static let symbols = ["", "cloud.rain", "cloud", "cloud.sun", "sun.max", "sparkles"]
    static func label(_ value: Int) -> String { T("feeling.\(min(max(value, 1), 5))") }
}
