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
    @AppStorage(ExpenditureSettings.storageKey) private var expSettingsData = Data()
    /// Angetippter oder gezogener Tag im Diagramm (Nr. 147: einzelne Werte lesen).
    @State private var selectedDate: Date?

    private var range: InsightRange { InsightRange(rawValue: rangeRaw) ?? .month }
    private var allowed: Bool { Protection.insightMetrics(plan: planStore.plan).contains(metric) }

    var body: some View {
        let data = InsightContext(meals: meals, weights: weights, plan: planStore.plan,
                                  settings: ExpenditureSettings.decode(expSettingsData))
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if allowed {
                    content(data)
                    explainer
                } else {
                    // Schutzfall: diese Seite gibt es nicht (keine Bilanz, kein Zielfortschritt).
                    Card(padding: GPSpace.outer) {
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
        .onChange(of: rangeRaw) { _, _ in selectedDate = nil }
        .onChange(of: versusGoals) { _, _ in selectedDate = nil }
        .onAppear {
            // Nur für Bildschirmfotos (`-chartSelectDaysAgo 3`): ein Wert ist schon angetippt.
            if let days = ScreenshotSupport.chartSelectDaysAgo, selectedDate == nil {
                let day = Calendar.current.date(byAdding: .day, value: -days, to: Calendar.current.startOfDay(for: .now)) ?? .now
                selectedDate = day.addingTimeInterval(12 * 3600)
            }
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
            Text(label).font(.caption).foregroundStyle(Color.surfaceSecondary)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value)
                    .font(theme.font(.title, weight: .bold))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                if !unit.isEmpty { Text(unit).font(.subheadline).foregroundStyle(Color.surfaceSecondary) }
            }
            ForEach(Array(lines.filter { !$0.isEmpty }.enumerated()), id: \.offset) { _, line in
                Text(line).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Diagramm-Karte. Darüber steht der angetippte Wert oder, solange nichts gewählt ist, wie man ihn liest.
    private func chartCard<C: View>(readout: String? = nil, selectable: Bool = false, @ViewBuilder _ chart: () -> C) -> some View {
        Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 8) {
                if selectable {
                    HStack(spacing: 6) {
                        if let readout {
                            Text(readout)
                                .font(.footnote.weight(.semibold))
                                .monospacedDigit()
                                .lineLimit(2)
                                .minimumScaleFactor(0.8)
                            Spacer(minLength: 4)
                            Button {
                                selectedDate = nil
                            } label: {
                                Image(systemName: "xmark.circle.fill").foregroundStyle(.tertiary)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(T("gx.sel.clear"))
                        } else {
                            Label(T("gx.sel.hint"), systemImage: "hand.tap")
                                .font(.caption)
                                .foregroundStyle(Color.surfaceSecondary)
                        }
                    }
                    .frame(minHeight: 22)
                }
                chart().frame(height: 230)
            }
        }
    }

    // MARK: Einzelne Werte (Nr. 147)

    /// Balken (Tag oder Woche), in dem der gewählte Tag liegt.
    private func selectedPoint(_ points: [InsightPoint]) -> InsightPoint? {
        guard let selectedDate else { return nil }
        let calendar = Calendar.current
        let size = range.bucketDays
        return points.first { p in
            let end = calendar.date(byAdding: .day, value: size, to: p.date) ?? p.date
            return selectedDate >= p.date && selectedDate < end
        }
    }

    /// Nächster Punkt einer Linie zum gewählten Tag.
    private func nearest<T>(_ items: [T], _ date: (T) -> Date) -> T? {
        guard let selectedDate, !items.isEmpty else { return nil }
        return items.min { abs(date($0).timeIntervalSince(selectedDate)) < abs(date($1).timeIntervalSince(selectedDate)) }
    }

    /// Mitte eines Balkens (für die Markierung).
    private func barMid(_ date: Date) -> Date { date.addingTimeInterval(Double(range.bucketDays) * 43_200) }

    private func dayLabel(_ date: Date) -> String {
        date.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated))
    }

    private func selLabel(_ date: Date) -> String {
        range.bucketDays == 1 ? dayLabel(date) : T("gx.review.weekOf", date.formatted(.dateTime.day().month(.abbreviated)))
    }

    private func emptyChart(_ text: String) -> some View {
        Text(text).font(.subheadline).foregroundStyle(Color.surfaceSecondary)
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
                    Text(item.0).font(.caption).foregroundStyle(Color.surfaceSecondary)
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
        .padding(GPSpace.outer)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: GPRadius.card, style: .continuous))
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

        let picked = selectedPoint(points)
        let readout: String? = picked.map { p in nutrientReadout(p, nutrient: nutrient, plan: plan) }

        header(T("insight.average"), InsightFormat.average(avg, nutrient), unit: nutrient.unit,
               lines: [InsightFormat.dates(start, data.today), basisLine(avg.loggedDays)])
        chartCard(readout: readout, selectable: !points.isEmpty) {
            if points.isEmpty {
                emptyChart(T("insight.empty.food"))
            } else {
                Chart {
                    if let picked {
                        RuleMark(x: .value("Tag", barMid(picked.date)))
                            .foregroundStyle(Color.secondary.opacity(0.35))
                            .lineStyle(StrokeStyle(lineWidth: 1))
                    }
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
                .chartXSelection(value: $selectedDate)
                // Paket P5 (Nr. 28): verschieben und zoomen.
                .chartZoomPan(start: start, end: data.axisEnd)
            }
        }
        rangeBar
        legend(legendItems(color: color, target: plan != nil, band: plan != nil && nutrient.band(target: 1) != nil))
        if avg.hasEstimates || nutrient == .kcal {
            Text(T("insight.note.estimates"))
                .font(.caption).foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// „Mi., 25. Nov.: ≈ 2.650 kcal (1 Tag mit Einträgen) · Ziel 2.900 kcal“.
    private func nutrientReadout(_ p: InsightPoint, nutrient: InsightNutrient, plan: GainPlan?) -> String {
        var text = T("gx.sel.nutrient", selLabel(p.date), "≈ " + p.value.insightStep(nutrient.step).whole, nutrient.unit,
                     InsightFormat.basis(p.days))
        if let plan, range.bucketDays == 1 {
            text += " · " + T("gx.sel.target", nutrient.target(plan: plan, on: p.date).whole, nutrient.unit)
        }
        return text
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
        let pickedTrend = nearest(trend) { $0.date }
        let weightReadout: String? = pickedTrend.map { t in weightReadoutText(t, dots: dots) }

        HStack(alignment: .top) {
            header(T("insight.weight.trend"), trend.last.map { Units.massNumber($0.kg) } ?? InsightFormat.dash(), unit: Units.symbol(Units.mass),
                   lines: [InsightFormat.dates(start, data.today),
                           dots.count == 1 ? T("insight.weighins.one") : T("insight.weighins", dots.count)])
            header(T("insight.weight.change"),
                   change.map { ($0 >= 0 ? "+" : "") + (Z2Units.isOn() ? Units.displayMass($0) : $0).oneDecimal } ?? InsightFormat.dash(),
                   unit: change == nil ? "" : (Z2Units.isOn() ? Units.massSymbol : "kg"), lines: [])
        }
        chartCard(readout: weightReadout, selectable: trend.count >= 2) {
            if dots.isEmpty {
                emptyChart(T("insight.empty.weight"))
            } else {
                Chart {
                    if let pickedTrend {
                        RuleMark(x: .value("Tag", pickedTrend.date))
                            .foregroundStyle(Color.secondary.opacity(0.35))
                            .lineStyle(StrokeStyle(lineWidth: 1))
                        PointMark(x: .value("Tag", pickedTrend.date), y: .value(T("insight.legend.trend"), pickedTrend.kg))
                            .foregroundStyle(GPData.weight)
                            .symbolSize(70)
                    }
                    ForEach(Array(dots.enumerated()), id: \.offset) { _, w in
                        PointMark(x: .value("Tag", w.date), y: .value(T("insight.legend.scale"), w.kg))
                            .foregroundStyle(GPData.weight.opacity(0.4))
                            .symbolSize(30)
                    }
                    ForEach(Array(trend.enumerated()), id: \.offset) { _, p in
                        LineMark(x: .value("Tag", p.date), y: .value(T("insight.legend.trend"), p.kg), series: .value("s", "trend"))
                            .foregroundStyle(GPData.weight)
                            .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round))
                            .interpolationMethod(.catmullRom)
                    }
                }
                .chartXScale(domain: start...data.axisEnd)
                .chartYScale(domain: .automatic(includesZero: false))
                .chartXSelection(value: $selectedDate)
                // Paket P5 (Nr. 28): verschieben und zoomen.
                .chartZoomPan(start: start, end: data.axisEnd)
            }
        }
        rangeBar
        legend([(T("insight.legend.scale"), LegendSwatch(kind: .dot, color: GPData.weight.opacity(0.5))),
                (T("insight.legend.trend"), LegendSwatch(kind: .line, color: GPData.weight))])
        if let since = data.settings.dataSince {
            Text(T("gx.exp.basisNote", since.formatted(.dateTime.day().month(.abbreviated).year())))
                .font(.caption).foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        Button { showWeight = true } label: {
            Label(T("insight.weight.past"), systemImage: "calendar.badge.plus")
        }
        .surfaceSecondaryButton()
        // Einzelne Wiegungen berichtigen oder löschen (G-21).
        Button { showWeighIns = true } label: {
            Label(T("weight.list.open"), systemImage: "list.bullet")
                .frame(minHeight: 44)
        }
        .font(GPText.section.font)
        .foregroundStyle(.primary)
        settingsLink
    }

    /// „Mi., 25. Nov.: Trend 67,2 kg · Waage 67,5 kg“.
    private func weightReadoutText(_ t: (date: Date, kg: Double), dots: [(date: Date, kg: Double)]) -> String {
        var text = T("gx.sel.weight", dayLabel(t.date), t.kg.oneDecimal)
        if let scale = dots.first(where: { Calendar.current.isDate($0.date, inSameDayAs: t.date) }) {
            text += " · " + T("gx.sel.scale", scale.kg.oneDecimal)
        }
        return text
    }

    // MARK: Zielfortschritt

    @ViewBuilder private func goalDetail(_ data: InsightContext) -> some View {
        if let plan = data.plan {
            let start = data.start(range)
            let trend = data.trend.filter { $0.date >= start }
            let current = data.trend.last?.kg
            let progress = InsightMath.goalProgress(plan: plan, trendKg: current)
            let gained = (current ?? plan.startWeight) - plan.startWeight
            // Beim Abnehmen steht der Weg nach unten als Minus (−2,5 von 6 kg).
            header(T("insight.goal.label"), progress.map { "≈ " + ($0 * 100).insightStep(5).whole } ?? InsightFormat.dash(),
                   unit: progress == nil ? "" : "%",
                   lines: [T("insight.goal.kg", (gained >= 0 ? "+" : "") + gained.oneDecimal, plan.totalGain.oneDecimal),
                           T("insight.goal.basis")])
            if let progress {
                ProgressView(value: progress).tint(GPData.weight)
            }
            let pickedGoal = nearest(trend) { $0.date }
            let goalReadout: String? = pickedGoal.map { t in T("gx.sel.weight", dayLabel(t.date), t.kg.oneDecimal) }
            chartCard(readout: goalReadout, selectable: trend.count >= 2) {
                if trend.isEmpty {
                    emptyChart(T("insight.empty.weight"))
                } else {
                    Chart {
                        if let pickedGoal {
                            RuleMark(x: .value("Tag", pickedGoal.date))
                                .foregroundStyle(Color.secondary.opacity(0.35))
                                .lineStyle(StrokeStyle(lineWidth: 1))
                        }
                        RuleMark(y: .value(T("insight.legend.goal"), plan.targetWeight))
                            .foregroundStyle(GPData.reference)
                            .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                        RuleMark(y: .value(T("insight.legend.start"), plan.startWeight))
                            .foregroundStyle(Color.secondary.opacity(0.6))
                            .lineStyle(StrokeStyle(lineWidth: 1, dash: [2, 3]))
                        ForEach(Array(trend.enumerated()), id: \.offset) { _, p in
                            LineMark(x: .value("Tag", p.date), y: .value(T("insight.legend.trend"), p.kg), series: .value("s", "trend"))
                                .foregroundStyle(GPData.weight)
                                .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round))
                                .interpolationMethod(.catmullRom)
                        }
                    }
                    .chartXScale(domain: start...data.axisEnd)
                    .chartYScale(domain: .automatic(includesZero: false))
                    .chartXSelection(value: $selectedDate)
                    // Paket P5 (Nr. 28): verschieben und zoomen.
                    .chartZoomPan(start: start, end: data.axisEnd)
                }
            }
            rangeBar
            legend([(T("insight.legend.trend"), LegendSwatch(kind: .line, color: GPData.weight)),
                    (T("insight.legend.goal"), LegendSwatch(kind: .dashed, color: GPData.reference)),
                    (T("insight.legend.start"), LegendSwatch(kind: .dashed, color: .secondary))])
            // Paket P5 (Nr. 27): Zielfortschritt je Woche.
            goalWeekCard(plan: plan, trend: data.trend, start: start, end: data.axisEnd, now: data.now)
        }
    }

    // MARK: Zielfortschritt je Woche (Paket P5, Nr. 27)

    @ViewBuilder private func goalWeekCard(plan: GainPlan, trend: [(date: Date, kg: Double)], start: Date, end: Date,
                                           now: Date) -> some View {
        let weeks: [GoalWeekPoint] = GoalWeekly.points(plan: plan, trend: trend, from: start, now: now)
        if let latest = weeks.last {
            let first: Date = min(weeks.first?.weekStart ?? start, start)
            Card(padding: GPSpace.outer) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("p5.goalWeeks.title"))
                        .font(theme.font(.headline, weight: .semibold))
                    Text(goalWeekLine(latest))
                        .font(.footnote)
                        .foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Chart {
                        RuleMark(y: .value(T("insight.legend.goal"), 100.0))
                            .foregroundStyle(GPData.reference)
                            .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                        ForEach(weeks, id: \.weekStart) { w in
                            BarMark(x: .value("Woche", w.weekStart, unit: .weekOfYear), y: .value("%", w.progress * 100))
                                .foregroundStyle(GPData.weight.opacity(0.8))
                                .cornerRadius(3)
                        }
                    }
                    .chartYScale(domain: 0.0...100.0)
                    .chartXScale(domain: first...end)
                    .chartZoomPan(start: first, end: end)
                    .frame(height: 190)
                    .accessibilityLabel(T("p5.goalWeeks.title"))
                    .accessibilityValue(goalWeekLine(latest))
                    Text(T("p5.goalWeeks.note"))
                        .font(.caption)
                        .foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    /// „Woche ab 23. Nov.: ≈ 40 % des Weges (+5 Punkte zur Woche davor)“.
    private func goalWeekLine(_ p: GoalWeekPoint) -> String {
        let percent: String = (p.progress * 100).insightStep(5).whole
        var text: String = T("p5.goalWeeks.last", p.weekStart.formatted(.dateTime.day().month(.abbreviated)), percent)
        if let change = p.change {
            let points: Double = (change * 100).rounded()
            text += " " + T("p5.goalWeeks.change", (points > 0 ? "+" : "") + points.whole)
        }
        return text
    }

    // MARK: Energieverbrauch

    private var historyStep: Int {
        guard let days = range.days else { return 7 }
        return days <= 30 ? 1 : days <= 91 ? 3 : 7
    }

    @ViewBuilder private func expenditureDetail(_ data: InsightContext) -> some View {
        let start = data.start(range)
        let e = data.expenditure
        let history = data.expenditureHistory(from: start, step: historyStep)
        let pickedExp = nearest(history) { $0.date }
        let expReadout: String? = pickedExp.map { h in
            T("gx.sel.exp", dayLabel(h.date), T("insight.range.value", h.low.whole, h.high.whole))
        }

        header(T("insight.exp.label"), e.map(InsightFormat.range) ?? InsightFormat.dash(), unit: e == nil ? "" : "kcal",
               lines: expenditureLines(e))
        chartCard(readout: expReadout, selectable: history.count >= 2) {
            if history.count < 2 {
                emptyChart(T("insight.exp.empty"))
            } else {
                Chart {
                    if let pickedExp {
                        RuleMark(x: .value("Tag", pickedExp.date))
                            .foregroundStyle(Color.secondary.opacity(0.35))
                            .lineStyle(StrokeStyle(lineWidth: 1))
                    }
                    ForEach(history, id: \.date) { p in
                        AreaMark(x: .value("Tag", p.date), yStart: .value("von", p.low), yEnd: .value("bis", p.high))
                            .foregroundStyle(GPNutrient.kcal.color.opacity(0.2))
                        LineMark(x: .value("Tag", p.date), y: .value("kcal", (p.low + p.high) / 2), series: .value("s", "mid"))
                            .foregroundStyle(GPNutrient.kcal.color)
                            .lineStyle(StrokeStyle(lineWidth: 2))
                    }
                }
                .chartXScale(domain: start...data.axisEnd)
                .chartYScale(domain: .automatic(includesZero: false))
                .chartXSelection(value: $selectedDate)
                // Paket P5 (Nr. 28): verschieben und zoomen.
                .chartZoomPan(start: start, end: data.axisEnd)
            }
        }
        rangeBar
        legend([(T("insight.legend.expRange"), LegendSwatch(kind: .band, color: GPNutrient.kcal.color)),
                (T("insight.legend.expMid"), LegendSwatch(kind: .line, color: GPNutrient.kcal.color))])
        Label(T("insight.exp.how"), systemImage: "function")
            .font(.caption).foregroundStyle(Color.surfaceSecondary)
            .fixedSize(horizontal: false, vertical: true)
        settingsLink
    }

    /// „Rechnung anpassen“: neue Basis, eigene Start-Schätzung, fester Verbrauch (Nr. 119, 123, 124).
    private var settingsLink: some View {
        NavigationLink {
            GoalFineTuneView(focus: .expenditure)
        } label: {
            Card(padding: GPSpace.outer) {
                HStack {
                    PurposeRow(title: T("gx.exp.title"), purpose: T("gx.exp.row"), systemImage: "slider.horizontal.3")
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.tertiary)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private func expenditureLines(_ e: ExpenditureEstimate?) -> [String] {
        guard let e else { return [T("insight.exp.none")] }
        switch e.source {
        case .data:
            return [T("insight.exp.source.data", e.loggedDays, e.spanDays, e.weighIns)]
        case .formula:
            return [T("insight.exp.source.formula"), T("insight.notEnough") + ": " + InsightFormat.missing(e)]
        case .ownStart:
            return [T("gx.exp.source.own"), T("insight.notEnough") + ": " + InsightFormat.missing(e)]
        case .fixed:
            return [T("gx.exp.source.fixed")]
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
            data.expenditureHistory(from: start, step: historyStep)
        let pickedBar = selectedPoint(points)
        let balanceReadout: String? = pickedBar.map { p in balanceReadoutText(p, data: data, reference: reference) }
        let goalPlan: GainPlan? = versusGoals ? data.plan : nil
        let targets: [(date: Date, value: Double)] = goalPlan.map { p in linePoints(data, start: start) { p.kcalTarget(on: $0) } } ?? []

        Picker(T("insight.energyBalance"), selection: $versusGoals) {
            Text(T("insight.balance.vsExp")).tag(false)
            Text(T("insight.balance.vsGoals")).tag(true)
        }
        .pickerStyle(.segmented)
        header(T("insight.average"), overall.map { InsightFormat.verdict($0.verdict, goals: versusGoals) } ?? InsightFormat.dash(),
               unit: "", lines: [InsightFormat.dates(start, data.today), basisLine(overall?.loggedDays ?? 0)])
        chartCard(readout: balanceReadout, selectable: !points.isEmpty) {
            if points.isEmpty {
                emptyChart(T("insight.empty.food"))
            } else {
                Chart {
                    if let pickedBar {
                        RuleMark(x: .value("Tag", barMid(pickedBar.date)))
                            .foregroundStyle(Color.secondary.opacity(0.35))
                            .lineStyle(StrokeStyle(lineWidth: 1))
                    }
                    ForEach(points, id: \.date) { p in
                        BarMark(x: .value("Tag", p.date, unit: barUnit), y: .value("kcal", p.value))
                            .foregroundStyle(GPNutrient.kcal.color.opacity(0.8))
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
                                .foregroundStyle(GPData.reference)
                                .lineStyle(StrokeStyle(lineWidth: 2))
                        }
                    } else if let e {
                        RuleMark(y: .value("kcal", e.mid))
                            .foregroundStyle(GPData.reference)
                            .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                    }
                }
                .chartXScale(domain: start...data.axisEnd)
                .chartXSelection(value: $selectedDate)
                // Paket P5 (Nr. 28): verschieben und zoomen.
                .chartZoomPan(start: start, end: data.axisEnd)
            }
        }
        rangeBar
        legend([(T("insight.legend.intake"), LegendSwatch(kind: .bar, color: GPNutrient.kcal.color)),
                versusGoals ? (T("insight.legend.target"), LegendSwatch(kind: .dashed, color: .secondary))
                            : (T("insight.exp.label"), LegendSwatch(kind: .line, color: GPData.reference))])
        Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 10) {
                Text(versusGoals ? T("insight.balance.table.goals") : T("insight.balance.table.exp"))
                    .font(theme.font(.headline, weight: .semibold))
                ForEach(rows, id: \.days) { row in
                    HStack(alignment: .firstTextBaseline) {
                        Text(T("insight.balance.days", row.days))
                            .font(.subheadline).foregroundStyle(Color.surfaceSecondary)
                            .frame(width: 70, alignment: .leading)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(InsightFormat.verdict(row.verdict, goals: versusGoals))
                                .font(.subheadline.weight(.semibold))
                                .fixedSize(horizontal: false, vertical: true)
                            if row.loggedDays > 0 {
                                Text(InsightFormat.basis(row.loggedDays)).font(.caption).foregroundStyle(Color.surfaceSecondary)
                            }
                        }
                        Spacer(minLength: 0)
                    }
                    .accessibilityElement(children: .combine)
                }
                Text(balanceNote(e))
                    .font(.caption).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func balanceNote(_ e: ExpenditureEstimate?) -> String {
        if versusGoals { return T("insight.balance.note") }
        guard let e else { return T("insight.exp.none") }
        switch e.source {
        case .data: return T("insight.balance.note") + " " + T("insight.balance.note.data")
        case .formula: return T("insight.balance.note") + " " + T("insight.balance.note.formula")
        case .ownStart: return T("insight.balance.note") + " " + T("gx.exp.balance.own")
        case .fixed: return T("insight.balance.note") + " " + T("gx.exp.balance.fixed")
        }
    }

    /// Gegessen am gewählten Tag (bzw. in der Woche) und das, womit verglichen wird.
    private func balanceReadoutText(_ p: InsightPoint, data: InsightContext,
                                    reference: (Date) -> (low: Double, high: Double)?) -> String {
        var text = T("gx.sel.nutrient", selLabel(p.date), "≈ " + p.value.insightStep(50).whole, "kcal", InsightFormat.basis(p.days))
        if versusGoals {
            if let plan = data.plan, range.bucketDays == 1 {
                text += " · " + T("gx.sel.target", plan.kcalTarget(on: p.date).whole, "kcal")
            }
        } else if let ref = reference(p.date) {
            text += " · " + T("gx.sel.expShort", ref.low == ref.high ? ref.low.whole : T("insight.range.value", ref.low.whole, ref.high.whole))
        }
        return text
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
                        .gpChoice(selected)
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
