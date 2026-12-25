import SwiftUI
import SwiftData
import PhotoCore

/// Zeitraum der Statistik.
enum StatsPeriod: String, CaseIterable, Identifiable {
    case weeks4, months3, year, all
    var id: String { rawValue }
    var title: String { T("stats.span.\(rawValue)") }

    /// Zahl der Wochen (bei „Alles“ seit dem ersten Training, höchstens fünf Jahre).
    func weeks(first: Date?, now: Date = .now) -> Int {
        switch self {
        case .weeks4: return 4
        case .months3: return 13
        case .year: return 52
        case .all:
            guard let first else { return 4 }
            let days = Calendar.current.dateComponents([.day], from: first, to: now).day ?? 0
            return min(max(days / 7 + 1, 4), 260)
        }
    }
}

/// Texte einer Kennzahl. Die Rechnung steht in `LogMath`.
extension LogMath.WeeklyMetric {
    /// Name in der Zeile und auf der eigenen Seite.
    var title: String { T("stats.metric.\(rawValue)") }
    /// Satz unter der großen Zahl: „diese Woche bewegt“.
    var thisWeek: String { T("stats.now.\(rawValue)") }

    /// Große Zahl und ihre Einheit.
    func number(_ value: Double) -> (value: String, unit: String) {
        switch self {
        case .volume: return (value.whole, WeightUnit.current.symbol)
        case .duration: return (value.rounded().whole, T("set.col.min"))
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

/// Statistik: eine große Zahl für diese Woche, die Wochen als Scheiben auf einer Stange und darunter die übrigen Kennzahlen
/// als Zeilen. Dieselbe Seite zeigt auch jede einzelne Kennzahl. Ganzer Zeitraum gratis.
struct StatsScreen: View {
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
        let weeks = period.weeks(first: workouts.last?.start)
        let comparable = period != .all
        let all = LogMath.weeklyMetric(workouts, metric: metric, custom: custom, weeks: comparable ? weeks * 2 + 1 : weeks,
                                       unit: WeightUnit.current)
        let shown = Array(all.suffix(weeks))
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    PageTitle(metric == .volume ? T("me.stats") : metric.title)
                    PeriodPicker(selection: $period).padding(.top, 14)
                    now(shown).padding(.top, 26)
                }
                .padding(.horizontal, 20)
                WeekDiscs(weeks: shown, title: metric.title) { metric.text($0) }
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
                        Text(T("stats.free")).padding(.top, 20)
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

    // MARK: Diese Woche

    private func now(_ shown: [(week: Date, value: Double)]) -> some View {
        let value = shown.last?.value ?? 0
        let before = shown.count > 1 ? shown[shown.count - 2].value : 0
        let number = metric.number(value)
        return VStack(alignment: .leading, spacing: 2) {
            NumberUnit(value: number.value, unit: number.unit, size: 84)
            Text(metric.thisWeek)
                .font(Brand.font(.body))
                .foregroundStyle(Brand.ink)
            if value > before, before > 0 {
                Text(T("stats.more", metric.text(value - before)))
                    .font(Brand.font(.body, weight: .medium))
                    .foregroundStyle(Brand.accent)
            } else if before > 0 {
                Text(T("stats.before", metric.text(before)))
                    .font(Brand.font(.body))
                    .foregroundStyle(Brand.muted)
            }
        }
        .monospacedDigit()
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    // MARK: Übrige Kennzahlen

    private func rows(weeks: Int) -> some View {
        let muscles = LogMath.muscleSets(workouts, custom: custom, days: weeks * 7)
        let records = LiftLoad.bestsThisWeek(workouts)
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
        LogMath.weeklyMetric(workouts, metric: item, custom: custom, weeks: weeks).reduce(0.0) { $0 + $1.value }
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

/// Wochen als Scheiben auf einer geraden Stange über die ganze Breite. Orange ist nur, was diese Woche mehr ist als letzte.
/// Bis fünf Wochen steht die Zahl in der Scheibe, danach werden es schmale Scheiben ohne Zahl.
struct WeekDiscs: View {
    let weeks: [(week: Date, value: Double)]
    let title: String
    let text: (Double) -> String

    private static let tallest: CGFloat = 176

    /// Anteil der aktuellen Scheibe, der über der Vorwoche liegt (0 ohne Vorwoche oder wenn es weniger ist).
    static func gain(_ values: [Double]) -> Double {
        guard values.count > 1, let now = values.last, now > 0 else { return 0 }
        let before = values[values.count - 2]
        return before > 0 && now > before ? (now - before) / now : 0
    }

    var body: some View {
        let values = weeks.map(\.value)
        let top = max(values.max() ?? 0, 1)
        let hasNumbers = weeks.count <= 5
        VStack(spacing: 14) {
            ZStack {
                Rectangle().fill(Brand.ink).frame(height: 7)
                HStack(spacing: 0) {
                    ForEach(Array(values.enumerated()), id: \.offset) { index, value in
                        disc(value, height: CGFloat(value / top) * Self.tallest, gain: index == values.count - 1 ? Self.gain(values) : 0,
                             hasNumber: hasNumbers)
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal, 17)
            }
            .frame(height: Self.tallest)
            labels(hasNumbers: hasNumbers)
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("stats.chart.a11y", title))
        .accessibilityValue(spoken)
    }

    @ViewBuilder
    private func disc(_ value: Double, height: CGFloat, gain: Double, hasNumber: Bool) -> some View {
        if value > 0 {
            let tall = max(height, 9)
            ZStack(alignment: .top) {
                Brand.ink
                Brand.accent.frame(height: tall * CGFloat(gain))
            }
            .frame(height: tall)
            .frame(maxWidth: 58)
            .clipShape(RoundedRectangle(cornerRadius: hasNumber ? 10 : 2, style: .continuous))
            .padding(.horizontal, hasNumber ? 4 : 0.5)
            .overlay {
                if hasNumber {
                    // In eine flache Scheibe passt keine Zahl, dann steht sie darüber.
                    let fits = tall * CGFloat(1 - gain) >= 40
                    Text(value.whole)
                        .font(Brand.fixed(17, medium: true))
                        .monospacedDigit()
                        .foregroundStyle(fits ? Brand.onInk : Brand.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.55)
                        .padding(.horizontal, 6)
                        .offset(y: fits ? 0 : -(tall / 2 + 14))
                }
            }
        } else {
            Color.clear.frame(height: 1)
        }
    }

    private func labels(hasNumbers: Bool) -> some View {
        HStack(spacing: 0) {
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
        .padding(.horizontal, 17)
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
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    @Query private var custom: [CustomLift]
    @State private var period: StatsPeriod

    init(period: StatsPeriod = .weeks4) {
        _period = State(initialValue: period)
    }

    var body: some View {
        let days = period.weeks(first: workouts.last?.start) * 7
        let muscles = LogMath.muscleSets(workouts, custom: custom, days: days)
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
                    .monospacedDigit()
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
            LiftBar(kg: kg, equipment: lift.equipment).frame(width: 88, height: 36)
            Text(WeightUnit.current.format(kg))
                .font(Brand.number(.title3))
                .monospacedDigit()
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
