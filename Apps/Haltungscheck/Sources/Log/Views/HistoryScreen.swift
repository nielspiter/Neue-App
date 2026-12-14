import SwiftUI
import SwiftData
import PhotoCore

/// Reiter „Verlauf“ (Entwurf Start-A1): Wochen-Serie mit Tagespunkten, darunter die eigenen Trainings als Karten.
struct HistoryScreen: View {
    @Environment(\.theme) private var theme
    @Environment(WorkoutSession.self) private var session
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    @Query private var custom: [CustomLift]

    let onStart: () -> Void

    var body: some View {
        let recordCounts = LogMath.recordCounts(workouts)
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if session.current != nil {
                        ResumeCard()
                    }
                    WeekStreakCard(workouts: workouts)
                    if workouts.isEmpty {
                        Card {
                            EmptyStateView(systemImage: "list.bullet.rectangle.portrait", title: T("history.empty.title"),
                                           message: T("history.empty.msg"), actionTitle: T("history.empty.cta"), action: onStart)
                        }
                    } else {
                        SectionHeader(T("history.workouts"), trailing: T("history.count", workouts.count))
                        ForEach(workouts) { workout in
                            NavigationLink(value: workout.id) {
                                WorkoutCard(workout: workout, custom: custom, records: recordCounts[workout.id] ?? 0)
                            }
                            .buttonStyle(.plain)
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
                        Text(T("resume.title")).font(theme.font(.headline))
                        TimelineView(.periodic(from: .now, by: 1)) { context in
                            Text(T("resume.detail", current.title, LogMath.clock(context.date.timeIntervalSince(current.start))))
                                .font(theme.font(.subheadline))
                                .foregroundStyle(.secondary)
                                .monospacedDigit()
                        }
                    }
                    Spacer()
                    Text(T("resume.cta")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(theme.accent)
                }
                .padding(14)
                .cardSurface(selected: true)
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("resume.cta"))
        }
    }
}

/// Wochen-Serie: Zahl der Wochen in Folge und Punkte für die Tage dieser Woche.
struct WeekStreakCard: View {
    @Environment(\.theme) private var theme
    let workouts: [Workout]

    var body: some View {
        let streak = LogMath.weekStreak(workouts)
        let days = LogMath.weekDays(workouts)
        Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .firstTextBaseline) {
                    Image(systemName: "flame.fill").foregroundStyle(theme.accent)
                    Text(streak == 1 ? T("streak.one") : T("streak.many", streak))
                        .font(theme.heading(.title3))
                    Spacer()
                    Text(T("streak.week", days.filter { $0.trained }.count))
                        .font(theme.font(.subheadline))
                        .foregroundStyle(.secondary)
                }
                HStack(spacing: 0) {
                    ForEach(days) { item in
                        let today = Calendar.current.isDateInToday(item.day)
                        VStack(spacing: 6) {
                            Text(item.day.formatted(.dateTime.weekday(.narrow)))
                                .font(.caption.weight(today ? .bold : .regular))
                                .foregroundStyle(today ? theme.accent : .secondary)
                            Circle()
                                .fill(item.trained ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Color.secondary.opacity(0.18)))
                                .frame(width: 26, height: 26)
                                .overlay {
                                    if item.trained {
                                        Image(systemName: "checkmark").font(.caption2.weight(.bold)).foregroundStyle(theme.onAccent)
                                    }
                                }
                        }
                        .frame(maxWidth: .infinity)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(item.day.formatted(.dateTime.weekday(.wide)) + ", " + (item.trained ? T("streak.day.yes") : T("streak.day.no")))
                    }
                }
                Text(T("streak.hint")).font(.caption).foregroundStyle(.secondary)
            }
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
                Text(workout.title).font(theme.font(.headline)).foregroundStyle(.primary)
                Spacer()
                Text(workout.start.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated)))
                    .font(theme.font(.subheadline))
                    .foregroundStyle(.secondary)
            }
            HStack(spacing: 14) {
                Label(LogMath.duration(workout.duration), systemImage: "clock")
                Label(LogMath.volume(workout.volume), systemImage: "scalemass")
                if records > 0 {
                    Label(T("history.records", records), systemImage: "trophy.fill").foregroundStyle(theme.accent)
                }
            }
            .font(theme.font(.subheadline))
            .foregroundStyle(.secondary)
            .labelStyle(.titleAndIcon)
            Divider()
            VStack(alignment: .leading, spacing: 5) {
                ForEach(entries.prefix(4)) { entry in
                    let lift = LiftLibrary.lift(entry.liftID, custom: custom)
                    HStack {
                        Text(T("history.sets", entry.doneSets.count, lift.name))
                            .font(theme.font(.subheadline))
                            .foregroundStyle(.primary)
                            .lineLimit(1)
                        Spacer()
                        if let best = entry.doneSets.max(by: { ($0.kg ?? 0) < ($1.kg ?? 0) }) {
                            Text(SetText.short(best, measure: lift.measure))
                                .font(theme.font(.subheadline))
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

/// Text für einen Satz: „60 kg × 8“, „12 Wdh.“, „45 s“.
enum SetText {
    static func short(_ set: LoggedSet, measure: Measure) -> String {
        let reps = set.reps ?? 0
        switch measure {
        case .time:
            return T("set.text.time", reps)
        case .reps where (set.kg ?? 0) == 0:
            return T("set.text.reps", reps)
        default:
            return T("set.text.kgreps", LogMath.kg(set.kg ?? 0), reps)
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
                                .font(theme.font(.subheadline, weight: .semibold))
                                .foregroundStyle(set.kind == .normal ? Color.secondary : theme.accent)
                                .frame(width: 28, alignment: .leading)
                            Text(SetText.short(set, measure: lift.measure)).monospacedDigit()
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
