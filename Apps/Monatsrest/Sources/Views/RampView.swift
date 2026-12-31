import SwiftUI
import PhotoCore

/// Umrechnung Tage und Beträge → Punkte der Restlinie. Ohne Ansicht, damit sie prüfbar ist.
/// Eine Zeitachse für alles: Der Monat beginnt bei 24 und endet 24 vor dem rechten Rand, bündig mit dem Text.
struct RampGeometry {
    static let margin: CGFloat = 24
    /// Platz oben und unten für den Punkt.
    static let inset: CGFloat = 10

    let ramp: MonthRamp
    let size: CGSize

    private var values: [Double] { [ramp.start.double] + ramp.rest.map(\.double) }
    private var top: Double { max(values.max() ?? 1, 1) }
    private var bottom: Double { min(values.min() ?? 0, 0) }
    var isNegative: Bool { bottom < 0 }

    /// `days` Tage seit Monatsbeginn.
    func x(_ days: Double) -> CGFloat {
        Self.margin + (size.width - 2 * Self.margin) * CGFloat(days / Double(max(ramp.days.count, 1)))
    }

    func y(_ value: Double) -> CGFloat {
        let share = (top - value) / max(top - bottom, 1)
        return Self.inset + CGFloat(share) * (size.height - 2 * Self.inset)
    }

    private var isLastDay: Bool { ramp.todayIndex == ramp.days.count - 1 }
    /// Letzter Tag und nicht im Minus: Der Monat ist angekommen.
    var hasLanded: Bool { isLastDay && (ramp.rest.last ?? 0) >= 0 }

    /// Heute steht am Anfang seines Tages, mit dem Stand von jetzt: Davor liegt, was war, dahinter liegen alle Tage, durch die „pro Tag“ teilt.
    /// Am letzten Tag kommt nichts mehr: Dann steht der Punkt am Ende des Monats, am rechten Rand, auch im Minus.
    var now: CGPoint { CGPoint(x: x(Double(ramp.todayIndex + (isLastDay ? 1 : 0))), y: y(ramp.rest.last?.double ?? 0)) }

    /// Stand am Ende eines vergangenen Tages, gezeichnet in seiner Mitte; für heute der von jetzt, danach die offenen Punkte.
    func point(_ index: Int) -> CGPoint {
        let step = index - ramp.todayIndex
        if step >= 1, step <= ramp.stepsAhead { return ahead[step - 1] }
        return step >= 0 ? now : CGPoint(x: x(Double(max(index, 0)) + 0.5), y: y(ramp.rest[max(index, 0)].double))
    }

    /// Liegt der gewählte Punkt so nah an heute, dass er den Ring berühren würde?
    func touchesToday(_ index: Int) -> Bool {
        let p = point(index)
        return hypot(p.x - now.x, p.y - now.y) < RampDashes.dot + RampDashes.today / 2 + 2
    }

    /// Vom Bildrand über den Startwert und jeden vergangenen Tag bis genau in die Mitte des Heute-Punkts.
    var line: [CGPoint] {
        let first = y(ramp.start.double)
        guard ramp.todayIndex > 0 else { return [CGPoint(x: 0, y: first), now] }
        return [CGPoint(x: 0, y: first), CGPoint(x: x(0), y: first)] + (0..<ramp.todayIndex).map(point) + [now]
    }

    /// Je Tag, der noch bleibt (heute eingeschlossen), ein Schritt von genau „pro Tag“, bis auf null am Monatsende. Leer im Minus
    /// und am letzten Tag: Was dann noch da ist, bleibt übrig.
    var ahead: [CGPoint] {
        let left = ramp.stepsAhead
        guard left > 0, let today = ramp.rest.last?.double else { return [] }
        return (1...left).map { step in
            CGPoint(x: x(Double(ramp.todayIndex + step)), y: y(today * (1 - Double(step) / Double(left))))
        }
    }

    /// Klammer am letzten Tag vom Punkt bis null: Ihre Höhe ist der Rest. `nil`, wenn nichts übrig oder noch Zeit ist.
    var bracket: ClosedRange<CGFloat>? {
        guard hasLanded, y(0) - now.y >= 1 else { return nil }
        return now.y...y(0)
    }

    /// „0,00 €“ an der Nulllinie nur, solange ein Minus zu sehen ist und keine Klammer: Sie zeigt null schon, und beide Texte
    /// lägen übereinander.
    var showsZero: Bool { isNegative && bracket == nil }

    /// Oberkante eines Textes links neben der Klammer, `gap` davon entfernt: mittig zwischen Linie und null, nie auf der Linie.
    /// `nil`, wenn er dort keinen Platz hat.
    func bracketLabelTop(_ label: CGSize, gap: CGFloat) -> CGFloat? {
        guard let bracket, now.x - gap - label.width >= Self.margin else { return nil }
        let left = now.x - gap - label.width
        var lowest = bracket.lowerBound + RampDashes.dot
        for (a, b) in zip(line, line.dropFirst()) where b.x >= left {
            let share = b.x > a.x ? max(0, (left - a.x) / (b.x - a.x)) : 0
            lowest = max(lowest, a.y + (b.y - a.y) * share + 3, b.y + 3)
        }
        let free = bracket.upperBound - lowest
        return free >= label.height ? lowest + (free - label.height) / 2 : nil
    }

    /// Welcher Tag liegt unter dem Finger? Nie später als heute.
    func index(at x: CGFloat) -> Int {
        let share = (x - Self.margin) / max(size.width - 2 * Self.margin, 1)
        let raw = Int((share * CGFloat(ramp.days.count)).rounded(.down))
        return min(max(raw, 0), ramp.todayIndex)
    }

    /// Was liegt unter dem Finger? Bis heute der Tag, danach der nächste offene Punkt.
    func pick(at x: CGFloat) -> Int {
        guard x > now.x, ramp.stepsAhead > 0 else { return index(at: x) }
        let step = Int(((x - now.x) / (self.x(1) - self.x(0))).rounded())
        return ramp.todayIndex + min(step, ramp.stepsAhead)
    }
}

/// Striche zwischen dem Heute-Punkt und den offenen Punkten: in jedem Zwischenraum gleich verteilt, nie ein Stummel am Ring.
/// Wo weniger als 6 pt frei sind, bleibt es bei den Ringen.
enum RampDashes {
    static let dot: CGFloat = 7
    static let ring: CGFloat = 4.05
    /// Durchmesser des Rings für heute, solange ein anderer Tag gewählt ist.
    static let today: CGFloat = 11
    /// Länge samt runder Enden.
    static let dash: CGFloat = 3

    /// Zahl der Striche und die Lücke davor, dazwischen und danach.
    static func fit(free: CGFloat) -> (count: Int, gap: CGFloat) {
        guard free >= 6 else { return (0, free) }
        let count = max(1, Int((free - 3) / 6))
        return (count, (free - dash * CGFloat(count)) / CGFloat(count + 1))
    }

    static func path(_ points: [CGPoint]) -> Path {
        var p = Path()
        for (i, (a, b)) in zip(points, points.dropFirst()).enumerated() {
            let length = hypot(b.x - a.x, b.y - a.y)
            let start = i == 0 ? dot : ring
            let (count, gap) = fit(free: length - start - ring)
            guard count > 0 else { continue }
            let step = CGPoint(x: (b.x - a.x) / length, y: (b.y - a.y) / length)
            for k in 0..<count {
                // Der Strich ist 1 lang und 2 stark: Mit runden Enden werden daraus 3.
                let at = start + gap * CGFloat(k + 1) + dash * CGFloat(k) + 1
                p.move(to: CGPoint(x: a.x + step.x * at, y: a.y + step.y * at))
                p.addLine(to: CGPoint(x: a.x + step.x * (at + 1), y: a.y + step.y * (at + 1)))
            }
        }
        return p
    }
}

/// Offener Punkt je Tag, der noch bleibt, dazwischen Striche. Gefüllt ist ein Tag, an dem noch etwas abgebucht wird.
struct RampAhead: View {
    let from: CGPoint
    let points: [CGPoint]
    var filled: Set<Int> = []

    var body: some View {
        ZStack(alignment: .topLeading) {
            RampDashes.path([from] + points).stroke(MR.ac, style: StrokeStyle(lineWidth: 2, lineCap: .round))
            ForEach(points.indices, id: \.self) { i in
                RampRing(isFilled: filled.contains(i)).position(points[i])
            }
        }
    }
}

/// Punkt eines Tages, der noch kommt. Gefüllt steht er auch in „Demnächst“ vor dem Tag der Abbuchung.
struct RampRing: View {
    var isFilled = false

    var body: some View {
        Circle().fill(isFilled ? MR.ac : MR.bg).overlay(Circle().stroke(MR.ac, lineWidth: 1.5)).frame(width: 6.6, height: 6.6)
    }
}

/// Heute, solange ein anderer Tag gewählt ist: ein Ring, größer als die Tage, die noch kommen. Voll ist nur der gewählte.
struct RampTodayRing: View {
    var color = MR.ac

    var body: some View {
        Circle().fill(MR.bg).overlay(Circle().strokeBorder(color, lineWidth: 2)).frame(width: RampDashes.today, height: RampDashes.today)
    }
}

struct RampDot: View {
    var color = MR.ac
    var size: CGFloat = 14

    var body: some View {
        Circle().fill(color).frame(width: size, height: size).accessibilityHidden(true)
    }
}

struct RampLine: Shape {
    let points: [CGPoint]
    /// Gesetzt: Fläche bis zu dieser Höhe schließen.
    var floor: CGFloat?

    func path(in rect: CGRect) -> Path {
        var p = Path()
        guard let first = points.first, let last = points.last else { return p }
        p.addLines(points)
        if let floor {
            p.addLine(to: CGPoint(x: last.x, y: floor))
            p.addLine(to: CGPoint(x: first.x, y: floor))
            p.closeSubpath()
        }
        return p
    }
}

/// Ein Zug mit dem Finger. Ob er der Linie gilt, entscheidet seine erste Bewegung: Senkrecht rollt die Seite, dann ändert er nichts, auch
/// wenn schon ein Tag gewählt ist.
struct RampDrag: Equatable {
    let start: CGPoint
    let isSideways: Bool

    static func next(_ last: RampDrag?, start: CGPoint, translation: CGSize) -> RampDrag {
        if let last, last.start == start { return last }
        return RampDrag(start: start, isSideways: abs(translation.width) > abs(translation.height))
    }
}

/// Die Restlinie, das Zeichen von Quedo: Sie fällt vom Monatsanfang bis heute, danach ein offener Punkt je Tag, der noch bleibt.
/// Jeder Schritt ist genau das „pro Tag“ aus der großen Zeile. Mit dem Finger lässt sich jeder Tag ansehen, auch die kommenden.
/// Alles steht vom ersten Bild an ganz da, nichts hängt an einer Bewegung.
struct RampView: View {
    let ramp: MonthRamp
    @Binding var picked: Int?
    /// Offene Punkte, an deren Tag noch etwas abgebucht wird.
    var marks: Set<Int> = []
    /// Beschriftung der Nulllinie, nur im Minus zu sehen.
    let zeroText: String
    /// Für VoiceOver: „12. Dezember: 1.100,00 €“.
    let valueText: (Int) -> String
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var drag: RampDrag?

    var body: some View {
        GeometryReader { geo in
            let g = RampGeometry(ramp: ramp, size: geo.size)
            let index = picked ?? ramp.todayIndex
            let value = ramp.value(index) ?? 0
            ZStack(alignment: .topLeading) {
                RampDrawing(geometry: g, marks: marks)
                if index == ramp.todayIndex { landing(g) }
                if picked != nil {
                    MR.line.frame(width: 1, height: geo.size.height).position(x: g.point(index).x, y: geo.size.height / 2)
                }
                // Die gezogene Linie endet immer in einem Zeichen, auch wenn ein anderer Tag gewählt ist.
                if index != ramp.todayIndex {
                    RampTodayRing(color: (ramp.rest.last ?? 0) < 0 ? MR.over : MR.ac).position(g.now)
                    // Der Tag gleich daneben: ein heller Rand trennt ihn vom Ring.
                    if g.touchesToday(index) { RampDot(color: MR.bg, size: 18).position(g.point(index)) }
                }
                RampDot(color: value < 0 ? MR.over : MR.ac).position(g.point(index))
                if g.showsZero { zeroLabel(g) }
            }
            .contentShape(Rectangle())
            .gesture(SpatialTapGesture().onEnded { tap in
                let hit = g.pick(at: tap.location.x)
                pick(hit == index || hit == ramp.todayIndex ? nil : hit)
            })
            .simultaneousGesture(DragGesture(minimumDistance: 14)
                .onChanged { value in
                    let now = RampDrag.next(drag, start: value.startLocation, translation: value.translation)
                    if drag != now { drag = now }
                    if now.isSideways { pick(g.pick(at: value.location.x)) }
                }
                .onEnded { _ in
                    if drag?.isSideways == true { pick(nil) }
                    drag = nil
                })
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("ramp.label"))
        .accessibilityValue(valueText(picked ?? ramp.todayIndex))
        .accessibilityAdjustableAction { direction in
            let index = picked ?? ramp.todayIndex
            switch direction {
            case .increment: step(to: min(index + 1, ramp.todayIndex + ramp.stepsAhead))
            case .decrement: step(to: max(0, index - 1))
            @unknown default: break
            }
        }
    }

    /// „0,00 €“ rechtsbündig, 7 über der Nulllinie.
    private func zeroLabel(_ g: RampGeometry) -> some View {
        Text(zeroText).mr(.axis).foregroundStyle(MR.sub).lineLimit(1).fixedSize()
            .frame(width: g.size.width - RampGeometry.margin, height: max(0, g.y(0) - 3), alignment: .bottomTrailing)
    }

    /// Letzter Tag: Klammer vom Punkt bis null, daneben „bleibt übrig“.
    @ViewBuilder
    private func landing(_ g: RampGeometry) -> some View {
        if let bracket = g.bracket {
            RampBracket(x: g.now.x, top: bracket.lowerBound, bottom: bracket.upperBound)
                .stroke(MR.ac, style: StrokeStyle(lineWidth: 2, lineCap: .round))
            let text = T("ramp.left")
            let type = MRType.link.metrics(typeSize)
            let width = (text as NSString).size(withAttributes: [.font: MRType.link.face.ui(type.size)]).width.rounded(.up)
            if let top = g.bracketLabelTop(CGSize(width: width, height: type.line), gap: 12) {
                Text(verbatim: text).mr(.link).foregroundStyle(MR.ink).lineLimit(1).fixedSize()
                    .position(x: g.now.x - 12 - width / 2, y: top + type.line / 2)
            }
        }
    }

    private func step(to index: Int) { pick(index == ramp.todayIndex ? nil : index) }

    private func pick(_ index: Int?) {
        guard index != picked else { return }
        picked = index
        Haptics.tick()
    }
}

/// Senkrechte Linie mit einem kleinen Fuß auf der Nulllinie.
struct RampBracket: Shape {
    let x: CGFloat
    let top: CGFloat
    let bottom: CGFloat

    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: x, y: top))
        p.addLine(to: CGPoint(x: x, y: bottom))
        p.move(to: CGPoint(x: x - 5, y: bottom))
        p.addLine(to: CGPoint(x: x + 5, y: bottom))
        return p
    }
}

/// Fläche, Linie bis heute und die Tage, die noch kommen. Unter null rot.
struct RampDrawing: View {
    let geometry: RampGeometry
    var marks: Set<Int> = []

    var body: some View {
        let zero = geometry.y(0)
        let isNegative = geometry.isNegative
        ZStack(alignment: .topLeading) {
            part(MR.tint, above: true, zero)
            if isNegative { part(MR.overTint, above: false, zero) }
            (isNegative ? MR.line : MR.hair).frame(height: 1).offset(y: zero - 0.5)
            RampAhead(from: geometry.now, points: geometry.ahead, filled: marks)
            stroke(MR.ac, above: true, zero)
            if isNegative { stroke(MR.over, above: false, zero) }
        }
        .accessibilityHidden(true)
    }

    private func part(_ fill: Color, above: Bool, _ zero: CGFloat) -> some View {
        RampLine(points: geometry.line, floor: zero).fill(fill)
            .clipShape(RampHalf(zero: zero, above: above))
    }

    private func stroke(_ color: Color, above: Bool, _ zero: CGFloat) -> some View {
        RampLine(points: geometry.line)
            .stroke(color, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
            .clipShape(RampHalf(zero: geometry.isNegative ? zero : geometry.size.height + 9, above: above))
    }
}

/// Der Teil des Bildes über oder unter null.
private struct RampHalf: Shape {
    let zero: CGFloat
    let above: Bool

    func path(in rect: CGRect) -> Path {
        Path(above ? CGRect(x: 0, y: -9, width: rect.width, height: max(0, zero + 9))
             : CGRect(x: 0, y: zero, width: rect.width, height: max(0, rect.height - zero + 9)))
    }
}

/// Achse unter der Restlinie: erster Tag, „Heute“ genau unter seinem Punkt, letzter Tag. Was „Heute“ zu nahe käme, entfällt;
/// der letzte Tag wird vorher noch auf „31.“ gekürzt. Ist ein anderer Tag gewählt, steht er in Violett da und „Heute“ in Grau.
struct RampAxis: View {
    var first = ""
    let today: String
    let last: String
    var lastShort = ""
    /// Lage des Punkts im Bild.
    let point: (CGFloat) -> CGFloat
    /// „Heute“ in Grau neben einem gewählten Tag, und seine Lage.
    var aside = ""
    var asidePoint: (CGFloat) -> CGFloat = { _ in 0 }
    /// Der Tag liegt im Minus: Beschriftung rot wie sein Punkt.
    var isOver = false

    /// Unter der Restlinie eines Monats; `picked` ist der Tag unter dem Finger.
    init(ramp: MonthRamp, picked: Int?) {
        first = ramp.days.first?.dayShort ?? ""
        last = ramp.days.last?.dayShort ?? ""
        lastShort = ramp.days.last?.dayOnly ?? ""
        today = picked.flatMap { ramp.day($0)?.dayShort } ?? T("month.today")
        point = { width in RampGeometry(ramp: ramp, size: CGSize(width: width, height: 100)).point(picked ?? ramp.todayIndex).x }
        isOver = (ramp.value(picked ?? ramp.todayIndex) ?? 0) < 0
        if let picked, picked != ramp.todayIndex {
            aside = T("month.today")
            asidePoint = { width in RampGeometry(ramp: ramp, size: CGSize(width: width, height: 100)).now.x }
        }
    }

    init(first: String = "", today: String, last: String, lastShort: String = "", point: @escaping (CGFloat) -> CGFloat) {
        self.first = first
        self.today = today
        self.last = last
        self.lastShort = lastShort
        self.point = point
    }

    var body: some View {
        RampAxisLayout(point: point, asidePoint: asidePoint) {
            Text(verbatim: first).mr(.axis).foregroundStyle(MR.sub)
            Text(verbatim: today).mr(.axisStrong).foregroundStyle(isOver ? MR.over : MR.ac)
            Text(verbatim: last).mr(.axis).foregroundStyle(MR.sub)
            Text(verbatim: lastShort).mr(.axis).foregroundStyle(MR.sub)
            Text(verbatim: aside).mr(.axis).foregroundStyle(MR.sub)
        }
        .lineLimit(1)
        .accessibilityHidden(true)
    }
}

/// Setzt die Beschriftungen der Achse: erster Tag, „Heute“ oder der gewählte Tag, letzter Tag, letzter Tag gekürzt, „Heute“ neben dem
/// gewählten Tag.
struct RampAxisLayout: Layout {
    let point: (CGFloat) -> CGFloat
    var asidePoint: (CGFloat) -> CGFloat = { _ in 0 }
    static let margin: CGFloat = 24
    /// So nah dürfen sich zwei Beschriftungen kommen.
    static let gap: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        CGSize(width: proposal.width ?? 320, height: subviews.map { $0.sizeThatFits(.unspecified).height }.max() ?? 0)
    }

    /// Mitte von „Heute“: unter dem Punkt, aber nie über den Textrand hinaus.
    static func todayX(width: CGFloat, point: CGFloat, label: CGFloat) -> CGFloat {
        min(max(point, margin + label / 2), width - margin - label / 2)
    }

    /// Passen erster und letzter Tag neben „Heute“?
    static func shows(width: CGFloat, today x: CGFloat, label: CGFloat, first: CGFloat, last: CGFloat) -> (first: Bool, last: Bool) {
        guard label > 0 else { return (true, true) }
        return (x - label / 2 - margin - first >= gap, width - margin - last - x - label / 2 >= gap)
    }

    /// Mitte von „Heute“ neben dem gewählten Tag. Es rückt zur Seite, damit beide lesbar sind, aber nur so weit, dass es noch unter seinem
    /// Ring steht; `nil`, wenn das nicht reicht.
    static func asideX(width: CGFloat, point: CGFloat, label: CGFloat, picked: CGFloat, pickedLabel: CGFloat) -> CGFloat? {
        guard label > 0 else { return nil }
        let own = todayX(width: width, point: point, label: label)
        let other = todayX(width: width, point: picked, label: pickedLabel)
        let apart = (label + pickedLabel) / 2 + gap
        let x = point < picked ? min(own, other - apart) : max(own, other + apart)
        guard abs(x - point) <= label / 2, todayX(width: width, point: x, label: label) == x else { return nil }
        return x
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 5 else { return }
        let widths = subviews.map { $0.sizeThatFits(.unspecified).width }
        let x = Self.todayX(width: bounds.width, point: point(bounds.width), label: widths[1])
        let aside = Self.asideX(width: bounds.width, point: asidePoint(bounds.width), label: widths[4], picked: point(bounds.width), pickedLabel: widths[1])
        /// Neben beiden Namen muss Platz sein.
        func fits(_ first: CGFloat, _ last: CGFloat) -> (first: Bool, last: Bool) {
            let a = Self.shows(width: bounds.width, today: x, label: widths[1], first: first, last: last)
            guard let aside else { return a }
            let b = Self.shows(width: bounds.width, today: aside, label: widths[4], first: first, last: last)
            return (a.first && b.first, a.last && b.last)
        }
        let shows = fits(widths[0], widths[2])
        // Was entfällt, liegt weit außerhalb des Bildschirms.
        let away = CGPoint(x: bounds.minX - 4000, y: bounds.midY)
        let left = CGPoint(x: bounds.minX + Self.margin, y: bounds.midY)
        let right = CGPoint(x: bounds.maxX - Self.margin, y: bounds.midY)
        subviews[0].place(at: shows.first ? left : away, anchor: .leading, proposal: .unspecified)
        subviews[1].place(at: CGPoint(x: bounds.minX + x, y: bounds.midY), anchor: .center, proposal: .unspecified)
        subviews[2].place(at: shows.last ? right : away, anchor: .trailing, proposal: .unspecified)
        let short = !shows.last && fits(0, widths[3]).last
        subviews[3].place(at: short ? right : away, anchor: .trailing, proposal: .unspecified)
        subviews[4].place(at: aside.map { CGPoint(x: bounds.minX + $0, y: bounds.midY) } ?? away, anchor: .center, proposal: .unspecified)
    }
}

/// Beispiel-Restlinie für Begrüßung, Bezahlseite und Sperrbild: nur eine Zeichnung, ohne Zahlen.
struct RampSketch: View {
    /// Mit „Heute“ und „Monatsende“ darunter.
    var named = false

    private static let steps = [0.97, 0.95, 0.86, 0.84, 0.8, 0.79, 0.68, 0.66, 0.63, 0.61, 0.57, 0.56, 0.49, 0.47, 0.45, 0.43, 0.4]

    private static let ramp: MonthRamp = {
        let day = Date(timeIntervalSince1970: 0)
        return MonthRamp(days: (0..<30).map { day.addingTimeInterval(Double($0) * 86_400) }, start: 1000,
                         rest: steps.map { Decimal(Int($0 * 1000)) })
    }()

    var body: some View {
        VStack(spacing: 6) {
            GeometryReader { geo in
                let g = RampGeometry(ramp: Self.ramp, size: geo.size)
                ZStack(alignment: .topLeading) {
                    RampDrawing(geometry: g)
                    RampDot().position(g.now)
                }
            }
            if named {
                RampAxis(today: T("month.today"), last: T("ramp.end")) { width in
                    RampGeometry(ramp: Self.ramp, size: CGSize(width: width, height: 100)).now.x
                }
            }
        }
        .accessibilityHidden(true)
    }
}

/// Noch kein Geld im Monat: nur die Richtung, vom ersten bis zum letzten Tag.
struct RampPlan: View {
    var body: some View {
        GeometryReader { geo in
            let bottom = geo.size.height - RampGeometry.inset
            ZStack(alignment: .topLeading) {
                MR.hair.frame(height: 1).offset(y: bottom - 0.5)
                RampLine(points: [CGPoint(x: RampGeometry.margin, y: 12), CGPoint(x: geo.size.width - RampGeometry.margin, y: bottom)])
                    .stroke(MR.bar, style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [2, 6]))
            }
        }
        .accessibilityHidden(true)
    }
}
