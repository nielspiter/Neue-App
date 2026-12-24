import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Alles, was Kacheln und Detailseiten der Einblicke brauchen, einmal aus Tagebuch, Wiegungen und Plan gerechnet.
/// Rechnet nur auf dem iPhone.
struct InsightContext {
    let intake: [IntakeDay]
    let weights: [(date: Date, kg: Double)]
    let trend: [(date: Date, kg: Double)]
    let plan: GainPlan?
    let now: Date
    /// Ziellinie, Zielbereich und Bilanz erlaubt (kein Schutzfall).
    let compares: Bool
    let expenditure: ExpenditureEstimate?

    /// Wahl zum Verbrauch (neue Basis, eigene Start-Schätzung, fester Wert).
    let settings: ExpenditureSettings
    /// Tage und Wiegungen ab der neuen Basis: daraus rechnen Verbrauch und Verlauf.
    let basisIntake: [IntakeDay]
    let basisWeights: [(date: Date, kg: Double)]

    init(meals: [Meal], weights: [WeightEntry], plan: GainPlan?, settings: ExpenditureSettings = .load(), now: Date = .now) {
        let incomplete = DayCompleteness.incompleteDays(DayCompleteness.load())
        let intake = IntakeDay.make(meals: meals, incompleteDays: incomplete)
        let list = weights.map { (date: $0.date, kg: $0.kg) }
        let basis = settings.filter(intake: intake, weights: list)
        self.intake = intake
        self.weights = list
        self.settings = settings
        self.basisIntake = basis.intake
        self.basisWeights = basis.weights
        // Neuer Trend ab der gewählten Basis (Nr. 119); die Punkte der Waage bleiben alle sichtbar.
        self.trend = WeightTrend.smooth(basis.weights)
        self.plan = plan
        self.now = now
        self.compares = Protection.showsInsightComparisons(plan: plan)
        self.expenditure = Expenditure.estimate(intake: intake, weights: list, plan: plan, settings: settings, now: now)
    }

    /// Verlauf der Rechnung aus Waage und Tagebuch ab der neuen Basis.
    func expenditureHistory(from start: Date, step: Int) -> [(date: Date, low: Double, high: Double)] {
        Expenditure.history(intake: basisIntake, weights: basisWeights, from: start, now: now, step: step)
    }

    /// Frühester Tag mit Daten (für „Alle“).
    var earliest: Date? {
        [intake.first?.day, weights.first?.date, plan?.startDate].compactMap { $0 }.min()
    }

    var today: Date { Calendar.current.startOfDay(for: now) }
    /// Ende der x-Achse: Ende von heute, damit der heutige Balken ganz zu sehen ist.
    var axisEnd: Date { Calendar.current.date(byAdding: .day, value: 1, to: today) ?? now }

    func start(_ range: InsightRange) -> Date { range.start(now: now, earliest: earliest) }

    /// Vergleich für die Bilanz: Verbrauch (aktuelle Spanne) oder Tagesziel.
    func balanceReference(goals: Bool) -> (Date) -> (low: Double, high: Double)? {
        if goals {
            guard let plan else { return { _ in nil } }
            return { day in
                let t = plan.kcalTarget(on: day)
                return (low: t, high: t)
            }
        }
        guard let e = expenditure else { return { _ in nil } }
        return { _ in (low: e.low, high: e.high) }
    }
}

/// Texte der Einblicke an einer Stelle, damit Kachel und Detailseite gleich runden und gleich formulieren.
enum InsightFormat {
    static func dash() -> String { "–" }

    /// „≈ 2.350“ (kcal auf 50, Gramm auf 5 gerundet), ohne Einheit; „–“ ohne Tage.
    static func average(_ avg: InsightAverage, _ nutrient: InsightNutrient) -> String {
        guard avg.loggedDays > 0 else { return dash() }
        // kcal immer mit „≈“: ein Schnitt aus Tagen mit Lücken ist nie auf die kcal genau.
        let approx = nutrient == .kcal || avg.hasEstimates
        return (approx ? "≈ " : "") + avg.value.insightStep(nutrient.step).whole
    }

    /// „2.650–2.950“ ohne Einheit; ein fester Wert als eine Zahl.
    static func range(_ e: ExpenditureEstimate) -> String {
        e.low == e.high ? e.low.whole : T("insight.range.value", e.low.whole, e.high.whole)
    }

    static func basis(_ days: Int) -> String {
        days == 1 ? T("insight.basis.one") : T("insight.basis", days)
    }

    static func verdict(_ verdict: BalanceRow.Verdict, goals: Bool) -> String {
        switch verdict {
        case .noData: return T("insight.balance.noData")
        case .balanced: return goals ? T("insight.balance.onTarget") : T("insight.balance.even")
        case .surplus(let kcal): return goals ? T("insight.balance.over", kcal.whole) : T("insight.balance.surplus", kcal.whole)
        case .deficit(let kcal): return goals ? T("insight.balance.under", kcal.whole) : T("insight.balance.deficit", kcal.whole)
        }
    }

    static func dates(_ start: Date, _ end: Date) -> String {
        T("insight.dates", start.formatted(.dateTime.day().month(.abbreviated)), end.formatted(.dateTime.day().month(.abbreviated)))
    }

    static func missing(_ e: ExpenditureEstimate) -> String {
        switch e.missing {
        case .nothing: return ""
        case .weighIns: return T("insight.exp.missing.weighins")
        case .span: return T("insight.exp.missing.span", Expenditure.minSpanDays)
        case .loggedDays: return T("insight.exp.missing.logged", e.loggedDays, e.neededLoggedDays)
        case .implausible: return T("insight.exp.missing.implausible")
        }
    }
}

extension InsightNutrient {
    /// Die feste Farbe des Nährwerts (`GPNutrient`), gleich wie auf „Heute“ und in „Meine Woche“.
    func color(_ theme: Theme) -> Color {
        GPNutrient(self).color
    }
}

extension ScreenshotSupport {
    /// `-openInsight weightTrend`: auf „Fortschritt“ ist diese Detailseite der Einblicke gleich offen.
    static var openInsight: InsightMetric? {
        UserDefaults.standard.string(forKey: "openInsight").flatMap { InsightMetric(rawValue: $0) }
    }
}

/// Abschnitt „Einblicke“ auf Fortschritt: Kacheln in zwei Spalten, jede öffnet ihre Detailseite.
/// Seit Navigationskarte Fassung 3 zeigt jede Stelle nur ihre Kacheln (`metrics`): Essverlauf auf dem Reiter
/// (kcal, Eiweiß, Kohlenhydrate, Fett und die eine Nährstoff-Übersicht), Gewicht im Detail, Verbrauch und Bilanz.
/// Der Schutz entscheidet zuerst (`Protection.insightMetrics`).
struct InsightsSection: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Query(sort: \Meal.date) private var meals: [Meal]
    @Query(sort: \WeightEntry.date) private var weights: [WeightEntry]

    @AppStorage(ExpenditureSettings.storageKey) private var expSettingsData = Data()

    /// Gezeigte Kacheln; `nil` = alle erlaubten.
    var metrics: [InsightMetric]? = nil
    /// Überschrift; `nil` = keine (die Seite hat schon eine).
    var title: String? = nil
    /// Karte zur Nährstoff-Übersicht (Ballaststoffe, Vitamine, Mineralstoffe, Alkohol).
    var showsNutrientCard: Bool = true
    /// Zeile „Rückblick“.
    var showsReviewLink: Bool = true

    private var shownMetrics: [InsightMetric] {
        let allowed = Protection.insightMetrics(plan: planStore.plan)
        guard let metrics else { return allowed }
        return allowed.filter { metrics.contains($0) }
    }

    var body: some View {
        let data = InsightContext(meals: meals, weights: weights, plan: planStore.plan,
                                  settings: ExpenditureSettings.decode(expSettingsData))
        VStack(alignment: .leading, spacing: 10) {
            if let title {
                GPSectionTitle(title)
            }
            // Paket P7 (Nr. 37): auf dem iPad (reguläre Breite) vier Kacheln nebeneinander, auf dem iPhone wie bisher zwei.
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: GPSpace.row),
                                     count: GPReadable.columns(phone: 2, sizeClass: sizeClass)), spacing: GPSpace.row) {
                ForEach(shownMetrics) { metric in
                    NavigationLink(value: metric) {
                        tile(metric, data)
                    }
                    .buttonStyle(.plain)
                }
            }
            if showsNutrientCard {
                // Alles jenseits der vier Hauptwerte: Ballaststoffe, Vitamine, Mineralstoffe, Alkohol.
                NavigationLink(value: ProgressPage.nutrients) {
                    NutrientInsightCard(meals: meals)
                }
                .buttonStyle(.plain)
            }
            if showsReviewLink {
                // Rückblick (Nr. 146, 150, 151): Monate und Wochen im Ganzen, mit Zweck-Zeile.
                NavigationLink(value: ProgressPage.yearReview) {
                    Card(padding: GPSpace.outer) {
                        HStack {
                            PurposeRow(title: T("gx.review.title"), purpose: T("gx.review.row"), systemImage: "calendar.badge.clock")
                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.tertiary)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }

    @ViewBuilder private func tile(_ metric: InsightMetric, _ data: InsightContext) -> some View {
        switch metric {
        case .expenditure: expenditureTile(data)
        case .weightTrend: weightTile(data)
        case .energyBalance: balanceTile(data)
        case .goalProgress: goalTile(data)
        case .kcal, .protein, .carbs, .fat:
            if let nutrient = metric.nutrient { nutrientTile(metric, nutrient, data) }
        }
    }

    private func nutrientTile(_ metric: InsightMetric, _ nutrient: InsightNutrient, _ data: InsightContext) -> some View {
        let start = data.start(.week)
        let avg = InsightMath.average(data.intake, nutrient: nutrient, from: start, now: data.now)
        let points = InsightMath.series(data.intake, nutrient: nutrient, from: start, now: data.now)
        let target = data.compares ? data.plan.map { nutrient.target(plan: $0, on: data.now) } : nil
        return InsightTile(title: metric.title, period: T("insight.period.week"),
                           value: InsightFormat.average(avg, nutrient), unit: nutrient.unit) {
            Chart {
                ForEach(points, id: \.date) { point in
                    BarMark(x: .value("Tag", point.date, unit: .day), y: .value(nutrient.unit, point.value))
                        .foregroundStyle(nutrient.color(theme).opacity(0.8))
                        .cornerRadius(2)
                }
                if let target {
                    RuleMark(y: .value("Ziel", target))
                        .foregroundStyle(Color.surfaceSecondary)
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [3, 3]))
                }
            }
            .chartXScale(domain: start...data.axisEnd)
            .insightSparkline()
        }
    }

    private func expenditureTile(_ data: InsightContext) -> some View {
        let e = data.expenditure
        let history = data.expenditureHistory(from: data.start(.month), step: 3)
        let period: String
        switch e?.source {
        case .data: period = T("insight.period.fourWeeks")
        case .fixed: period = T("gx.exp.period.fixed")
        case .ownStart: period = T("gx.exp.period.own")
        default: period = T("insight.period.formula")
        }
        return InsightTile(title: InsightMetric.expenditure.title, period: period,
                           value: e.map(InsightFormat.range) ?? InsightFormat.dash(), unit: "kcal") {
            if history.count >= 2 {
                Chart {
                    ForEach(history, id: \.date) { point in
                        AreaMark(x: .value("Tag", point.date), yStart: .value("von", point.low), yEnd: .value("bis", point.high))
                            .foregroundStyle(GPNutrient.kcal.color.opacity(0.25))
                    }
                }
                .chartYScale(domain: .automatic(includesZero: false))
                .insightSparkline()
            } else {
                Text(T("insight.notEnough")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            }
        }
    }

    private func weightTile(_ data: InsightContext) -> some View {
        let start = data.start(.month)
        let trend = data.trend.filter { $0.date >= start }
        let dots = data.weights.filter { $0.date >= start }
        return InsightTile(title: InsightMetric.weightTrend.title, period: T("insight.period.month"),
                           value: data.trend.last.map { Units.massNumber($0.kg) } ?? InsightFormat.dash(), unit: Units.symbol(Units.mass)) {
            if dots.isEmpty {
                Text(T("insight.notEnough")).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            } else {
                Chart {
                    ForEach(Array(dots.enumerated()), id: \.offset) { _, w in
                        PointMark(x: .value("Tag", w.date), y: .value("kg", Units.displayMass(w.kg)))
                            .foregroundStyle(GPData.weight.opacity(0.4))
                            .symbolSize(10)
                    }
                    ForEach(Array(trend.enumerated()), id: \.offset) { _, p in
                        LineMark(x: .value("Tag", p.date), y: .value("kg", Units.displayMass(p.kg)), series: .value("s", "trend"))
                            .foregroundStyle(GPData.weight)
                            .interpolationMethod(.catmullRom)
                    }
                }
                .chartXScale(domain: start...data.axisEnd)
                .chartYScale(domain: .automatic(includesZero: false))
                .insightSparkline()
            }
        }
    }

    private func balanceTile(_ data: InsightContext) -> some View {
        let row = InsightMath.balanceRows(data.intake, periods: [7], now: data.now,
                                          reference: data.balanceReference(goals: false)).first
        let e = data.expenditure
        let start = data.start(.week)
        let bars = InsightMath.series(data.intake, nutrient: .kcal, from: start, now: data.now)
            .filter { $0.date < data.today }
        let value = row.map { InsightFormat.verdict($0.verdict, goals: false) } ?? InsightFormat.dash()
        return InsightTile(title: InsightMetric.energyBalance.title, period: T("insight.period.week"), value: value, unit: "") {
            Chart {
                if let e {
                    ForEach(bars, id: \.date) { p in
                        BarMark(x: .value("Tag", p.date, unit: .day), y: .value("kcal", p.value - e.mid))
                            .foregroundStyle(GPNutrient.kcal.color.opacity(0.7))
                    }
                }
                RuleMark(y: .value("0", 0.0))
                    .foregroundStyle(Color.surfaceSecondary)
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [3, 3]))
            }
            .chartXScale(domain: start...data.axisEnd)
            .insightSparkline()
        }
    }

    private func goalTile(_ data: InsightContext) -> some View {
        let progress = data.plan.flatMap { InsightMath.goalProgress(plan: $0, trendKg: data.trend.last?.kg) }
        return InsightTile(title: InsightMetric.goalProgress.title, period: T("insight.period.sinceStart"),
                           value: progress.map { "≈ " + ($0 * 100).insightStep(5).whole } ?? InsightFormat.dash(),
                           unit: progress == nil ? "" : "%") {
            VStack {
                Spacer(minLength: 0)
                ProgressView(value: progress ?? 0)
                    .tint(GPData.weight)
                Spacer(minLength: 0)
            }
        }
    }
}

/// Eine Kachel: Titel, Zeitraum, kleines Diagramm, Wert.
struct InsightTile<Spark: View>: View {
    @Environment(\.theme) private var theme
    let title: String
    let period: String
    let value: String
    let unit: String
    let spark: Spark

    init(title: String, period: String, value: String, unit: String, @ViewBuilder spark: () -> Spark) {
        self.title = title
        self.period = period
        // Gewählte Einheit (kg/lb, kcal/kJ), gerechnet bleibt metrisch.
        let shown = Units.split(value: value, unit: unit)
        self.value = shown.value
        self.unit = shown.unit
        self.spark = spark()
    }

    var body: some View {
        Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(GPText.section.font)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                Text(period)
                    .font(GPText.caption.font)
                    .foregroundStyle(Color.surfaceSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                spark
                    .frame(maxWidth: .infinity)
                    .frame(height: 40)
                Divider()
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text(value)
                        .font(GPText.section.font)
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.55)
                    if !unit.isEmpty {
                        Text(unit).font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.tertiary)
                }
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("insight.tile.hint"))
    }
}

extension View {
    /// Kleines Diagramm ohne Achsen und Legende.
    func insightSparkline() -> some View {
        self
            .chartXAxis(.hidden)
            .chartYAxis(.hidden)
            .chartLegend(.hidden)
    }
}
