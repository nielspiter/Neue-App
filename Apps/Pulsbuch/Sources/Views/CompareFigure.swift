import SwiftUI
import PhotoCore

/// Zwei gleich lange Zeiträume nebeneinander: links davor, rechts jetzt. Dasselbe Bild auf der Bezahlseite und im Vergleich, den sie
/// bewirbt. Zahlen und Urteile stehen auf gleicher Höhe, nur die Striche liegen dort, wo ihr Wert liegt.
struct CompareFigure: View {
    let comparison: PeriodComparison
    var part: Daypart = .morning
    let beforeTitle: String
    let nowTitle: String
    var height: CGFloat = 176

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    /// Erst links, dann rechts.
    @State private var grown: [CGFloat] = [0, 0]

    private static let bar: CGFloat = 24
    private static let strokeWidth: CGFloat = 46

    private struct Scale {
        let top: Double
        let unit: CGFloat
        func y(_ value: Double) -> CGFloat { CGFloat(top - value) * unit }
    }

    private var scale: Scale {
        let both = [comparison.previous, comparison.current]
        var highs = both.map(\.exactSystolic)
        var lows = both.map(\.exactDiastolic)
        if let target = comparison.target {
            highs.append(Double(target.systolicBelow))
            lows.append(Double(target.diastolicBelow))
        }
        let top = highs.max() ?? 140
        let bottom = min(lows.min() ?? 80, top - 1)
        return Scale(top: top, unit: height / CGFloat(top - bottom))
    }

    var body: some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 32) {
                    side(comparison.previous, title: beforeTitle, index: 0)
                    side(comparison.current, title: nowTitle, index: 1)
                }
            } else {
                HStack(alignment: .top, spacing: 8) {
                    side(comparison.previous, title: beforeTitle, index: 0)
                    side(comparison.current, title: nowTitle, index: 1)
                }
            }
        }
        .onAppear {
            guard !reduceMotion else { grown = [1, 1]; return }
            withAnimation(.easeOut(duration: 0.6).delay(0.2)) { grown[0] = 1 }
            withAnimation(.easeOut(duration: 0.6).delay(0.7)) { grown[1] = 1 }
        }
    }

    private func side(_ mean: Average, title: String, index: Int) -> some View {
        let check = comparison.target?.check(mean) ?? TargetCheck()
        let shown = mean.shown(comparison.target)
        return HStack(alignment: .top, spacing: 11) {
            stroke(mean, grown: grown[index])
            GeometryReader { geo in
                let size = InkMetrics.fitting(texts, size: min(64, height * 0.36), width: geo.size.width - 2)
                VStack(alignment: .leading, spacing: 0) {
                    InkNumber(shown.systolic, size: size, isOver: check.isUpperOver)
                    Spacer(minLength: 0)
                    VStack(alignment: .leading, spacing: 1) {
                        if comparison.target != nil { GoalSentence(isUnder: check.isUnder, base: 17, limit: 28) }
                        Text(title).font(Praxis.text(15, relativeTo: .footnote, max: 26)).foregroundStyle(Praxis.mute)
                            .lineLimit(1).minimumScaleFactor(0.7)
                    }
                    Spacer(minLength: 0)
                    InkNumber(shown.diastolic, size: size, isOver: check.isLowerOver)
                }
            }
        }
        .frame(height: height)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(MeasureColumn.spokenMean(mean, target: comparison.target, meta: ""))
        .accessibilityValue(title)
    }

    /// Alle vier Zahlen in derselben Größe.
    private var texts: [String] {
        [comparison.previous, comparison.current].flatMap { mean -> [String] in
            let shown = mean.shown(comparison.target)
            return ["\(shown.systolic)", "\(shown.diastolic)"]
        }
    }

    private func stroke(_ mean: Average, grown: CGFloat) -> some View {
        let scale = self.scale
        let span = BarSpan(mean, width: Self.bar, target: comparison.target, y: scale.y)
        let goals = comparison.target.map { [$0.systolicBelow, $0.diastolicBelow] } ?? []
        return ZStack(alignment: .top) {
            ForEach(goals, id: \.self) { goal in GoalLine().offset(y: scale.y(Double(goal)) - 1) }
            StrokeBar(span: span, width: Self.bar, part: part)
                .scaleEffect(x: 1, y: grown, anchor: .top)
                .offset(y: span.top)
        }
        .frame(width: Self.strokeWidth, height: height, alignment: .top)
    }
}
