import SwiftUI
import Charts
import PhotoCore

/// GP-0355 Stufe 3 (Video 10.12., H25–H29): Bausteine der Seite „Fortschritt“ ab Werk der Testversion. Rechnung in
/// `Z2ProgressTen`; Farben und Maße nur über `SurfaceStyle.current`, Bewegung nur über `Z2Motion`. Eigenes Aussehen:
/// Weg als breite Strecke mit drei Haltepunkten, Zeitraum als Kapseln, Kalorien als Säulen gegen eine Linie.

// MARK: - Zeitraum-Kapseln

struct Z2TenRangeChips: View {
    @Binding var selection: Z2ProgressTen.Range
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        Z2XxlStack(spacing: style.spacing.xs) {
            ForEach(Z2ProgressTen.Range.allCases) { item in
                let on: Bool = selection == item
                Button {
                    Z2Motion.change { selection = item }
                } label: {
                    Text(T(item.titleKey))
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(on ? style.background.color : style.primaryText.color)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(Capsule().fill(on ? style.primaryText.color : style.secondaryText.color.opacity(0.12)))
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Z2Spoken.weightRange(T(item.titleKey)))
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
    }
}

// MARK: - H25/H27 Ziel: wie weit noch

/// Der Weg zum Zielgewicht als breite Strecke mit Start, Jetzt und Ziel. Groß steht, was noch fehlt; das aktuelle
/// Gewicht ist ein Haltepunkt am Weg (nicht die größte Zahl der Seite).
struct Z2GoalWayCard: View {
    let goal: Z2ProgressTen.Goal
    /// Voraussichtlicher Zielmonat (nur mit Prognose-Erlaubnis, sonst nil).
    let month: Date?
    @ScaledMetric(relativeTo: .body) private var track: CGFloat = 18
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("gp355c.goal.title"))
                .font(.footnote.weight(.semibold))
                .textCase(.uppercase)
                .foregroundColor(style.secondaryText.color)
                .accessibilityAddTraits(.isHeader)
            Text(goal.reached ? T("gp355c.goal.reached", Units.massText(goal.goalKg))
                              : T("gp355c.goal.left", Units.massText(goal.leftKg), Units.massText(goal.goalKg)))
                .font(.system(.title2, design: style.numberDesign).weight(.bold))
                .foregroundColor(style.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            way
            HStack(alignment: .top) {
                stop(T("gp355c.goal.start"), Units.massText(goal.startKg), alignment: .leading, highlighted: false)
                Spacer(minLength: style.spacing.s)
                stop(T("gp355c.goal.now"), Units.massText(goal.currentKg), alignment: .center, highlighted: true)
                Spacer(minLength: style.spacing.s)
                stop(T("gp355c.goal.target"), Units.massText(goal.goalKg), alignment: .trailing, highlighted: false)
            }
            Text(T("gp355c.goal.change", Units.massText(goal.changeKg, signed: true)))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            if let month {
                Text(T("gp355c.goal.month", month.formatted(.dateTime.month(.wide).year())))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("gp355c.goal.a11y", Units.massText(goal.leftKg), Units.massText(goal.goalKg),
                              Units.massText(goal.currentKg), Int((goal.progress * 100).rounded())))
    }

    /// Breite Strecke: gegangener Teil gefüllt, Rest als Spur, Ziel-Fähnchen am Ende, Jetzt als Ring.
    private var way: some View {
        GeometryReader { geo in
            let width: CGFloat = geo.size.width
            let done: CGFloat = max(track, width * goal.progress)
            ZStack(alignment: .leading) {
                Capsule().fill(style.cardBorder.color)
                Capsule().fill(style.balanceGood.color).frame(width: done)
                Image(systemName: "flag.checkered")
                    .font(.caption.weight(.bold))
                    .foregroundColor(style.secondaryText.color)
                    .frame(width: track, height: track)
                    .offset(x: width - track)
                Circle()
                    .fill(style.card.color)
                    .overlay(Circle().strokeBorder(style.primaryText.color, lineWidth: 2))
                    .frame(width: track, height: track)
                    .offset(x: min(max(done - track, 0), width - track))
            }
        }
        .frame(height: track)
        .accessibilityHidden(true)
    }

    private func stop(_ title: String, _ value: String, alignment: HorizontalAlignment, highlighted: Bool) -> some View {
        VStack(alignment: alignment, spacing: 2) {
            Text(title).font(.caption).foregroundColor(style.secondaryText.color)
            Text(value)
                .font(.subheadline.weight(.semibold))
                .monospacedDigit()
                .foregroundColor(highlighted ? style.balanceGood.color : style.primaryText.color)
        }
    }
}

// MARK: - H26 Verlauf Gewicht

struct Z2WeightTenCard: View {
    let data: NewProgressSummary
    let plan: GainPlan?
    /// Prognose-Zahlen erlaubt (`ProtectionGate` .forecast): Ziel-Linie und geplanter Weg.
    let showsForecast: Bool
    let onAdd: () -> Void
    let onLog: () -> Void
    let nextWeighLine: String
    /// Schon in einer Karte (aufgeklappte Zeile auf „Fortschritt“): ohne eigene Karte, ohne zweite Überschrift und Hauptknopf.
    var isEmbedded: Bool = false
    @State private var range: Z2ProgressTen.Range = .month
    @Environment(\.dynamicTypeSize) private var typeSize
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        let weights: [(date: Date, kg: Double)] = data.weightPoints.map { (date: $0.date, kg: $0.kg) }
        let first: Date? = Z2ProgressTen.firstDate(weights: weights.map(\.date), planStart: plan?.startDate)
        let domain: ClosedRange<Date> = Z2ProgressTen.xDomain(range, firstDate: first)
        let model: Z2WeightHistory.Model = Z2WeightHistory.make(
            weights: weights, range: historyRange, goalKg: data.goalKg, showsGoal: showsForecast)
        let planLine: [Z2ProgressTen.Point] = Z2ProgressTen.planLine(plan: plan, domain: domain, showsForecast: showsForecast)
        VStack(alignment: .leading, spacing: style.spacing.s) {
            if !isEmbedded { Z2TwoPart(alignment: .firstTextBaseline, minGap: style.spacing.s) {
                Text(T("gp355c.weight.title"))
                    .font(.headline)
                    .foregroundColor(style.primaryText.color)
                    .accessibilityAddTraits(.isHeader)
            } trailing: {
                if let kg = data.currentKg {
                    Text(Units.massText(kg))
                        .font(.system(.title3, design: style.numberDesign).weight(.bold))
                        .monospacedDigit()
                        .foregroundColor(style.primaryText.color)
                }
            } }
            if data.weightPoints.count >= 2 { Z2TenRangeChips(selection: $range) }
            if model.hasChart {
                chart(model, planLine: planLine, domain: domain)
                Text(planLine.isEmpty ? T("gp355c.weight.legend") : T("gp355c.weight.legend.plan"))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityHidden(true)
                if let change = model.changeKg {
                    Text(T("ns.range.change", Units.massText(change, signed: true)))
                        .font(.footnote)
                        .foregroundColor(style.secondaryText.color)
                        .accessibilityLabel(T("ns.range.a11y", T(range.titleKey), Units.massText(change, signed: true),
                                              Units.massText(model.trend.last?.kg ?? 0)))
                }
            } else {
                Text(T("gp355c.weight.empty"))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !isEmbedded {
                Button(action: onAdd) {
                    Label(T("weight.add"), systemImage: "scalemass")
                }
                .buttonStyle(SurfacePrimaryButtonStyle())
            }
            if !data.weightPoints.isEmpty {
                Button(action: onLog) {
                    Text(T("ns.weight.history"))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(SurfaceSecondaryButtonStyle())
            }
            Text(nextWeighLine)
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .modifier(Z2CardUnless(isEmbedded: isEmbedded))
    }

    private var historyRange: Z2WeightHistory.Range {
        switch range {
        case .week: return .week
        case .month: return .month
        case .year: return .year
        case .total: return .all
        }
    }

    @ViewBuilder
    private func chart(_ model: Z2WeightHistory.Model, planLine: [Z2ProgressTen.Point],
                       domain: ClosedRange<Date>) -> some View {
        let points: [Z2ProgressTen.Point] = model.points.map { Z2ProgressTen.Point(date: $0.date, kg: $0.kg) }
        let trend: [Z2ProgressTen.Point] = model.trend.map { Z2ProgressTen.Point(date: $0.date, kg: $0.kg) }
        let yDomain: ClosedRange<Double> = Z2ProgressTen.yDomain([points, trend, planLine], goalKg: model.goalKg) ?? 0...1
        Chart {
            ForEach(planLine) { point in
                LineMark(x: .value("Tag", point.date), y: .value("kg", Units.displayMass(point.kg)),
                         series: .value("Reihe", "plan"))
                    .foregroundStyle(style.secondaryText.color)
                    .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
            }
            ForEach(points) { point in
                PointMark(x: .value("Tag", point.date), y: .value("kg", Units.displayMass(point.kg)))
                    .foregroundStyle(style.secondaryText.color.opacity(0.55))
                    .symbolSize(18)
            }
            ForEach(trend) { point in
                LineMark(x: .value("Tag", point.date), y: .value("kg", Units.displayMass(point.kg)),
                         series: .value("Reihe", "trend"))
                    .foregroundStyle(style.balanceGood.color)
                    .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round))
                    .interpolationMethod(.monotone)
            }
            if let goal = model.goalKg {
                RuleMark(y: .value("Ziel", Units.displayMass(goal)))
                    .foregroundStyle(style.secondaryText.color.opacity(0.6))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [2, 3]))
            }
        }
        // H26: feste Zeitachse über den ganzen Zeitraum (Ursache für „Jahr tat nichts“, siehe `Z2ProgressTen.xDomain`).
        .chartXScale(domain: domain)
        .chartYScale(domain: yDomain)
        .frame(height: NewTypeScaling.chartHeight(base: 160, size: typeSize))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Z2Spoken.weightChart(model: model, rangeTitle: T(range.titleKey)) ?? "")
    }
}

/// Karte nur, wenn der Inhalt nicht schon in einer steht.
struct Z2CardUnless: ViewModifier {
    let isEmbedded: Bool

    func body(content: Content) -> some View {
        if isEmbedded { content } else { content.surfaceCard() }
    }
}

// MARK: - H28/H29 Verlauf Kalorien

struct Z2CaloriesTenCard: View {
    /// Gezeigte Zahl je Tag (`Z2ProgressBoard.shownByDay`).
    let byDay: [Date: Double]
    /// Unvollständige Tage und Schutztage (`Z2OneCount.excludedDays`).
    let excluded: Set<String>
    let firstDate: Date?
    let baseline: Z2ProgressTen.Baseline?
    @State private var range: Z2ProgressTen.Range = .month
    @Environment(\.dynamicTypeSize) private var typeSize
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        let domain: ClosedRange<Date> = Z2ProgressTen.xDomain(range, firstDate: firstDate)
        let days: [Z2ProgressTen.CalorieDay] = Z2ProgressTen.calorieDays(byDay: byDay, excluded: excluded, range: range,
                                                                         firstDate: firstDate)
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("gp355c.kcal.title"))
                .font(.headline)
                .foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            Text(T("gp355c.kcal.sub"))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            Z2TenRangeChips(selection: $range)
            if days.isEmpty {
                Text(T("gp355c.kcal.empty"))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                chart(days, domain: domain)
            }
            if let baseline {
                Text(baselineLine(baseline))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let average = Z2ProgressTen.averageKcal(days) {
                Text(Z2Units.sentence("gp355c.kcal.average", Z2Balance.energy(average)))
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    /// „Linie: Tagesziel zum Start (12. Nov. 2026): 2.900 kcal“ bzw. ehrlich beschriftet, wenn der Startwert fehlt.
    private func baselineLine(_ baseline: Z2ProgressTen.Baseline) -> String {
        guard let date = baseline.date, baseline.source != .currentOnly else {
            return Z2Units.sentence(baseline.source.labelKey, Z2Balance.energy(baseline.kcal))
        }
        return Z2Units.sentence(baseline.source.labelKey, date.formatted(date: .abbreviated, time: .omitted),
                                Z2Balance.energy(baseline.kcal))
    }

    private func chart(_ days: [Z2ProgressTen.CalorieDay], domain: ClosedRange<Date>) -> some View {
        let top: Double = max(days.map(\.kcal).max() ?? 0, baseline?.kcal ?? 0) * 1.1
        return Chart {
            ForEach(days) { day in
                BarMark(x: .value("Tag", day.date, unit: .day), y: .value("kcal", Z2Units.chartEnergy(day.kcal)))
                    .foregroundStyle(style.kcalAccent.color)
            }
            if let baseline {
                RuleMark(y: .value("Start", Z2Units.chartEnergy(baseline.kcal)))
                    .foregroundStyle(style.primaryText.color)
                    .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
            }
        }
        .chartXScale(domain: domain)
        .chartYScale(domain: 0...max(Z2Units.chartEnergy(top), 1))
        .frame(height: NewTypeScaling.chartHeight(base: 150, size: typeSize))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("gp355c.kcal.a11y", T(range.titleKey), days.count))
    }
}

// MARK: - H29 Energiebilanz und Verbrauch in einem Überblick

struct Z2EnergyOverviewCard: View {
    let weeks: [Z2ProgressTen.WeekBalance]
    /// Änderungen des gerechneten Verbrauchs (`NewProgressSummary.energyChanges`).
    let changes: [(days: Int, kcal: Double)]
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("gp355c.energy.title"))
                .font(.headline)
                .foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            Text(T("gp355c.energy.sub"))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            if weeks.isEmpty && changes.isEmpty {
                Text(T("gp355c.energy.empty"))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ForEach(weeks) { week in
                Z2TwoPart(minGap: style.spacing.s) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T(week.titleKey))
                            .foregroundColor(style.primaryText.color)
                        Text(Z2Units.sentence("gp355c.balance.row", Z2Balance.energy(week.intake), Z2Balance.energy(week.spent)))
                            .font(.caption)
                            .foregroundColor(style.secondaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                } trailing: {
                    Text(Z2ProgressTen.signedEnergy(week.delta))
                        .monospacedDigit()
                        .foregroundColor(style.primaryText.color)
                }
                .font(.subheadline)
                .accessibilityElement(children: .combine)
            }
            if !changes.isEmpty {
                if !weeks.isEmpty { Divider() }
                Text(T("gp355c.energy.changes"))
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(style.primaryText.color)
                ForEach(Array(changes.enumerated()), id: \.offset) { _, item in
                    Z2TwoPart(minGap: style.spacing.s) {
                        Text(T("ns.changes.days", item.days))
                            .foregroundColor(style.primaryText.color)
                    } trailing: {
                        Text(Z2ProgressTen.signedEnergy(item.kcal))
                            .monospacedDigit()
                            .foregroundColor(style.secondaryText.color)
                    }
                    .font(.subheadline)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(NewProgressSummary.energyA11yLine(period: T("ns.changes.days", item.days), kcal: item.kcal))
                }
            }
            Text(T("gp355c.energy.note"))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }
}
