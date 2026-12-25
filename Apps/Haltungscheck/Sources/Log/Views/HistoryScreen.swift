import SwiftUI
import SwiftData
import PhotoCore

/// Reiter „Verlauf“: oben das Wochenziel als Stange, darunter je Monat die Trainings. Jede Zeile zeigt die Hauptübung des
/// Tages mit Gewicht und Zuwachs, beim heutigen Bestwert mit Stange. Über das Plus lässt sich ein vergessenes Training nachtragen.
struct HistoryScreen: View {
    @Environment(WorkoutSession.self) private var session
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    @Query private var custom: [CustomLift]
    @AppStorage(WeeklyGoal.storageKey) private var storedGoal = 3
    @State private var adding = false
    @State private var path: [UUID] = []

    let onStart: () -> Void

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if workouts.isEmpty, session.current == nil {
                    EmptyBarPage(title: T("tab.history"), headline: StreakBand.left(done: 0, goal: goal), text: T("history.empty.msg"),
                                 action: T("history.empty.cta"), run: onStart, second: T("edit.add.title"), goal: goal) { adding = true }
                        .tabPage()
                } else {
                    list
                }
            }
            .sheet(isPresented: $adding) { WorkoutEditor(workout: nil) }
            .navigationDestination(for: UUID.self) { id in
                if let workout = workouts.first(where: { $0.id == id }) {
                    WorkoutDetailView(workout: workout)
                }
            }
            .navigationDestination(for: LiftRoute.self) { LiftDetailView(liftID: $0.id) }
        }
    }

    private var goal: Int { WeeklyGoal.value(plan: planStore.plan, stored: storedGoal) }

    /// Mit echter Leiste wie „Übungen“, damit das Plus überall gleich groß ist und gleich hoch steht.
    private var list: some View {
        let lifted = LiftLoad.byWorkout(workouts)
        let bests = LiftLoad.bests(workouts)
        return ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                PageTitle(T("tab.history"))
                if session.current != nil {
                    ResumeCard().padding(.top, 20)
                }
                if !workouts.isEmpty {
                    StreakBand(workouts: workouts, goal: goal)
                        .padding(.top, 12)
                    ForEach(HistoryMonth.group(workouts)) { month in
                        SectionTitle(month.title)
                            .padding(.top, 32)
                            .padding(.bottom, 10)
                        ForEach(month.workouts) { workout in
                            Hairline()
                            NavigationLink(value: workout.id) {
                                TimelineRow(workout: workout, main: LiftLoad.main(lifted[workout.id] ?? []), bests: bests, custom: custom)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .subpage()
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { adding = true } label: { Image(systemName: "plus") }
                    .tint(Brand.ink)
                    .accessibilityLabel(T("edit.add.title"))
            }
        }
    }
}

/// Trainings eines Kalendermonats für die Zeitleiste (neueste zuerst).
struct HistoryMonth: Identifiable {
    let id: Date
    let workouts: [Workout]

    /// „Dezember“, in früheren Jahren „Dezember 2025“.
    var title: String {
        let thisYear = Calendar.current.isDate(id, equalTo: .now, toGranularity: .year)
        let style = Date.FormatStyle.dateTime.month(.wide).locale(AppLanguage.locale)
        return id.formatted(thisYear ? style : style.year()).firstUppercased
    }

    static func group(_ workouts: [Workout], calendar: Calendar = .current) -> [HistoryMonth] {
        let grouped = Dictionary(grouping: workouts) { workout -> Date in
            calendar.dateInterval(of: .month, for: workout.start)?.start ?? calendar.startOfDay(for: workout.start)
        }
        return grouped
            .map { entry in HistoryMonth(id: entry.key, workouts: entry.value.sorted { $0.start > $1.start }) }
            .sorted { $0.id > $1.id }
    }
}

extension String {
    /// Erster Buchstabe groß, für Monate am Zeilenanfang („décembre“ → „Décembre“).
    var firstUppercased: String { self.prefix(1).uppercased() + self.dropFirst() }
}

/// Kopf des Verlaufs: das Wochenziel als Stange, je Training eine Scheibe, und in einem Satz, was noch fehlt.
struct StreakBand: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let workouts: [Workout]
    let goal: Int

    var body: some View {
        let done = WeeklyGoal.doneThisWeek(workouts)
        VStack(alignment: .leading, spacing: 2) {
            BarbellGoal(done: done, goal: goal)
                .frame(height: typeSize.isAccessibilitySize ? 60 : 104)
                .padding(.bottom, 14)
            Text(Self.left(done: done, goal: goal))
                .font(Brand.font(.body, weight: .medium))
                .foregroundStyle(Brand.ink)
            if let streak = Self.streak(LogMath.weekStreak(workouts)) {
                Text(streak)
                    .font(Brand.font(.body))
                    .foregroundStyle(Brand.muted)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// „Noch ein Training diese Woche“.
    static func left(done: Int, goal: Int) -> String {
        let open = goal - done
        if open <= 0 { return T("me.goal.done") }
        return open == 1 ? T("me.goal.left.one") : T("me.goal.left", open)
    }

    /// „Du bist die vierte Woche in Folge dabei.“; ausgeschrieben bis zehn, danach als Zahl. In der ersten Woche nichts.
    static func streak(_ weeks: Int) -> String? {
        guard weeks > 1 else { return nil }
        return weeks <= 10 ? T("streak.nth", T("streak.nth.\(weeks)")) : T("streak.many", weeks)
    }
}

/// Zeile im Verlauf: Tag, Titel, bewegtes Gewicht; rechts groß das Gewicht der Hauptübung mit dem Zuwachs, darunter ihr Name.
/// Die Stange steht nur bei dem Training, dessen Gewicht bis heute der Bestwert ist.
struct TimelineRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let workout: Workout
    let main: LiftLoad.Lifted?
    let bests: [LiftLoad.Lifted]
    var custom: [CustomLift] = []

    private var showsBar: Bool { main.map { LiftLoad.isStillBest($0, in: bests) } ?? false }

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 4) {
                    Text(day + " " + weekday).font(Brand.font(.body)).foregroundStyle(Brand.muted)
                    texts
                    if let main { mainText(main) }
                }
                .padding(.vertical, 14)
            } else {
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(day).font(Brand.big(30)).foregroundStyle(Brand.ink)
                        Text(weekday).font(Brand.font(.subheadline)).foregroundStyle(Brand.muted)
                    }
                    .lineLimit(1)
                    .fixedSize()
                    .frame(minWidth: 40, alignment: .leading)
                    texts
                    Spacer(minLength: 4)
                    if let main {
                        VStack(alignment: .trailing, spacing: 4) {
                            mainText(main)
                            if showsBar {
                                LiftBar(kg: main.kg, previous: main.before, equipment: lift(main).equipment)
                                    .frame(width: 124, height: 42)
                            }
                        }
                        .fixedSize(horizontal: true, vertical: false)
                        .layoutPriority(1)
                    }
                }
                .frame(minHeight: showsBar ? 112 : 76)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var day: String { workout.start.formatted(.dateTime.day().locale(AppLanguage.locale)) }
    private var weekday: String { workout.start.formatted(.dateTime.weekday(.abbreviated).locale(AppLanguage.locale)) }

    private func lift(_ item: LiftLoad.Lifted) -> Lift { LiftLibrary.lift(item.liftID, custom: custom) }

    private var texts: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(workout.title)
                .font(Brand.font(.body, weight: .medium))
                .foregroundStyle(Brand.ink)
                .lineLimit(typeSize.isAccessibilitySize ? nil : 2)
            Text(detail)
                .font(Brand.font(.subheadline))
                .foregroundStyle(Brand.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var detail: String {
        let unit = WeightUnit.current
        guard workout.volume > 0 else { return LogMath.duration(workout.duration) }
        return T("history.moved", unit.movedText(unit.moved(workout.volume)))
    }

    /// „+5  70 kg“ und darunter „Kniebeuge“: Ohne den Namen wäre unklar, welche Übung rechts steht.
    private func mainText(_ item: LiftLoad.Lifted) -> some View {
        let large = typeSize.isAccessibilitySize
        var plus: String?
        if item.isMore, let kg = item.kg, let before = item.before { plus = LoadText.plus(from: before, to: kg) }
        return VStack(alignment: large ? .leading : .trailing, spacing: 0) {
            if let kg = item.kg { LoadValue(value: WeightUnit.current.format(kg), plus: plus) }
            Text(lift(item).name)
                .font(large ? Brand.font(.body) : Brand.font(.footnote))
                .foregroundStyle(Brand.muted)
                .multilineTextAlignment(large ? .leading : .trailing)
                .lineLimit(large ? nil : 2)
                .frame(maxWidth: large ? nil : 150, alignment: large ? .leading : .trailing)
        }
    }
}

/// Laufendes Training mit Fortsetzen; in der Pause zählt hier die Pausen-Uhr weiter, auch wenn das Training verkleinert ist.
struct ResumeCard: View {
    @Environment(WorkoutSession.self) private var session

    var body: some View {
        if let current = session.current {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    PageTitle(current.title.softHyphens)
                    Text(session.restEnd == nil ? T("resume.title") : T("rest.title"))
                        .font(Brand.font(.body))
                        .foregroundStyle(Brand.muted)
                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        let left = session.restRemaining(at: context.date)
                        NumberUnit(value: LogMath.clock(left.map { TimeInterval($0) } ?? context.date.timeIntervalSince(current.start)), size: 84, cap: 110,
                                   isClock: true)
                    }
                    if !session.nextText.isEmpty {
                        Text(session.nextText)
                            .font(Brand.font(.body))
                            .foregroundStyle(Brand.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .accessibilityElement(children: .combine)
                Button(T("resume.cta")) { session.isPresented = true }
                    .buttonStyle(MainButtonStyle())
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, 8)
        }
    }
}

/// Übungen eines gespeicherten Trainings als Zeilen: Name, bester Satz, orange was mehr war als je zuvor.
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
                Hairline()
                AdaptiveStack(spacing: 8, vertical: .center) {
                    Text(lift.name.softHyphens)
                        .font(Brand.font(.body, weight: .medium))
                        .foregroundStyle(Brand.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    LoadValue(value: value(item, best: best, measure: lift.measure), plus: plus(item))
                }
                .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
                .accessibilityElement(children: .combine)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
    }

    private func value(_ item: LiftLoad.Lifted, best: LoggedSet?, measure: Measure) -> String {
        if let kg = item.kg { return WeightUnit.current.format(kg) }
        return best.map { SetText.short($0, measure: measure) } ?? ""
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
    @Query private var workouts: [Workout]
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
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(workout.title.softHyphens)
                Text(workout.start.text(date: .complete, time: .shortened))
                    .font(Brand.font(.body))
                    .foregroundStyle(Brand.muted)
                    .fixedSize(horizontal: false, vertical: true)
                if workout.volume > 0 {
                    NumberUnit(value: WeightUnit.current.moved(workout.volume).whole, unit: WeightUnit.current.symbol, size: 84)
                        .padding(.top, 20)
                }
                facts.padding(.top, 8)
                ForEach(workout.entries) { entry in
                    exercise(entry).padding(.top, 28)
                }
                Button(role: .destructive) { confirmDelete = true } label: {
                    Text(T("detail.delete")).frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(QuietButtonStyle())
                .padding(.top, 28)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .subpage()
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(T("edit.open")) { editing = true }.tint(Brand.ink)
            }
        }
        .sheet(isPresented: $editing) { WorkoutEditor(workout: workout) }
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

    private var facts: some View {
        let records = LogMath.recordCounts(workouts, custom: custom)[workout.id] ?? 0
        return VStack(alignment: .leading, spacing: 2) {
            Text(T("detail.line", LogMath.duration(workout.duration), workout.doneSetCount))
                .foregroundStyle(Brand.ink)
            if records > 0 {
                Text(records == 1 ? T("history.records.one") : T("history.records", records)).foregroundStyle(Brand.accent)
            }
            if workout.feeling > 0 {
                Text(T("detail.felt", Feeling.label(workout.feeling))).foregroundStyle(Brand.muted)
            }
            if !workout.note.isEmpty {
                Text(workout.note).foregroundStyle(Brand.muted).padding(.top, 6)
            }
        }
        .font(Brand.font(.body))
        .fixedSize(horizontal: false, vertical: true)
    }

    private func exercise(_ entry: LoggedExercise) -> some View {
        let lift = LiftLibrary.lift(entry.liftID, custom: custom)
        return VStack(alignment: .leading, spacing: 0) {
            NavigationLink { LiftDetailView(liftID: entry.liftID) } label: {
                HStack(spacing: 8) {
                    SectionTitle(lift.name.softHyphens)
                    Spacer(minLength: 0)
                    RowArrow()
                }
                .frame(minHeight: 48)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            ForEach(Array(entry.sets.enumerated()), id: \.element.id) { index, set in
                Hairline()
                setRow(set, number: index + 1, measure: lift.measure)
            }
            if !entry.note.isEmpty {
                Text(entry.note)
                    .font(Brand.font(.subheadline))
                    .foregroundStyle(Brand.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)
            }
        }
    }

    private func setRow(_ set: LoggedSet, number: Int, measure: Measure) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(set.kind.short ?? "\(number)")
                .foregroundStyle(Brand.muted)
                .frame(minWidth: 20, alignment: .leading)
            Text(SetText.short(set, measure: measure)).foregroundStyle(Brand.ink)
            Spacer(minLength: 4)
            if let rpe = set.rpe { Text(RPE.label(rpe)).font(Brand.font(.subheadline)).foregroundStyle(Brand.muted) }
            if !set.done { Text(T("detail.notdone")).font(Brand.font(.subheadline)).foregroundStyle(Brand.muted) }
        }
        .font(Brand.font(.body))
        .frame(minHeight: 44)
        .accessibilityElement(children: .combine)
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

/// Wie schwer das Training war. Gespeichert von 1 (sehr schwer) bis 5 (sehr leicht), wie schon frühere Einträge zählen.
enum Feeling {
    /// Reihenfolge der Anzeige: links leicht, rechts schwer.
    static let scale = [5, 4, 3, 2, 1]

    static func label(_ value: Int) -> String { T("feeling.\(min(max(value, 1), 5))") }
}
