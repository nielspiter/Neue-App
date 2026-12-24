import SwiftUI
import PhotoCore

/// Was ein getippter Betrag mit dem Rest macht: der bisherige und der neue Verlauf von heute bis zum Monatsende.
/// Beide Zahlen kommen aus derselben Monatsrechnung wie die große Zahl. Ohne Ansicht, damit es prüfbar ist.
struct SpendPreview: Equatable {
    /// So weit liegen die beiden Heute-Punkte mindestens auseinander, damit auch ein Kaffee zu sehen ist.
    static let minimumGap: Double = 6

    let before: Double
    let after: Double
    let daysLeft: Int

    init(before: MonthSummary, after: MonthSummary) {
        self.init(before: before.rest.double, after: after.rest.double, daysLeft: before.daysLeft)
    }

    init(before: Double, after: Double, daysLeft: Int) {
        self.before = before
        self.after = after
        self.daysLeft = max(1, daysLeft)
    }

    /// Sichtbarer Ausschnitt: so viele Tage ab jetzt und diese Beträge oben und unten. Er vergrößert nur; der Maßstab bleibt
    /// für beide Verläufe gleich und gerade, kein Abstand wird größer gezeichnet, als er in diesem Maßstab ist.
    struct Window: Equatable {
        var days: Double
        var top: Double
        var bottom: Double
    }

    func window(height: Double) -> Window {
        let all = Double(daysLeft)
        let high = max(before, after), low = min(before, after), gap = high - low
        // Höchstens so viele Euro dürfen auf die ganze Höhe, damit der Abstand reicht.
        let range = gap * height / Self.minimumGap
        if high <= 0 {
            // Alles im Minus: zwei waagrechte Linien, wenn es geht mit der Nulllinie.
            if gap == 0 || range >= -low { return Window(days: all, top: 0, bottom: min(low, -1)) }
            return Window(days: all, top: low + range, bottom: low)
        }
        if low < 0 { return Window(days: all, top: high, bottom: low) }
        if gap == 0 || range >= high { return Window(days: all, top: high, bottom: 0) }
        // Kleiner Betrag: die nächsten Tage vergrößert, in beide Richtungen gleich stark.
        return Window(days: all * range / high, top: high, bottom: high - range)
    }

    /// Rest nach `days` Tagen: gleichmäßig auf null; ein Minus wird von allein nicht kleiner.
    static func rest(_ start: Double, after days: Double, of daysLeft: Int) -> Double {
        start > 0 ? start * (1 - days / Double(max(1, daysLeft))) : start
    }

    /// Letzter ganz oder teilweise sichtbarer Tag, 0 = heute.
    func lastVisibleDay(height: Double) -> Int { max(0, Int(window(height: height).days.rounded(.up)) - 1) }
}

/// Zeichnet `SpendPreview`: gepunktet, wie es wäre, violett, wie es wird. Jeder Kreis ist ein Tag. Ändert sich der Betrag, wandert alles gemeinsam.
struct SpendCurve: View, Animatable {
    private var before: Double
    private var after: Double
    private var window: SpendPreview.Window
    private let daysLeft: Int

    /// Linker Rand des Heute-Punkts, bündig mit dem Text.
    private static let lead: CGFloat = 31
    /// Platz oben und unten für den Punkt.
    private static let inset: CGFloat = 10

    static func inner(_ height: CGFloat) -> Double { Double(height - 2 * inset) }

    init(_ preview: SpendPreview, height: CGFloat) {
        before = preview.before
        after = preview.after
        daysLeft = preview.daysLeft
        window = preview.window(height: Self.inner(height))
    }

    var animatableData: AnimatablePair<AnimatablePair<Double, Double>, AnimatablePair<Double, AnimatablePair<Double, Double>>> {
        get { AnimatablePair(AnimatablePair(before, after), AnimatablePair(window.days, AnimatablePair(window.top, window.bottom))) }
        set {
            before = newValue.first.first
            after = newValue.first.second
            window.days = newValue.second.first
            window.top = newValue.second.second.first
            window.bottom = newValue.second.second.second
        }
    }

    var body: some View {
        GeometryReader { geo in
            drawing(geo.size)
        }
        .clipped()
        .accessibilityHidden(true)
    }

    private func x(_ day: Double, _ size: CGSize) -> CGFloat {
        Self.lead + (size.width - RampGeometry.edge - Self.lead) * CGFloat(day / max(window.days, 0.0001))
    }

    private func y(_ value: Double, _ size: CGSize) -> CGFloat {
        let share = (window.top - value) / max(window.top - window.bottom, 0.0001)
        return Self.inset + CGFloat(share) * (size.height - 2 * Self.inset)
    }

    private func point(_ start: Double, _ day: Double, _ size: CGSize) -> CGPoint {
        CGPoint(x: x(day, size), y: y(SpendPreview.rest(start, after: day, of: daysLeft), size))
    }

    /// Ende der Linien: Monatsende oder ein Stück außerhalb des Ausschnitts.
    private var end: Double { min(Double(daysLeft), window.days * 1.6) }

    private func drawing(_ size: CGSize) -> some View {
        let old = point(before, 0, size)
        let new = point(after, 0, size)
        let color = after < 0 ? MR.over : MR.ac
        return ZStack(alignment: .topLeading) {
            if window.bottom <= 0, window.top >= 0 {
                SpendLine(points: [CGPoint(x: 0, y: y(0, size)), CGPoint(x: size.width, y: y(0, size))]).stroke(MR.line, lineWidth: 1)
            }
            if before != after {
                SpendLine(points: [old, point(before, end, size)]).stroke(MR.was, style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: [0.1, 7]))
            }
            // Bis heute war es der bisherige Rest, jetzt sackt er ab.
            SpendLine(points: [CGPoint(x: 0, y: old.y), old, new]).stroke(color, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
            ahead(new, size, color)
            RampDot(color: color).position(new)
        }
    }

    @ViewBuilder
    private func ahead(_ new: CGPoint, _ size: CGSize, _ color: Color) -> some View {
        if after < 0 {
            SpendLine(points: [new, CGPoint(x: size.width - RampGeometry.edge, y: new.y)]).stroke(color, style: RampAhead.dash)
        } else if after > 0 {
            let days = max(0, Int(end))
            let whole = (0..<days).map { point(after, Double($0 + 1), size) }
            if Double(days) == end {
                RampAhead(from: new, points: whole)
            } else {
                RampAhead(from: new, points: whole + [point(after, end, size)], open: 1)
            }
        }
    }
}

private struct SpendLine: Shape {
    let points: [CGPoint]

    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.addLines(points)
        return p
    }
}

/// Die Kurve mit ihrer Achse: links „Heute“, rechts der letzte Tag im Bild. So sagt sie selbst, wenn nur die nächsten Tage zu sehen sind.
struct SpendCurveView: View {
    let preview: SpendPreview
    let height: CGFloat
    let today: Date
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 2) {
            SpendCurve(preview, height: height)
                .frame(height: height)
                .animation(reduceMotion ? nil : .easeOut(duration: 0.25), value: preview)
            HStack {
                Text(T("month.today")).mr(.axisStrong).foregroundStyle(MR.ac)
                Spacer(minLength: 8)
                Text(verbatim: lastDay).mr(.axis).foregroundStyle(MR.sub)
            }
            .padding(.horizontal, 24)
        }
        .accessibilityHidden(true)
    }

    private var lastDay: String {
        let days = preview.lastVisibleDay(height: SpendCurve.inner(height))
        guard days > 0, let day = Calendar.current.date(byAdding: .day, value: days, to: today) else { return "" }
        return "\(day.dayNumber)."
    }
}
