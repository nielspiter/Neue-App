import SwiftUI
import Charts
import PhotoCore

/// GP-0123 (D285, nur Stufe 2): Gewichtsverlauf mit Zeitraum-Chips, einzelnen Wiegungen und geglättetem Trend.
/// Rechnung in `Z2WeightHistory`; Farben und Maße nur über `SurfaceStyle.current`, Bewegung nur über `Z2Motion`.
/// Im Schutzfall kommt der Aufrufer mit leeren Wiegungen und ohne Ziel (keine Ziel-Linie, keine Prognose).
struct Z2WeightHistoryView: View {
    let data: NewProgressSummary
    let showsGoal: Bool
    @State private var range: Z2WeightHistory.Range = .month
    @Environment(\.dynamicTypeSize) private var typeSize

    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        let model: Z2WeightHistory.Model = Z2WeightHistory.make(
            weights: data.weightPoints.map { (date: $0.date, kg: $0.kg) }, range: range,
            goalKg: data.goalKg, showsGoal: showsGoal)
        VStack(alignment: .leading, spacing: style.spacing.s) {
            if data.weightPoints.count >= 2 { chips }
            if model.hasChart {
                chart(model)
                Text(T("gp123.legend"))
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
                if let direction = data.weekDirection() {
                    Text(T(direction.textKey))
                        .font(.subheadline)
                        .foregroundColor(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } else {
                Text(T("np12.weight.chart.empty"))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Chips: Tippfläche mindestens 44 pt, wächst mit großer Schrift, Auswahl für VoiceOver.
    private var chips: some View {
        Z2XxlStack(spacing: style.spacing.s) {
            ForEach(Z2WeightHistory.Range.allCases) { item in
                let on: Bool = range == item
                Button {
                    Z2Motion.change { range = item }
                } label: {
                    Text(T(item.titleKey))
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(on ? style.background.color : style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, style.spacing.m)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(Capsule().fill(on ? style.primaryText.color : style.secondaryText.color.opacity(0.15)))
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Z2Spoken.weightRange(T(item.titleKey)))
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
    }

    @ViewBuilder private func chart(_ model: Z2WeightHistory.Model) -> some View {
        let domain: ClosedRange<Double> = model.yDomain() ?? 0...1
        // GP-0324: Zum Aussehen „Tiefgrün und Salbei“ (GP-0297) gehört die eigene Kurvenform: Trend als Fläche mit Kante,
        // Wiegungen als Rauten. Sonst unverändert Punkte und Linie.
        let deep: Bool = Z2Look.current() == .deepGreen
        Chart {
            if deep {
                ForEach(model.trend) { point in
                    AreaMark(x: .value("Tag", point.date), yStart: .value("kg", domain.lowerBound),
                             yEnd: .value("kg", Units.displayMass(point.kg)))
                        .foregroundStyle(style.primaryButtonFill.color.opacity(0.18))
                        .interpolationMethod(.monotone)
                }
                ForEach(model.trend) { point in
                    LineMark(x: .value("Tag", point.date), y: .value("kg", Units.displayMass(point.kg)))
                        .foregroundStyle(style.primaryButtonFill.color)
                        .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round))
                        .interpolationMethod(.monotone)
                }
                ForEach(model.points) { point in
                    PointMark(x: .value("Tag", point.date), y: .value("kg", Units.displayMass(point.kg)))
                        .foregroundStyle(style.primaryText.color)
                        .symbol(.diamond)
                        .symbolSize(24)
                }
            } else {
                ForEach(model.points) { point in
                    PointMark(x: .value("Tag", point.date), y: .value("kg", Units.displayMass(point.kg)))
                        .foregroundStyle(style.secondaryText.color.opacity(0.5))
                        .symbolSize(16)
                }
                ForEach(model.trend) { point in
                    LineMark(x: .value("Tag", point.date), y: .value("kg", Units.displayMass(point.kg)))
                        .foregroundStyle(style.kcalAccent.color)
                        .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round))
                        .interpolationMethod(.monotone)
                }
            }
            if let goal = model.goalKg {
                RuleMark(y: .value("Ziel", Units.displayMass(goal)))
                    .foregroundStyle(style.secondaryText.color)
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
            }
        }
        .chartYScale(domain: domain)
        // GP-0355 (H26, Fehler „Jahr tat nichts“): feste Zeitachse über den ganzen Zeitraum statt nur um die Wiegungen.
        .chartXScale(domain: Z2ProgressTen.xDomain(Z2ProgressTen.range(range),
                                                   firstDate: data.weightPoints.first?.date))
        .frame(height: NewTypeScaling.chartHeight(base: 140, size: typeSize))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Z2Spoken.weightChart(model: model, rangeTitle: T(range.titleKey)) ?? "")
    }
}
