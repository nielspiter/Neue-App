import SwiftUI
import SwiftData
import Combine
import PhotoCore

/// Eine Zeile im Verlaufsbild: eine Nacht, oder in der Gesamtansicht der Schnitt eines Monats. Stunden ab 18:00 des Abends.
struct BedSpan: Identifiable, Equatable {
    let id: Date
    let label: String
    let start: Double
    let end: Double
    let isLast: Bool

    var length: TimeInterval { (end - start) * 3600 }

    /// 18:00 des Abends, zu dem eine Zubettgehzeit gehört. Wer zwischen Mittag und 18:00 ins Bett geht (Schichtarbeit),
    /// bekommt den Abend desselben Tages; der Balken beginnt dann links der Achse.
    static func evening(for bed: Date, calendar: Calendar = .current) -> Date {
        let day = calendar.startOfDay(for: bed)
        let six = calendar.date(bySettingHour: 18, minute: 0, second: 0, of: day) ?? day
        let noon = calendar.date(bySettingHour: 12, minute: 0, second: 0, of: day) ?? day
        return bed < noon ? (calendar.date(byAdding: .day, value: -1, to: six) ?? six) : six
    }

    static func nights(_ nights: [NightFacts], short: Bool, calendar: Calendar = .current) -> [BedSpan] {
        let finished = nights.filter { $0.wakeTime != nil }.sorted { $0.bedtime < $1.bedtime }
        return finished.enumerated().map { index, night in
            let evening = evening(for: night.bedtime, calendar: calendar)
            let wake = night.wakeTime ?? night.bedtime
            return BedSpan(id: night.bedtime,
                           label: short ? wake.local(.dateTime.weekday(.abbreviated)) : wake.local(.dateTime.day().month(.defaultDigits)),
                           start: night.bedtime.timeIntervalSince(evening) / 3600,
                           end: wake.timeIntervalSince(evening) / 3600,
                           isLast: index == finished.count - 1)
        }
    }

    /// Je Monat die mittlere Zubettgeh- und Aufstehzeit.
    static func months(_ facts: [NightFacts], calendar: Calendar = .current) -> [BedSpan] {
        let groups = Dictionary(grouping: facts.filter { $0.wakeTime != nil }) { night in
            calendar.dateInterval(of: .month, for: night.wakeTime ?? night.bedtime)?.start ?? night.bedtime
        }
        let keys = groups.keys.sorted()
        return keys.map { key in
            let spans = nights(groups[key] ?? [], short: true, calendar: calendar)
            let count = Double(max(spans.count, 1))
            return BedSpan(id: key, label: key.local(.dateTime.month(.abbreviated).year(.twoDigits)),
                           start: spans.map(\.start).reduce(0, +) / count,
                           end: spans.map(\.end).reduce(0, +) / count,
                           isLast: key == keys.last)
        }
    }

    /// Achse mindestens 21 bis 10 Uhr, bei Schichtarbeit so weit wie nötig.
    static func domain(_ spans: [BedSpan]) -> ClosedRange<Double> {
        let low = min(3, (spans.map(\.start).min() ?? 3).rounded(.down))
        let high = max(16, (spans.map(\.end).max() ?? 16).rounded(.up))
        return low...high
    }

    /// Beschriftete Stunden (ab 18:00): 22, 0, 3, 6, 9 Uhr, dazu weitere Dreierschritte bei langen Achsen.
    static func ticks(_ domain: ClosedRange<Double>) -> [Double] {
        let late = stride(from: 6.0, through: 48.0, by: 3).filter { $0 <= domain.upperBound - 0.5 }
        // Wird die Achse sehr lang, reicht jede zweite Marke.
        let thin = late.count > 6 ? late.enumerated().filter { $0.offset % 2 == 0 }.map(\.element) : late
        let early: [Double] = domain.upperBound - domain.lowerBound <= 16 ? [4] : []
        return early + thin
    }

    /// Marken, die beschriftet werden: nur so viele, wie bei dieser Breite und Schrift nebeneinander passen. Mitternacht hat Vorrang.
    static func labels(_ domain: ClosedRange<Double>, width: CGFloat, minGap: CGFloat) -> [Double] {
        let perHour = width / CGFloat(domain.upperBound - domain.lowerBound)
        var shown: [Double] = []
        for tick in ticks(domain).sorted(by: { ($0 < 6 ? 1 : 0, $0) < ($1 < 6 ? 1 : 0, $1) })
        where shown.allSatisfy({ CGFloat(abs($0 - tick)) * perHour >= minGap }) {
            shown.append(tick)
        }
        return shown.sorted()
    }
}

/// Verlauf: mittlere Zeit im Bett groß, Bettzeiten je Nacht als Balken auf einer gemeinsamen Zeitachse, darunter
/// Regelmäßigkeit, Gefühl und Vergleich der Abende.
struct TrendView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.scenePhase) private var scenePhase
    /// Bezugstag der Zeiträume; rückt über Mitternacht und beim Zurückkehren in die App weiter.
    @State private var today = Date.now
    @Query(sort: \Night.bedtime, order: .reverse) private var nights: [Night]
    @State private var range = Range(rawValue: UserDefaults.standard.string(forKey: "shotRange") ?? "") ?? .week

    enum Range: String, CaseIterable, Identifiable {
        case week, month, all
        var id: String { rawValue }
        var title: String {
            switch self {
            case .week: return T("trend.7")
            case .month: return T("trend.30")
            case .all: return T("trend.all")
            }
        }
        var days: Int? {
            switch self {
            case .week: return 7
            case .month: return 30
            case .all: return nil
            }
        }
    }

    private var hasAccess: Bool {
        #if DEBUG
        // Nur für Bildschirmfotos: Ansicht mit Tintono Plus.
        if UserDefaults.standard.bool(forKey: "shotPlus") { return true }
        #endif
        return core.purchases.hasAccess
    }

    private var isLocked: Bool { range != .week && !hasAccess }

    private var facts: [NightFacts] { Self.select(nights.map(\.facts), days: range.days, now: today) }

    /// Nächte im Zeitraum, ab Mitternacht vor (days − 1) Tagen: jeder Wochentag höchstens einmal in der 7-Tage-Ansicht.
    static func select(_ nights: [NightFacts], days: Int?, now: Date = .now, calendar: Calendar = .current) -> [NightFacts] {
        let finished = nights.filter { $0.wakeTime != nil }
        guard let days else { return finished }
        let start = calendar.date(byAdding: .day, value: -(days - 1), to: calendar.startOfDay(for: now)) ?? now
        return finished.filter { ($0.wakeTime ?? .distantPast) >= start }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(T("tab.trend"))
                rangeTabs.padding(.top, 10)
                if isLocked {
                    lockedPreview.padding(.top, 22)
                } else if facts.isEmpty {
                    empty.padding(.top, 48)
                } else {
                    content
                }
            }
            .padding(.horizontal, Metrics.side)
            .padding(.top, 12)
            .padding(.bottom, 28)
        }
        .softBottom()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if isLocked {
                Button(T("trend.locked.button")) { core.isPaywallPresented = true }
                    .buttonStyle(MainButtonStyle())
                    .padding(.horizontal, Metrics.side)
                    .padding(.vertical, 10)
                    .background(Palette.ground)
            }
        }
        .nachtBackground()
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)) { _ in today = .now }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { today = .now }
        }
    }

    @ViewBuilder private var content: some View {
        let spans = range == .all ? BedSpan.months(facts) : BedSpan.nights(facts, short: range == .week)
        if let average = SleepMath.averageInBed(facts) {
            Text(SleepMath.durationText(average)).font(Typo.book(52)).monospacedDigit()
                .padding(.leading, -3).padding(.top, 18)
            Text(T("trend.inbed.average")).font(Typo.text(15)).foregroundStyle(Palette.muted)
        }
        SpanChart(spans: spans, dense: range == .month).padding(.top, 22)
        VStack(spacing: 0) {
            if let bed = SleepMath.bedtimeRegularity(facts) {
                valueRow(T("trend.bedtime"), SleepMath.clockLabel(minutesOfDay: bed.eveningMinutes + 18 * 60),
                         facts.count > 1 ? T("trend.spread", bed.spread) : nil)
            }
            if let sleep = SleepMath.averageDuration(facts) {
                valueRow(T("trend.duration"), SleepMath.durationText(sleep), T("trend.duration.sub", SleepMath.nightsWithDuration(facts)))
            }
            if let feeling = SleepMath.averageFeeling(facts) {
                valueRow(T("trend.feeling"), T("trend.feeling.value", feeling.oneDecimal), nil, mark: Int(feeling.rounded()))
            }
        }
        .padding(.top, 18)
        comparison.padding(.top, 28)
    }

    private var rangeTabs: some View {
        // Sehr große Schrift: untereinander, damit kein Wort gequetscht wird.
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
        return layout {
            ForEach(Range.allCases) { item in
                let on = range == item
                Button { range = item } label: {
                    ChipLabel(text: item.title, on: on, wide: true)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? [.isSelected, .isButton] : .isButton)
            }
        }
    }

    private func valueRow(_ title: String, _ value: String, _ detail: String?, mark: Int? = nil) -> some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(Typo.text(17))
                if let detail { Text(detail).font(Typo.text(14)).foregroundStyle(Palette.muted) }
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 12)
            Text(value).font(Typo.book(20, bold: true)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
            if let mark { FeelingMark(value: mark, height: 20).accessibilityHidden(true) }
        }
        .padding(.vertical, 12)
        .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
        .accessibilityElement(children: .combine)
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 8) {
            StepRamp(levels: StepRamp.full, color: Palette.hollow, barWidth: 6, hollow: true).frame(height: 110).padding(.bottom, 20)
            PageTitle(T("trend.empty"), size: 21)
            Text(T("trend.empty.sub")).font(Typo.text(16)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder private var comparison: some View {
        let items = Array(SleepMath.comparisons(facts).prefix(3))
        VStack(alignment: .leading, spacing: 12) {
            PageTitle(T("trend.compare"), size: 21)
            if !hasAccess {
                Text(T("trend.compare.locked.sub")).font(Typo.text(15)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                comparisonPreview
                Button(T("trend.locked.button")) { core.isPaywallPresented = true }.buttonStyle(QuietButtonStyle())
            } else if items.isEmpty {
                Text(T("trend.compare.empty")).font(Typo.text(15)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                ForEach(items, id: \.note) { item in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(item.note.title).font(Typo.text(17, bold: true))
                        Text(T("trend.compare.nights", item.nightsWith, item.nightsWithout))
                            .font(Typo.text(14)).foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true)
                        CompareBars(item: item, labelWidth: typeSize.isAccessibilitySize ? 96 : 56)
                    }
                    .padding(.vertical, 6)
                    .accessibilityElement(children: .combine)
                }
                Text(T("trend.compare.note")).font(Typo.text(14)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Ein Vergleich nur als Umriss, damit man sieht, was dort steht.
    @ViewBuilder private var comparisonPreview: some View {
        let preview = PlusPreview.make(nights.map(\.facts), days: 30, now: today)
        if let item = preview.comparison {
            VStack(alignment: .leading, spacing: 8) {
                Text(item.note.title).font(Typo.text(17, bold: true))
                CompareBars(item: item, hollow: true, labelWidth: typeSize.isAccessibilitySize ? 96 : 56)
                if preview.isExample { Text(T("preview.example")).font(Typo.text(13)).foregroundStyle(Palette.muted) }
            }
            .padding(.vertical, 6)
            .accessibilityHidden(true)
        }
    }

    /// Gesperrter Zeitraum: dieselbe Grafik wie später, freie Nächte gefüllt, ältere umrandet. Eigene Nächte, sonst ein Beispiel.
    private var lockedPreview: some View {
        let preview = PlusPreview.make(nights.map(\.facts), days: range.days, now: today)
        let monthly = range == .all
        let nightSpans = BedSpan.nights(preview.facts, short: false)
        let spans = monthly ? BedSpan.months(preview.facts) : nightSpans
        let edge = monthly ? (spans.last?.id ?? preview.freeFrom) : preview.freeFrom.addingTimeInterval(-12 * 3600)
        let older = nightSpans.filter { $0.id < preview.freeFrom.addingTimeInterval(-12 * 3600) }.count
        return VStack(alignment: .leading, spacing: 4) {
            PageTitle(range == .month ? T("trend.locked.title") : T("trend.locked.title.all"), size: 21)
            Text(preview.isExample ? T("preview.example") : T("trend.locked.yours", older))
                .font(Typo.text(15)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            SpanChart(spans: spans, dense: !monthly, hollowBefore: edge).padding(.top, 14)
        }
    }
}

/// Bettzeiten als runde Balken; links der Tag, rechts die Dauer, oben die Uhrzeiten.
struct SpanChart: View {
    let spans: [BedSpan]
    var dense = false
    /// Ältere Nächte nur umrandet und ohne Dauer (Vorschau von Tintono Plus).
    var hollowBefore: Date?
    @Environment(\.dynamicTypeSize) private var typeSize

    private var big: Bool { typeSize.isAccessibilitySize }
    private var labelWidth: CGFloat { big ? 84 : (dense ? 48 : 52) }
    private var valueWidth: CGFloat { big ? 104 : 64 }
    private var rowHeight: CGFloat { big ? 44 : (dense ? 22 : 32) }
    private var barHeight: CGFloat { dense ? 10 : 14 }
    /// Platz, den eine zweistellige Uhrzeit braucht; wächst mit der Schrift.
    @ScaledMetric(relativeTo: .footnote) private var labelGap: CGFloat = 20

    /// Stunde auf der Achse als Punkt von links.
    private func place(_ hour: Double, in domain: ClosedRange<Double>, width: CGFloat) -> CGFloat {
        width * CGFloat((hour - domain.lowerBound) / (domain.upperBound - domain.lowerBound))
    }

    var body: some View {
        let domain = BedSpan.domain(spans)
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                Color.clear.frame(width: labelWidth, height: 1)
                GeometryReader { proxy in
                    ForEach(BedSpan.labels(domain, width: proxy.size.width, minGap: labelGap), id: \.self) { tick in
                        Text("\((Int(tick) + 18) % 24)")
                            .font(Typo.text(13)).monospacedDigit().foregroundStyle(Palette.muted)
                            .fixedSize()
                            .position(x: place(tick, in: domain, width: proxy.size.width), y: 9)
                    }
                }
                .frame(height: big ? 30 : 18)
                Color.clear.frame(width: valueWidth, height: 1)
            }
            .accessibilityHidden(true)
            ZStack {
                HStack(spacing: 8) {
                    Color.clear.frame(width: labelWidth)
                    GeometryReader { proxy in
                        ForEach(BedSpan.ticks(domain), id: \.self) { tick in
                            Rectangle().fill(Palette.line).frame(width: 1, height: proxy.size.height)
                                .position(x: place(tick, in: domain, width: proxy.size.width), y: proxy.size.height / 2)
                        }
                    }
                    Color.clear.frame(width: valueWidth)
                }
                VStack(spacing: 0) {
                    ForEach(spans) { span in row(span, domain: domain) }
                }
            }
        }
    }

    private func row(_ span: BedSpan, domain: ClosedRange<Double>) -> some View {
        let hidden = hollowBefore.map { span.id < $0 } ?? false
        return HStack(spacing: 8) {
            Text(span.label)
                .font(Typo.text(dense ? 12 : 14, bold: span.isLast)).foregroundStyle(span.isLast ? Palette.ink : Palette.muted)
                .monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
                .frame(width: labelWidth, alignment: .leading)
            GeometryReader { proxy in
                let start = place(span.start, in: domain, width: proxy.size.width)
                let width = max(barHeight, place(span.end, in: domain, width: proxy.size.width) - start)
                NightStroke(color: hidden ? Palette.hollow : (span.isLast ? Palette.accent : Palette.quiet), hollow: hidden)
                    .frame(width: width, height: barHeight)
                    .position(x: start + width / 2, y: proxy.size.height / 2)
            }
            Text(hidden ? "" : SleepMath.durationText(span.length))
                .font(Typo.text(dense ? 12 : 13, bold: span.isLast)).foregroundStyle(span.isLast ? Palette.ink : Palette.muted)
                .monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
                .frame(width: valueWidth, alignment: .trailing)
        }
        .frame(height: rowHeight)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(span.label)
        .accessibilityValue(hidden ? T("paywall.headline") : SleepMath.durationText(span.length))
    }
}
