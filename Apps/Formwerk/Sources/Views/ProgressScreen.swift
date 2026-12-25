import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Fortschritt: ein Verlauf (Körperfett-Spanne, Muskelgruppe in Stufen, Gewicht, Taille), 12-Wochen-Plan, Abzeichen.
struct ProgressScreen: View {
    enum Metric: String, CaseIterable, Identifiable {
        case bodyFat, level, weight, waist
        var id: String { rawValue }
    }

    /// Ein Punkt im Verlauf; `low`/`high` nur bei Spannen.
    struct Point: Identifiable {
        let id = UUID()
        let date: Date
        let value: Double
        var low: Double?
        var high: Double?
    }

    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \CheckIn.date) private var checkIns: [CheckIn]
    @Query(sort: \Workout.date) private var workouts: [Workout]
    @Query(sort: \BodyMeasure.date) private var measures: [BodyMeasure]

    let now: Date
    let onCheckIn: () -> Void

    @State private var metric: Metric?
    @State private var region = BodyRegion.shoulders
    @State private var showMeasure = false
    @State private var showsAllBadges = false

    private var plan: BodyPlan? { planStore.plan }
    /// „Zahlen ausblenden“: kein Körperfett, kein Gewicht, kein Maßband.
    private var hidesNumbers: Bool { plan?.hideBodyFat ?? false }
    private var metrics: [Metric] { hidesNumbers ? [.level] : Metric.allCases }
    private var current: Metric {
        if let metric, metrics.contains(metric) { return metric }
        return hidesNumbers ? .level : .bodyFat
    }

    var body: some View {
        FormPage(title: T("tab.progress")) {
            Text(T("progress.sentence", checkIns.count, workouts.count))
                .font(.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
            if let plan { planBlock(plan) }
            chartBlock
            if !hidesNumbers {
                Button(T("measure.open")) { showMeasure = true }.buttonStyle(.formText)
            }
            badgeBlock
        }
        .sheet(isPresented: $showMeasure) { MeasureSheet() }
    }

    // MARK: Verlauf

    private func title(_ metric: Metric) -> String {
        switch metric {
        case .bodyFat: return T("progress.metric.bf")
        case .level: return T("progress.metric.level")
        case .weight: return T("measure.weight")
        case .waist: return T("measure.waist.tape")
        }
    }

    private var unit: String {
        switch current {
        case .bodyFat: return T("progress.unit.bf")
        case .level: return region.title
        case .weight: return "kg"
        case .waist: return "cm"
        }
    }

    private var points: [Point] {
        switch current {
        case .bodyFat:
            return checkIns.filter { $0.bfHigh > 0 }.map { checkIn in
                let shown = checkIn.bodyFat.shown
                return Point(date: checkIn.date, value: shown.mid, low: shown.low, high: shown.high)
            }
        case .level:
            return checkIns.compactMap { checkIn in
                checkIn.score(for: region.rawValue).map { Point(date: checkIn.date, value: Double(RegionLevel(score: $0).rawValue)) }
            }
        case .weight:
            return CheckInMath.weights(checkIns: checkIns, measures: measures).map { Point(date: $0.date, value: $0.kg) }
        case .waist:
            return measures.filter { $0.waistCm > 0 }.map { Point(date: $0.date, value: $0.waistCm) }
        }
    }

    private var chartBlock: some View {
        VStack(alignment: .leading, spacing: 14) {
            Hairline()
            HStack {
                if metrics.count > 1 { menu } else { Text(title(current)).font(.wide(.title3)).foregroundStyle(Ink.text) }
                Spacer(minLength: 8)
                if current == .level { regionMenu }
            }
            if points.isEmpty {
                Text(emptyText).font(.body).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
                if checkIns.isEmpty, current == .bodyFat || current == .level {
                    Button(T("home.first.cta"), action: onCheckIn).buttonStyle(.formMain)
                }
            } else {
                Text(unit).font(.footnote).foregroundStyle(Ink.sub)
                chart.frame(height: 220)
                Text(caption).font(.footnote).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var menu: some View {
        Menu {
            Picker(T("progress.metric"), selection: Binding(get: { current }, set: { metric = $0 })) {
                ForEach(metrics) { Text(title($0)).tag($0) }
            }
        } label: {
            menuLabel(title(current), font: .wide(.title3))
        }
        .accessibilityLabel(T("progress.metric") + ": " + title(current))
    }

    private var regionMenu: some View {
        Menu {
            Picker(T("progress.region"), selection: $region) {
                ForEach(BodyRegion.allCases, id: \.self) { Text($0.title).tag($0) }
            }
        } label: {
            menuLabel(region.title, font: .subheadline.weight(.semibold))
        }
        .accessibilityLabel(T("progress.region") + ": " + region.title)
    }

    private func menuLabel(_ text: String, font: Font) -> some View {
        HStack(spacing: 6) {
            Text(text).font(font).lineLimit(1).minimumScaleFactor(0.6)
            Image(systemName: "chevron.up.chevron.down").font(.caption2.weight(.semibold))
        }
        .foregroundStyle(Ink.text)
        .frame(minHeight: 44)
    }

    private var emptyText: String {
        switch current {
        case .bodyFat, .level: return checkIns.isEmpty ? T("progress.empty") : T("progress.empty.ai")
        case .weight, .waist: return T("progress.empty.measure")
        }
    }

    private var caption: String {
        switch current {
        case .bodyFat: return T("progress.caption.bf")
        case .level: return T("progress.caption.level")
        case .weight, .waist: return T("progress.caption.measure")
        }
    }

    /// Genau drei Daten auf der Achse: Anfang, Mitte, letzter Eintrag.
    private var axisDates: [Date] {
        guard let first = points.first?.date, let last = points.last?.date else { return [] }
        guard last.timeIntervalSince(first) > 6 * 86_400 else { return [last] }
        return [first, first.addingTimeInterval(last.timeIntervalSince(first) / 2), last]
    }

    private var chart: some View {
        let newest = points.last?.id
        return Chart(points) { point in
            if let low = point.low, let high = point.high {
                // Nur die Spanne, keine Linie durch die Mitte: Einen genauen Wert gibt es nicht.
                BarMark(x: .value("x", point.date), yStart: .value("low", low), yEnd: .value("high", high), width: .fixed(12))
                    .foregroundStyle(point.id == newest ? theme.accent : Ink.line(1, of: 3))
                    .cornerRadius(2)
            } else {
                LineMark(x: .value("x", point.date), y: .value("y", point.value))
                    .foregroundStyle(theme.accent)
                    .lineStyle(StrokeStyle(lineWidth: 2))
                PointMark(x: .value("x", point.date), y: .value("y", point.value))
                    .foregroundStyle(theme.accent)
                    .symbolSize(point.id == newest ? 90 : 30)
            }
        }
        .chartXScale(range: .plotDimension(padding: 10))
        .chartYScale(domain: yDomain)
        .chartXAxis {
            AxisMarks(values: axisDates) { value in
                AxisValueLabel(anchor: anchor(value.index, of: value.count), collisionResolution: .disabled) {
                    Text(value.as(Date.self)?.shortDay ?? "").font(.caption).foregroundStyle(Ink.sub)
                }
            }
        }
        .chartYAxis {
            if current == .level {
                AxisMarks(position: .leading, values: [1.0, 2.0, 3.0]) { value in
                    AxisGridLine().foregroundStyle(Ink.hair)
                    AxisValueLabel {
                        Text(RegionLevel(rawValue: Int(value.as(Double.self) ?? 1))?.title ?? "").font(.caption).foregroundStyle(Ink.sub)
                    }
                }
            } else {
                AxisMarks(position: .leading, values: .automatic(desiredCount: 4)) { value in
                    AxisGridLine().foregroundStyle(Ink.hair)
                    AxisValueLabel {
                        Text(value.as(Double.self)?.whole ?? "").font(.caption).foregroundStyle(Ink.sub)
                    }
                }
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }

    private func anchor(_ index: Int, of count: Int) -> UnitPoint {
        if count == 1 || index == count - 1 { return .topTrailing }
        return index == 0 ? .topLeading : .top
    }

    private var yDomain: ClosedRange<Double> {
        if current == .level { return 0.7...3.3 }
        let lows = points.map { $0.low ?? $0.value }, highs = points.map { $0.high ?? $0.value }
        let low = lows.min() ?? 0, high = highs.max() ?? 1
        return (low - 2).rounded(.down)...(high + 2).rounded(.up)
    }

    // MARK: Plan

    private func planBlock(_ plan: BodyPlan) -> some View {
        let done = plan.doneDates(checkIns: checkIns.map(\.date))
        let open = zip(plan.checkInDates, done).first { !$0.1 }?.0
        let isOver = plan.isOver(now: now)
        return VStack(alignment: .leading, spacing: 12) {
            FormHeading(T("progress.plan"), trailing: isOver ? nil : T("week.of", min(plan.week(now: now), BodyPlan.blockWeeks), BodyPlan.blockWeeks))
            WeekTape(plan: plan, done: done, now: now, showsDates: true)
            Text(isOver ? T("plan.over") : nextText(open)).font(.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
            if isOver {
                Button(T("plan.again")) { planStore.startNextBlock(now: now) }.buttonStyle(.formText)
            }
        }
    }

    private func nextText(_ open: Date?) -> String {
        guard let open else { return T("progress.plan.done") }
        return open <= now ? T("progress.plan.due") : T("progress.plan.next", open.weekdayDay)
    }

    // MARK: Abzeichen

    private var badgeBlock: some View {
        let all = AppRecipe.badges
        let open = all.filter { badges.unlocked[$0.id] == nil }
        // Erreichte und das nächste offene; der Rest auf Wunsch.
        let shown = showsAllBadges ? all : all.filter { badges.unlocked[$0.id] != nil || $0.id == open.first?.id }
        return VStack(alignment: .leading, spacing: 0) {
            FormHeading(T("progress.badges"), trailing: T("progress.badges.count", badges.unlocked.count, all.count)).padding(.bottom, 8)
            ForEach(shown) { badge in
                Hairline()
                badgeRow(badge)
            }
            if shown.count < all.count {
                Hairline()
                Button(T("progress.badges.all")) { withAnimation { showsAllBadges = true } }.buttonStyle(.formText)
            }
        }
    }

    private func badgeRow(_ badge: Badge) -> some View {
        let date = badges.unlocked[badge.id]
        return HStack(alignment: .firstTextBaseline, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(badge.title).font(.body.weight(.medium)).foregroundStyle(date == nil ? Ink.sub : Ink.text)
                Text(badge.detail).font(.footnote).foregroundStyle(Ink.sub)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            if let date {
                Text(date.shortDay).font(.subheadline.weight(.semibold)).foregroundStyle(theme.accent)
            }
        }
        .padding(.vertical, 10)
        .accessibilityElement(children: .combine)
        .accessibilityValue(date == nil ? T("badge.open") : "")
    }
}
