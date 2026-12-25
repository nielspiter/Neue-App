import SwiftUI
import Charts

// GP-0374: Fortschritt als eine ruhige Rollseite (Entwurf „Dein Tag auf einem Teller“): oben die Veränderung mit Kurve,
// dann die Woche vor dem grünen Band. Zahlen kommen fertig von der Seite; nur gezeigt, wo Gewichtszahlen erlaubt sind.

/// Große Zahl „+3,2 kg seit dem 1. September“, darunter der geglättete Verlauf mit Anfangs- und Endwert.
struct Z2WeightHeadline: View {
    let data: NewProgressSummary
    let changeKg: Double?
    let since: Date?
    let onAdd: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        let points: [Z2ProgressTen.Point] = data.weightPoints.map { Z2ProgressTen.Point(date: $0.date, kg: $0.kg) }
        VStack(alignment: .leading, spacing: style.spacing.m) {
            if let changeKg, let since {
                Z2BigNumber(number: Units.number(Units.displayMass(changeKg), decimals: 1, signed: changeKg > 0),
                            words: T("gp374.progress.since", Units.massSymbol, Self.day(since)))
                    .accessibilityElement(children: .combine)
            }
            if points.count >= 2 {
                chart(points)
            } else {
                Text(T("gp355c.weight.empty"))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button(action: onAdd) { Text(T("weight.add")).frame(maxWidth: .infinity) }
                .buttonStyle(SurfaceSecondaryButtonStyle())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// „1. September“: Tag und Monat bleiben in einer Zeile.
    static func day(_ date: Date) -> String {
        date.formatted(.dateTime.day().month(.wide).locale(AppLanguage.locale)).replacingOccurrences(of: " ", with: "\u{00A0}")
    }

    /// Wiegungen und geglättete Linie; die Linie beginnt und endet mit der gewogenen Zahl daneben.
    private func chart(_ points: [Z2ProgressTen.Point]) -> some View {
        let trend: [Z2ProgressTen.Point] = WeightTrend.smooth(points.map { (date: $0.date, kg: $0.kg) })
            .map { Z2ProgressTen.Point(date: $0.date, kg: $0.kg) }
        let domain: ClosedRange<Double> = Self.domain(points.map(\.kg))
        return Chart {
            ForEach(trend) { point in
                AreaMark(x: .value("Tag", point.date), yStart: .value("Boden", domain.lowerBound),
                         yEnd: .value("kg", Units.displayMass(point.kg)))
                    .foregroundStyle(style.kcalAccent.color.opacity(0.1))
                    .interpolationMethod(.monotone)
            }
            ForEach(points) { point in
                PointMark(x: .value("Tag", point.date), y: .value("kg", Units.displayMass(point.kg)))
                    .foregroundStyle(style.kcalAccent.color.opacity(0.4))
                    .symbolSize(18)
            }
            ForEach(trend) { point in
                LineMark(x: .value("Tag", point.date), y: .value("kg", Units.displayMass(point.kg)))
                    .foregroundStyle(style.kcalAccent.color)
                    .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round))
                    .interpolationMethod(.monotone)
            }
            if let first = points.first, let last = points.last {
                // Jede Zahl steht auf der Seite, auf der die Kurve nicht verläuft: steigt sie, der Anfang darunter und das Ende
                // darüber; fällt sie, umgekehrt.
                let rises: Bool = last.kg >= first.kg
                endMark(first, alignment: .leading, above: !rises)
                endMark(last, alignment: .trailing, above: rises)
            }
        }
        .chartYScale(domain: domain)
        .chartYAxis(.hidden)
        .chartXAxis {
            AxisMarks(values: .stride(by: .month, count: Self.monthStep(points, labels: typeSize.isAccessibilitySize ? 2 : 4))) { _ in
                AxisValueLabel(format: .dateTime.month(.abbreviated).locale(AppLanguage.locale))
                    .font(.footnote)
                    .foregroundStyle(style.secondaryText.color)
            }
        }
        .frame(height: NewTypeScaling.chartHeight(base: 190, size: typeSize))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("ns.range.a11y", T("gp355c.weight.title"),
                              Units.massText((points.last?.kg ?? 0) - (points.first?.kg ?? 0), signed: true),
                              Units.massText(points.last?.kg ?? 0)))
    }

    /// Jeden Monat, jeden zweiten …: höchstens so viele Monatsnamen, wie nebeneinander Platz haben.
    static func monthStep(_ points: [Z2ProgressTen.Point], labels: Int) -> Int {
        guard let first = points.first?.date, let last = points.last?.date else { return 1 }
        let months: Int = Int((last.timeIntervalSince(first) / (30.4 * 86_400)).rounded(.up))
        return max(1, (months + labels - 1) / max(labels, 1))
    }

    private func endMark(_ point: Z2ProgressTen.Point, alignment: Alignment, above: Bool) -> some ChartContent {
        PointMark(x: .value("Tag", point.date), y: .value("kg", Units.displayMass(point.kg)))
            .foregroundStyle(style.kcalAccent.color)
            .symbolSize(alignment == .trailing ? 90 : 30)
            .annotation(position: above ? .top : .bottom, alignment: alignment, spacing: style.spacing.s) {
                Text(Units.massText(point.kg))
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(style.primaryText.color)
                    .fixedSize()
            }
    }

    /// Oben und unten Platz für eine Beschriftung; bei gleichen Werten mindestens 1.
    static func domain(_ kilos: [Double]) -> ClosedRange<Double> {
        let values: [Double] = kilos.map { Units.displayMass($0) }
        guard let low = values.min(), let high = values.max() else { return 0...1 }
        let span: Double = max(high - low, 1)
        return (low - span * 0.35)...(high + span * 0.35)
    }
}

/// „Alle Zahlen“, „Gewicht“: eine Zeile, die an Ort und Stelle aufklappt.
struct Z2Fold<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content
    @State private var isOpen = false
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                Z2Motion.change { isOpen.toggle() }
            } label: {
                HStack(spacing: style.spacing.s) {
                    Text(title)
                        .font(.body)
                        .foregroundColor(style.primaryText.color)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: style.spacing.s)
                    Image(systemName: isOpen ? "chevron.up" : "chevron.down")
                        .font(.footnote.weight(.semibold))
                        .foregroundColor(style.secondaryText.color)
                        .accessibilityHidden(true)
                }
                .frame(maxWidth: .infinity, minHeight: 54, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(.isHeader)
            .accessibilityValue(T(isOpen ? "gp374.fold.open" : "gp374.fold.closed"))
            if isOpen { content().padding(.bottom, style.spacing.m) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
