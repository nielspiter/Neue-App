import SwiftUI
import SwiftData
import PhotoCore

/// Reiter „Verlauf“: oben die laufende Woche mit ihren sieben Tagen, darunter die Trainings, neueste zuerst. Jede Zeile zeigt
/// die ersten zwei Übungen des Tages mit Gewicht und Zuwachs in Spalten, das führende Gewicht groß; in der neuen Gestaltung steht
/// nur das neueste Training groß mit seiner Beladung, ältere kompakt darunter. „Nachtragen“ legt ein vergessenes Training an.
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
            SectionTitle(Self.left(done: done, goal: goal))
            WeekRow(days: LogMath.weekDays(workouts, now: today), done: done, goal: goal)
                .padding(.top, 12)
            if let streak = Self.streak(LogMath.weekStreak(workouts, now: today)) {
                Text(streak)
                    .font(Brand.font(.body))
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

    /// Bisher sind alle Zeilen gleich. In der neuen Gestaltung führt das neueste Training mit einer sehr großen Zahl und seiner Beladung,
    /// ältere stehen flach darunter, ohne Bild, mit Gewicht und Zuwachs in festen Spalten.
    enum Style {
        case even, latest, older

        static func of(isBold: Bool, isLatest: Bool) -> Style {
            guard isBold else { return .even }
            return isLatest ? .latest : .older
        }
    }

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
    static func others(_ entries: [LoggedExercise], lifted: [LiftLoad.Lifted], lines: [LiftLoad.Lifted]? = nil) -> [String] {
        var seen = Set((lines ?? picked(lifted)).map(\.liftID))
        return entries.compactMap { entry -> String? in
            guard !LogMath.doneSets(of: entry.liftID, in: entries).isEmpty, seen.insert(entry.liftID).inserted else { return nil }
            return entry.liftID
        }
    }

    /// Neue Gestaltung: Es führt die Übung mit dem größten Zuwachs, bei gleichem Zuwachs die frühere, ohne Zuwachs die erste des Trainings.
    static func lead(_ lifted: [LiftLoad.Lifted]) -> LiftLoad.Lifted? {
        var best: LiftLoad.Lifted?
        var most: Double = 0
        for item in lifted where item.isMore {
            let gain: Double = (item.kg ?? 0) - (item.before ?? 0)
            if gain > most + 0.001 {
                best = item
                most = gain
            }
        }
        return best ?? lifted.first
    }

    /// Die Übungen mit eigener Zeile: ein älteres Training nennt nur die führende, das neueste dazu noch die erste andere.
    static func lines(_ lifted: [LiftLoad.Lifted], style: Style) -> [LiftLoad.Lifted] {
        guard style != .even else { return picked(lifted) }
        guard let first = Self.lead(lifted) else { return [] }
        if style == .older { return [first] }
        let others = lifted.filter { $0.id != first.id }
        return [first] + Array(others.prefix(shown - 1))
    }

    /// „und 2 weitere“ hinter der führenden Übung eines älteren Trainings; nichts, wenn es die einzige war.
    static func more(_ count: Int) -> String? {
        guard count > 0 else { return nil }
        return count == 1 ? T("history.more.one") : T("history.more.other", count)
    }

    /// Ab sehr großer Schrift braucht der Text die ganze Breite; dort sind alle Trainings gleich aufgebaut.
    private var isLarge: Bool { typeSize >= .xxLarge }
    private var isCompact: Bool { style == .older && !isLarge }

    /// In der größten Schrift stehen auch ältere Trainings mit zwei Übungen da.
    private var lines: [LiftLoad.Lifted] {
        Self.lines(lifted, style: isLarge && style == .older ? .latest : style)
    }

    var body: some View {
        if style == .latest, !isLarge {
            LatestWorkout(workout: workout, lines: lines, custom: custom, picture: picture) {
                heading
            } rest: {
                also(Self.others(workout.entries, lifted: lifted, lines: lines))
            }
        } else {
            row
        }
    }

    private var picture: LatestPicture {
        lines.first.map { LatestPicture.of($0, lift: lift($0)) } ?? .empty
    }

    private var row: some View {
        let entries = workout.entries
        let lines = self.lines
        let first = style == .even ? Self.pictured(lifted) : lines.first
        let record = first?.isMore == true ? first : nil
        let lead = record ?? lines.first
        let others = Self.others(entries, lifted: lifted, lines: lines)
        return VStack(alignment: .leading, spacing: 0) {
            heading
            VStack(alignment: .leading, spacing: isLarge ? 8 : 0) {
                ForEach(lines) { item in
                    if isLarge {
                        stacked(item, entries: entries, isRecord: item.id == record?.id)
                    } else if isCompact {
                        flat(item, entries: entries, more: Self.more(others.count))
                    } else {
                        line(item, entries: entries, isRecord: item.id == record?.id, isLead: item.id == lead?.id)
                    }
                }
            }
            .padding(.top, isLarge ? 7 : isCompact ? 1 : 4)
            if !isCompact { also(others) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, isCompact ? 9 : 14)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// Das führende Gewicht: große Zahl mit kleiner Einheit.
    private func big(_ value: String) -> some View {
        let parts = Self.parts(value)
        return NumberUnit(value: parts.number, unit: parts.unit, size: 34, cap: 40)
    }

    /// „70 kg“ in Zahl und Einheit geteilt; ohne geschütztes Leerzeichen bleibt alles zusammen.
    static func parts(_ value: String) -> (number: String, unit: String) {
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
            .font(titleFont)
            .foregroundStyle(Brand.ink)
            .multilineTextAlignment(.leading)
    }

    private var titleFont: Font {
        if isLarge || style == .even { return Brand.font(.title3, weight: .medium) }
        return style == .latest ? Brand.heading(.title3) : Brand.font(.body, weight: .medium)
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

    /// Die führende Übung eines älteren Trainings: eine schmale Zeile mit festen Spalten, ohne Bild.
    private func flat(_ item: LiftLoad.Lifted, entries: [LoggedExercise], more: String?) -> some View {
        let name = lift(item).name
        let value = WorkoutLifts.value(item, entries: entries, measure: lift(item).measure)
        let plus = WorkoutLifts.plus(item)
        // Vorgelesen kommt „und 2 weitere“ nach dem Gewicht, sonst klänge es wie die Summe aller Übungen.
        let spoken = [value, plus, more].compactMap { $0 }.joined(separator: ", ")
        return HStack(alignment: .firstTextBaseline, spacing: 8) {
            flatName(name.softHyphens, more: more)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityLabel(name)
            Text(value)
                .foregroundStyle(Brand.ink)
                .fixedSize()
                .frame(minWidth: valueWidth, alignment: .trailing)
                .accessibilityLabel(spoken)
            Text(plus ?? "")
                .font(Brand.font(.body, weight: .medium))
                .foregroundStyle(Brand.accent)
                .fixedSize()
                .frame(minWidth: plusWidth, alignment: .trailing)
                .accessibilityHidden(true)
        }
        .font(Brand.font(.body))
    }

    private func flatName(_ name: String, more: String?) -> Text {
        let lead = Text(name).foregroundStyle(Brand.ink)
        guard let more else { return lead }
        let small = Text(" " + more.replacingOccurrences(of: " ", with: "\u{00A0}"))
        return lead + small.font(Brand.font(.subheadline)).foregroundStyle(Brand.muted)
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

/// Was neben der großen Zahl des neuesten Trainings zu sehen ist. Eine Hantel nur, wenn ihre Scheiben genau das Gewicht ergeben.
enum LatestPicture: Equatable {
    case bar([LoadPlate])
    /// Kurzhantel, Kettlebell oder Gewichtsblock.
    case gear(LiftLoad.Lifted, Lift)
    case empty

    static func of(_ item: LiftLoad.Lifted, lift: Lift, unit: WeightUnit = .current) -> LatestPicture {
        guard let kg = item.kg, kg > 0 else { return .empty }
        switch Gear.of(lift, kg: kg) {
        case .barbell:
            let load = SideLoad.of(kg: kg, previous: item.before, equipment: lift.equipment, unit: unit)
            guard load != nil else { return .empty }
            return .bar(LiftLoad.plates(kg: kg, previous: item.before, equipment: lift.equipment, unit: unit))
        case .dumbbell, .kettlebell, .stack: return .gear(item, lift)
        default: return .empty
        }
    }

    /// So viel gehört dem Bild, vom rechten Bildschirmrand gemessen. Weiter links steht nur Text.
    static let room: CGFloat = 150
    static let radius: CGFloat = 90

    /// Das Hantelende am rechten Rand. Viele Scheiben machen es kleiner, damit es nie bis unter die Zahl reicht.
    static func fitted(_ plates: [LoadPlate], width: CGFloat, y: CGFloat) -> BoldBar {
        var size: CGFloat = radius
        var bar = BoldBar.make(plates, width: width, y: y, radius: size)
        while left(bar) < width - room, size > 20 {
            size *= 0.96
            bar = BoldBar.make(plates, width: width, y: y, radius: size)
        }
        return bar
    }

    /// Linkester Punkt von Scheiben und Hülse.
    static func left(_ bar: BoldBar) -> CGFloat {
        let plates: [CGFloat] = bar.spots.map(\.left)
        return min(bar.tip, plates.min() ?? bar.tip)
    }
}

/// Das neueste Training in der neuen Gestaltung: das führende Gewicht sehr groß, rechts seine Beladung über den Bildrand hinaus.
struct LatestWorkout<Heading: View, Rest: View>: View {
    let workout: Workout
    /// Führende Übung zuerst, dahinter höchstens eine weitere.
    let lines: [LiftLoad.Lifted]
    let custom: [CustomLift]
    let picture: LatestPicture
    @ViewBuilder let heading: Heading
    @ViewBuilder let rest: Rest

    /// Seitenrand der Liste; das Bild läuft darüber hinaus bis an den Bildschirmrand.
    private static var margin: CGFloat { 20 }
    private var hasPicture: Bool { picture != .empty }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            heading
            if let lead = lines.first {
                number(lead)
                Text(lift(lead).name.softHyphens)
                    .font(Brand.font(.body, weight: .medium))
                    .foregroundStyle(Brand.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ForEach(lines.dropFirst()) { item in
                second(item)
                    .font(Brand.font(.subheadline))
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 3)
            }
            rest
        }
        .multilineTextAlignment(.leading)
        .padding(.trailing, hasPicture ? LatestPicture.room - Self.margin + 8 : 0)
        .frame(maxWidth: .infinity, minHeight: hasPicture ? 168 : nil, alignment: .leading)
        .padding(.vertical, 14)
        .background {
            image
                .padding(.horizontal, -Self.margin)
                .padding(.vertical, -40)
                .allowsHitTesting(false)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private func lift(_ item: LiftLoad.Lifted) -> Lift { LiftLibrary.lift(item.liftID, custom: custom) }

    private func value(_ item: LiftLoad.Lifted) -> String {
        WorkoutLifts.value(item, entries: workout.entries, measure: lift(item).measure)
    }

    /// Die größte Zahl, die mit ihrem Zuwachs neben das Bild passt.
    private func number(_ item: LiftLoad.Lifted) -> some View {
        let parts = TimelineRow.parts(value(item))
        let plus = WorkoutLifts.plus(item)
        return ViewThatFits(in: .horizontal) {
            digits(parts.number, unit: parts.unit, plus: plus, size: 92)
            digits(parts.number, unit: parts.unit, plus: plus, size: 80)
            digits(parts.number, unit: parts.unit, plus: plus, size: 68)
            digits(parts.number, unit: parts.unit, plus: plus, size: 56)
            digits(parts.number, unit: parts.unit, plus: plus, size: 46)
            digits(parts.number, unit: parts.unit, plus: plus, size: 36)
            digits(parts.number, unit: parts.unit, plus: plus, size: 26)
        }
    }

    private func digits(_ number: String, unit: String, plus: String?, size: CGFloat) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: size * 0.12) {
            BoldNumber(value: number, unit: unit, size: size)
            if let plus {
                Text(plus)
                    .font(Brand.fixed(max(size * 0.36, 17)))
                    .foregroundStyle(Brand.accent)
                    .lineLimit(1)
                    .fixedSize()
            }
        }
        // Über und unter den Ziffern lässt die Schrift viel Luft; ein Teil davon fällt weg.
        .padding(.vertical, -size * 0.16)
        .padding(.leading, -size * 0.03)
    }

    /// „Bankdrücken 55 kg +2,5“ in einer Zeile.
    private func second(_ item: LiftLoad.Lifted) -> Text {
        let name = Text(lift(item).name.softHyphens).foregroundStyle(Brand.muted)
        let load = Text(" " + value(item)).foregroundStyle(Brand.ink)
        guard let plus = WorkoutLifts.plus(item) else { return name + load }
        return name + load + Text("\u{00A0}" + plus).foregroundStyle(Brand.accent)
    }

    private var image: some View {
        GeometryReader { geo in
            let width: CGFloat = geo.size.width
            let y: CGFloat = geo.size.height / 2
            ZStack(alignment: .topLeading) {
                if hasPicture {
                    BoldGlow(reach: 170, high: 90)
                        .position(x: width - 80, y: y)
                }
                drawing(width: width, y: y)
            }
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private func drawing(width: CGFloat, y: CGFloat) -> some View {
        switch picture {
        case .bar(let plates):
            let bar = LatestPicture.fitted(plates, width: width, y: y)
            Arriving { seated in
                BoldBarImage(bar: bar, unitText: WeightUnit.current.symbol.uppercased(), seated: seated)
            }
        case .gear(let item, let lift):
            LiftImage(lift: lift, kg: item.kg, previous: item.before, place: .alone)
                .frame(width: 126, height: 126)
                .position(x: width - 81, y: y)
        case .empty:
            EmptyView()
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
