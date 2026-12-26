import SwiftUI
import PhotoCore

/// Was ein getippter Betrag mit dem Rest macht: der bisherige Stand, der neue und wie er bis zum Monatsende reicht.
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

    /// Weniger als ein halber Cent ist keine Änderung.
    var isChanged: Bool { abs(before - after) > 0.004 }

    /// Höhen im Bild, von oben.
    struct Levels: Equatable {
        let old: Double
        let zero: Double
        let new: Double
    }

    /// So tief liegt ein Minus mindestens unter der Nulllinie: Dazwischen steht „0,00 €“.
    static let minusDepth = 27.0

    /// So weit liegen alter und neuer Stand mindestens auseinander, Mitte zu Mitte: Auch ein kleiner Betrag ist zu sehen.
    static let minimumStep = 8.0

    /// Der höhere Stand liegt oben. Der Fall steht im wahren Verhältnis von Betrag zu Rest; nur was kleiner als der Mindestabstand
    /// wäre, bekommt diesen.
    /// `lift` blendet den Mindestabstand ein: 0 = unverändert, 1 = geändert.
    static func levels(before: Double, after: Double, height: Double, lift: Double = 1) -> Levels {
        let high = max(before, after), low = min(before, after)
        let step = min(minimumStep, height) * lift
        let top: Double, zero: Double, bottom: Double
        if low >= 0 {
            zero = height
            top = high > 0 ? 0 : height
            bottom = high > 0 ? max(step, height * (high - low) / high) : height
        } else if high <= 0 {
            zero = 0
            bottom = height
            top = min(height - step, height * high / low)
        } else {
            // Durch null hindurch: Ein kleines Minus rückt so weit herunter, dass es klar unter der Nulllinie liegt.
            zero = height - max(-low / (high - low) * height, min(minusDepth, height * 0.5))
            top = 0
            bottom = height
        }
        return before >= after ? Levels(old: top, zero: zero, new: bottom) : Levels(old: bottom, zero: zero, new: top)
    }

    /// Rest nach `days` Tagen: gleichmäßig auf null; ein Minus wird von allein nicht kleiner.
    static func rest(_ start: Double, after days: Double, of daysLeft: Int) -> Double {
        start > 0 ? start * (1 - days / Double(max(1, daysLeft))) : start
    }
}

/// Zeichnet `SpendPreview`. Blass ist, was war: die Linie bis heute und der Punkt an ihrem Ende. Kräftig ist, was wird: der Strich,
/// der neue Punkt davor und als einzige Linie nach rechts ein offener Punkt je Tag. Am letzten Tag steht statt der Tage die Klammer
/// wie auf „Monat“. Ändert sich der Betrag, wandert alles gemeinsam.
struct SpendCurve: View, Animatable {
    private var before: Double
    private var after: Double
    /// 0 = kein Betrag, 1 = Betrag getippt.
    private var lift: Double
    private let daysLeft: Int
    /// Beschriftung der Nulllinie, nur im Minus zu sehen.
    private let zeroText: String

    /// Mitte des Heute-Punkts: Sein linker Rand ist bündig mit dem Text.
    private static let lead: CGFloat = 31

    init(_ preview: SpendPreview, zeroText: String) {
        self.zeroText = zeroText
        before = preview.before
        after = preview.after
        lift = preview.isChanged ? 1 : 0
        daysLeft = preview.daysLeft
    }

    var animatableData: AnimatablePair<AnimatablePair<Double, Double>, Double> {
        get { AnimatablePair(AnimatablePair(before, after), lift) }
        set {
            before = newValue.first.first
            after = newValue.first.second
            lift = newValue.second
        }
    }

    var body: some View {
        GeometryReader { geo in drawing(geo.size) }
            .accessibilityHidden(true)
    }

    private var isLastDay: Bool { daysLeft == 1 }

    /// Lage von „Heute“, der beiden Stände und der Nulllinie.
    private struct Spots {
        let x: CGFloat
        let right: CGFloat
        let old: CGFloat
        let zero: CGFloat
        let new: CGFloat
    }

    private func spots(_ size: CGSize) -> Spots {
        let inset = RampGeometry.inset
        let levels = SpendPreview.levels(before: before, after: after, height: Double(max(0, size.height - 2 * inset)), lift: lift)
        let right = size.width - RampGeometry.margin
        return Spots(x: isLastDay ? right : Self.lead, right: right, old: inset + CGFloat(levels.old), zero: inset + CGFloat(levels.zero),
                     new: inset + CGFloat(levels.new))
    }

    private func drawing(_ size: CGSize) -> some View {
        let s = spots(size)
        let isNegative = after < 0 || before < 0
        return ZStack(alignment: .topLeading) {
            if after < 0 && !isLastDay { loss(s) }
            (isNegative ? MR.line : MR.hair).frame(height: 1).offset(y: s.zero - 0.5)
            if showsZero(s, isNegative) { zeroLabel(s) }
            RampLine(points: [CGPoint(x: 0, y: s.old), CGPoint(x: s.x, y: s.old)])
                .stroke(before < 0 ? MR.over : lift > 0 ? MR.was : MR.ac, style: StrokeStyle(lineWidth: 3, lineCap: .round))
            if lift > 0 {
                step(s)
                oldDot(s)
            }
            ahead(s)
            // Neben dem bisherigen Punkt ist der neue kleiner als sonst: 10 statt 14.
            RampDot(color: after < 0 ? MR.over : MR.ac, size: 14 - 4 * CGFloat(lift)).position(x: s.x, y: s.new)
        }
    }

    /// Der bisherige Stand, 9 breit und blass, im Minus ein roter Ring. Liegt der neue Punkt dicht davor, trennt sie ein feiner Rand
    /// in der Farbe des Grunds; mit wachsendem Abstand verschwindet er.
    @ViewBuilder
    private func oldDot(_ s: Spots) -> some View {
        Circle().fill(before < 0 ? MR.bg : MR.was).overlay(Circle().strokeBorder(before < 0 ? MR.over : MR.was, lineWidth: 2))
            .frame(width: 9, height: 9)
            .opacity(lift)
            .position(x: s.x, y: s.old)
        Circle().fill(MR.bg)
            .frame(width: 13, height: 13)
            .opacity(lift * Double(min(1, max(0, (13 - abs(s.new - s.old)) / 4))))
            .position(x: s.x, y: s.new)
    }

    /// Auf dem kleinen iPhone kann ein kleines Minus für die Beschriftung zu flach sein: Dann sagt es nur die Zeile darunter.
    /// Am letzten Tag läuft die bisherige Linie bis nach rechts; käme sie der Beschriftung zu nahe, entfällt diese.
    private func showsZero(_ s: Spots, _ isNegative: Bool) -> Bool {
        guard isNegative, max(s.old, s.new) - s.zero >= 20 else { return false }
        return !isLastDay || before >= 0 || s.old - s.zero >= 24
    }

    /// „0,00 €“ rechtsbündig direkt unter der Nulllinie, am letzten Tag links neben dem Strich.
    private func zeroLabel(_ s: Spots) -> some View {
        Text(verbatim: zeroText).mr(.axis).foregroundStyle(MR.sub).lineLimit(1).fixedSize()
            .frame(width: max(0, isLastDay ? s.x - 14 : s.right), alignment: .trailing)
            .offset(y: s.zero + 1)
    }

    /// Was unter null dazukommt, rot getönt.
    private func loss(_ s: Spots) -> some View {
        let top = before < 0 ? s.old : s.zero
        return MR.overTint.frame(width: max(0, s.right - Self.lead), height: max(0, s.new - top)).offset(x: Self.lead, y: top)
    }

    @ViewBuilder
    private func ahead(_ s: Spots) -> some View {
        if isLastDay {
            if after > 0, s.zero - s.new >= 1 {
                RampBracket(x: s.x, top: s.new, bottom: s.zero).stroke(MR.ac, style: StrokeStyle(lineWidth: 2, lineCap: .round))
            }
        } else if after > 0 {
            RampAhead(from: CGPoint(x: s.x, y: s.new), points: (1...daysLeft).map { day in
                let share = SpendPreview.rest(after, after: Double(day), of: daysLeft) / after
                return CGPoint(x: s.x + (s.right - s.x) * CGFloat(day) / CGFloat(daysLeft), y: s.zero + (s.new - s.zero) * CGFloat(share))
            })
        } else if after < 0 {
            RampLine(points: [CGPoint(x: s.x, y: s.new), CGPoint(x: s.right, y: s.new)])
                .stroke(MR.over, style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [2, 6]))
        }
    }

    /// Senkrecht vom bisherigen Stand auf den neuen: bis null violett, darunter rot.
    @ViewBuilder
    private func step(_ s: Spots) -> some View {
        let old = CGPoint(x: s.x, y: s.old), zero = CGPoint(x: s.x, y: s.zero), new = CGPoint(x: s.x, y: s.new)
        let style = StrokeStyle(lineWidth: 3, lineCap: .round)
        if min(before, after) < 0 && max(before, after) > 0 {
            RampLine(points: [zero, before < 0 ? old : new]).stroke(MR.over, style: style)
            RampLine(points: [before < 0 ? new : old, zero]).stroke(MR.ac, style: style)
        } else {
            RampLine(points: [old, new]).stroke(min(before, after) < 0 ? MR.over : MR.ac, style: style)
        }
    }
}

/// Die Kurve mit ihrer Achse: links „Heute“, rechts der letzte Tag des Monats. Ist er heute, steht nur „Heute“ da, unter dem Punkt.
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
                if preview.daysLeft == 1 { Spacer(minLength: 0) }
                Text(T("month.today")).mr(.axisStrong).foregroundStyle(MR.ac)
                if preview.daysLeft > 1 {
                    Spacer(minLength: 8)
                    Text(verbatim: lastDay.dayShort).mr(.axis).foregroundStyle(MR.sub)
                }
            }
            .padding(.horizontal, RampGeometry.margin)
        }
        .accessibilityHidden(true)
    }
}
