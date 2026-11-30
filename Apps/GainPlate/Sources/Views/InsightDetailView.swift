import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Detailseite einer Kachel der Einblicke (Vorbild MacroFactor): Durchschnitt mit Zeitraum und Zahl der Tage, Diagramm,
/// gemeinsame Zeitraum-Leiste 1W–Alle, Legende und ein Erklärkasten. Nur Tage mit Einträgen zählen.
struct InsightDetailView: View {
    let metric: InsightMetric

    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \Meal.date) private var meals: [Meal]
    @Query(sort: \WeightEntry.date) private var weights: [WeightEntry]
    /// Gemeinsamer Zeitraum aller Detailseiten (bleibt beim Wechsel zwischen den Seiten gleich).
    @AppStorage("gain.insights.range") private var rangeRaw: String = InsightRange.month.rawValue
    /// Energiebilanz: gegen Ziele statt gegen den Energieverbrauch.
    @State private var versusGoals = false
    @State private var showWeight = false
    @State private var showWeighIns = false

    private var range: InsightRange { InsightRange(rawValue: rangeRaw) ?? .month }
    private var allowed: Bool { Protection.insightMetrics(plan: planStore.plan).contains(metric) }

    var body: some View {
        let data = InsightContext(meals: meals, weights: weights, plan: planStore.plan)
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if allowed {
                    content(data)
                    explainer
                } else {
                    // Schutzfall: diese Seite gibt es nicht (keine Bilanz, kein Zielfortschritt).
                    Card {
                        Text(T("weekly.protected")).font(.subheadline)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .screenBackground()
        .navigationTitle(metric.title)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showWeight) {
            WeightEntrySheet(initial: data.trend.last?.kg ?? planStore.plan?.startWeight ?? 70)
        }
        .sheet(isPresented: $showWeighIns) {
            NavigationStack { WeightLogView() }
        }
    }

    @ViewBuilder private func content(_ data: InsightContext) -> some View {
        switch metric {
        case .expenditure: expenditureDetail(data)
        case .weightTrend: weightDetail(data)
        case .energyBalance: balanceDetail(data)
        case .goalProgress: goalDetail(data)
        case .kcal, .protein, .carbs, .fat:
            if let nutrient = metric.nutrient { nutrientDetail(nutrient, data) }
        }
    }

    // MARK: Bausteine

    /// Kopf: kleine Überschrift, großer Wert mit Einheit, darunter Zeilen (Zeitraum, Grundlage).
    private func header(_ label: String, _ rawValue: String, unit rawUnit: String, lines: [String]) -> some View {
        // Gewählte Einheit (kg/lb, kcal/kJ), gerechnet bleibt metrisch.
        let (value, unit) = Units.split(value: rawValue, unit: rawUnit)
        return VStack(alignment: .leading, spacing: 4) {
            Text(label).font(.caption).foregroundStyle(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value)
                    .font(theme.font(.title, weight: .bold))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                if !unit.isEmpty { Text(unit).font(.subheadline).foregroundStyle(.secondary) }
            }
            ForEach(Array(lines.filter { !$0.isEmpty }.enumerated()), id: \.offset) { _, line in
                Text(line).font(.footnote).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func chartCard<C: View>(@ViewBuilder _ chart: () -> C) -> some View {
        Card(padding: 14) {
            chart().frame(height: 230)
        }
    }

    private func emptyChart(_ text: String) -> some View {
        Text(text).font(.subheadline).foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var rangeBar: some View {
        InsightRangeBar(selection: $rangeRaw)
    }

    private func legend(_ items: [(String, LegendSwatch)]) -> some View {
        HStack(spacing: 16) {
            ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                HStack(spacing: 6) {
                    item.1
                    Text(item.0).font(.caption).foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 4)
        .accessibilityElement(children: .combine)
    }

    private var explainer: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(metric.aboutTitle, systemImage: "lightbulb")
                .font(theme.font(.headline, weight: .semibold))
            Text(metric.aboutText)
                .font(.subheadline)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.accent.opacity(0.1), in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
    }

    private func basisLine(_ days: Int) -> String {
        days == 0 ? T("insight.basis.none") : InsightFormat.basis(days) + " · " + T("insight.today.later")
    }

    /// Punkte für eine Ziel- oder Vergleichslinie: je Tag bzw. je Woche (Mitte des Balkens) der Schnitt der Tageswerte.
    private func linePoints(_ data: InsightContext, start: Date, value: (Date) -> Double) -> [(date: Date, value: Double)] {
        let calendar = Calendar.current
        let size = range.bucketDays
        var first = calendar.startOfDay(for: start)
        if size == 7, let week = calendar.dateInterval(of: .weekOfYear, for: first) { first = week.start }
        var out: [(date: Date, value: Double)] = []
        var day = first
        while day <= data.today {
            var sum = 0.0
            for i in 0..<size {
                let d = calendar.date(byAdding: .day, value: i, to: day) ?? day
                sum += value(d)
            }
            let mid = day.addingTimeInterval(Double(size) * 43_200)
            out.append((date: mid, value: sum / Double(size)))
            guard let next = calendar.date(byAdding: .day, value: size, to: day) else { break }
            day = next
        }
        return out
    }

    private var barUnit: Calendar.Component { range.bucketDays == 1 ? .day : .weekOfYear }

    // MARK: Kalorien und Nährwerte

    @ViewBuilder private func nutrientDetail(_ nutrient: InsightNutrient, _ data: InsightContext) -> some View {
        let start = data.start(range)
        let avg = InsightMath.average(data.intake, nutrient: nutrient, from: start, now: data.now)
        let points = InsightMath.series(data.intake, nutrient: nutrient, from: start, now: data.now, bucketDays: range.bucketDays)
        let plan = data.compares ? data.plan : nil
        let targets: [(date: Date, value: Double)] = plan.map { p in linePoints(data, start: start) { nutrient.target(plan: p, on: $0) } } ?? []
        let color = nutrient.color(theme)

        header(T("insight.average"), InsightFormat.average(avg, nutrient), unit: nutrient.unit,
               lines: [InsightFormat.dates(start, data.today), basisLine(avg.loggedDays)])
        chartCard {
            if points.isEmpty {
                emptyChart(T("insight.empty.food"))
            } else {
                Chart {
                    ForEach(Array(targets.enumerated()), id: \.offset) { _, t in
                        if let band = nutrient.band(target: t.value) {
                            AreaMark(x: .value("Tag", t.date), yStart: .value("von", band.low), yEnd: .value("bis", band.high))
                                .foregroundStyle(color.opacity(0.12))
                        }
                    }
                    ForEach(points, id: \.date) { p in
                        BarMark(x: .value("Tag", p.date, unit: barUnit), y: .value(nutrient.unit, p.value))
                            .foregroundStyle(color.opacity(0.85))
                            .cornerRadius(3)
                    }
                    ForEach(Array(targets.enumerated()), id: \.offset) { _, t in
                        LineMark(x: .value("Tag", t.date), y: .value(T("insight.legend.target"), t.value), series: .value("s", "target"))
                            .foregroundStyle(Color.secondary)
                            .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                            .interpolationMethod(.stepCenter)
                    }
                }
                .chartXScale(domain: start...data.axisEnd)
            }
        }
        rangeBar
        legend(legendItems(color: color, target: plan != nil, band: plan != nil && nutrient.band(target: 1) != nil))
        if avg.hasEstimates || nutrient == .kcal {
            Text(T("insight.note.estimates"))
                .font(.caption).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func legendItems(color: Color, target: Bool, band: Bool) -> [(String, LegendSwatch)] {
        var items: [(String, LegendSwatch)] = [(T("insight.legend.intake"), LegendSwatch(kind: .bar, color: color))]
        if target { items.append((T("insight.legend.target"), LegendSwatch(kind: .dashed, color: .secondary))) }
        if band { items.append((T("insight.legend.band"), LegendSwatch(kind: .band, color: color))) }
        return items
    }

    // MARK: Gewichtstrend

    @ViewBuilder private func weightDetail(_ data: InsightContext) -> some View {
        let start = data.start(range)
        let dots = data.weights.filter { $0.date >= start && $0.date <= data.now }
        let trend = data.trend.filter { $0.date >= start }
        let change: Double? = trend.count >= 2 ? (trend.last?.kg ?? 0) - (trend.first?.kg ?? 0) : nil

        HStack(alignment: .top) {
            header(T("insight.weight.trend"), trend.last.map { $0.kg.oneDecimal } ?? InsightFormat.dash(), unit: "kg",
                   lines: [InsightFormat.dates(start, data.today),
                           dots.count == 1 ? T("insight.weighins.one") : T("insight.weighins", dots.count)])
            header(T("insight.weight.change"),
                   change.map { ($0 >= 0 ? "+" : "") + $0.oneDecimal } ?? InsightFormat.dash(), unit: change == nil ? "" : "kg", lines: [])
        }
        chartCard {
            if dots.isEmpty {
                emptyChart(T("insight.empty.weight"))
            } else {
                Chart {
                    ForEach(Array(dots.enumerated()), id: \.offset) { _, w in
                        PointMark(x: .value("Tag", w.date), y: .value(T("insight.legend.scale"), w.kg))
                            .foregroundStyle(theme.accent.opacity(0.4))
                            .symbolSize(30)
                    }
                    ForEach(Array(trend.enumerated()), id: \.offset) { _, p in
                        LineMark(x: .value("Tag", p.date), y: .value(T("insight.legend.trend"), p.kg), series: .value("s", "trend"))
                            .foregroundStyle(theme.accent)
                            .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round))
                            .interpolationMethod(.catmullRom)
                    }
                }
                .chartXScale(domain: start...data.axisEnd)
                .chartYScale(domain: .automatic(includesZero: false))
            }
        }
        rangeBar
        legend([(T("insight.legend.scale"), LegendSwatch(kind: .dot, color: theme.accent.opacity(0.5))),
                (T("insight.legend.trend"), LegendSwatch(kind: .line, color: theme.accent))])
        Button { showWeight = true } label: {
            Label(T("insight.weight.past"), systemImage: "calendar.badge.plus")
        }
        .buttonStyle(.secondary)
        // Einzelne Wiegungen berichtigen oder löschen (G-21).
        Button { showWeighIns = true } label: {
            Label(T("weight.list.open"), systemImage: "list.bullet")
                .frame(minHeight: 44)
        }
        .font(.system(.subheadline, weight: .semibold))
        .foregroundStyle(theme.accent)
    }

    // MARK: Zielfortschritt

    @ViewBuilder private func goalDetail(_ data: InsightContext) -> some View {
        if let plan = data.plan {
            let start = data.start(range)
            let trend = data.trend.filter { $0.date >= start }
            let current = data.trend.last?.kg
            let progress = InsightMath.goalProgress(plan: plan, trendKg: current)
            let gained = (current ?? plan.startWeight) - plan.startWeight
            header(T("insight.goal.label"), progress.map { "≈ " + ($0 * 100).insightStep(5).whole } ?? InsightFormat.dash(),
                   unit: progress == nil ? "" : "%",
                   lines: [T("insight.goal.kg", (gained >= 0 ? "+" : "") + gained.oneDecimal, plan.totalGain.oneDecimal),
                           T("insight.goal.basis")])
            if let progress {
                ProgressView(value: progress).tint(theme.accent)
            }
            chartCard {
                if trend.isEmpty {
                    emptyChart(T("insight.empty.weight"))
                } else {
                    Chart {
                        RuleMark(y: .value(T("insight.legend.goal"), plan.targetWeight))
                            .foregroundStyle(theme.accentSecondary)
                            .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                        RuleMark(y: .value(T("insight.legend.start"), plan.startWeight))
                            .foregroundStyle(Color.secondary.opacity(0.6))
                            .lineStyle(StrokeStyle(lineWidth: 1, dash: [2, 3]))
                        ForEach(Array(trend.enumerated()), id: \.offset) { _, p in
                            LineMark(x: .value("Tag", p.date), y: .value(T("insight.legend.trend"), p.kg), series: .value("s", "trend"))
                                .foregroundStyle(theme.accent)
                                .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round))
                                .interpolationMethod(.catmullRom)
                        }
                    }
                    .chartXScale(domain: start...data.axisEnd)
                    .chartYScale(domain: .automatic(includesZero: false))
                }
            }
            rangeBar
            legend([(T("insight.legend.trend"), LegendSwatch(kind: .line, color: theme.accent)),
                    (T("insight.legend.goal"), LegendSwatch(kind: .dashed, color: theme.accentSecondary)),
                    (T("insight.legend.start"), LegendSwatch(kind: .dashed, color: .secondary))])
        }
    }

    // MARK: Energieverbrauch

    private var historyStep: Int {
        guard let days = range.days else { return 7 }
        return days <= 30 ? 1 : days <= 91 ? 3 : 7
    }

    @ViewBuilder private func expenditureDetail(_ data: InsightContext) -> some View {
        let start = data.start(range)
        let e = data.expenditure
        let history = Expenditure.history(intake: data.intake, weights: data.weights, from: start, now: data.now, step: historyStep)

        header(T("insight.exp.label"), e.map(InsightFormat.range) ?? InsightFormat.dash(), unit: e == nil ? "" : "kcal",
               lines: expenditureLines(e))
        chartCard {
            if history.count < 2 {
                emptyChart(T("insight.exp.empty"))
            } else {
                Chart {
                    ForEach(history, id: \.date) { p in
                        AreaMark(x: .value("Tag", p.date), yStart: .value("von", p.low), yEnd: .value("bis", p.high))
                            .foregroundStyle(theme.accent.opacity(0.2))
                        LineMark(x: .value("Tag", p.date), y: .value("kcal", (p.low + p.high) / 2), series: .value("s", "mid"))
                            .foregroundStyle(theme.accent)
                            .lineStyle(StrokeStyle(lineWidth: 2))
                    }
                }
                .chartXScale(domain: start...data.axisEnd)
                .chartYScale(domain: .automatic(includesZero: false))
            }
        }
        rangeBar
        legend([(T("insight.legend.expRange"), LegendSwatch(kind: .band, color: theme.accent)),
                (T("insight.legend.expMid"), LegendSwatch(kind: .line, color: theme.accent))])
        Label(T("insight.exp.how"), systemImage: "function")
            .font(.caption).foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func expenditureLines(_ e: ExpenditureEstimate?) -> [String] {
        guard let e else { return [T("insight.exp.none")] }
        switch e.source {
        case .data:
            return [T("insight.exp.source.data", e.loggedDays, e.spanDays, e.weighIns)]
        case .formula:
            return [T("insight.exp.source.formula"), T("insight.notEnough") + ": " + InsightFormat.missing(e)]
        }
    }

    // MARK: Energiebilanz

    @ViewBuilder private func balanceDetail(_ data: InsightContext) -> some View {
        let start = data.start(range)
        let e = data.expenditure
        let reference = data.balanceReference(goals: versusGoals)
        let periodDays = (Calendar.current.dateComponents([.day], from: start, to: data.today).day ?? 0) + 1
        let overall = InsightMath.balanceRows(data.intake, periods: [periodDays], now: data.now, reference: reference).first
        let rows = InsightMath.balanceRows(data.intake, now: data.now, reference: reference)
        let points = InsightMath.series(data.intake, nutrient: .kcal, from: start, now: data.now, bucketDays: range.bucketDays)
        let history: [(date: Date, low: Double, high: Double)] = versusGoals ? [] :
            Expenditure.history(intake: data.intake, weights: data.weights, from: start, now: data.now, step: historyStep)
        let goalPlan: GainPlan? = versusGoals ? data.plan : nil
        let targets: [(date: Date, value: Double)] = goalPlan.map { p in linePoints(data, start: start) { p.kcalTarget(on: $0) } } ?? []

        Picker(T("insight.energyBalance"), selection: $versusGoals) {
            Text(T("insight.balance.vsExp")).tag(false)
            Text(T("insight.balance.vsGoals")).tag(true)
        }
        .pickerStyle(.segmented)
        header(T("insight.average"), overall.map { InsightFormat.verdict($0.verdict, goals: versusGoals) } ?? InsightFormat.dash(),
               unit: "", lines: [InsightFormat.dates(start, data.today), basisLine(overall?.loggedDays ?? 0)])
        chartCard {
            if points.isEmpty {
                emptyChart(T("insight.empty.food"))
            } else {
                Chart {
                    ForEach(points, id: \.date) { p in
                        BarMark(x: .value("Tag", p.date, unit: barUnit), y: .value("kcal", p.value))
                            .foregroundStyle(theme.accent.opacity(0.8))
                            .cornerRadius(3)
                    }
                    if versusGoals {
                        ForEach(Array(targets.enumerated()), id: \.offset) { _, t in
                            LineMark(x: .value("Tag", t.date), y: .value(T("insight.legend.target"), t.value), series: .value("s", "goal"))
                                .foregroundStyle(Color.secondary)
                                .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                                .interpolationMethod(.stepCenter)
                        }
                    } else if history.count >= 2 {
                        ForEach(history, id: \.date) { h in
                            LineMark(x: .value("Tag", h.date), y: .value("kcal", (h.low + h.high) / 2), series: .value("s", "exp"))
                                .foregroundStyle(theme.accentSecondary)
                                .lineStyle(StrokeStyle(lineWidth: 2))
                        }
                    } else if let e {
                        RuleMark(y: .value("kcal", e.mid))
                            .foregroundStyle(theme.accentSecondary)
                            .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                    }
                }
                .chartXScale(domain: start...data.axisEnd)
            }
        }
        rangeBar
        legend([(T("insight.legend.intake"), LegendSwatch(kind: .bar, color: theme.accent)),
                versusGoals ? (T("insight.legend.target"), LegendSwatch(kind: .dashed, color: .secondary))
                            : (T("insight.exp.label"), LegendSwatch(kind: .line, color: theme.accentSecondary))])
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Text(versusGoals ? T("insight.balance.table.goals") : T("insight.balance.table.exp"))
                    .font(theme.font(.headline, weight: .semibold))
                ForEach(rows, id: \.days) { row in
                    HStack(alignment: .firstTextBaseline) {
                        Text(T("insight.balance.days", row.days))
                            .font(.subheadline).foregroundStyle(.secondary)
                            .frame(width: 70, alignment: .leading)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(InsightFormat.verdict(row.verdict, goals: versusGoals))
                                .font(.subheadline.weight(.semibold))
                                .fixedSize(horizontal: false, vertical: true)
                            if row.loggedDays > 0 {
                                Text(InsightFormat.basis(row.loggedDays)).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                        Spacer(minLength: 0)
                    }
                    .accessibilityElement(children: .combine)
                }
                Text(balanceNote(e))
                    .font(.caption).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func balanceNote(_ e: ExpenditureEstimate?) -> String {
        if versusGoals { return T("insight.balance.note") }
        guard let e else { return T("insight.exp.none") }
        return T("insight.balance.note") + " " + (e.source == .formula ? T("insight.balance.note.formula") : T("insight.balance.note.data"))
    }
}

/// Gemeinsame Zeitraum-Leiste 1W / 1M / 3M / 6M / 1J / Alle.
struct InsightRangeBar: View {
    @Environment(\.theme) private var theme
    @Binding var selection: String

    var body: some View {
        HStack(spacing: 6) {
            ForEach(InsightRange.allCases) { range in
                let selected = range.rawValue == selection
                Button {
                    withAnimation(.snappy) { selection = range.rawValue }
                } label: {
                    Text(range.label)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background(selected ? theme.accent : Color.secondary.opacity(0.12), in: Capsule())
                        .foregroundStyle(selected ? theme.onAccent : Color.primary)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
    }
}

/// Kleines Zeichen in der Legende.
struct LegendSwatch: View {
    enum Kind { case bar, line, dashed, band, dot }
    let kind: Kind
    let color: Color

    var body: some View {
        switch kind {
        case .bar:
            RoundedRectangle(cornerRadius: 2).fill(color).frame(width: 8, height: 12)
        case .line:
            Capsule().fill(color).frame(width: 16, height: 3)
        case .dashed:
            HStack(spacing: 2) {
                ForEach(0..<3, id: \.self) { _ in Capsule().fill(color).frame(width: 4, height: 2) }
            }
        case .band:
            RoundedRectangle(cornerRadius: 2).fill(color.opacity(0.2)).frame(width: 14, height: 10)
        case .dot:
            Circle().fill(color).frame(width: 7, height: 7)
        }
    }
}
