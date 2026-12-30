import SwiftUI
import PhotoCore

/// Maße der Gegenüberstellung: Jede Zahl hängt an ihrer Grenze, über der Linie, wenn sie nicht im Ziel ist, sonst darunter.
/// Die Linien liegen immer so weit auseinander, dass sich Zahlen und Worte nicht berühren.
struct CompareLayout: Equatable {
    static let gap: CGFloat = 10

    let top: Double
    let unit: CGFloat
    /// Oberkante der Zeichnung liegt so weit über dem höchsten Wert.
    let lead: CGFloat
    let height: CGFloat
    /// Höhe der Ziffern und der Worte.
    let digit: CGFloat
    let label: CGFloat
    let target: TargetRange?

    init(_ means: [Average], target: TargetRange?, digit: CGFloat, label: CGFloat, unit wanted: CGFloat) {
        self.target = target
        self.digit = digit
        self.label = label
        let high = max(means.map(\.exactSystolic).max() ?? 140, target.map { Double($0.systolicBelow) } ?? 0)
        let low = min(means.map(\.exactDiastolic).min() ?? 80, target.map { Double($0.diastolicBelow) } ?? 999)
        top = high
        // Schlimmster Fall: eine Zahl unter der oberen und eine über der unteren Linie.
        let room = 2 * digit + 2 * Self.gap + 14
        let distance = target.map { CGFloat($0.systolicBelow - $0.diastolicBelow) } ?? CGFloat(max(high - low, 1))
        unit = max(wanted, room / max(distance, 1))
        guard let target else {
            lead = 0
            height = CGFloat(high - low) * unit
            return
        }
        let isAbove = means.contains { target.check($0).isUpperOver }
        let above = CGFloat(high - Double(target.systolicBelow)) * unit
        lead = max((isAbove ? digit : label) + Self.gap + 2 - above, 0)
        let below = CGFloat(Double(target.diastolicBelow) - low) * unit
        height = lead + CGFloat(high - Double(target.diastolicBelow)) * unit + max(below, digit + Self.gap) + 6
    }

    func y(_ value: Double) -> CGFloat { lead + CGFloat(top - value) * unit }

    /// Oberkante einer Zahl.
    func number(_ mean: Average, isUpper: Bool) -> CGFloat {
        guard let target else { return isUpper ? y(mean.exactSystolic) : max(y(mean.exactDiastolic) - digit, y(mean.exactSystolic) + digit + 8) }
        let line = y(Double(isUpper ? target.systolicBelow : target.diastolicBelow))
        let check = target.check(mean)
        return (isUpper ? check.isUpperOver : check.isLowerOver) ? line - Self.gap - digit : line + Self.gap
    }

    /// Oberkante des Worts „Ziel unter 135“: auf der freien Seite der Linie.
    func word(_ mean: Average, isUpper: Bool) -> CGFloat {
        guard let target else { return 0 }
        let line = y(Double(isUpper ? target.systolicBelow : target.diastolicBelow))
        return number(mean, isUpper: isUpper) < line ? line + 3 : line - label * 1.25 - 4
    }
}

/// Zwei gleich lange Zeiträume nebeneinander: links davor, rechts jetzt, beide gleich gebaut. Grenzen und „Oben“/„Unten“ stehen rechts am Rand
/// wie im Diagramm des Berichts. Dasselbe Bild auf der Bezahlseite und im Vergleich, den sie
/// bewirbt. Größte Schrift: untereinander.
struct CompareFigure: View {
    let comparison: PeriodComparison
    var part: Daypart = .morning
    let beforeTitle: String
    let nowTitle: String
    /// Punkte je mmHg.
    var unit: CGFloat = 1.9
    /// Größe der Ziffern bei normaler Schrift.
    var digits: CGFloat = 50
    /// Größte Schrift auf der Bezahlseite: beide Zeiträume klein nebeneinander, damit Bild und Preis ohne Rollen zu sehen sind.
    var isCompact = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    /// Erst links, dann rechts.
    @State private var grown: [CGFloat] = [0, 0]

    private var isLarge: Bool { dynamicTypeSize.isAccessibilitySize && !isCompact }
    private var bar: CGFloat { isLarge ? 32 : 22 }

    var body: some View {
        let size: CGFloat = isLarge ? 96 : (isCompact ? 32 : digits)
        let plan = CompareLayout([comparison.previous, comparison.current], target: comparison.target, digit: InkMetrics("0", size: size).height,
                                 label: Praxis.size(15, relativeTo: .footnote, max: isCompact ? 17 : 34), unit: unit)
        Group {
            if isLarge {
                VStack(alignment: .leading, spacing: 32) {
                    side(comparison.previous, title: beforeTitle, index: 0, plan: plan, size: size)
                    side(comparison.current, title: nowTitle, index: 1, plan: plan, size: size)
                }
            } else {
                // Unten bündig: Die Randspalte steht so auf Höhe der Zeichnungen.
                HStack(alignment: .bottom, spacing: 0) {
                    side(comparison.previous, title: beforeTitle, index: 0, plan: plan, size: size)
                    side(comparison.current, title: nowTitle, index: 1, plan: plan, size: size)
                    margin(plan)
                }
            }
        }
        .onAppear {
            guard !reduceMotion else { grown = [1, 1]; return }
            withAnimation(.easeOut(duration: 0.6).delay(0.2)) { grown[0] = 1 }
            withAnimation(.easeOut(duration: 0.6).delay(0.7)) { grown[1] = 1 }
        }
    }

    private func side(_ mean: Average, title: String, index: Int, plan: CompareLayout, size: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(Praxis.text(17, .semibold, max: isCompact ? 22 : .infinity)).foregroundStyle(Praxis.ink)
                    .lineLimit(isLarge ? nil : 1).minimumScaleFactor(0.7)
                // Das Urteil in Worten, damit das Bild niemand erst lernen muss. Nur im kleinen Bild der größten Schrift fehlt der Platz.
                if !isCompact, let target = comparison.target {
                    Text(verdict(mean)).font(Praxis.text(15, .semibold, relativeTo: .footnote))
                        .foregroundStyle(target.check(mean).isUnder ? Praxis.ink : Praxis.over)
                        .lineLimit(isLarge ? nil : 1).minimumScaleFactor(0.7)
                }
            }
            .padding(.trailing, 6)
            GeometryReader { geo in
                drawing(mean, index: index, plan: plan, size: size, width: geo.size.width)
            }
            .frame(height: plan.height)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Spoken.mean(mean, target: comparison.target, meta: verdict(mean)))
        .accessibilityValue(title)
    }

    private func verdict(_ mean: Average) -> String {
        guard let target = comparison.target else { return "" }
        return target.check(mean).isUnder ? T("today.under") : T("today.notunder")
    }

    /// Je Grenze ihre Zahl auf Höhe der Linie, darunter, ob sie zum oberen oder unteren Wert gehört. Ohne Ziel nur die Namen an den Werten.
    private func margin(_ plan: CompareLayout) -> some View {
        let text = plan.label
        let line = Praxis.lineHeight(text)
        return ZStack(alignment: .topTrailing) {
            ForEach(Array(Track.allCases.enumerated()), id: \.offset) { _, track in
                let limit = comparison.target.map { track.limit($0) }
                let level: CGFloat = limit.map { plan.y(Double($0)) - line / 2 }
                    ?? plan.number(comparison.current, isUpper: track == .upper) + (plan.digit - line) / 2
                VStack(alignment: .trailing, spacing: 0) {
                    if let limit {
                        Text(verbatim: "\(limit)").font(.system(size: text, weight: .medium)).foregroundStyle(Praxis.ink)
                    }
                    Text(track.name).font(.system(size: text)).foregroundStyle(Praxis.mute)
                }
                .lineLimit(1).minimumScaleFactor(0.6)
                .offset(y: level)
            }
        }
        .frame(width: TrackSide.width(text), height: plan.height, alignment: .topTrailing)
        .accessibilityHidden(true)
    }

    private func drawing(_ mean: Average, index: Int, plan: CompareLayout, size: CGFloat, width: CGFloat) -> some View {
        let span = BarSpan(mean, width: bar, target: comparison.target, y: plan.y)
        let shown = mean.shown(comparison.target)
        let goals = comparison.target.map { [$0.systolicBelow, $0.diastolicBelow] } ?? []
        let both = [comparison.previous, comparison.current].map { BarSpan($0, width: bar, target: comparison.target, y: plan.y) }
        let zones = comparison.target.map { GoalZones($0, spans: both, bottom: plan.height, y: plan.y) }
        let x = bar + 16
        let own = InkMetrics.fitting(["\(shown.systolic)", "\(shown.diastolic)"], size: size, width: width - x - 4)
        return ZStack(alignment: .topLeading) {
            GoalZonesView(zones: zones)
            StrokeBar(span: span, part: part)
                .scaleEffect(x: 1, y: grown[index], anchor: .top)
                .offset(y: span.top)
            InkNumber(shown.systolic, size: own, isOver: span.check.isUpperOver).offset(x: x, y: plan.number(mean, isUpper: true))
            InkNumber(shown.diastolic, size: own, isOver: span.check.isLowerOver).offset(x: x, y: plan.number(mean, isUpper: false))
            // Untereinander (größte Schrift) gibt es keine Randspalte: Jedes Bild nennt seine Ziele selbst.
            if isLarge {
                ForEach(Array(goals.enumerated()), id: \.offset) { place, goal in
                    Text(T("goal.short", goal)).font(.system(size: plan.label)).foregroundStyle(Praxis.mute)
                        .lineLimit(1).minimumScaleFactor(0.6)
                        .frame(width: max(width - x, 1), alignment: .leading)
                        .offset(x: x, y: plan.word(mean, isUpper: place == 0))
                }
            }
        }
        .frame(width: width, height: plan.height, alignment: .topLeading)
    }
}
