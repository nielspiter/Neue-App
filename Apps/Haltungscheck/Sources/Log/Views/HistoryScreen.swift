import SwiftUI
import SwiftData
import PhotoCore

/// Reiter „Verlauf“ (Entwurf Verlauf-3, „Serien-Band und Zeitleiste“): Band in Akzentfarbe mit Wochen-Serie,
/// 12 Mini-Wochenbalken und dem nächsten Training (Starten mit einem Tipp), darunter eine dichte Zeitleiste je Monat.
struct HistoryScreen: View {
    @Environment(\.theme) private var theme
    @Environment(WorkoutSession.self) private var session
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    @Query(sort: \Routine.created) private var routines: [Routine]
    @AppStorage(WeeklyGoal.storageKey) private var storedGoal = 3

    let onStart: () -> Void

    var body: some View {
        let recordCounts = LogMath.recordCounts(workouts)
        let months = HistoryMonth.group(workouts)
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if session.current != nil {
                        ResumeCard()
                    }
                    StreakBand(workouts: workouts,
                               next: NextUp.find(routines: routines, workouts: workouts),
                               goal: WeeklyGoal.value(plan: planStore.plan, stored: storedGoal),
                               onStartNext: { routine in NextUp.start(routine, session: session, workouts: workouts) },
                               onOpenTraining: onStart)
                    if workouts.isEmpty {
                        Card {
                            EmptyStateView(systemImage: "list.bullet.rectangle.portrait", title: T("history.empty.title"),
                                           message: T("history.empty.msg"), actionTitle: T("history.empty.cta"), action: onStart)
                        }
                    } else {
                        ForEach(months) { month in
                            SectionHeader(month.title, trailing: T("history.count.month", month.workouts.count))
                            VStack(spacing: 8) {
                                ForEach(month.workouts) { workout in
                                    NavigationLink(value: workout.id) {
                                        TimelineRow(workout: workout, records: recordCounts[workout.id] ?? 0)
                                    }
                                    .buttonStyle(.plain)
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

    var title: String { id.formatted(.dateTime.month(.wide).year()) }

    static func group(_ workouts: [Workout], calendar: Calendar = .current) -> [HistoryMonth] {
        let grouped = Dictionary(grouping: workouts) { workout -> Date in
            calendar.dateInterval(of: .month, for: workout.start)?.start ?? calendar.startOfDay(for: workout.start)
        }
        return grouped
            .map { entry in HistoryMonth(id: entry.key, workouts: entry.value.sorted { $0.start > $1.start }) }
            .sorted { $0.id > $1.id }
    }
}

/// Band in Akzentfarbe: große Serien-Zahl, Wochenziel, 12 Mini-Wochenbalken und „Als Nächstes“ mit Starten.
struct StreakBand: View {
    @Environment(\.theme) private var theme
    @Environment(WorkoutSession.self) private var session
    let workouts: [Workout]
    let next: NextUp?
    let goal: Int
    let onStartNext: (Routine) -> Void
    let onOpenTraining: () -> Void

    var body: some View {
        let streak = LogMath.weekStreak(workouts)
        let thisWeek = WeeklyGoal.doneThisWeek(workouts)
        AccentBand {
            HStack(alignment: .bottom, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(streak)")
                        .font(Brand.number(.largeTitle))
                        .monospacedDigit()
                    Text(streak == 1 ? T("band.weeks.one") : T("band.weeks"))
                        .font(Brand.font(.subheadline, weight: .bold))
                    Text(T("band.week", thisWeek, goal))
                        .font(Brand.font(.caption, weight: .semibold))
                        .opacity(0.8)
                }
                .accessibilityElement(children: .combine)
                Spacer(minLength: 8)
                // Hantel-Wochenziel statt Mini-Balken (Entwurf Verlauf-3, SOLL.md 7b).
                BarbellGoal(done: thisWeek, goal: goal)
                    .frame(width: 150, height: 52)
            }
            Rectangle()
                .fill(Brand.line)
                .frame(height: 1)
            nextRow
        }
    }

    @ViewBuilder
    private var nextRow: some View {
        if let next {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("next.title").uppercased())
                        .font(Brand.font(.caption2, weight: .bold))
                        .opacity(0.8)
                    Text(next.routine.name)
                        .font(Brand.font(.headline, weight: .heavy))
                        .lineLimit(1)
                    Text(T("starter.count", next.routine.items.count))
                        .font(Brand.font(.caption, weight: .semibold))
                        .opacity(0.8)
                }
                .accessibilityElement(children: .combine)
                Spacer(minLength: 8)
                Button {
                    onStartNext(next.routine)
                } label: {
                    Label(T("routine.start"), systemImage: "play.fill")
                }
                .buttonStyle(OnAccentButtonStyle())
                .disabled(session.current != nil)
                .accessibilityLabel(T("next.start.a11y", next.routine.name))
            }
        } else {
            HStack(spacing: 12) {
                Text(T("next.none"))
                    .font(Brand.font(.subheadline, weight: .semibold))
                Spacer(minLength: 8)
                Button(T("tab.training"), action: onOpenTraining)
                    .buttonStyle(OnAccentButtonStyle())
            }
        }
    }
}

/// 12 kleine Wochenbalken (Trainings je Woche, älteste links, aktuelle Woche voll deckend).
struct MiniWeekBars: View {
    @Environment(\.theme) private var theme
    let weeks: [Int]

    var body: some View {
        let top = max(weeks.max() ?? 0, 1)
        HStack(alignment: .bottom, spacing: 3) {
            ForEach(Array(weeks.enumerated()), id: \.offset) { index, count in
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(theme.onAccent.opacity(index == weeks.count - 1 ? 1 : (count > 0 ? 0.55 : 0.2)))
                    .frame(height: 4 + 44 * CGFloat(count) / CGFloat(top))
                    .frame(maxWidth: .infinity)
            }
        }
        .frame(maxHeight: .infinity, alignment: .bottom)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("band.bars.a11y", weeks.reduce(0, +)))
    }
}

/// Zeile der Zeitleiste: Datumsspalte (Wochentag klein, Tag groß), Titel, Zahlen-Zeile, Rekord-Chip, Pfeil.
struct TimelineRow: View {
    @Environment(\.theme) private var theme
    let workout: Workout
    var records: Int = 0

    var body: some View {
        HStack(spacing: 14) {
            VStack(spacing: 0) {
                Text(workout.start.formatted(.dateTime.weekday(.abbreviated)).uppercased())
                    .font(Brand.font(.caption2, weight: .bold))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Text(workout.start.formatted(.dateTime.day()))
                    .font(theme.number(.title))
                    .monospacedDigit()
                    .foregroundStyle(.primary)
            }
            .frame(minWidth: 44)
            Rectangle()
                .fill(Color.secondary.opacity(0.25))
                .frame(width: 1)
                .frame(maxHeight: .infinity)
            VStack(alignment: .leading, spacing: 4) {
                Text(workout.title)
                    .font(Brand.font(.headline))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                Text(T("history.line", LogMath.duration(workout.duration), LogMath.volume(workout.volume), workout.doneSetCount))
                    .font(Brand.font(.subheadline))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
                if let first = workout.entries.first(where: { !$0.doneSets.isEmpty }) {
                    RepArcStrip(reps: first.doneSets.compactMap(\.reps))
                        .frame(height: 18)
                        .frame(maxWidth: 200, alignment: .leading)
                }
                if records > 0 {
                    SmallChip(text: T("history.records", records), systemImage: "trophy.fill")
                }
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.bold))
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Karte „Training läuft“ mit Fortsetzen.
struct ResumeCard: View {
    @Environment(\.theme) private var theme
    @Environment(WorkoutSession.self) private var session

    var body: some View {
        if let current = session.current {
            Button {
                session.isPresented = true
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "timer")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(theme.onAccent)
                        .frame(width: 44, height: 44)
                        .background(theme.accent, in: Circle())
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("resume.title")).font(Brand.font(.headline))
                        TimelineView(.periodic(from: .now, by: 1)) { context in
                            Text(T("resume.detail", current.title, LogMath.clock(context.date.timeIntervalSince(current.start))))
                                .font(Brand.font(.subheadline))
                                .foregroundStyle(.secondary)
                                .monospacedDigit()
                        }
                    }
                    Spacer()
                    Text(T("resume.cta")).font(Brand.font(.subheadline, weight: .semibold)).foregroundStyle(Brand.accentText)
                }
                .padding(14)
                .cardSurface(selected: true)
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("resume.cta"))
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
            HStack(alignment: .firstTextBaseline) {
                Text(workout.title).font(Brand.font(.headline)).foregroundStyle(.primary)
                Spacer()
                Text(workout.start.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated)))
                    .font(Brand.font(.subheadline))
                    .foregroundStyle(.secondary)
            }
            HStack(spacing: 14) {
                Label(LogMath.duration(workout.duration), systemImage: "clock")
                Label(LogMath.volume(workout.volume), systemImage: "scalemass")
                if records > 0 {
                    Label(T("history.records", records), systemImage: "trophy.fill").foregroundStyle(Brand.accentText)
                }
            }
            .font(Brand.font(.subheadline))
            .foregroundStyle(.secondary)
            .labelStyle(.titleAndIcon)
            Divider()
            VStack(alignment: .leading, spacing: 5) {
                ForEach(entries.prefix(4)) { entry in
                    let lift = LiftLibrary.lift(entry.liftID, custom: custom)
                    HStack {
                        Text(T("history.sets", entry.doneSets.count, lift.name))
                            .font(Brand.font(.subheadline))
                            .foregroundStyle(.primary)
                            .lineLimit(1)
                        Spacer()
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
        .accessibilityElement(children: .combine)
    }
}

/// Text für einen Satz in der gewählten Einheit: „60 kg × 8“ / „135 lb × 8“, „12 Wdh.“, „45 s“.
enum SetText {
    static func short(_ set: LoggedSet, measure: Measure) -> String {
        let reps = set.reps ?? 0
        switch measure {
        case .time:
            return T("set.text.time", reps)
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

    var body: some View {
        List {
            Section {
                LabeledContent(T("detail.date"), value: workout.start.formatted(date: .complete, time: .shortened))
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
        .navigationDestination(for: LiftRoute.self) { route in
            LiftDetailView(liftID: route.id)
        }
        .confirmationDialog(T("detail.delete.q"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("detail.delete"), role: .destructive) {
                context.delete(workout)
                try? context.save()
                dismiss()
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
