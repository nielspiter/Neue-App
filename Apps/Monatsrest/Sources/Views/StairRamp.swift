import SwiftUI
import PhotoCore

// Neue Gestaltung von „Monat“ (`LookVariant.bold`): nur die Tage, die noch bleiben, als Treppe. Jede Stufe ist ein Tag, gleich breit und so
// hoch wie der Rest, mit dem er am Morgen beginnt. Links steht, was heute da ist, rechts null. Feste Abbuchungen stehen mit Namen auf ihrer
// Stufe. Der bisherige Verlauf des Monats steht unter „So gerechnet“ (`RampView`); im Minus gibt es keine Stufen, dann bleibt dieselbe Linie.

/// Umrechnung Tage und Beträge → Stufen. Ohne Ansicht, damit sie prüfbar ist.
struct StairGeometry {
    static let margin = RampGeometry.margin
    /// Durchmesser der Kugel.
    static let ball: CGFloat = 14
    /// So tief sitzt die Kugel in der Kante ihrer Stufe, damit sie aufliegt und nicht darüber schwebt.
    static let ballSink: CGFloat = 2
    /// Abstand zwischen der letzten Stufe und dem Endbetrag.
    static let endGap: CGFloat = 6
    /// Breiter wird der Name einer Abbuchung nicht; längere enden mit „…“.
    static let widestName: CGFloat = 150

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

    /// Wo stehen die Namen der Abbuchungen? Jeder auf seiner Stufe; liegt dort schon einer, rückt er darüber, und ein Strich führt hinab.
    /// Was keinen Platz hat, fehlt hier und steht nur in „Demnächst“.
    func nameFrames(_ widths: [Int: CGFloat], start: CGRect) -> [Int: CGRect] {
        let list: [CGRect] = stairs
        // Knapper als die Zeile, damit zwei Namen auf niedrigen Stufen übereinander passen; die Buchstaben sind kleiner.
        let height: CGFloat = line - 3
        var out: [Int: CGRect] = [:]
        for step in widths.keys.sorted(by: >) where step > 0 && step < left {
            let pole: CGFloat = dayX(step)
            let width: CGFloat = min(widths[step] ?? 0, Self.widestName)
            let x: CGFloat = min(pole, size.width - Self.margin - width)
            guard width > 0, x >= Self.margin else { continue }
            let under: Int = min(max(Int((x - Self.margin) / slot), 0), left - 1)
            var frame = CGRect(x: x, y: list[under].minY - 2 - height, width: width, height: height)
            // Von unten nach oben an allem vorbei, was schon steht.
            let taken: [CGRect] = (Array(out.values) + [endFrame]).sorted { $0.minY > $1.minY }
            for other in taken where frame.insetBy(dx: -4, dy: 0).intersects(other) { frame.origin.y = other.minY - height - 0.5 }
            let isCrossed: Bool = out.values.contains { $0.minX - 2 < pole && pole < $0.maxX + 2 }
            let hitsStart: Bool = frame.insetBy(dx: -4, dy: 0).intersects(start)
            if frame.minY >= 0 && !isCrossed && !hitsStart { out[step] = frame }
        }
        return out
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

    func path(in rect: CGRect) -> Path {
        var p = Path()
        guard let first = stairs.first, let last = stairs.last else { return p }
        p.move(to: CGPoint(x: first.minX, y: first.minY))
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

/// Treppe, Kugel und Beschriftung. Antippen und Ziehen wie bei `RampView`.
struct StairRampView: View {
    let ramp: MonthRamp
    @Binding var picked: Int?
    /// Was an den Tagen ab heute (0 = heute) noch abgebucht wird.
    var names: [Int: String] = [:]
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
                StairFront(stairs: g.stairs)
                    .fill(LinearGradient(colors: [MR.stairFront, MR.stairFoot], startPoint: .top, endPoint: .bottom))
                MR.hair.frame(height: 1).offset(y: g.zero - 0.5)
                StairEdge(stairs: g.stairs).stroke(MR.ac, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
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

    /// „Heute 874,32 €“ neben der Kugel und die Namen der Abbuchungen auf ihren Stufen.
    private func start(_ g: StairGeometry) -> some View {
        let text: String = T("month.today") + " " + startText
        let frame: CGRect = g.startFrame(stairTextWidth(text, typeSize))
        let widths: [Int: CGFloat] = names.mapValues { stairTextWidth($0, typeSize) }
        let frames: [Int: CGRect] = g.nameFrames(widths, start: frame)
        let stairs: [CGRect] = g.stairs
        return ZStack(alignment: .topLeading) {
            label(text, .axisStrong, MR.ac, frame)
            ForEach(frames.keys.sorted(), id: \.self) { step in
                if let place = frames[step] {
                    let height: CGFloat = max(stairs[step].minY - place.maxY, 0)
                    MR.ac.frame(width: 1, height: height).position(x: g.dayX(step), y: place.maxY + height / 2)
                    label(names[step] ?? "", .axis, MR.ink, place)
                }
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

/// Achse unter der Treppe: die Tage von heute bis zum letzten, jeder oder in gleichen Abständen. Stark ist der Tag, dessen Betrag oben steht.
struct StairAxis: View {
    struct Label: Identifiable, Equatable {
        /// Tag ab heute.
        let id: Int
        let text: String
        /// Mitte im Bild.
        let x: CGFloat
        var isStrong = false
    }

    let ramp: MonthRamp
    let picked: Int?
    let zeroText: String
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let line: CGFloat = MRType.axis.metrics(typeSize).line
        GeometryReader { geo in
            let g = StairGeometry(ramp: ramp, size: CGSize(width: geo.size.width, height: 100), endWidth: stairTextWidth(zeroText, typeSize))
            ForEach(Self.labels(g, picked: picked, width: { stairTextWidth($0, typeSize) })) { label in
                Text(verbatim: label.text)
                    .mr(label.isStrong ? .axisStrong : .axis)
                    .foregroundStyle(label.isStrong ? MR.ac : MR.sub)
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

    /// Wichtiges zuerst: der gewählte Tag, heute, der letzte, dann die übrigen vom letzten zurückgezählt. Was zu nahe käme, entfällt.
    static func labels(_ g: StairGeometry, picked: Int?, width: (String) -> CGFloat) -> [Label] {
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
        let steps: [Int] = [strong, 0, last] + Array(stride(from: last - every, through: every, by: -every))
        for step in steps where !names[step].isEmpty {
            let x: CGFloat = g.dayX(step)
            let isFree: Bool = out.allSatisfy { abs($0.x - x) >= (width($0.text) + width(names[step])) / 2 + gap }
            if isFree { out.append(Label(id: step, text: names[step], x: x, isStrong: step == strong)) }
        }
        return out
    }
}
