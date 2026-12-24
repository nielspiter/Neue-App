import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Rückblick (Abgleich MacroFactor Nr. 146, 150, 151): ein Jahr oder ein anderer Zeitraum auf einen Blick, nach Monat
/// oder Woche gruppiert. Nur aus Tagebuch und Waage auf dem iPhone. Ehrlich: Schnitte nur aus Tagen mit Einträgen,
/// als Spanne mit „≈“; Tage ohne Eintrag sind offen, nicht 0.
struct YearReviewView: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \Meal.date) private var meals: [Meal]
    @Query(sort: \WeightEntry.date) private var weights: [WeightEntry]
    @State private var span: ReviewSpan = .last12

    var body: some View {
        let intake = IntakeDay.make(meals: meals, incompleteDays: DayCompleteness.incompleteDays(DayCompleteness.load()))
        let review = PeriodReviewMath.make(span: span, intake: intake,
                                           weights: weights.map { (date: $0.date, kg: $0.kg) },
                                           mealNames: meals.map { (date: $0.date, name: $0.name) })
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                PurposeHeader(text: T("gx.review.purpose"))
                Picker(T("gx.review.span"), selection: $span) {
                    ForEach(ReviewSpan.allCases) { s in
                        Text(label(s)).tag(s)
                    }
                }
                .pickerStyle(.segmented)
                Text(T("insight.dates", review.interval.start.formatted(.dateTime.day().month(.abbreviated).year()),
                       (Calendar.current.date(byAdding: .day, value: -1, to: review.interval.end) ?? review.interval.end)
                        .formatted(.dateTime.day().month(.abbreviated).year())))
                    .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                if review.hasData {
                    summary(review)
                    foodChart(review)
                    weightChart(review)
                    table(review)
                    highlights(review)
                } else {
                    Card(padding: GPSpace.outer) {
                        Text(T("gx.review.empty")).font(.subheadline).foregroundStyle(Color.surfaceSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Label(T("gx.review.honest"), systemImage: "info.circle")
                    .font(.caption).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .screenBackground()
        .navigationTitle(T("gx.review.title"))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if let s = ScreenshotSupport.reviewSpan { span = s }
        }
    }

    private func label(_ s: ReviewSpan) -> String {
        switch s {
        case .thisYear: return T("gx.review.span.thisYear")
        case .last12: return T("gx.review.span.last12")
        case .lastYear: return T("gx.review.span.lastYear")
        case .last3: return T("gx.review.span.last3")
        }
    }

    // MARK: Überblick

    private func summary(_ r: PeriodReview) -> some View {
        let plan = planStore.plan
        let change = r.changeKg
        // Zielweg mit Bezug (Startgewicht, Planstart), damit er nicht der Gewichtsänderung des Zeitraums widerspricht.
        let goalLine: ReviewGoal.Line? = Protection.reviewShowsGoal(plan: plan)
            ? plan.flatMap { ReviewGoal.line(plan: $0, trendKg: r.trendEndKg, periodStart: r.interval.start) } : nil
        return Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top, spacing: 12) {
                    tile(T("gx.review.weight"),
                         change.map { "≈ " + signedKg($0.mid) } ?? InsightFormat.dash(),
                         change.map { T("gx.review.weight.range", signedKg($0.low), signedKg($0.high)) } ?? T("gx.review.weight.none"))
                    tile(T("gx.review.logged"),
                         "\(r.loggedDays)",
                         T("gx.review.logged.of", r.elapsedDays))
                }
                HStack(alignment: .top, spacing: 12) {
                    tile(T("gx.review.kcal"), kcalText(r.avgKcalLow, r.avgKcalHigh, r.loggedDays),
                         r.loggedDays > 0 ? InsightFormat.basis(r.loggedDays) : T("insight.basis.none"))
                    tile(T("gx.review.protein"),
                         r.loggedDays > 0 ? "≈ " + r.avgProtein.insightStep(5).whole + " g" : InsightFormat.dash(),
                         T("gx.review.perDay"))
                }
                if let goalLine {
                    Divider()
                    VStack(alignment: .leading, spacing: 6) {
                        Text(ReviewGoal.text(goalLine, percent: "≈ " + (goalLine.progress * 100).insightStep(5).whole))
                            .font(.subheadline)
                            .fixedSize(horizontal: false, vertical: true)
                        ProgressView(value: goalLine.progress).tint(theme.accent)
                        if goalLine.periodStartsEarlier {
                            Text(T("plan3.fix.review.goal.d"))
                                .font(.caption)
                                .foregroundStyle(Color.surfaceSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
        }
    }

    private func tile(_ title: String, _ value: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.caption).foregroundStyle(Color.surfaceSecondary)
            Text(value)
                .font(theme.font(.title3, weight: .bold))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(detail).font(.caption).foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func signedKg(_ value: Double) -> String {
        if Z2Units.isOn() { return (value >= 0 ? "+" : "−") + Units.massText(abs(value)) }
        return (value >= 0 ? "+" : "−") + abs(value).oneDecimal + " kg"
    }

    /// „ca. 2.650 kcal“: eine Zahl statt einer Spanne (Entscheidung Niels 2.12.2026), Mitte der Spanne auf 50 gerundet.
    private func kcalText(_ low: Double, _ high: Double, _ days: Int) -> String {
        guard days > 0 else { return InsightFormat.dash() }
        let middle: Double = ((low + high) / 2).insightStep(50)
        return T("one.kcal", middle.whole)
    }

    // MARK: Diagramme

    private var unit: Calendar.Component { span.grouping == .month ? .month : .weekOfYear }

    private func foodChart(_ r: PeriodReview) -> some View {
        let groups = r.groups.filter { $0.loggedDays > 0 }
        return Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("gx.review.chart.food")).font(theme.font(.headline, weight: .semibold))
                if groups.isEmpty {
                    Text(T("insight.empty.food")).font(.subheadline).foregroundStyle(Color.surfaceSecondary)
                } else {
                    Chart {
                        ForEach(groups) { g in
                            BarMark(x: .value("Zeit", g.start, unit: unit),
                                    yStart: .value("von", g.avgKcalLow), yEnd: .value("bis", g.avgKcalHigh))
                                .foregroundStyle(GPNutrient.kcal.color.opacity(0.2))
                            BarMark(x: .value("Zeit", g.start, unit: unit), y: .value("kcal", g.avgKcal), width: .ratio(0.35))
                                .foregroundStyle(GPNutrient.kcal.color.opacity(0.8))
                                .cornerRadius(3)
                        }
                    }
                    .frame(height: 180)
                    Text(T("gx.review.chart.food.d")).font(.caption).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    @ViewBuilder private func weightChart(_ r: PeriodReview) -> some View {
        let points: [(date: Date, kg: Double)] = r.groups.compactMap { g in g.trendKg.map { (date: g.start, kg: $0) } }
        if points.count >= 2 {
            Card(padding: GPSpace.outer) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("gx.review.chart.weight")).font(theme.font(.headline, weight: .semibold))
                    Chart {
                        ForEach(Array(points.enumerated()), id: \.offset) { _, p in
                            LineMark(x: .value("Zeit", p.date, unit: unit), y: .value("kg", Units.displayMass(p.kg)))
                                .foregroundStyle(GPData.weight)
                                .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round))
                                .interpolationMethod(.catmullRom)
                            PointMark(x: .value("Zeit", p.date, unit: unit), y: .value("kg", Units.displayMass(p.kg)))
                                .foregroundStyle(GPData.weight)
                                .symbolSize(20)
                        }
                    }
                    .chartYScale(domain: .automatic(includesZero: false))
                    .frame(height: 160)
                }
            }
        }
    }

    // MARK: Tabelle

    private func table(_ r: PeriodReview) -> some View {
        Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 8) {
                Text(span.grouping == .month ? T("gx.review.table.months") : T("gx.review.table.weeks"))
                    .font(theme.font(.headline, weight: .semibold))
                HStack {
                    Text(T("gx.review.col.period")).frame(maxWidth: .infinity, alignment: .leading)
                    Text(T("gx.review.col.days")).frame(width: 56, alignment: .trailing)
                    Text(T("gx.review.col.kcal")).frame(width: 80, alignment: .trailing)
                    Text(Z2Units.isOn() ? Units.massSymbol : T("gx.review.col.kg")).frame(width: 56, alignment: .trailing)
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.surfaceSecondary)
                ForEach(Array(r.groups.reversed())) { g in
                    Divider()
                    HStack {
                        Text(groupName(g.start)).frame(maxWidth: .infinity, alignment: .leading)
                        Text("\(g.loggedDays)/\(g.days)").frame(width: 56, alignment: .trailing)
                        Text(g.loggedDays > 0 ? "≈ " + g.avgKcal.insightStep(50).whole : InsightFormat.dash())
                            .frame(width: 80, alignment: .trailing)
                        Text(g.trendKg.map { Z2Units.isOn() ? Units.massNumber($0) : $0.oneDecimal } ?? InsightFormat.dash()).frame(width: 56, alignment: .trailing)
                    }
                    .font(.subheadline)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .accessibilityElement(children: .combine)
                }
                Text(T("gx.review.table.d")).font(.caption).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func groupName(_ date: Date) -> String {
        span.grouping == .month
            ? date.formatted(.dateTime.month(.abbreviated).year(.twoDigits))
            : T("gx.review.weekOf", date.formatted(.dateTime.day().month(.abbreviated)))
    }

    // MARK: Auffälliges

    @ViewBuilder private func highlights(_ r: PeriodReview) -> some View {
        let showsRun = Protection.reviewShowsRun(plan: planStore.plan) && r.longestRun > 1
        if showsRun || r.topWeekday != nil || !r.topMeals.isEmpty {
            Card(padding: GPSpace.outer) {
                VStack(alignment: .leading, spacing: 10) {
                    Text(T("gx.review.highlights")).font(theme.font(.headline, weight: .semibold))
                    if showsRun {
                        Label(T("gx.review.run", r.longestRun), systemImage: "calendar")
                    }
                    if let day = r.topWeekday {
                        Label(T("gx.review.weekday", Calendar.current.weekdaySymbols[day - 1]), systemImage: "calendar.day.timeline.left")
                    }
                    if !r.topMeals.isEmpty {
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(T("gx.review.meals"))
                                ForEach(Array(r.topMeals.enumerated()), id: \.offset) { _, m in
                                    Text(T("gx.review.meal", m.name, m.count))
                                        .font(.subheadline).foregroundStyle(Color.surfaceSecondary)
                                }
                            }
                        } icon: {
                            Image(systemName: "fork.knife")
                        }
                    }
                }
                .font(.subheadline)
            }
        }
    }
}
