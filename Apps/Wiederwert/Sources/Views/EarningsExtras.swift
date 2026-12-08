import SwiftUI
import Charts
import PhotoCore

/// Einnahmen: Wie gut passte unsere grobe Orientierung zu den eigenen Verkäufen? Nur aus eingetragenen Erlösen gerechnet.
struct AccuracyCard: View {
    @Environment(\.theme) private var theme
    let accuracy: OrientationAccuracy

    var body: some View {
        let text = Selling.accuracyText(accuracy)
        PlanCard(padding: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("accuracy.title")).font(theme.font(.body, weight: .semibold))
                Text(text.headline)
                    .font(theme.font(.body, weight: .semibold))
                    .fixedSize(horizontal: false, vertical: true)
                Text(text.detail)
                    .font(theme.font(.body)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("accuracy.source"))
                    .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Einnahmen: aufaddierter Erlös über die Zeit. Nur echte, eingetragene Verkäufe; die Kurve steigt mit jedem Verkauf um eine Stufe.
struct EarningsCurveCard: View {
    @Environment(\.theme) private var theme
    let points: [EarningPoint]

    var body: some View {
        PlanCard(padding: 16) {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("curve.title")).font(theme.font(.body, weight: .semibold))
                    Text(T("curve.subtitle")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                }
                Chart(points) { point in
                    AreaMark(x: .value(T("curve.axis.date"), point.date), y: .value(T("curve.axis.sum"), point.total))
                        .interpolationMethod(.stepEnd)
                        .foregroundStyle(theme.accent.opacity(0.12))
                    LineMark(x: .value(T("curve.axis.date"), point.date), y: .value(T("curve.axis.sum"), point.total))
                        .interpolationMethod(.stepEnd)
                        .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                        .foregroundStyle(theme.accent)
                    PointMark(x: .value(T("curve.axis.date"), point.date), y: .value(T("curve.axis.sum"), point.total))
                        .symbolSize(40)
                        .foregroundStyle(theme.accent)
                }
                .chartYAxis {
                    AxisMarks(position: .leading, values: .automatic(desiredCount: 3)) { value in
                        AxisGridLine().foregroundStyle(Color.secondary.opacity(0.15))
                        AxisValueLabel {
                            if let amount = value.as(Double.self) {
                                Text(Money.format(amount)).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                            }
                        }
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .automatic(desiredCount: 3)) { _ in
                        AxisValueLabel(format: .dateTime.day().month(.abbreviated))
                    }
                }
                .frame(height: 140)
                .accessibilityLabel(T("curve.title"))
                // WW-0104: in der neuen Oberfläche der ganze Verlauf als Satz statt nur des letzten Werts.
                .accessibilityValue(NewSurface.isOn ? Announce.curveSummary(points) : (points.last.map { Money.format($0.total) } ?? ""))
            }
        }
    }
}
