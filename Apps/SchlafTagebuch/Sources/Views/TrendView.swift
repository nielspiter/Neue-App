import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Verlauf (Entwurf Verlauf-B1): Schlafzeit je Nacht, Zubettgehzeit mit Streuung, Gefühl und Notizen im Vergleich.
struct TrendView: View {
    @Environment(CoreServices.self) private var core
    @Query(sort: \Night.bedtime, order: .reverse) private var nights: [Night]
    @State private var days = 7

    private var hasAccess: Bool { core.purchases.hasAccess }

    private var range: [Night] {
        let start = Calendar.current.date(byAdding: .day, value: -days, to: .now) ?? .now
        return nights.filter { ($0.wakeTime ?? .distantPast) >= start }
    }

    private var facts: [NightFacts] { range.map(\.facts) }

    struct Bar: Identifiable {
        let id: Date
        let label: String
        let hours: Double
        let isLast: Bool
    }

    private var bars: [Bar] {
        let finished = range.filter { $0.duration != nil }.reversed()
        let lastID = finished.last?.id
        return finished.map { night in
            let day = night.wakeTime ?? night.bedtime
            let label = days <= 7 ? day.formatted(.dateTime.weekday(.abbreviated)) : day.formatted(.dateTime.day())
            return Bar(id: day, label: label, hours: (night.duration ?? 0) / 3600, isLast: night.id == lastID)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                SerifTitle(T("tab.trend"))
                Picker(T("trend.range"), selection: $days) {
                    Text(T("trend.7")).tag(7)
                    Text(T("trend.30")).tag(30)
                }
                .pickerStyle(.segmented)
                if days > AppRecipe.freeHistoryDays && !hasAccess {
                    lockedCard
                } else if bars.isEmpty {
                    Text(T("trend.empty")).foregroundStyle(Palette.muted).nachtCard()
                } else {
                    durationCard
                    HStack(alignment: .top, spacing: 12) {
                        bedtimeCard
                        feelingCard
                    }
                    comparisonCard
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .nachtBackground()
    }

    private var durationCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text(T("trend.duration")).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.ink)
                Spacer()
                if let average = SleepMath.averageDuration(facts) {
                    Text(T("trend.average", SleepMath.durationText(average)))
                        .font(.system(.title3, design: .serif, weight: .semibold)).foregroundStyle(Palette.ink)
                }
            }
            Chart(bars) { bar in
                BarMark(x: .value(T("trend.axis.day"), bar.label), y: .value(T("trend.axis.hours"), bar.hours))
                    .foregroundStyle(bar.isLast ? Palette.accent : Palette.accent.opacity(0.4))
                    .cornerRadius(6)
                    .annotation(position: .top) {
                        if days <= 7 {
                            Text(bar.hours.formatted(.number.precision(.fractionLength(1))))
                                .font(.caption2).foregroundStyle(Palette.muted)
                        }
                    }
            }
            .chartYAxis(.hidden)
            .frame(height: 150)
            .accessibilityLabel(T("trend.duration"))
        }
        .nachtCard(padding: 14)
    }

    private var bedtimeCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("trend.bedtime")).font(.footnote.weight(.semibold)).foregroundStyle(Palette.muted)
            if let regularity = SleepMath.bedtimeRegularity(facts) {
                Text(SleepMath.clockText(eveningMinutes: regularity.eveningMinutes))
                    .font(.system(.title2, design: .serif, weight: .semibold)).monospacedDigit().foregroundStyle(Palette.ink)
                BedtimeStrip(minutes: facts.map { SleepMath.minutesAfterEvening($0.bedtime) })
                Text(T("trend.spread", regularity.spread)).font(.caption).foregroundStyle(Palette.sage)
            }
        }
        .nachtCard(padding: 14)
    }

    private var feelingCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("trend.feeling")).font(.footnote.weight(.semibold)).foregroundStyle(Palette.muted)
            if let average = SleepMath.averageFeeling(facts) {
                FeelingFace(value: Int(average.rounded()), size: 40)
                Text(T("trend.feeling.value", average.formatted(.number.precision(.fractionLength(1)))))
                    .font(.system(.title3, design: .serif, weight: .semibold)).foregroundStyle(Palette.ink)
            } else {
                Text("–").foregroundStyle(Palette.muted)
            }
        }
        .frame(maxHeight: .infinity, alignment: .topLeading)
        .nachtCard(padding: 14)
    }

    @ViewBuilder
    private var comparisonCard: some View {
        let comparisons = SleepMath.comparisons(facts).prefix(3)
        VStack(alignment: .leading, spacing: 12) {
            Text(T("trend.compare")).font(.subheadline.weight(.semibold)).foregroundStyle(Palette.ink)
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
                            Label(T("trend.compare.with", item.note.title), systemImage: item.note.symbol)
                                .font(.subheadline).foregroundStyle(Palette.ink)
                            Spacer()
                            Text(T("trend.compare.values",
                                   item.withNote.formatted(.number.precision(.fractionLength(1))),
                                   item.withoutNote.formatted(.number.precision(.fractionLength(1)))))
                                .font(.subheadline.weight(.semibold)).foregroundStyle(Palette.accent)
                        }
                        GeometryReader { proxy in
                            HStack(spacing: 6) {
                                Capsule().fill(Palette.accent).frame(width: proxy.size.width * 0.48 * item.withNote / 5)
                                Capsule().fill(Palette.sage.opacity(0.6)).frame(width: proxy.size.width * 0.48 * item.withoutNote / 5)
                            }
                        }
                        .frame(height: 6)
                        .accessibilityHidden(true)
                    }
                }
                Text(T("trend.compare.note")).font(.footnote).foregroundStyle(Palette.muted)
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Palette.accentSoft.opacity(0.6), in: RoundedRectangle(cornerRadius: 10))
            }
        }
        .nachtCard(padding: 14)
    }

    private var lockedCard: some View {
        VStack(spacing: 12) {
            Image(systemName: "chart.bar.xaxis").font(.largeTitle).foregroundStyle(Palette.accent)
            Text(T("trend.locked.title")).font(.headline).foregroundStyle(Palette.ink)
            Text(T("trend.locked.body")).font(.subheadline).foregroundStyle(Palette.muted).multilineTextAlignment(.center)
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
