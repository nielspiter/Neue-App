import SwiftUI
import SwiftData
import PhotoCore

/// Reiter „Verlauf“: oben die laufende Woche mit ihren sieben Tagen, darunter die Trainings, neueste zuerst. Jede Zeile zeigt
/// die ersten zwei Übungen des Tages mit Gewicht und Zuwachs in Spalten, das führende Gewicht groß. „Nachtragen“ legt ein vergessenes Training an.
struct HistoryScreen: View {
    @Environment(\.today) private var today
    @Environment(WorkoutSession.self) private var session
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    @Query private var custom: [CustomLift]
    @AppStorage(WeeklyGoal.storageKey) private var storedGoal = 3
    @State private var adding = false
    @State private var path: [UUID] = []
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    let onStart: () -> Void

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if workouts.isEmpty, session.current == nil {
                    EmptyBarPage(title: T("tab.history"), headline: StreakBand.left(done: 0, goal: goal), text: T("history.empty.msg"),
                                 action: T("history.empty.cta"), run: onStart, second: T("edit.add.title"), showsWeek: true) { adding = true }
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

    private var list: some View {
        let lifted = LiftLoad.byWorkout(workouts)
        let isBold = LookVariant.shown(lookRaw) == .bold
        let latest = workouts.first?.id
        return ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                head
                if session.current != nil {
                    ResumeCard().padding(.top, 20)
                }
                if !workouts.isEmpty {
                    StreakBand(workouts: workouts, goal: goal)
                        .padding(.top, 18)
                        .padding(.bottom, 10)
                    ForEach(HistoryMonth.group(workouts)) { month in
                        let isCurrent = month.isCurrent(today)
                        if !isCurrent {
                            SectionTitle(month.title(today))
                                .padding(.top, 28)
                                .padding(.bottom, 10)
                        }
                        ForEach(month.workouts) { workout in
                            if !isCurrent || workout.id != month.workouts.first?.id { Hairline() }
                            NavigationLink(value: workout.id) {
                                TimelineRow(workout: workout, lifted: lifted[workout.id] ?? [], custom: custom,
                                            style: .of(isBold: isBold, isLatest: workout.id == latest))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .tabPage()
    }

    private var head: some View {
        AdaptiveStack(spacing: 10, vertical: .center) {
            PageTitle(T("tab.history"))
            Spacer(minLength: 0)
            Button { adding = true } label: { Label(T("history.add"), systemImage: "plus") }
                .buttonStyle(SoftButtonStyle())
                .accessibilityLabel(T("edit.add.title"))
        }
        .padding(.top, 12)
    }
}

/// Trainings eines Kalendermonats für die Zeitleiste (neueste zuerst).
struct HistoryMonth: Identifiable {
    let id: Date
    let workouts: [Workout]

    /// Der laufende Monat braucht keine Überschrift.
    func isCurrent(_ today: Date) -> Bool { Calendar.current.isDate(id, equalTo: today, toGranularity: .month) }

    /// „Dezember“, in früheren Jahren „Dezember 2025“.
    func title(_ today: Date) -> String {
        let thisYear = Calendar.current.isDate(id, equalTo: today, toGranularity: .year)
        let style = Date.FormatStyle.appDateTime.month(.wide).locale(AppLanguage.locale)
        return id.formatted(thisYear ? style : style.year()).firstUppercased
    }

    static func group(_ workouts: [Workout], calendar: Calendar = TextLanguage.calendar) -> [HistoryMonth] {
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

/// Kopf des Verlaufs: in einem Satz, was diese Woche noch fehlt, darunter ihre sieben Tage.
struct StreakBand: View {
    @Environment(\.today) private var today
    let workouts: [Workout]
    let goal: Int

    var body: some View {
        let done = WeeklyGoal.doneThisWeek(workouts, now: today)
        VStack(alignment: .leading, spacing: 0) {
            // Leiser als der Seitentitel darüber und die Namen der Trainings darunter.
            Text(Self.left(done: done, goal: goal))
                .font(Brand.font(.body))
                .foregroundStyle(Brand.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            WeekRow(days: LogMath.weekDays(workouts, now: today), done: done, goal: goal)
                .padding(.top, 12)
            if let streak = Self.streak(LogMath.weekStreak(workouts, now: today)) {
                Text(streak)
                    .font(Brand.font(.subheadline))
                    .foregroundStyle(Brand.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)
            }
        }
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

/// Die sieben Tage dieser Woche: ein Haken auf dunklem Grund an jedem Trainingstag, heute kräftig.
struct WeekRow: View {
    @Environment(\.today) private var today
    let days: [LogMath.DayMark]
    var done = 0
    var goal = 0
    /// Im Fragebogen ist die Woche nur ein Beispiel, dort sticht heute nicht heraus.
    var marksToday = true

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(days) { mark in
                if mark.id != days.first?.id { Spacer(minLength: 2) }
                day(mark)
            }
        }
        // Sieben Kreise passen nur nebeneinander, wenn die kurzen Tagesnamen nicht weiterwachsen.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
    }

    private func day(_ mark: LogMath.DayMark) -> some View {
        let isToday = marksToday && Calendar.current.isDate(mark.day, inSameDayAs: today)
        return VStack(spacing: 6) {
            Text(mark.day.formatted(.appDateTime.weekday(.abbreviated).locale(AppLanguage.locale)))
                .font(Brand.font(.subheadline, weight: isToday ? .medium : .regular))
                .foregroundStyle(isToday ? Brand.ink : Brand.muted)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            ZStack {
                Circle().fill(mark.trained ? Brand.ink : Brand.surface2)
                if mark.trained {
                    Image(systemName: "checkmark")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundStyle(Brand.onInk)
                }
            }
            .frame(width: 42, height: 42)
        }
        .frame(width: 42)
    }

    /// Vorgelesen: das Wochenziel und die Tage, an denen trainiert wurde.
    private var spoken: String {
        let names = days.filter(\.trained).map { mark -> String in
            mark.day.formatted(.appDateTime.weekday(.wide).locale(AppLanguage.locale)) + " " + T("streak.day.yes")
        }
        let start = goal > 0 ? [T("me.goal.a11y", done, goal)] : [T("me.goal")]
        return (start + names).joined(separator: ", ")
    }
}

/// Zeile im Verlauf: Name und Tag, darunter die ersten zwei Übungen in Spalten, dann die Namen der übrigen.
/// Führend ist das neue Bestgewicht, sonst die erste Übung; ihr Gewicht steht groß, direkt davor das Bild der Beladung. Immer dieselbe Auswahl, damit zwei gleiche
/// Trainingstage gleich aussehen. Jedes Bild ist gleich groß, damit kein leichteres Gewicht schwerer aussieht.
struct TimelineRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Spalten für Gewicht und Zuwachs; sie wachsen mit der Schrift.
    @ScaledMetric(relativeTo: .body) private var valueWidth: CGFloat = 86
    @ScaledMetric(relativeTo: .body) private var plusWidth: CGFloat = 48
    let workout: Workout
    let lifted: [LiftLoad.Lifted]
    var custom: [CustomLift] = []
    var style: Style = .even

    /// Bisher sind alle Zeilen gleich. In der neuen Gestaltung führt das neueste Training groß, ältere stehen flach darunter; die
    /// Scheiben stehen dort links in einer festen Spalte.
    enum Style {
        case even, latest, older

        static func of(isBold: Bool, isLatest: Bool) -> Style {
            guard isBold else { return .even }
            return isLatest ? .latest : .older
        }
    }

    /// Spalte der Scheiben und Kantenlänge ihrer Bilder; die 20-kg-Scheibe ist darin 72 und 40 hoch.
    static let imageColumn: CGFloat = 80
    static func imageSide(_ style: Style) -> CGFloat { style == .latest ? 78.5 : 44 }

    /// So viele Übungen stehen mit Gewicht in der Zeile, der Rest nur mit Namen.
    static let shown = 2

    static func picked(_ lifted: [LiftLoad.Lifted]) -> [LiftLoad.Lifted] { Array(lifted.prefix(shown)) }

    /// Die Übung, die kräftiger steht: die erste der gezeigten mit einem neuen Bestgewicht.
    static func pictured(_ lifted: [LiftLoad.Lifted]) -> LiftLoad.Lifted? { picked(lifted).first(where: \.isMore) }

    /// „dazu Rudern und Unterarmstütz“, ab drei weiteren „dazu Rudern und 2 weitere“; nichts, wenn alle dastehen.
    static func rest(_ names: [String]) -> String? {
        guard let first = names.first else { return nil }
        switch names.count {
        case 1: return T("history.also.one", first)
        case 2: return T("history.also.two", first, names[1])
        default: return T("history.also.more", first, names.count - 1)
        }
    }

    /// Übungen mit einem geschafften Satz, die oben keinen Platz haben, in der Reihenfolge des Trainings.
    static func others(_ entries: [LoggedExercise], lifted: [LiftLoad.Lifted]) -> [String] {
        var seen = Set(picked(lifted).map(\.liftID))
        return entries.compactMap { entry -> String? in
            guard !LogMath.doneSets(of: entry.liftID, in: entries).isEmpty, seen.insert(entry.liftID).inserted else { return nil }
            return entry.liftID
        }
    }

    var body: some View {
        // Ab sehr großer Schrift braucht der Text die ganze Breite.
        if style != .even, typeSize < .xxLarge, let lead = Self.pictured(lifted) ?? lifted.first {
            column(lead)
        } else {
            rows
        }
    }

    // MARK: Neue Gestaltung

    private func column(_ lead: LiftLoad.Lifted) -> some View {
        let isLatest = style == .latest
        let side = Self.imageSide(style)
        return HStack(alignment: isLatest ? .top : .center, spacing: 14) {
            LiftImage(lift: lift(lead), kg: lead.kg, previous: lead.before, place: .row)
                .frame(width: side, height: side)
                // Der Bund der kleinen Scheiben liegt unter dem der großen.
                .padding(.trailing, isLatest ? 0 : 6)
                .frame(width: Self.imageColumn, alignment: .trailing)
                // Mitte des Bildes auf Höhe der großen Zahl.
                .padding(.top, isLatest ? 16 : 0)
            if isLatest { latestText(lead) } else { olderText(lead) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, isLatest ? 14 : 10)
        .padding(.bottom, isLatest ? 20 : 10)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// Das neueste Training: Name und Tag, das führende Gewicht sehr groß, darunter seine Übung und die übrigen.
    private func latestText(_ lead: LiftLoad.Lifted) -> some View {
        let entries = workout.entries
        let value = split(WorkoutLifts.value(lead, entries: entries, measure: lift(lead).measure))
        let second = Self.picked(lifted).filter { $0.id != lead.id }
        return VStack(alignment: .leading, spacing: 0) {
            heading
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                NumberUnit(value: value.number, unit: value.unit, size: 48, cap: 56)
                if let plus = WorkoutLifts.plus(lead) {
                    Text(plus)
                        .font(Brand.font(.title3, weight: .medium))
                        .foregroundStyle(Brand.accent)
                        .lineLimit(1)
                        .fixedSize()
                }
            }
            .padding(.vertical, -4)
            Text(lift(lead).name.softHyphens)
                .font(Brand.font(.body, weight: .medium))
                .foregroundStyle(Brand.ink)
                .fixedSize(horizontal: false, vertical: true)
            ForEach(second) { item in
                small(item, entries: entries).padding(.top, 4)
            }
            also(Self.others(entries, lifted: lifted))
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Ein älteres Training in zwei Zeilen; alle Übungen stehen eine Seite weiter.
    private func olderText(_ lead: LiftLoad.Lifted) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            heading
            small(lead, entries: workout.entries)
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// „Kreuzheben 90 kg +5“, klein in einem Satz; ein langer Name bricht um.
    private func small(_ item: LiftLoad.Lifted, entries: [LoggedExercise]) -> some View {
        let value: String = WorkoutLifts.value(item, entries: entries, measure: lift(item).measure).replacingOccurrences(of: " ", with: "\u{00A0}")
        let name = Text(lift(item).name.softHyphens + "  ").foregroundStyle(Brand.muted)
        let weight = Text(value).foregroundStyle(Brand.ink)
        let plus: String = WorkoutLifts.plus(item).map { "  " + $0 } ?? ""
        let more = Text(plus).font(Brand.font(.subheadline, weight: .medium)).foregroundStyle(Brand.accent)
        return (name + weight + more)
            .font(Brand.font(.subheadline))
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Bisherige Gestaltung und sehr große Schrift

    private var rows: some View {
        let isLarge = typeSize >= .xxLarge
        let entries = workout.entries
        let record = Self.pictured(lifted)
        let lead = record ?? lifted.first
        return VStack(alignment: .leading, spacing: 0) {
            heading
            VStack(alignment: .leading, spacing: isLarge ? 8 : 0) {
                ForEach(Self.picked(lifted)) { item in
                    if isLarge {
                        stacked(item, entries: entries, isRecord: item.id == record?.id)
                    } else {
                        line(item, entries: entries, isRecord: item.id == record?.id, isLead: item.id == lead?.id)
                    }
                }
            }
            .padding(.top, isLarge ? 7 : 4)
            also(Self.others(entries, lifted: lifted))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 14)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// Das führende Gewicht: große Zahl mit kleiner Einheit.
    private func big(_ value: String) -> some View {
        let parts = split(value)
        return NumberUnit(value: parts.number, unit: parts.unit, size: 34, cap: 40)
    }

    private func split(_ value: String) -> (number: String, unit: String) {
        guard let gap = value.lastIndex(of: "\u{00A0}") else { return (value, "") }
        return (String(value[..<gap]), String(value[value.index(after: gap)...]))
    }

    /// Die übrigen Übungen in einer Zeile, sonst umbrochen. Jede heißt überall gleich, nie einmal „Rudern“ und einmal „Rudern vorgebeugt“.
    @ViewBuilder
    private func also(_ ids: [String]) -> some View {
        if let full = Self.rest(ids.map { LiftLibrary.lift($0, custom: custom).name }) {
            Text(full)
                .font(Brand.font(.subheadline))
                .foregroundStyle(Brand.muted)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
        }
    }

    private var date: String {
        (workout.start.formatted(.appDateTime.weekday(.abbreviated).locale(AppLanguage.locale)) + " " + workout.start.dayMonthShort)
            .replacingOccurrences(of: " ", with: "\u{00A0}")
    }

    /// Name und Tag in einer Zeile; ein langer Name schiebt den Tag darunter.
    private var heading: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 9) {
                title.lineLimit(1).fixedSize()
                day
            }
            VStack(alignment: .leading, spacing: 1) {
                title.fixedSize(horizontal: false, vertical: true)
                day
            }
        }
    }

    private var title: some View {
        Text(workout.title)
            .font(style == .older && typeSize < .xxLarge ? Brand.font(.body, weight: .medium) : Brand.heading(.title3))
            .foregroundStyle(Brand.ink)
            .multilineTextAlignment(.leading)
    }

    private var day: some View {
        Text(date)
            .font(Brand.font(.subheadline))
            .foregroundStyle(Brand.muted)
            .lineLimit(1)
            .fixedSize()
    }

    private func lift(_ item: LiftLoad.Lifted) -> Lift { LiftLibrary.lift(item.liftID, custom: custom) }

    private func line(_ item: LiftLoad.Lifted, entries: [LoggedExercise], isRecord: Bool, isLead: Bool) -> some View {
        let value = WorkoutLifts.value(item, entries: entries, measure: lift(item).measure)
        return HStack(alignment: .firstTextBaseline, spacing: 8) {
            // Der ganze Name, ein langer bricht um.
            Text(lift(item).name.softHyphens)
                .foregroundStyle(Brand.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            if isLead {
                // Neue Scheiben orange wie überall, damit dasselbe Gewicht auf jeder Seite gleich beladen aussieht.
                LiftImage(lift: lift(item), kg: item.kg, previous: item.before, place: .row)
                    .frame(width: 52, height: 52)
                    // Mitte des Bildes auf halber Höhe der großen Ziffern.
                    .alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + 12 }
            }
            Group {
                if isLead {
                    big(value)
                } else {
                    Text(value).foregroundStyle(Brand.ink)
                }
            }
            .fixedSize()
            .frame(minWidth: valueWidth, alignment: .trailing)
            Text(WorkoutLifts.plus(item) ?? "")
                .font(Brand.font(isLead ? .title3 : .body, weight: .medium))
                .foregroundStyle(Brand.accent)
                .fixedSize()
                // Rechtsbündig: „+5“ und „+2,5“ enden auf einer Linie.
                .frame(minWidth: plusWidth, alignment: .trailing)
        }
        .font(Brand.font(.body, weight: isRecord ? .medium : .regular))
    }

    private func stacked(_ item: LiftLoad.Lifted, entries: [LoggedExercise], isRecord: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(lift(item).name.softHyphens)
                .foregroundStyle(Brand.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(WorkoutLifts.value(item, entries: entries, measure: lift(item).measure)).foregroundStyle(Brand.ink)
                if let plus = WorkoutLifts.plus(item) {
                    Text(plus).font(Brand.font(.body, weight: .medium)).foregroundStyle(Brand.accent)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
        }
        .font(Brand.font(.body, weight: isRecord ? .medium : .regular))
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
                    Text(current.isPaused ? T("pause.title") : session.restEnd == nil ? T("resume.title") : T("rest.title"))
                        .font(Brand.font(.body))
                        .foregroundStyle(Brand.muted)
                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        let left = session.restRemaining(at: context.date)
                        NumberUnit(value: LogMath.clock(left.map { TimeInterval($0) } ?? current.elapsed(at: context.date)), size: 84, cap: 110,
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
                Button(T("resume.cta")) {
                    session.resume()
                    session.isPresented = true
                }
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
                Hairline()
                // Name, Zuwachs und Gewicht auf einer Grundlinie.
                AdaptiveStack(spacing: 8, vertical: .firstTextBaseline) {
                    Text(lift.name.softHyphens)
                        .font(Brand.font(.body, weight: .medium))
                        .foregroundStyle(Brand.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    LoadValue(value: Self.value(item, entries: entries, measure: lift.measure), plus: Self.plus(item))
                }
                .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
                .accessibilityElement(children: .combine)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
    }

    /// Schwerstes Gewicht; ohne Gewicht der beste Satz („12 Wdh.“, „45 s“).
    static func value(_ item: LiftLoad.Lifted, entries: [LoggedExercise], measure: Measure) -> String {
        if let kg = item.kg { return WeightUnit.current.format(kg) }
        return LogMath.bestSet(LogMath.doneSets(of: item.liftID, in: entries)).map { SetText.short($0, measure: measure) } ?? ""
    }

    static func plus(_ item: LiftLoad.Lifted) -> String? {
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

    /// Wie auf dem Plan geschrieben, für die Pause: „8 × 70 kg“; ohne Gewicht wie `short`.
    static func load(_ set: LoggedSet, measure: Measure) -> String {
        guard measure != .time, let kg = set.kg, kg > 0 else { return short(set, measure: measure) }
        return T("set.text.repskg", set.reps ?? 0, WeightUnit.current.format(kg))
    }
}

/// Einzelnes gespeichertes Training mit allen Sätzen; löschen möglich.
struct WorkoutDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(WorkoutSession.self) private var session
    @Query private var custom: [CustomLift]
    @Query private var workouts: [Workout]
    let workout: Workout
    @State private var confirmDelete = false
    @State private var editing = false
    /// Nach dem Löschen nichts mehr aus dem gelöschten Training lesen, solange die Seite noch zufährt.
    @State private var removed = false
    @State private var saveFailed = false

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
                resumeButton
                ForEach(workout.entries) { entry in
                    exercise(entry).padding(.top, 28)
                }
                // Wird es gerade weitergeführt, erst speichern oder verwerfen, dann ändern oder löschen.
                if !isReopened {
                    Button(role: .destructive) { confirmDelete = true } label: {
                        Text(T("detail.delete"))
                    }
                    .buttonStyle(SoftButtonStyle())
                    .padding(.top, 28)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .subpage {
            if !isReopened {
                Button(T("edit.open")) { editing = true }.buttonStyle(SoftButtonStyle())
            }
        }
        .sheet(isPresented: $editing) { WorkoutEditor(workout: workout) }
        .confirmationDialog(T("detail.delete.q", deleteName), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("detail.delete"), role: .destructive) {
                removed = true
                context.delete(workout)
                if context.saveOrRestore() {
                    dismiss()
                } else {
                    removed = false
                    saveFailed = true
                }
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .saveFailedAlert($saveFailed)
    }

    private var isReopened: Bool { session.current?.reopenedID == workout.id }

    /// Gerade beendet: wieder öffnen und weiterführen.
    @ViewBuilder
    private var resumeButton: some View {
        if isReopened {
            Button(T("resume.cta")) {
                session.resume()
                session.isPresented = true
            }
            .buttonStyle(SoftButtonStyle())
            .padding(.top, 20)
        } else if session.current == nil, WorkoutSession.canReopen(workout) {
            Button(T("reopen.cta")) { session.reopen(workout) }
                .buttonStyle(SoftButtonStyle())
                .padding(.top, 20)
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
