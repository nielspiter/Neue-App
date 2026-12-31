import SwiftUI
import PhotoCore

// Neue Gestaltung der Restlinie auf „Monat“ (`LookVariant.bold`): bis heute die Linie, danach eine Treppe. Jede Stufe ist ein Tag, der noch
// bleibt, und so hoch wie der Rest, mit dem er am Morgen beginnt. Im Minus gibt es keine Stufen, nur die Tage bis zum Monatsende und was
// bis null fehlt.

/// Umrechnung Tage und Beträge → Linie und Stufen. Ohne Ansicht, damit sie prüfbar ist.
struct StairGeometry {
    static let margin = RampGeometry.margin
    /// Durchmesser der Kugel.
    static let ball: CGFloat = 14
    /// So tief sitzt die Kugel in der Kante ihrer Stufe, damit sie aufliegt und nicht darüber schwebt.
    static let ballSink: CGFloat = 2
    /// So breit darf eine Stufe werden, wenn nur wenige Tage bleiben.
    static let widest: CGFloat = 30
    /// Vergangene Tage bekommen mindestens diesen Anteil der Breite.
    static let pastShare: CGFloat = 1 / 3
    /// Platz über der höchsten Stelle: Kugel und die Zeile daneben.
    static let roomAbove: CGFloat = 24
    /// Im Minus: „0,00 €“ über der Nulllinie, darunter „fehlen bis null“ und der Pfeil.
    static let roomForZero: CGFloat = 26
    static let roomForMissing: CGFloat = 58
    /// Von der Mitte von heute bis zum rechten Rand: Pfeil und „fehlen bis null“.
    static let missingWidth: CGFloat = 210
    /// War der Monat nur zwischendurch im Minus, steht „0,00 €“ unter der Nulllinie.
    static let roomBelowStairs: CGFloat = 28

    let ramp: MonthRamp
    let size: CGSize
    let zero: CGFloat
    /// Punkte je Währungseinheit.
    private let unit: CGFloat

    init(ramp: MonthRamp, size: CGSize) {
        self.ramp = ramp
        self.size = size
        let values: [Double] = [ramp.start.double] + ramp.rest.map(\.double)
        let up = CGFloat(max(values.max() ?? 0, 0))
        let down = CGFloat(max(-(values.min() ?? 0), 0))
        let isMinus: Bool = (ramp.rest.last ?? 0) < 0
        let above: CGFloat = isMinus ? RampGeometry.inset : Self.roomAbove
        let below: CGFloat = down > 0 ? RampGeometry.inset : 6
        let free: CGFloat = max(size.height - above - below, 1)
        var unit: CGFloat = free / max(up + down, 1)
        var zero: CGFloat = above + up * unit
        // Platz für die Beschriftung an der Nulllinie: Sie rückt, und Linie und Tiefe behalten denselben Maßstab.
        if isMinus && zero < Self.roomForZero {
            zero = Self.roomForZero
            unit = min(unit, (size.height - below - zero) / max(down, 1))
        }
        let room: CGFloat = isMinus ? Self.roomForMissing : down > 0 ? Self.roomBelowStairs : 6
        if zero > size.height - room {
            zero = size.height - room
            unit = min(unit, (zero - above) / max(up, 1))
        }
        self.unit = unit
        self.zero = zero
    }

    /// Lohnt sich die Treppe? Am letzten Tag und bei genau null bleibt die bisherige Ansicht.
    static func fits(_ ramp: MonthRamp) -> Bool {
        let isLastDay: Bool = ramp.todayIndex >= ramp.days.count - 1
        return !isLastDay && (ramp.rest.last ?? 0) != 0
    }

    /// Tage, die noch bleiben, heute eingeschlossen.
    var left: Int { max(1, ramp.days.count - ramp.todayIndex) }
    var isMinus: Bool { (ramp.rest.last ?? 0) < 0 }
    /// War der Monat irgendwann unter null?
    var isNegative: Bool { ramp.start < 0 || ramp.rest.contains { $0 < 0 } }

    func y(_ value: Double) -> CGFloat { zero - CGFloat(value) * unit }

    private var inner: CGFloat { size.width - 2 * Self.margin }

    /// Hier beginnt heute. Davor liegen die vergangenen Tage, mindestens auf einem Drittel der Breite; am Ersten gibt es keine.
    var todayX: CGFloat {
        guard ramp.todayIndex > 0 else { return Self.margin }
        let even: CGFloat = Self.margin + inner * CGFloat(ramp.todayIndex) / CGFloat(max(ramp.days.count, 1))
        var ahead: CGFloat = Self.widest * CGFloat(left)
        // Im Minus braucht der Satz neben dem Pfeil Platz, auch kurz vor Monatsende.
        if isMinus { ahead = max(ahead, Self.missingWidth / (1 - 0.5 / CGFloat(left))) }
        let wide: CGFloat = size.width - Self.margin - ahead
        return max(size.width * Self.pastShare, min(even, wide))
    }

    /// Breite eines Tages ab heute.
    var slot: CGFloat { (size.width - Self.margin - todayX) / CGFloat(left) }

    /// Breite eines vergangenen Tages.
    var pastSlot: CGFloat { (todayX - Self.margin) / CGFloat(max(ramp.todayIndex, 1)) }

    /// Vergangene Tage sind deutlich schmaler als die, die noch kommen: Dann steht bei „Heute“ ein Bruch in der Zeitachse.
    var hasBreak: Bool { ramp.todayIndex > 0 && pastSlot < slot * 0.8 }

    /// Mitte des Tages `step` ab heute (0 = heute).
    func dayX(_ step: Int) -> CGFloat { todayX + slot * (CGFloat(step) + 0.5) }

    /// Mitte eines vergangenen Tages.
    func pastX(_ index: Int) -> CGFloat {
        return Self.margin + pastSlot * (CGFloat(max(index, 0)) + 0.5)
    }

    /// Vorderseiten der Stufen von heute bis zum letzten Tag. Leer im Minus.
    var stairs: [CGRect] {
        guard ramp.stepsAhead > 0 else { return [] }
        let count: Int = ramp.stepsAhead
        return (0..<count).map { step in
            let value: Double = ramp.value(ramp.todayIndex + step)?.double ?? 0
            let top: CGFloat = y(value)
            return CGRect(x: todayX + slot * CGFloat(step), y: top, width: slot, height: max(zero - top, 0))
        }
    }

    /// Ende der Linie: im Minus die Mitte von heute, sonst die Vorderkante der ersten Stufe.
    private var lineEnd: CGPoint {
        CGPoint(x: isMinus ? dayX(0) : todayX, y: y(ramp.rest.last?.double ?? 0))
    }

    /// Vom Bildrand über den Startwert und jeden vergangenen Tag bis heute.
    var line: [CGPoint] {
        let first: CGFloat = y(ramp.start.double)
        var out: [CGPoint] = [CGPoint(x: 0, y: first)]
        if ramp.todayIndex > 0 {
            out.append(CGPoint(x: Self.margin, y: first))
            out += (0..<ramp.todayIndex).map { CGPoint(x: pastX($0), y: y(ramp.rest[$0].double)) }
        }
        out.append(lineEnd)
        return out
    }

    /// Mitte der Kugel: bis heute auf der Linie, danach auf der Stufe des Tages.
    func ballCenter(_ pick: Int) -> CGPoint {
        if pick < ramp.todayIndex { return CGPoint(x: pastX(pick), y: y(ramp.rest[max(pick, 0)].double)) }
        let list: [CGRect] = stairs
        guard !list.isEmpty else { return lineEnd }
        let step: Int = min(Self.step(pick, ramp), list.count - 1)
        return CGPoint(x: dayX(step), y: list[step].minY - Self.ball / 2 + Self.ballSink)
    }

    /// Welche Stelle liegt unter dem Finger? Dieselben Nummern wie bei der bisherigen Linie: bis heute der Tag, danach der offene Punkt am
    /// Ende des Tages, auf dessen Stufe der Finger liegt.
    func pick(at x: CGFloat) -> Int {
        if x >= todayX {
            guard ramp.stepsAhead > 0 else { return ramp.todayIndex }
            let step: Int = min(max(Int((x - todayX) / slot), 0), ramp.stepsAhead - 1)
            return Self.pick(step, ramp)
        }
        guard ramp.todayIndex > 0 else { return 0 }
        let index = Int(((x - Self.margin) / pastSlot).rounded(.down))
        return min(max(index, 0), ramp.todayIndex - 1)
    }

    // MARK: Stufe und Stelle

    /// Stufe zu einer Stelle nach heute; 0 = heute.
    static func step(_ pick: Int, _ ramp: MonthRamp) -> Int { max(0, pick - ramp.todayIndex - 1) }

    /// Stelle zu einer Stufe.
    static func pick(_ step: Int, _ ramp: MonthRamp) -> Int { step <= 0 ? ramp.todayIndex : ramp.todayIndex + step + 1 }

    /// Stelle, die gilt; `nil` = heute. Das Ende von heute hat keine eigene Stufe.
    static func shown(_ pick: Int?, _ ramp: MonthRamp) -> Int? {
        guard let pick, ramp.value(pick) != nil else { return nil }
        return pick == ramp.todayIndex || pick == ramp.todayIndex + 1 ? nil : pick
    }

    /// Betrag zu einer Stelle: bis heute wie bisher, danach die Höhe der Stufe, also der Rest am Morgen dieses Tages.
    static func value(_ pick: Int, _ ramp: MonthRamp) -> Decimal? {
        pick > ramp.todayIndex + 1 ? ramp.value(pick - 1) : ramp.value(min(pick, ramp.todayIndex))
    }

    /// Nächste Stelle für „lauter/leiser“ mit VoiceOver; das Ende von heute wird übersprungen.
    static func next(_ pick: Int, by change: Int, _ ramp: MonthRamp) -> Int {
        let last: Int = ramp.todayIndex + (ramp.stepsAhead > 0 ? ramp.stepsAhead : 0)
        var out: Int = pick + change
        if out == ramp.todayIndex + 1 { out += change }
        return min(max(out, 0), last)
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
    let isOver: Bool

    var body: some View {
        let colors: [Color] = isOver ? [MR.ballOverLight, MR.over] : [MR.ballLight, MR.btn]
        Circle()
            .fill(RadialGradient(colors: colors, center: UnitPoint(x: 0.35, y: 0.3), startRadius: 0, endRadius: StairGeometry.ball * 0.75))
            .frame(width: StairGeometry.ball, height: StairGeometry.ball)
            .overlay { Circle().strokeBorder(MR.bg.opacity(0.7), lineWidth: 0.5) }
            .accessibilityHidden(true)
    }
}

/// Linie, Treppe und Kugel. Antippen und Ziehen wie bei `RampView`.
struct StairRampView: View {
    let ramp: MonthRamp
    @Binding var picked: Int?
    /// Tage ab heute (0 = heute), an denen noch etwas abgebucht wird.
    var marks: Set<Int> = []
    let zeroText: String
    /// Für VoiceOver: „12. Dezember: 1.100,00 €“.
    let valueText: (Int) -> String
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var drag: RampDrag?

    private var current: Int { StairGeometry.shown(picked, ramp) ?? ramp.todayIndex }

    var body: some View {
        GeometryReader { geo in
            let g = StairGeometry(ramp: ramp, size: geo.size)
            let index: Int = current
            ZStack(alignment: .topLeading) {
                StairDrawing(geometry: g, marks: marks)
                if index == ramp.todayIndex {
                    if g.isMinus { shortfall(g) } else { hint(g) }
                } else {
                    MR.line.frame(width: 1, height: geo.size.height).position(x: g.ballCenter(index).x, y: geo.size.height / 2)
                    RampTodayRing(color: g.isMinus ? MR.over : MR.ac).position(g.ballCenter(ramp.todayIndex))
                }
                StairBall(isOver: (StairGeometry.value(index, ramp) ?? 0) < 0).position(g.ballCenter(index))
                if g.isNegative { zeroLabel(g) }
            }
            .contentShape(Rectangle())
            .gesture(SpatialTapGesture().onEnded { tap in
                let hit: Int = g.pick(at: tap.location.x)
                pick(hit == index ? ramp.todayIndex : hit)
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

    private func width(_ text: String, _ type: MRType) -> CGFloat {
        let font = type.face.ui(type.metrics(typeSize).size)
        return (text as NSString).size(withAttributes: [.font: font]).width.rounded(.up)
    }

    /// „jede Stufe ein Tag“ neben der Kugel, wo die Treppe schon tiefer liegt.
    @ViewBuilder
    private func hint(_ g: StairGeometry) -> some View {
        let text: String = T("ramp.step")
        let wide: CGFloat = width(text, .link)
        let line: CGFloat = MRType.link.metrics(typeSize).line
        let ball: CGPoint = g.ballCenter(ramp.todayIndex)
        let left: CGFloat = max(g.todayX + g.slot, ball.x + StairGeometry.ball / 2) + 8
        if left + wide <= g.size.width - StairGeometry.margin {
            Text(verbatim: text).mr(.link).foregroundStyle(MR.ac).lineLimit(1).fixedSize()
                .position(x: left + wide / 2, y: max(ball.y - 3, line / 2))
        }
    }

    /// Im Minus: ein Pfeil von heute bis null, daneben „fehlen bis null“. Der Betrag steht schon groß darüber.
    @ViewBuilder
    private func shortfall(_ g: StairGeometry) -> some View {
        let ball: CGPoint = g.ballCenter(ramp.todayIndex)
        let arrow: CGFloat = ball.x + StairGeometry.ball / 2 + 9
        if ball.y - g.zero >= 22 {
            StairArrow(x: arrow, top: g.zero + 7, bottom: ball.y)
                .stroke(MR.over, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
        }
        Text(T("ramp.missing")).mr(.link).foregroundStyle(MR.over)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(width: max(g.size.width - StairGeometry.margin - arrow - 12, 1), alignment: .leading)
            .offset(x: arrow + 12, y: g.zero + 9)
    }

    /// „0,00 €“ rechts an der Nulllinie: im Minus darüber, sonst darunter, denn darüber steht die Treppe.
    private func zeroLabel(_ g: StairGeometry) -> some View {
        let line: CGFloat = MRType.axis.metrics(typeSize).line
        return Text(zeroText).mr(.axis).foregroundStyle(MR.sub).lineLimit(1).fixedSize()
            .frame(width: g.size.width - StairGeometry.margin, alignment: .trailing)
            .offset(y: g.isMinus ? g.zero - line - 5 : g.zero + 6)
    }
}

/// Pfeil nach oben.
private struct StairArrow: Shape {
    let x: CGFloat
    let top: CGFloat
    let bottom: CGFloat

    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: x, y: bottom))
        p.addLine(to: CGPoint(x: x, y: top))
        p.move(to: CGPoint(x: x - 4.5, y: top + 4.5))
        p.addLine(to: CGPoint(x: x, y: top))
        p.addLine(to: CGPoint(x: x + 4.5, y: top + 4.5))
        return p
    }
}

/// Fläche und Linie bis heute, dahinter die Treppe, im Minus nur die Tage an der Nulllinie.
private struct StairDrawing: View {
    let geometry: StairGeometry
    let marks: Set<Int>

    var body: some View {
        let zero: CGFloat = geometry.zero
        let isNegative: Bool = geometry.isNegative
        ZStack(alignment: .topLeading) {
            if geometry.isMinus {
                MR.surf.frame(height: max(geometry.size.height - zero, 0)).offset(y: zero)
            }
            // Vergangenes ist blasser als das, was noch kommt.
            Group {
                past(MR.tint, above: true)
                if isNegative { past(MR.overTint, above: false) }
            }
            .opacity(0.6)
            steps
            (isNegative ? MR.line : MR.hair).frame(height: 1).offset(y: zero - 0.5)
            if geometry.isMinus { ticks }
            Group {
                curve(MR.ac, above: true)
                if isNegative { curve(MR.over, above: false) }
            }
            .opacity(0.55)
            if geometry.hasBreak { axisBreak }
            // Ein Punkt je Tag mit Abbuchung, an der Nulllinie genau über seinem Datum; derselbe steht in „Demnächst“.
            ForEach(marks.sorted(), id: \.self) { step in
                if step >= 0 && step < geometry.left {
                    RampRing(isFilled: true)
                        .background { Circle().fill(MR.bg).padding(-1.5) }
                        .position(x: geometry.dayX(step), y: zero)
                }
            }
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private var steps: some View {
        let stairs: [CGRect] = geometry.stairs
        if !stairs.isEmpty {
            StairFront(stairs: stairs)
                .fill(LinearGradient(colors: [MR.stairFront, MR.stairFoot], startPoint: .top, endPoint: .bottom))
            StairEdge(stairs: stairs).stroke(MR.ac, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
        }
    }

    /// Zwei kurze schräge Striche auf der Nulllinie kurz vor heute: Hier wechselt der Maßstab der Tage.
    private var axisBreak: some View {
        StairBreak()
            .stroke(MR.sub, style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
            .frame(width: 9, height: 11)
            .background { MR.bg.frame(width: 4, height: 3) }
            .position(x: geometry.todayX - 7, y: geometry.zero)
    }

    /// Kleine Striche zwischen den Tagen, die noch kommen.
    private var ticks: some View {
        ForEach(1...geometry.left, id: \.self) { step in
            MR.line.frame(width: 1, height: 5)
                .position(x: geometry.todayX + geometry.slot * CGFloat(step), y: geometry.zero + 3)
        }
    }

    private func past(_ fill: Color, above: Bool) -> some View {
        RampLine(points: geometry.line, floor: geometry.zero).fill(fill).clipShape(StairHalf(zero: geometry.zero, above: above))
    }

    private func curve(_ color: Color, above: Bool) -> some View {
        let cut: CGFloat = geometry.isNegative ? geometry.zero : geometry.size.height + 9
        return RampLine(points: geometry.line)
            .stroke(color, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
            .clipShape(StairHalf(zero: cut, above: above))
    }
}

/// „//“: Bruch in der Zeitachse.
private struct StairBreak: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let lean: CGFloat = rect.width * 0.4
        for left in [rect.minX, rect.maxX - lean] {
            p.move(to: CGPoint(x: left, y: rect.maxY))
            p.addLine(to: CGPoint(x: left + lean, y: rect.minY))
        }
        return p
    }
}

/// Vorderseiten aller Stufen als eine Fläche: ein gemeinsamer, leichter Verlauf.
private struct StairFront: Shape {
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

/// Der Teil des Bildes über oder unter null.
private struct StairHalf: Shape {
    let zero: CGFloat
    let above: Bool

    func path(in rect: CGRect) -> Path {
        let height: CGFloat = above ? max(0, zero + 9) : max(0, rect.height - zero + 9)
        return Path(CGRect(x: 0, y: above ? -9 : zero, width: rect.width, height: height))
    }
}

/// Achse unter der Treppe: die vergangenen Tage als „1.–23. Dez.“, „Heute“ genau unter der Kugel, danach jeder Tag, für den Platz ist,
/// und immer der letzte. Wäre „Heute“ zu breit für den Tag daneben, steht unter der Kugel „24.“ und „Heute“ links davor: So ist jede
/// Stufe gleichmäßig beschriftet.
struct StairAxis: View {
    struct Label: Identifiable, Equatable {
        enum Role: Equatable { case first, day, main, now, aside }
        let id: Int
        let text: String
        /// Mitte im Bild.
        let x: CGFloat
        let role: Role

        var isStrong: Bool { role == .main || role == .now }
    }

    let ramp: MonthRamp
    let picked: Int?
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let line: CGFloat = MRType.axis.metrics(typeSize).line
        GeometryReader { geo in
            let g = StairGeometry(ramp: ramp, size: CGSize(width: geo.size.width, height: 100))
            ForEach(Self.labels(g, picked: picked, width: { width($0) })) { label in
                Text(verbatim: label.text)
                    .mr(label.isStrong ? .axisStrong : .axis)
                    .foregroundStyle(label.isStrong ? (g.isMinus ? MR.over : MR.ac) : MR.sub)
                    .lineLimit(1)
                    .fixedSize()
                    .position(x: label.x, y: line / 2)
            }
        }
        .frame(height: line)
        .accessibilityHidden(true)
    }

    /// In der stärkeren der beiden Schriften gemessen, damit nichts zu knapp wird.
    private func width(_ text: String) -> CGFloat {
        let font = MRType.axisStrong.face.ui(MRType.axisStrong.metrics(typeSize).size)
        return (text as NSString).size(withAttributes: [.font: font]).width.rounded(.up)
    }

    /// Luft zwischen zwei Beschriftungen.
    static let gap: CGFloat = 6

    /// Welche Beschriftungen stehen wo? Wichtiges zuerst: der gewählte Tag, „Heute“, der letzte Tag, der erste, dann die übrigen in
    /// gleichen Abständen. Was einer wichtigeren zu nahe käme, entfällt.
    static func labels(_ g: StairGeometry, picked: Int?, width: (String) -> CGFloat) -> [Label] {
        let ramp: MonthRamp = g.ramp
        let right: CGFloat = g.size.width - StairGeometry.margin
        var out: [Label] = []

        @discardableResult
        func add(_ text: String, at x: CGFloat, _ role: Label.Role) -> Bool {
            guard !text.isEmpty else { return false }
            let half: CGFloat = width(text) / 2
            let middle: CGFloat = role == .day ? x : min(max(x, StairGeometry.margin + half), max(right - half, StairGeometry.margin + half))
            let isFree: Bool = out.allSatisfy { abs($0.x - middle) >= width($0.text) / 2 + half + gap }
            if isFree { out.append(Label(id: out.count, text: text, x: middle, role: role)) }
            return isFree
        }

        let last: Int = g.left - 1
        func dayName(_ step: Int) -> String {
            let index: Int = ramp.todayIndex + step
            return ramp.days.indices.contains(index) ? ramp.days[index].dayOnly : ""
        }
        // Jeder, jeder zweite, jeder dritte … Tag.
        let widest: CGFloat = last > 0 ? (1...last).map { width(dayName($0)) }.max() ?? 0 : 0
        let every: Int = max(1, Int(((widest + gap) / max(g.slot, 1)).rounded(.up)))
        let first: String = ramp.days.first?.dayShort ?? ""
        let today: String = T("month.today")
        let number: String = dayName(0)
        // „Heute“ links vor der Zahl, wenn es dem nächsten Tag seine Beschriftung nähme und links neben dem Monatsanfang Platz ist.
        let isTight: Bool = every == 1 && last > 0 && (width(today) + width(dayName(1))) / 2 + gap > g.slot
        let beside: CGFloat = g.dayX(0) - width(number) / 2 - gap - 0.5 - width(today) / 2
        let hasRoom: Bool = ramp.todayIndex > 0 && beside - width(today) / 2 >= StairGeometry.margin + width(first) + gap
        if let pick = StairGeometry.shown(picked, ramp), let day = ramp.day(pick) {
            add(day.dayShort, at: g.ballCenter(pick).x, .main)
            add(today, at: g.dayX(0), .aside)
        } else if isTight && hasRoom {
            add(number, at: g.dayX(0), .main)
            add(today, at: beside, .now)
        } else {
            add(today, at: g.dayX(0), .main)
        }
        if last > 0 { add(dayName(last), at: g.dayX(last), .day) }
        if ramp.todayIndex > 0 {
            // Alle vergangenen Tage zusammen; ist dafür kein Platz, nur der erste.
            let past: String = ramp.todayIndex > 1 ? MRDay.range(ramp.days[0], ramp.days[ramp.todayIndex - 1]) : first
            if !add(past, at: StairGeometry.margin + width(past) / 2, .first) {
                add(first, at: StairGeometry.margin + width(first) / 2, .first)
            }
        }
        guard last > 1 else { return out }
        // Vom letzten zurückgezählt.
        for step in stride(from: last - every, through: 1, by: -every) { add(dayName(step), at: g.dayX(step), .day) }
        return out
    }
}
