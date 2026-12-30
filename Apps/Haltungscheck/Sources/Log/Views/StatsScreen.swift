import SwiftUI
import SwiftData
import PhotoCore

/// Zeitraum der Statistik.
enum StatsPeriod: String, CaseIterable, Identifiable {
    case weeks4, months3, year, all
    var id: String { rawValue }
    var title: String { T("stats.span.\(rawValue)") }

    /// „in 4 Wochen“, „seit dem ersten Training“.
    var phrase: String { T("stats.in.\(rawValue)") }

    /// Zahl der Kalenderwochen bis zur laufenden; bei „Alles“ ab der Woche des ersten Trainings, damit keins fehlt.
    func weeks(first: Date?, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Int {
        switch self {
        case .weeks4: return 4
        case .months3: return 13
        case .year: return 52
        case .all: return max(first.map { LogMath.weekCount(from: $0, to: now, calendar: calendar) } ?? 0, 4)
        }
    }
}

/// Texte einer Kennzahl. Die Rechnung steht in `LogMath`.
extension LogMath.WeeklyMetric {
    /// Name in der Zeile und auf der eigenen Seite.
    var title: String { T("stats.metric.\(rawValue)") }
    /// Satz unter der Summe: „bewegt in 4 Wochen“.
    func sum(_ period: StatsPeriod) -> String { T("stats.sum.\(rawValue)", period.phrase) }
    /// Satz unter der Zahl auf „Ich“: „diese Woche bewegt“.
    var thisWeek: String { T("stats.now.\(rawValue)") }

    /// Nur Gewicht wird in Scheiben gestapelt, alles andere steht als schlichter Balken da.
    var isWeight: Bool { self == .volume }

    /// Große Zahl und ihre Einheit.
    func number(_ value: Double) -> (value: String, unit: String) {
        switch self {
        case .volume: return (value.whole, WeightUnit.current.symbol)
        case .duration: return (LogMath.duration(value * 60), "")
        case .reps, .workouts: return (value.whole, "")
        }
    }

    /// Fertiger Wert in einer Zeile: „494 kg“, „6 Std. 4 Min.“, „505“.
    func text(_ value: Double) -> String {
        switch self {
        case .volume: return WeightUnit.current.movedText(value)
        case .duration: return LogMath.duration(value * 60)
        case .reps, .workouts: return value.whole
        }
    }
}

/// Statistik: eine große Zahl für den gewählten Zeitraum, darunter genau die Wochen, aus denen sie besteht, und die übrigen
/// Kennzahlen für denselben Zeitraum. Dieselbe Seite zeigt auch jede einzelne Kennzahl. Ganzer Zeitraum gratis.
struct StatsScreen: View {
    @Environment(\.today) private var today
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    @Query private var custom: [CustomLift]

    var metric: LogMath.WeeklyMetric = .volume
    @State private var period: StatsPeriod

    init(metric: LogMath.WeeklyMetric = .volume, period: StatsPeriod = .weeks4) {
        self.metric = metric
        _period = State(initialValue: period)
    }

    var body: some View {
        let weeks = period.weeks(first: workouts.last?.start, now: today)
        let comparable = period != .all
        let all = LogMath.weeklyMetric(workouts, metric: metric, custom: custom, weeks: comparable ? weeks * 2 + 1 : weeks,
                                       now: today, unit: WeightUnit.current)
        let shown = Array(all.suffix(weeks))
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    PageTitle(metric == .volume ? T("me.stats") : metric.title)
                    PeriodPicker(selection: $period).padding(.top, 14)
                    total(shown).padding(.top, 22)
                }
                .padding(.horizontal, 20)
                WeekBars(weeks: shown, title: metric.title, isWeight: metric.isWeight) { metric.text($0) }
                    .padding(.top, 18)
                VStack(alignment: .leading, spacing: 0) {
                    if comparable, let change = LogMath.fullWeeksChange(all, weeks: weeks, firstWorkout: workouts.last?.start) {
                        Text(T("stats.trend", change > 0 ? "+\(change)" : "\(change)"))
                            .padding(.top, 16)
                    }
                    if metric == .reps {
                        Text(T("stats.reps.d")).padding(.top, 16)
                    }
                    if metric == .volume {
                        rows(weeks: weeks).padding(.top, 16)
                    }
                }
                .font(Brand.font(.footnote))
                .foregroundStyle(Brand.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 20)
            }
            .padding(.bottom, 24)
        }
        .subpage()
    }

    // MARK: Summe

    /// Die Summe aller gezeigten Wochen; sie ändert sich mit jedem Tipp auf den Zeitraum. Orange ist nur, was diese Woche mehr ist als
    /// letzte, genau wie oben auf dem letzten Stapel.
    private func total(_ shown: [(week: Date, value: Double)]) -> some View {
        let value = shown.last?.value ?? 0
        let before = shown.count > 1 ? shown[shown.count - 2].value : 0
        let number = metric.number(shown.reduce(0.0) { $0 + $1.value })
        return VStack(alignment: .leading, spacing: 2) {
            NumberUnit(value: number.value, unit: number.unit, size: metric == .duration ? 56 : 84)
            Text(metric.sum(period))
                .font(Brand.font(.body))
                .foregroundStyle(Brand.ink)
            if value > before, before > 0 {
                Text(T("stats.week.more", metric.text(value - before)))
                    .font(Brand.font(.body, weight: .medium))
                    .foregroundStyle(Brand.accent)
            } else {
                Text(T("stats.week", metric.text(value)))
                    .font(Brand.font(.body))
                    .foregroundStyle(Brand.muted)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    // MARK: Übrige Kennzahlen

    private func rows(weeks: Int) -> some View {
        let muscles = LogMath.muscleSets(workouts, custom: custom, weeks: weeks, now: today)
        let records = LiftLoad.bestsThisWeek(workouts, now: today)
        return VStack(alignment: .leading, spacing: 0) {
            ForEach([LogMath.WeeklyMetric.duration, .reps, .workouts]) { item in
                NavigationLink { StatsScreen(metric: item, period: period) } label: {
                    RegisterRow(title: item.title, value: item.text(sum(item, weeks: weeks)))
                }
                Hairline()
            }
            NavigationLink { MuscleScreen(period: period) } label: {
                RegisterRow(title: T("stats.muscles.short"), value: muscles.first.map { T("stats.muscles.most", $0.muscle.title) } ?? "")
            }
            Hairline()
            NavigationLink { RecordsScreen() } label: {
                RegisterRow(title: T("stats.records"), value: records > 0 ? T("stats.records.week", records) : "")
            }
        }
        .buttonStyle(.plain)
    }

    private func sum(_ item: LogMath.WeeklyMetric, weeks: Int) -> Double {
        LogMath.weeklyMetric(workouts, metric: item, custom: custom, weeks: weeks, now: today).reduce(0.0) { $0 + $1.value }
    }
}

/// Umschalter für den Zeitraum als Kapsel; bei sehr großer Schrift als Wörter zum Wischen.
struct PeriodPicker: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var selection: StatsPeriod

    var body: some View {
        if typeSize >= .xxLarge {
            WordTabs(items: StatsPeriod.allCases, selection: $selection) { $0.title }
        } else {
            HStack(spacing: 0) {
                ForEach(StatsPeriod.allCases) { item in
                    let isOn = item == selection
                    Button {
                        Haptics.tick()
                        selection = item
                    } label: {
                        Text(item.title)
                            .font(Brand.font(.subheadline, weight: isOn ? .medium : .regular))
                            .foregroundStyle(isOn ? Brand.ink : Brand.muted)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                            .padding(.horizontal, 6)
                            .frame(maxWidth: .infinity, minHeight: 42)
                            .background(isOn ? Brand.page : Color.clear, in: Capsule())
                            .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }
            .padding(3)
            .background(Brand.surface2, in: Capsule())
            .accessibilityElement(children: .contain)
            .accessibilityLabel(T("stats.span"))
        }
    }
}

/// Ein Wochenbalken; oben orange, was über der Vorwoche liegt.
struct WeekBar: View {
    /// Höhe als Anteil der größten Woche.
    let share: CGFloat
    let gain: Double
    let tallest: CGFloat
    let corner: CGFloat

    var body: some View {
        let tall = share > 0 ? max(share * tallest, 8) : 0
        ZStack(alignment: .top) {
            Brand.ink
            // Mindestens 5 hoch, sonst ist ein kleines Plus nicht zu sehen; die Zahl steht darüber.
            Brand.accent.frame(height: gain > 0 ? max(tall * CGFloat(gain), 5) : 0)
        }
        .frame(height: tall)
        .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
    }
}

/// Eine Woche als Stapel liegender Scheiben. Jede steht für dieselbe Menge (`step`), die oberste ist so dick wie der Rest; so bleibt die
/// Höhe genau. Orange ist, was über der Vorwoche liegt.
struct WeekStack: View {
    @Environment(\.colorScheme) private var scheme
    let value: Double
    /// Die Woche davor; 0, wenn nichts verglichen wird.
    var before: Double = 0
    let step: Double
    /// Größte Woche und ihre Höhe.
    let top: Double
    let tallest: CGFloat
    let width: CGFloat

    struct Slab: Equatable {
        /// Bis zu welchem Wert die Scheibe reicht.
        let upTo: Double
        let isNew: Bool
    }

    /// Menge je Scheibe: 1, 2 oder 5 mit Nullen, so dass die größte Woche höchstens acht hat.
    static func step(_ top: Double) -> Double {
        guard top > 0 else { return 1 }
        var unit = pow(10, (log10(top / 8)).rounded(.down))
        for factor in [1.0, 2, 5] where unit * factor * 8 >= top - 0.0001 { return unit * factor }
        unit *= 10
        return unit
    }

    /// Scheiben von unten nach oben. Wo die Vorwoche endet, beginnt eine neue, orange.
    static func slabs(_ value: Double, before: Double, step: Double) -> [Slab] {
        guard value > 0, step > 0 else { return [] }
        let grows = before > 0 && value > before
        var ends = Array(stride(from: step, to: value - 0.0001, by: step))
        if grows { ends.append(before) }
        ends.append(value)
        return ends.sorted().map { Slab(upTo: $0, isNew: grows && $0 > before + 0.0001) }
    }

    private var lip: CGFloat { width * 0.13 }
    private var height: CGFloat { top > 0 ? CGFloat(value / top) * tallest : 0 }

    var body: some View {
        let colors = LoadColors.of(scheme)
        Canvas { context, size in
            guard value > 0, size.width > 4 else { return }
            let bottom = size.height - lip
            var lower = bottom
            for slab in Self.slabs(value, before: before, step: step) {
                let upper = bottom - CGFloat(slab.upTo / top) * tallest
                // Dünner als ein halber Punkt wäre nur ein Strich.
                if lower - upper >= 0.5 { draw(from: lower, to: upper, tone: slab.isNew ? colors.fresh : colors.plate, in: context, size: size) }
                lower = upper
            }
            let hole = lid(lower, share: 0.24, in: size)
            context.fill(hole, with: .color(Brand.page))
        }
        .frame(width: width, height: value > 0 ? height + 2 * lip : 0)
        .accessibilityHidden(true)
    }

    private func lid(_ y: CGFloat, share: CGFloat = 1, in size: CGSize) -> Path {
        let half = (size.width / 2 - 1) * share
        let high = (lip - 1) * share
        return Path(ellipseIn: CGRect(x: size.width / 2 - half, y: y - high, width: 2 * half, height: 2 * high))
    }

    private func draw(from lower: CGFloat, to upper: CGFloat, tone: LoadTone, in context: GraphicsContext, size: CGSize) {
        let light = Gradient(stops: [.init(color: tone.side, location: 0), .init(color: tone.top, location: 0.25),
                                     .init(color: tone.side, location: 0.6), .init(color: tone.bottom, location: 1)])
        let side = GraphicsContext.Shading.linearGradient(light, startPoint: .zero, endPoint: CGPoint(x: size.width, y: 0))
        context.fill(lid(lower, in: size), with: side)
        context.fill(Path(CGRect(x: 1, y: upper, width: size.width - 2, height: lower - upper)), with: side)
        context.fill(lid(upper, in: size), with: .color(tone.face))
        context.stroke(lid(upper, in: size), with: .color(tone.edge.opacity(0.75)), lineWidth: width > 40 ? 1 : 0.7)
    }
}

/// Die Wochen des Zeitraums, zusammen die große Zahl darüber. Gewicht liegt bis 13 Wochen als Scheiben gestapelt, darunter steht, was eine
/// Scheibe wert ist; alles andere und lange Zeiträume sind schlichte Balken. Bis fünf Wochen steht die Zahl darüber.
struct WeekBars: View {
    let weeks: [(week: Date, value: Double)]
    let title: String
    var isWeight = false
    let text: (Double) -> String

    private static let tallest: CGFloat = 140

    /// Anteil des aktuellen Balkens, der über der Vorwoche liegt (0 ohne Vorwoche oder wenn es weniger ist).
    static func gain(_ values: [Double]) -> Double {
        guard values.count > 1, let now = values.last, now > 0 else { return 0 }
        let before = values[values.count - 2]
        return before > 0 && now > before ? (now - before) / now : 0
    }

    var body: some View {
        let values = weeks.map(\.value)
        let top = max(values.max() ?? 0, 1)
        let hasNumbers = weeks.count <= 5
        let isStacked = isWeight && weeks.count <= 13
        VStack(spacing: 10) {
            HStack(alignment: .bottom, spacing: hasNumbers ? 10 : isStacked ? 3 : weeks.count > 120 ? 0 : 1) {
                ForEach(Array(values.enumerated()), id: \.offset) { index, _ in
                    column(index, values: values, top: top, hasNumbers: hasNumbers, isStacked: isStacked)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, 20)
            // Über dem höchsten Stapel liegen noch sein Deckel und seine Zahl.
            .frame(height: Self.tallest + (hasNumbers ? 30 : 0) + (isStacked ? 18 : 0), alignment: .bottom)
            labels(hasNumbers: hasNumbers)
            if isStacked, values.contains(where: { $0 > 0 }) {
                Text(T("stats.slab", text(WeekStack.step(top))))
                    .font(Brand.font(.footnote))
                    .foregroundStyle(Brand.muted)
                    .padding(.horizontal, 20)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("stats.chart.a11y", title))
        .accessibilityValue(spoken)
    }

    private func column(_ index: Int, values: [Double], top: Double, hasNumbers: Bool, isStacked: Bool) -> some View {
        let value = values[index]
        let isNow = index == values.count - 1
        return VStack(spacing: 6) {
            if hasNumbers, value > 0 {
                Text(value.whole)
                    .font(Brand.fixed(17, medium: isNow))
                    .foregroundStyle(isNow ? Brand.ink : Brand.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.55)
            }
            if isStacked {
                WeekStack(value: value, before: isNow && index > 0 ? values[index - 1] : 0, step: WeekStack.step(top), top: top,
                          tallest: Self.tallest, width: hasNumbers ? 66 : 21)
            } else {
                WeekBar(share: CGFloat(value / top), gain: isNow ? Self.gain(values) : 0, tallest: Self.tallest, corner: hasNumbers ? 10 : 2)
                    .frame(maxWidth: 46)
            }
        }
    }

    private func labels(hasNumbers: Bool) -> some View {
        HStack(spacing: hasNumbers ? 10 : 0) {
            if hasNumbers {
                ForEach(Array(weeks.enumerated()), id: \.offset) { index, item in
                    label(index == weeks.count - 1 ? T("stats.now") : item.week.dayMonthShort)
                        .frame(maxWidth: .infinity)
                }
            } else {
                if let first = weeks.first { label(first.week.dayMonthShort) }
                Spacer(minLength: 8)
                label(T("stats.now"))
            }
        }
        .padding(.horizontal, 20)
    }

    private func label(_ text: String) -> some View {
        Text(text)
            .font(Brand.font(.subheadline))
            .foregroundStyle(Brand.muted)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
    }

    /// Bis 13 Wochen jede Woche vorlesen, sonst nur die letzten vier.
    private var spoken: String {
        weeks.suffix(weeks.count <= 13 ? 13 : 4).map { $0.week.dayMonth + ": " + text($0.value) }.joined(separator: ", ")
    }
}

/// Sätze je Muskelgruppe mit Anteil.
struct MuscleScreen: View {
    @Environment(\.today) private var today
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    @Query private var custom: [CustomLift]
    @State private var period: StatsPeriod

    init(period: StatsPeriod = .weeks4) {
        _period = State(initialValue: period)
    }

    var body: some View {
        let muscles = LogMath.muscleSets(workouts, custom: custom, weeks: period.weeks(first: workouts.last?.start, now: today), now: today)
        let total = max(muscles.reduce(0) { $0 + $1.sets }, 1)
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                PageTitle(T("stats.muscles.short"))
                PeriodPicker(selection: $period)
                if muscles.isEmpty {
                    Text(T("liftpage.empty.msg")).font(Brand.font(.body)).foregroundStyle(Brand.muted)
                }
                ForEach(muscles, id: \.muscle) { item in
                    row(item.muscle, sets: item.sets, share: Double(item.sets) / Double(total))
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .subpage()
    }

    private func row(_ muscle: MuscleGroup, sets: Int, share: Double) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            AdaptiveStack(spacing: 4, vertical: .firstTextBaseline) {
                Text(muscle.title).foregroundStyle(Brand.ink)
                Spacer(minLength: 8)
                Text(T("stats.sets.share", sets, Int((share * 100).rounded())))
                    .foregroundStyle(Brand.muted)
            }
            .font(Brand.font(.body))
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Brand.surface2)
                    Capsule().fill(Brand.ink).frame(width: max(geo.size.width * share, 5))
                }
            }
            .frame(height: 5)
            .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Bestgewichte aller Übungen, neueste zuerst; Tipp öffnet die Übungs-Seite.
struct RecordsScreen: View {
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    @Query private var custom: [CustomLift]

    var body: some View {
        let liftIDs = Array(Set(workouts.flatMap { $0.entries.map(\.liftID) }))
        let bests = liftIDs.map { (id: $0, records: LogMath.records(liftID: $0, in: workouts)) }
            .filter { $0.records.heaviest > 0 }
            .sorted { ($0.records.heaviestDate ?? .distantPast) > ($1.records.heaviestDate ?? .distantPast) }
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(T("stats.records")).padding(.bottom, 12)
                if bests.isEmpty {
                    Text(T("liftpage.empty.msg")).font(Brand.font(.body)).foregroundStyle(Brand.muted)
                }
                ForEach(bests, id: \.id) { item in
                    Hairline()
                    NavigationLink(value: LiftRoute(id: item.id)) {
                        row(item.id, kg: item.records.heaviest, date: item.records.heaviestDate)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .subpage()
    }

    private func row(_ liftID: String, kg: Double, date: Date?) -> some View {
        let lift = LiftLibrary.lift(liftID, custom: custom)
        return AdaptiveStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(lift.name.softHyphens)
                    .font(Brand.font(.body, weight: .medium))
                    .foregroundStyle(Brand.ink)
                    .multilineTextAlignment(.leading)
                if let date {
                    Text(date.text(date: .abbreviated, time: .omitted)).font(Brand.font(.subheadline)).foregroundStyle(Brand.muted)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            LiftImage(lift: lift, kg: kg, place: .slot)
                .frame(width: 48, height: 40)
            Text(WeightUnit.current.format(kg))
                .font(Brand.number(.title3))
                .foregroundStyle(Brand.ink)
                .lineLimit(1)
                .fixedSize()
        }
        .padding(.vertical, 8)
        .frame(minHeight: 72)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
