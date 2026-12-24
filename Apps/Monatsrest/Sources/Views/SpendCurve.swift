import SwiftUI
import PhotoCore

/// Was ein getippter Betrag mit dem Rest macht: der bisherige und der neue Verlauf von heute bis zum Monatsende, im wahren Maßstab.
/// Beide Zahlen kommen aus derselben Monatsrechnung wie die große Zahl. Ohne Ansicht, damit es prüfbar ist.
struct SpendPreview: Equatable {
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

    /// Oberer und unterer Rand des Bildes: null (oder das Minus) bis zum größeren der beiden Stände. Ein Euro ist immer gleich hoch.
    static func range(_ before: Double, _ after: Double) -> (top: Double, bottom: Double) {
        (max(before, after, 1), min(before, after, 0))
    }

    /// So weit springt der Punkt in einem Bild dieser Höhe.
    func jump(height: Double) -> Double {
        let r = Self.range(before, after)
        return abs(before - after) / (r.top - r.bottom) * height
    }

    /// Rest nach `days` Tagen: gleichmäßig auf null; ein Minus wird von allein nicht kleiner.
    static func rest(_ start: Double, after days: Double, of daysLeft: Int) -> Double {
        start > 0 ? start * (1 - days / Double(max(1, daysLeft))) : start
    }
}

/// Zeichnet `SpendPreview`: die bisherige Linie blass, die neue mit einem offenen Punkt je Tag, dazwischen die Ausgabe als Fläche.
/// Ändert sich der Betrag, wandert alles gemeinsam.
struct SpendCurve: View, Animatable {
    private var before: Double
    private var after: Double
    private let daysLeft: Int

    /// Mitte des Heute-Punkts: Sein linker Rand ist bündig mit dem Text.
    private static let lead: CGFloat = 31

    init(_ preview: SpendPreview) {
        before = preview.before
        after = preview.after
        daysLeft = preview.daysLeft
    }

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(before, after) }
        set {
            before = newValue.first
            after = newValue.second
        }
    }

    var body: some View {
        GeometryReader { geo in drawing(geo.size) }
            .accessibilityHidden(true)
    }

    private func point(_ day: Double, _ value: Double, _ size: CGSize) -> CGPoint {
        let r = SpendPreview.range(before, after)
        let x = Self.lead + (size.width - RampGeometry.margin - Self.lead) * CGFloat(day / Double(daysLeft))
        let y = RampGeometry.inset + CGFloat((r.top - value) / (r.top - r.bottom)) * (size.height - 2 * RampGeometry.inset)
        return CGPoint(x: x, y: y)
    }

    private func drawing(_ size: CGSize) -> some View {
        let old = point(0, before, size)
        let new = point(0, after, size)
        let zero = point(0, 0, size)
        let end = Double(daysLeft)
        let changed = abs(before - after) > 0.004
        return ZStack(alignment: .topLeading) {
            if changed {
                RampLine(points: [point(0, max(before, 0), size), point(end, 0, size), point(0, max(after, 0), size)], floor: nil).fill(MR.tint)
                if after < 0 { loss(size, zero: point(0, min(before, 0), size), new) }
            }
            (after < 0 || before < 0 ? MR.line : MR.hair).frame(height: 1).offset(y: zero.y - 0.5)
            if changed {
                RampLine(points: [old, point(end, SpendPreview.rest(before, after: end, of: daysLeft), size)])
                    .stroke(MR.was, style: StrokeStyle(lineWidth: 2, lineCap: .round))
            }
            ahead(size, new)
            fall(old, zero, new)
            RampDot(color: after < 0 ? MR.over : MR.ac).position(new)
        }
    }

    /// Was unter null liegt, rot getönt.
    private func loss(_ size: CGSize, zero: CGPoint, _ new: CGPoint) -> some View {
        MR.overTint.frame(width: max(0, size.width - RampGeometry.margin - Self.lead), height: max(0, new.y - zero.y))
            .offset(x: Self.lead, y: zero.y)
    }

    @ViewBuilder
    private func ahead(_ size: CGSize, _ new: CGPoint) -> some View {
        if after > 0 {
            RampAhead(from: new, points: (1...daysLeft).map { day in
                point(Double(day), SpendPreview.rest(after, after: Double(day), of: daysLeft), size)
            })
        } else if after < 0 {
            RampLine(points: [new, CGPoint(x: size.width - RampGeometry.margin, y: new.y)])
                .stroke(MR.over, style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [2, 6]))
        }
    }

    /// Vom bisherigen Rest auf den neuen: bis null violett, darunter rot.
    @ViewBuilder
    private func fall(_ old: CGPoint, _ zero: CGPoint, _ new: CGPoint) -> some View {
        let style = StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round)
        let edge = CGPoint(x: 0, y: old.y)
        if after < 0 && before > 0 {
            RampLine(points: [zero, new]).stroke(MR.over, style: style)
            RampLine(points: [edge, old, zero]).stroke(MR.ac, style: style)
        } else {
            RampLine(points: [edge, old, new]).stroke(after < 0 ? MR.over : MR.ac, style: style)
        }
    }
}

/// Die Kurve mit ihrer Achse: links „Heute“, rechts der letzte Tag des Monats.
struct SpendCurveView: View {
    let preview: SpendPreview
    let height: CGFloat
    let lastDay: Date
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 6) {
            SpendCurve(preview)
                // Reicht der Platz nicht, gibt zuerst die Kurve nach.
                .frame(minHeight: 40, idealHeight: height, maxHeight: height)
                .animation(reduceMotion ? nil : .easeOut(duration: 0.25), value: preview)
            HStack {
                Text(T("month.today")).mr(.axisStrong).foregroundStyle(MR.ac)
                Spacer(minLength: 8)
                Text(verbatim: lastDay.dayShort).mr(.axis).foregroundStyle(MR.sub)
            }
            .padding(.horizontal, RampGeometry.margin)
        }
        .accessibilityHidden(true)
    }
}
