import SwiftUI
import Charts
import PhotoCore

/// Wert-Verlauf der Sammlung als Band (untere bis obere Schätzung), keine Einzelzahl.
struct ValueHistoryChart: View {
    @Environment(\.theme) private var theme
    let points: [Valuation.HistoryPoint]
    let currency: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("history.title")).font(theme.font(.subheadline, weight: .semibold))
            Chart(points) { point in
                AreaMark(
                    x: .value(T("history.date"), point.date, unit: .day),
                    yStart: .value(T("history.low"), point.low),
                    yEnd: .value(T("history.high"), point.high)
                )
                .interpolationMethod(.stepEnd)
                .foregroundStyle(theme.accent.opacity(0.25))
                LineMark(x: .value(T("history.date"), point.date, unit: .day), y: .value(T("history.high"), point.high))
                    .interpolationMethod(.stepEnd)
                    .foregroundStyle(theme.accent)
            }
            .chartYAxis {
                AxisMarks(position: .leading) { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let number = value.as(Double.self) { Text(Money.format(number, currency: currency)) }
                    }
                }
            }
            .frame(height: 140)
            .accessibilityLabel(T("history.a11y", points.count))
            Text(T("history.hint")).font(theme.font(.caption)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
