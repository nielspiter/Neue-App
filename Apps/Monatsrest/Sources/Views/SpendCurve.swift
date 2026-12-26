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

    /// So tief liegt ein Minus mindestens unter der Nulllinie: Dazwischen steht „0,00 €“.
    static let minusDepth = 27.0

    /// Lage eines Betrags in einem Bild dieser Höhe, von oben. Über null ist ein Euro überall gleich hoch, ebenso darunter; ein
    /// kleines Minus rückt so weit herunter, dass es klar unter der Nulllinie liegt.
    static func y(_ value: Double, before: Double, after: Double, height: Double) -> Double {
        let r = range(before, after)
        let depth = r.bottom < 0 ? max(-r.bottom / (r.top - r.bottom) * height, min(minusDepth, height * 0.5)) : 0
        if value >= 0 || r.bottom >= 0 { return (r.top - value) / r.top * (height - depth) }
        return height - depth + value / r.bottom * depth
    }

    /// So weit springt der Punkt in einem Bild dieser Höhe.
    func jump(height: Double) -> Double {
        abs(Self.y(after, before: before, after: after, height: height) - Self.y(before, before: before, after: after, height: height))
    }

    /// Rest nach `days` Tagen: gleichmäßig auf null; ein Minus wird von allein nicht kleiner.
    static func rest(_ start: Double, after days: Double, of daysLeft: Int) -> Double {
        start > 0 ? start * (1 - days / Double(max(1, daysLeft))) : start
    }
}

/// Zeichnet `SpendPreview`: die bisherige Linie blass, die neue mit einem offenen Punkt je Tag, dazwischen die Ausgabe als Fläche.
/// Führt sie ins Minus, bleibt die Fläche weg: Violett heißt überall „noch da“. Ändert sich der Betrag, wandert alles gemeinsam.
struct SpendCurve: View, Animatable {
    private var before: Double
    private var after: Double
    private let daysLeft: Int
    /// Beschriftung der Nulllinie, nur im Minus zu sehen.
    private let zeroText: String

    /// Mitte des Heute-Punkts: Sein linker Rand ist bündig mit dem Text.
    private static let lead: CGFloat = 31

    init(_ preview: SpendPreview, zeroText: String) {
        self.zeroText = zeroText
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
        let x = Self.lead + (size.width - RampGeometry.margin - Self.lead) * CGFloat(day / Double(daysLeft))
        let y = RampGeometry.inset + CGFloat(SpendPreview.y(value, before: before, after: after, height: Double(size.height - 2 * RampGeometry.inset)))
        return CGPoint(x: x, y: y)
    }

    private func drawing(_ size: CGSize) -> some View {
        let old = point(0, before, size)
        let new = point(0, after, size)
        let zero = point(0, 0, size)
        let end = Double(daysLeft)
        let changed = abs(before - after) > 0.004
        let isNegative = after < 0 || before < 0
        return ZStack(alignment: .topLeading) {
            if changed && after < 0 {
                loss(size, zero: point(0, min(before, 0), size), new)
            } else if changed {
                RampLine(points: [point(0, max(before, 0), size), point(end, 0, size), point(0, after, size)], floor: nil).fill(MR.tint)
            }
            (isNegative ? MR.line : MR.hair).frame(height: 1).offset(y: zero.y - 0.5)
            // Auf dem kleinen iPhone kann ein kleines Minus für die Beschriftung zu flach sein: Dann sagt es nur die Zeile darunter.
            if isNegative && point(0, min(before, after), size).y - zero.y >= 20 { zeroLabel(size, zero.y) }
            if changed {
                RampLine(points: [old, point(end, SpendPreview.rest(before, after: end, of: daysLeft), size)])
                    .stroke(MR.was, style: StrokeStyle(lineWidth: 2, lineCap: .round))
            }
            ahead(size, new)
            fall(old, zero, new)
            RampDot(color: after < 0 ? MR.over : MR.ac).position(new)
        }
    }

    /// „0,00 €“ rechtsbündig direkt unter der Nulllinie; darüber läuft die bisherige Linie aus.
    private func zeroLabel(_ size: CGSize, _ y: CGFloat) -> some View {
        Text(verbatim: zeroText).mr(.axis).foregroundStyle(MR.sub).lineLimit(1).fixedSize()
            .frame(width: max(0, size.width - RampGeometry.margin), alignment: .trailing)
            .offset(y: y + 1)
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
    let currency: String
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 6) {
            SpendCurve(preview, zeroText: Decimal(0).money(currency))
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
