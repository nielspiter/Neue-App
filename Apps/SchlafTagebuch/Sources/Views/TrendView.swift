import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Verlauf (Nachtdruck, Platz 1 Astra-5-1): durchschnittliche Zeit im Bett groß, Bettzeit-Spannen je Nacht auf einer
/// gemeinsamen Zeitachse (aus den echten Zeitpunkten, über Mitternacht), darunter Gefühl und Vergleich der Abende.
struct TrendView: View {
    @Environment(CoreServices.self) private var core
    @Query(sort: \Night.bedtime, order: .reverse) private var nights: [Night]
    @State private var days = 7

    private var hasAccess: Bool { core.purchases.hasAccess }

    private var range: [Night] {
        // Ab Mitternacht vor (days - 1) Tagen: jeder Wochentag höchstens einmal in der 7-Tage-Ansicht.
        let calendar = Calendar.current
        let start = calendar.date(byAdding: .day, value: -(days - 1), to: calendar.startOfDay(for: .now)) ?? .now
        return nights.filter { ($0.wakeTime ?? .distantPast) >= start }
    }

    private var facts: [NightFacts] { range.map(\.facts) }

    struct Span: Identifiable {
        let id: Date
        let label: String
        let start: Double
        let end: Double
        let isLast: Bool
    }

    /// Stunden seit 18:00 des Abends, an dem die Nacht begann (Zeitumstellung über echte Zeitabstände).
    static func hoursSinceEvening(_ date: Date, evening: Date) -> Double { date.timeIntervalSince(evening) / 3600 }

    static func evening(for bed: Date, calendar: Calendar = .current) -> Date {
        let day = calendar.startOfDay(for: bed)
        let six = calendar.date(byAdding: .hour, value: 18, to: day) ?? day
        return bed < six ? (calendar.date(byAdding: .day, value: -1, to: six) ?? six) : six
    }

    private var spans: [Span] {
        let finished = range.filter { $0.wakeTime != nil }.reversed()
        let lastID = finished.last?.id
        return finished.map { night in
            let evening = Self.evening(for: night.bedtime)
            let day = night.wakeTime ?? night.bedtime
            let label = days <= 7 ? day.local(.dateTime.weekday(.abbreviated)) : day.local(.dateTime.day().month(.defaultDigits))
            return Span(id: day, label: label,
                        start: Self.hoursSinceEvening(night.bedtime, evening: evening),
                        end: Self.hoursSinceEvening(night.wakeTime ?? night.bedtime, evening: evening),
                        isLast: night.id == lastID)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SerifTitle(T("tab.trend"), style: .title)
                rangeTabs
                if days > AppRecipe.freeHistoryDays && !hasAccess {
                    lockedCard
                } else if spans.isEmpty {
                    Text(T("trend.empty")).foregroundStyle(Palette.muted).nachtCard()
                } else {
                    headline
                    spanChart
                    feelingLine
                    comparisonCard
                }
            }
            .padding(.horizontal, 22)
            .padding(.top, 12)
            .padding(.bottom, 16)
        }
        .nachtBackground()
    }

    private var rangeTabs: some View {
        HStack(spacing: 24) {
            ForEach([7, 30], id: \.self) { value in
                let on = days == value
                Button { days = value } label: {
                    VStack(spacing: 4) {
                        Text(value == 7 ? T("trend.7") : T("trend.30")).font(Typo.text(17, bold: on))
                            .foregroundStyle(on ? Palette.mint : Palette.ink)
                        Rectangle().fill(on ? Palette.accent : .clear).frame(height: 2)
                    }
                    .fixedSize()
                    .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? [.isSelected, .isButton] : .isButton)
            }
            Spacer()
        }
        .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
    }

    private var headline: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let average = SleepMath.averageDuration(facts) {
                Text(SleepMath.durationText(average)).font(Typo.book(44, relativeTo: .largeTitle))
            }
            Text(T("trend.inbed.average")).font(Typo.text(16)).foregroundStyle(Palette.muted)
            Text(T("diary.count", spans.count)).font(Typo.text(16)).foregroundStyle(Palette.muted)
        }
    }

    private var spanChart: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("trend.spans.title")).font(Typo.title(21))
            Chart(spans) { span in
                BarMark(xStart: .value(T("trend.axis.hours"), span.start),
                        xEnd: .value(T("trend.axis.hours"), span.end),
                        y: .value(T("trend.axis.day"), span.label),
                        height: .fixed(days <= 7 ? 4 : 3))
                    .foregroundStyle(span.isLast ? Palette.mint : Palette.muted)
                    .accessibilityLabel(Text(span.label))
                    .accessibilityValue(Text("\(Self.clock(span.start)) – \(Self.clock(span.end))"))
                RuleMark(x: .value("0", 6.0)).foregroundStyle(Palette.line).lineStyle(StrokeStyle(lineWidth: 1, dash: [2, 3]))
            }
            .chartXScale(domain: chartDomain)
            .chartPlotStyle { $0.clipped() }
            .chartXAxis {
                // Keine Beschriftung ganz am rechten Rand (wurde zu „0…“ abgeschnitten).
                AxisMarks(values: [4.0, 6.0, 9.0, 12.0, 15.0].filter { $0 <= chartDomain.upperBound - 2 }) { value in
                    AxisGridLine().foregroundStyle(Palette.line)
                    AxisValueLabel { Text(Self.clock(value.as(Double.self) ?? 0)).font(Typo.text(13, relativeTo: .caption)).foregroundStyle(Palette.muted) }
                }
            }
            .chartYAxis {
                AxisMarks { value in
                    AxisValueLabel { Text(value.as(String.self) ?? "").font(Typo.text(14, relativeTo: .caption, bold: true)).foregroundStyle(Palette.ink) }
                }
            }
            .frame(height: CGFloat(max(4, spans.count)) * (days <= 7 ? 38 : 16) + 30)
            if let last = spans.last {
                Text("\(last.label) · \(Self.clock(last.start)) – \(Self.clock(last.end))")
                    .font(Typo.text(16, bold: true)).foregroundStyle(Palette.mint)
            }
            Text(T("trend.spans.note")).font(Typo.text(15, relativeTo: .subheadline)).foregroundStyle(Palette.muted)
        }
        .nachtCard(padding: 14)
    }

    /// Zeitachse mindestens 21:00–10:00, bei Schichtarbeit so weit wie nötig (keine Striche über den Rand).
    private var chartDomain: ClosedRange<Double> {
        let low = min(3.0, (spans.map(\.start).min() ?? 3).rounded(.down))
        let high = max(16.0, (spans.map(\.end).max() ?? 16).rounded(.up))
        return low...high
    }

    /// Uhrzeit aus „Stunden seit 18:00“.
    static func clock(_ hours: Double) -> String {
        let minutes = Int((hours * 60).rounded()) + 18 * 60
        return SleepMath.clockText(minutesOfDay: ((minutes % 1440) + 1440) % 1440)
    }

    private var feelingLine: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(T("trend.feeling")).font(Typo.text(16)).foregroundStyle(Palette.muted)
            Spacer()
            if let average = SleepMath.averageFeeling(facts) {
                Text(T("trend.feeling.value", average.oneDecimal)).font(Typo.book(22, relativeTo: .title3))
            } else {
                Text("–").foregroundStyle(Palette.muted)
            }
        }
        .nachtCard(padding: 12)
    }

    @ViewBuilder
    private var comparisonCard: some View {
        let comparisons = SleepMath.comparisons(facts).prefix(3)
        VStack(alignment: .leading, spacing: 12) {
            Text(T("trend.compare")).font(Typo.title(21))
            if !hasAccess {
                Button { core.isPaywallPresented = true } label: {
                    Label(T("trend.compare.locked"), systemImage: "lock")
                        .font(.subheadline).frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.secondary)
            } else if comparisons.isEmpty {
                Text(T("trend.compare.empty")).font(.subheadline).foregroundStyle(Palette.muted)
            } else {
                ForEach(Array(comparisons), id: \.note) { item in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(T("trend.compare.with", item.note.title))
                                .font(Typo.text(16)).foregroundStyle(Palette.ink)
                            Spacer()
                            Text(T("trend.compare.values",
                                   item.withNote.oneDecimal,
                                   item.withoutNote.oneDecimal))
                                .font(Typo.text(16, bold: true)).foregroundStyle(Palette.ink)
                        }
                        GeometryReader { proxy in
                            HStack(spacing: 6) {
                                Rectangle().fill(Palette.ink).frame(width: proxy.size.width * 0.48 * item.withNote / 5)
                                Rectangle().fill(Palette.muted.opacity(0.5)).frame(width: proxy.size.width * 0.48 * item.withoutNote / 5)
                            }
                        }
                        .frame(height: 6)
                        .accessibilityHidden(true)
                    }
                }
                Text(T("trend.compare.note")).font(Typo.text(15, relativeTo: .subheadline)).foregroundStyle(Palette.muted)
            }
        }
        .nachtCard(padding: 14)
    }

    private var lockedCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(T("trend.locked.title")).font(Typo.title(21)).frame(maxWidth: .infinity, alignment: .leading)
            Text(T("trend.locked.body")).font(Typo.text(16)).foregroundStyle(Palette.muted)
            Button(T("trend.locked.button")) { core.isPaywallPresented = true }
                .buttonStyle(.primary)
        }
        .nachtCard(padding: 20)
    }
}

/// Zubettgehzeiten als Punkte auf einem Streifen von 22:00 bis 02:00.
struct BedtimeStrip: View {
    let minutes: [Int]

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(Palette.line).frame(height: 4)
                ForEach(Array(minutes.enumerated()), id: \.offset) { _, value in
                    let share = min(1, max(0, Double(value - 240) / 240))
                    Circle().fill(Palette.accent.opacity(0.8))
                        .frame(width: 10, height: 10)
                        .offset(x: share * (proxy.size.width - 10))
                }
            }
            .frame(maxHeight: .infinity)
        }
        .frame(height: 14)
        .accessibilityHidden(true)
    }
}
