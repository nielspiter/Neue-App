import SwiftUI
import PhotoCore

// Neue Gestaltung von „Monat“ (`LookVariant.bold`): nur die Tage, die noch bleiben, als Treppe. Jede Stufe ist ein Tag, gleich breit und so
// hoch wie der Rest, mit dem er am Morgen beginnt. Links steht, was heute da ist, rechts null. Tage mit einer festen Abbuchung
// tragen einen Punkt auf ihrer Stufe; am ersten mit Platz steht „Fixkosten“, derselbe Punkt steht in „Demnächst“ vor der Abbuchung.
// Die Treppe ist ein Plan, kein Verlauf: Nur die Kante von heute ist durchgezogen, was kommt, ist gestrichelt.
// Im Minus gibt es keine Stufen, dann bleibt die Linie des ganzen Monats (`RampView`).

/// Umrechnung Tage und Beträge → Stufen. Ohne Ansicht, damit sie prüfbar ist.
struct StairGeometry {
    static let margin = RampGeometry.margin
    /// Durchmesser der Kugel.
    static let ball: CGFloat = 14
    /// So tief sitzt die Kugel in der Kante ihrer Stufe, damit sie aufliegt und nicht darüber schwebt.
    static let ballSink: CGFloat = 2
    /// Abstand zwischen der letzten Stufe und dem Endbetrag.
    static let endGap: CGFloat = 6

    let ramp: MonthRamp
    let size: CGSize
    /// Breite von „0,00 €“ rechts neben der Treppe.
    let endWidth: CGFloat
    /// Zeilenhöhe der Beschriftung.
    let line: CGFloat
    let zero: CGFloat

    init(ramp: MonthRamp, size: CGSize, endWidth: CGFloat = 0, line: CGFloat = 18) {
        self.ramp = ramp
        self.size = size
        self.endWidth = endWidth
        self.line = line
        zero = size.height - 1
    }

    /// Lohnt sich die Treppe? Am letzten Tag, bei null und im Minus bleibt die bisherige Linie.
    static func fits(_ ramp: MonthRamp) -> Bool { ramp.stepsAhead > 0 }

    /// Tage, die noch bleiben, heute eingeschlossen.
    var left: Int { max(1, ramp.stepsAhead) }

    /// Rechte Kante der letzten Stufe; daneben steht der Endbetrag.
    var right: CGFloat { size.width - Self.margin - (endWidth > 0 ? endWidth + Self.endGap : 0) }

    /// Breite eines Tages.
    var slot: CGFloat { max(right - Self.margin, 1) / CGFloat(left) }

    /// Mitte des Tages `step` ab heute (0 = heute).
    func dayX(_ step: Int) -> CGFloat { Self.margin + slot * (CGFloat(step) + 0.5) }

    /// Vorderseiten der Stufen von heute bis zum letzten Tag.
    var stairs: [CGRect] {
        let roomAbove: CGFloat = line + 6
        let free: CGFloat = max(zero - roomAbove, 1)
        return (0..<left).map { step in
            let height: CGFloat = free * CGFloat(left - step) / CGFloat(left)
            return CGRect(x: Self.margin + slot * CGFloat(step), y: zero - height, width: slot, height: height)
        }
    }

    /// Mitte der Kugel auf der Stufe des Tages.
    func ballCenter(_ step: Int) -> CGPoint {
        let index: Int = min(max(step, 0), left - 1)
        return CGPoint(x: dayX(index), y: stairs[index].minY - Self.ball / 2 + Self.ballSink)
    }

    /// Platz für „Heute 874,32 €“ rechts neben der Kugel.
    func startFrame(_ width: CGFloat) -> CGRect {
        let ball: CGPoint = ballCenter(0)
        return CGRect(x: ball.x + Self.ball / 2 + 6, y: ball.y - 4 - line / 2, width: width, height: line)
    }

    /// Platz für „0,00 €“ auf der Nulllinie neben der letzten Stufe.
    var endFrame: CGRect { CGRect(x: right + Self.endGap, y: zero - line, width: endWidth, height: line) }

    /// Mitten der Punkte auf den Stufen mit Abbuchung. Heute liegt dort schon die Kugel.
    func marks(_ steps: Set<Int>) -> [CGPoint] {
        let list: [CGRect] = stairs
        return steps.filter { $0 > 0 && $0 < left }.sorted().map { CGPoint(x: dayX($0), y: list[$0].minY) }
    }

    /// Platz für „Fixkosten“ rechts über einem Punkt, wo die Treppe schon tiefer liegt: am ersten, neben dem weder „Heute 874,32 €“ noch der
    /// Endbetrag stehen. `nil`, wenn keiner Platz hat; dann erklären ihn die gleichen Punkte in „Demnächst“.
    func markLabel(_ steps: Set<Int>, width: CGFloat, start: CGRect) -> CGRect? {
        let others: [CGRect] = [start, endFrame].map { $0.insetBy(dx: -4, dy: 0) }
        let frames: [CGRect] = marks(steps).map { CGRect(x: $0.x + 7, y: $0.y - line, width: width, height: line) }
        return frames.first { frame in
            frame.minY >= 0 && frame.maxX <= size.width - Self.margin && !others.contains { $0.intersects(frame) }
        }
    }

    /// Welche Stelle liegt unter dem Finger? Dieselben Nummern wie bei der bisherigen Linie: heute oder der offene Punkt am Ende des Tages,
    /// auf dessen Stufe der Finger liegt.
    func pick(at x: CGFloat) -> Int {
        let step: Int = min(max(Int((x - Self.margin) / slot), 0), left - 1)
        return Self.pick(step, ramp)
    }

    // MARK: Stufe und Stelle

    /// Stufe zu einer Stelle; 0 = heute.
    static func step(_ pick: Int, _ ramp: MonthRamp) -> Int { max(0, pick - ramp.todayIndex - 1) }

    /// Stelle zu einer Stufe.
    static func pick(_ step: Int, _ ramp: MonthRamp) -> Int { step <= 0 ? ramp.todayIndex : ramp.todayIndex + step + 1 }

    /// Stelle, die gilt; `nil` = heute. Vergangene Tage und das Ende von heute haben keine Stufe.
    static func shown(_ pick: Int?, _ ramp: MonthRamp) -> Int? {
        guard let pick, ramp.value(pick) != nil else { return nil }
        return pick <= ramp.todayIndex + 1 ? nil : pick
    }

    /// Betrag zu einer Stelle: die Höhe der Stufe, also der Rest am Morgen dieses Tages, für heute der von jetzt.
    static func value(_ pick: Int, _ ramp: MonthRamp) -> Decimal? {
        pick > ramp.todayIndex + 1 ? ramp.value(pick - 1) : ramp.value(min(pick, ramp.todayIndex))
    }

    /// Nächste Stelle für „lauter/leiser“ mit VoiceOver; das Ende von heute wird übersprungen.
    static func next(_ pick: Int, by change: Int, _ ramp: MonthRamp) -> Int {
        let last: Int = max(ramp.stepsAhead - 1, 0)
        return Self.pick(min(max(step(pick, ramp) + change, 0), last), ramp)
    }
}

/// Feine Linie über alle Stufen bis null.
struct StairEdge: Shape {
    let stairs: [CGRect]
    /// Höhe der Stufe davor, von der die Linie herabkommt; `nil` = sie beginnt auf der ersten Stufe.
    var top: CGFloat?

    func path(in rect: CGRect) -> Path {
        var p = Path()
        guard let first = stairs.first, let last = stairs.last else { return p }
        p.move(to: CGPoint(x: first.minX, y: top ?? first.minY))
        for stair in stairs {
            p.addLine(to: CGPoint(x: stair.minX, y: stair.minY))
            p.addLine(to: CGPoint(x: stair.maxX, y: stair.minY))
        }
        p.addLine(to: CGPoint(x: last.maxX, y: last.maxY))
        return p
    }
}

/// Die Kugel: der Tag, dessen Betrag oben steht.
private struct StairBall: View {
    var body: some View {
        Circle()
            .fill(RadialGradient(colors: [MR.ballLight, MR.btn], center: UnitPoint(x: 0.35, y: 0.3), startRadius: 0,
                                 endRadius: StairGeometry.ball * 0.75))
            .frame(width: StairGeometry.ball, height: StairGeometry.ball)
            .overlay { Circle().strokeBorder(MR.bg.opacity(0.7), lineWidth: 0.5) }
            .accessibilityHidden(true)
    }
}

/// Breite einer Beschriftung an der Treppe, in der stärkeren der beiden Schriften gemessen, damit nichts zu knapp wird.
private func stairTextWidth(_ text: String, _ typeSize: DynamicTypeSize) -> CGFloat {
    let font = MRType.axisStrong.face.ui(MRType.axisStrong.metrics(typeSize).size)
    return (text as NSString).size(withAttributes: [.font: font]).width.rounded(.up) + 1
}

/// Über der Treppe: „So reicht es bis 31. Dez.“
struct StairTitle: View {
    let lastDay: Date

    var body: some View {
        Text(T("ramp.plan", lastDay.dayShort)).mr(.link).foregroundStyle(MR.ink).mrWrap()
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityLabel(T("ramp.plan", lastDay.dayAndMonthName))
    }
}

/// Treppe, Kugel und Beschriftung. Antippen und Ziehen wie bei `RampView`.
struct StairRampView: View {
    let ramp: MonthRamp
    @Binding var picked: Int?
    /// Tage ab heute (0 = heute), an denen noch etwas abgebucht wird.
    var marks: Set<Int> = []
    /// „874,32 €“ und „0,00 €“.
    let startText: String
    let zeroText: String
    /// Für VoiceOver: „12. Dezember: 1.100,00 €“.
    let valueText: (Int) -> String
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var drag: RampDrag?

    private var current: Int { StairGeometry.shown(picked, ramp) ?? ramp.todayIndex }

    var body: some View {
        GeometryReader { geo in
            let g = StairGeometry(ramp: ramp, size: geo.size, endWidth: stairTextWidth(zeroText, typeSize),
                                  line: MRType.axis.metrics(typeSize).line)
            let step: Int = StairGeometry.step(current, ramp)
            ZStack(alignment: .topLeading) {
                plan(g)
                MR.hair.frame(height: 1).offset(y: g.zero - 0.5)
                edges(g)
                dues(g)
                dueLabel(g)
                label(zeroText, .axis, MR.sub, g.endFrame)
                if step == 0 {
                    start(g)
                } else {
                    MR.line.frame(width: 1, height: geo.size.height).position(x: g.dayX(step), y: geo.size.height / 2)
                    RampTodayRing().position(g.ballCenter(0))
                }
                StairBall().position(g.ballCenter(step))
            }
            .contentShape(Rectangle())
            .gesture(SpatialTapGesture().onEnded { tap in
                let hit: Int = g.pick(at: tap.location.x)
                pick(hit == current ? ramp.todayIndex : hit)
            })
            .simultaneousGesture(DragGesture(minimumDistance: 14)
                .onChanged { value in
                    let now = RampDrag.next(drag, start: value.startLocation, translation: value.translation)
                    if drag != now { drag = now }
                    if now.isSideways { pick(g.pick(at: value.location.x)) }
                }
                .onEnded { _ in
                    if drag?.isSideways == true { pick(ramp.todayIndex) }
                    drag = nil
                })
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("ramp.label"))
        .accessibilityValue(valueText(current))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: pick(StairGeometry.next(current, by: 1, ramp))
            case .decrement: pick(StairGeometry.next(current, by: -1, ramp))
            @unknown default: break
            }
        }
    }

    private func pick(_ index: Int) {
        let new: Int? = index == ramp.todayIndex ? nil : index
        guard new != picked else { return }
        picked = new
        Haptics.tick()
    }

    private func label(_ text: String, _ type: MRType, _ color: Color, _ frame: CGRect) -> some View {
        Text(verbatim: text).mr(type).foregroundStyle(color).lineLimit(1).truncationMode(.tail)
            .frame(width: frame.width, height: frame.height, alignment: .leading)
            .position(x: frame.midX, y: frame.midY)
    }

    /// Eine Fläche für alle Tage. Heute war einmal dunkler, das sah nach einer eigenen Säule aus.
    private func plan(_ g: StairGeometry) -> some View {
        let fill = LinearGradient(colors: [MR.stairFront, MR.stairFoot], startPoint: .top, endPoint: .bottom)
        return StairFront(stairs: g.stairs).fill(fill).opacity(0.6)
    }

    /// Kanten: heute eine feste Linie, was kommt, gestrichelt.
    private func edges(_ g: StairGeometry) -> some View {
        let all: [CGRect] = g.stairs
        let today: CGRect = all[0]
        return ZStack(alignment: .topLeading) {
            StairEdge(stairs: Array(all.dropFirst()), top: today.minY)
                .stroke(MR.ac, style: StrokeStyle(lineWidth: 1.5, lineJoin: .round, dash: [3, 3]))
            Path { p in
                p.move(to: CGPoint(x: today.minX, y: today.minY))
                p.addLine(to: CGPoint(x: today.maxX, y: today.minY))
            }
            .stroke(MR.ac, style: StrokeStyle(lineWidth: 2, lineCap: .round))
        }
    }

    /// „Heute 874,32 €“ neben der Kugel.
    private func start(_ g: StairGeometry) -> some View {
        label(today, .axisStrong, MR.ac, g.startFrame(stairTextWidth(today, typeSize)))
    }

    private var today: String { T("month.today") + " " + startText }

    /// „Fixkosten“ direkt an einem der Punkte.
    @ViewBuilder
    private func dueLabel(_ g: StairGeometry) -> some View {
        let text: String = T("calc.fixed")
        let start: CGRect = g.startFrame(stairTextWidth(today, typeSize))
        if let frame = g.markLabel(marks, width: stairTextWidth(text, typeSize), start: start) {
            label(text, .axis, MR.ink, frame)
        }
    }

    /// Je Tag mit Abbuchung der Punkt, der auch in „Demnächst“ steht, und ein feiner Strich hinab zu seinem Tag in der Achse.
    private func dues(_ g: StairGeometry) -> some View {
        let places: [CGPoint] = g.marks(marks)
        return ZStack(alignment: .topLeading) {
            ForEach(places, id: \.x) { place in
                let height: CGFloat = max(g.zero - place.y, 0)
                MR.ac.opacity(0.4).frame(width: 1, height: height).position(x: place.x, y: place.y + height / 2)
            }
            ForEach(places, id: \.x) { place in
                // Heller Rand, damit der Punkt auf der Kante nicht mit ihr verschmilzt.
                RampRing(isFilled: true).padding(2.25).background(MR.bg, in: Circle()).position(place)
            }
        }
    }
}

/// Vorderseiten aller Stufen als eine Fläche: ein gemeinsamer, leichter Verlauf.
struct StairFront: Shape {
    let stairs: [CGRect]

    func path(in rect: CGRect) -> Path {
        var p = Path()
        guard let first = stairs.first, let last = stairs.last else { return p }
        p.move(to: CGPoint(x: first.minX, y: first.maxY))
        for stair in stairs {
            p.addLine(to: CGPoint(x: stair.minX, y: stair.minY))
            p.addLine(to: CGPoint(x: stair.maxX, y: stair.minY))
        }
        p.addLine(to: CGPoint(x: last.maxX, y: last.maxY))
        p.closeSubpath()
        return p
    }
}

/// Achse unter der Treppe: die Tage von heute bis zum letzten, jeder oder in gleichen Abständen. Violett ist der Tag, dessen Betrag oben steht, dunkel
/// und kräftig ein beschrifteter Tag mit einer Abbuchung. Abbuchungen bekommen keine eigene Beschriftung, sonst wird die Achse ungleichmäßig.
struct StairAxis: View {
    struct Label: Identifiable, Equatable {
        /// Tag ab heute.
        let id: Int
        let text: String
        /// Mitte im Bild.
        let x: CGFloat
        var isStrong = false
        var isMarked = false
    }

    let ramp: MonthRamp
    let picked: Int?
    let zeroText: String
    /// Wie bei `StairRampView`.
    var marks: Set<Int> = []
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let line: CGFloat = MRType.axis.metrics(typeSize).line
        GeometryReader { geo in
            let g = StairGeometry(ramp: ramp, size: CGSize(width: geo.size.width, height: 100), endWidth: stairTextWidth(zeroText, typeSize))
            ForEach(Self.labels(g, picked: picked, marks: marks, width: { stairTextWidth($0, typeSize) })) { label in
                Text(verbatim: label.text)
                    .mr(label.isStrong || label.isMarked ? .axisStrong : .axis)
                    .foregroundStyle(label.isStrong ? MR.ac : label.isMarked ? MR.ink : MR.sub)
                    .lineLimit(1)
                    .fixedSize()
                    .position(x: label.x, y: line / 2)
            }
        }
        .frame(height: line)
        .accessibilityHidden(true)
    }

    /// Luft zwischen zwei Beschriftungen.
    static let gap: CGFloat = 6

    /// Beschriftete Tage von heute (0) bis `last`, mindestens `every` auseinander. Geht es genau auf, sind alle Abstände gleich, sonst
    /// unterscheiden sie sich um höchstens einen Tag.
    static func evenSteps(last: Int, every: Int) -> [Int] {
        guard last > 0 else { return [0] }
        let most: Int = max(1, last / max(every, 1))
        let fewest: Int = max(1, (most * 3 + 4) / 5)
        let parts: Int = (fewest...most).last { last % $0 == 0 } ?? most
        return (0...parts).map { (2 * $0 * last + parts) / (2 * parts) }
    }

    /// Wichtiges zuerst: der gewählte Tag, heute, der letzte, dann die übrigen in gleichen Abständen. Was zu nahe käme, entfällt.
    static func labels(_ g: StairGeometry, picked: Int?, marks: Set<Int> = [], width: (String) -> CGFloat) -> [Label] {
        let ramp: MonthRamp = g.ramp
        let last: Int = g.left - 1
        let names: [String] = (0...last).map { step in
            let index: Int = ramp.todayIndex + step
            return ramp.days.indices.contains(index) ? ramp.days[index].dayOnly : ""
        }
        let widest: CGFloat = names.map(width).max() ?? 0
        // Jeder, jeder zweite, jeder dritte … Tag.
        let every: Int = max(1, Int(((widest + gap) / max(g.slot, 1)).rounded(.up)))
        let strong: Int = StairGeometry.shown(picked, ramp).map { StairGeometry.step($0, ramp) } ?? 0
        var out: [Label] = []
        let steps: [Int] = [strong, 0, last] + evenSteps(last: last, every: every)
        for step in steps where !names[step].isEmpty {
            let x: CGFloat = g.dayX(step)
            let isFree: Bool = out.allSatisfy { abs($0.x - x) >= (width($0.text) + width(names[step])) / 2 + gap }
            if isFree { out.append(Label(id: step, text: names[step], x: x, isStrong: step == strong, isMarked: step > 0 && marks.contains(step))) }
        }
        return out
    }
}
