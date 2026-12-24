import SwiftUI
import PhotoCore

/// Umrechnung Tage und Beträge → Punkte der Monatsrampe. Ohne Ansicht, damit sie prüfbar ist.
struct RampGeometry {
    /// Rechter Rand der gezeichneten Rampe: So hat „Heute“ auch am letzten Tag Platz unter dem Punkt.
    static let edge: CGFloat = 32
    /// Linker Rand: So ist der Heute-Punkt auch am ersten Tag ganz zu sehen.
    static let lead: CGFloat = 14

    let ramp: MonthRamp
    let size: CGSize
    /// Platz oben und unten, damit Linie und Punkt nicht anstoßen.
    var inset: CGFloat = 10
    /// Rechts bleibt Platz, damit der Punkt am letzten Tag ganz zu sehen ist.
    var trailing: CGFloat = 14
    var leading: CGFloat = 0

    var width: CGFloat { max(size.width - trailing, 1) }
    private var span: CGFloat { max(width - leading, 1) }

    private var values: [Double] { [ramp.start.double] + ramp.rest.map(\.double) }
    private var top: Double { max(values.max() ?? 1, 1) }
    private var bottom: Double { min(values.min() ?? 0, 0) }

    /// Ende des Tages `index`; −1 = Monatsanfang.
    func x(_ index: Int) -> CGFloat {
        leading + span * CGFloat(index + 1) / CGFloat(max(ramp.days.count, 1))
    }

    func y(_ value: Double) -> CGFloat {
        let share = (top - value) / max(top - bottom, 1)
        return inset + CGFloat(share) * (size.height - 2 * inset)
    }

    /// Der Heute-Punkt steht am Anfang des heutigen Tages: Davor liegt, was war, dahinter liegen alle Tage, durch die „pro Tag“ teilt, mit heute.
    var now: CGPoint { CGPoint(x: x(ramp.todayIndex - 1), y: y(ramp.rest.last?.double ?? 0)) }

    /// Vom Monatsanfang bis heute: ein Punkt je vergangenem Tag, dann hinunter auf den Stand von jetzt.
    var line: [CGPoint] {
        let first = y(ramp.start.double)
        let past = ramp.rest.dropLast().enumerated().map { CGPoint(x: x($0.offset), y: y($0.element.double)) }
        return [CGPoint(x: 0, y: first), CGPoint(x: leading, y: first)] + past + [now]
    }

    /// Stand am Ende eines vergangenen Tages, für heute der von jetzt.
    func point(_ index: Int) -> CGPoint {
        index >= ramp.todayIndex ? now : CGPoint(x: x(index), y: y(ramp.rest[max(index, 0)].double))
    }

    /// Je Tag, der noch bleibt (heute eingeschlossen), ein Schritt von genau „pro Tag“, bis auf null am Monatsende. Leer im Minus.
    var ahead: [CGPoint] {
        guard let today = ramp.rest.last?.double, today > 0 else { return [] }
        let left = ramp.days.count - ramp.todayIndex
        guard left > 0 else { return [] }
        return (1...left).map { step in
            CGPoint(x: x(ramp.todayIndex - 1 + step), y: y(today * (1 - Double(step) / Double(left))))
        }
    }

    /// Welcher Tag liegt unter dem Finger? Nie später als heute.
    func index(at x: CGFloat) -> Int {
        let raw = Int(((x - leading) / span * CGFloat(ramp.days.count)).rounded(.down))
        return min(max(raw, 0), ramp.todayIndex)
    }
}

private struct Polyline: Shape {
    let points: [CGPoint]
    /// Gesetzt: Fläche bis zu dieser Höhe schließen.
    var floor: CGFloat?

    func path(in rect: CGRect) -> Path {
        var p = Path()
        guard let first = points.first, let last = points.last else { return p }
        p.move(to: first)
        for q in points.dropFirst() { p.addLine(to: q) }
        if let floor {
            p.addLine(to: CGPoint(x: last.x, y: floor))
            p.addLine(to: CGPoint(x: first.x, y: floor))
            p.closeSubpath()
        }
        return p
    }
}

/// Die Monatsrampe, das Zeichen von Quedo: Die Fläche fällt vom Monatsanfang bis heute. Danach führt die gestrichelte Linie
/// mit einem Kreis je Tag, der noch bleibt, auf null: Jeder Schritt ist genau das „pro Tag“ aus der großen Zeile. Mit dem Finger lässt sich jeder vergangene Tag ansehen.
struct RampView: View {
    let ramp: MonthRamp
    @Binding var picked: Int?
    /// Für VoiceOver: „12. Dezember: 1.100,00 €“.
    let valueText: (Int) -> String
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drawn: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            let g = RampGeometry(ramp: ramp, size: geo.size, trailing: RampGeometry.edge, leading: RampGeometry.lead)
            let index = picked ?? ramp.todayIndex
            ZStack(alignment: .topLeading) {
                RampDrawing(geometry: g, drawn: drawn)
                if picked != nil {
                    Rectangle().fill(MR.line).frame(width: 1, height: geo.size.height)
                        .position(x: g.point(index).x, y: geo.size.height / 2)
                }
                RampDot().position(g.point(index))
                    .opacity(drawn > 0.95 || reduceMotion ? 1 : 0)
            }
            .contentShape(Rectangle())
            .gesture(SpatialTapGesture().onEnded { tap in
                let hit = g.index(at: tap.location.x)
                pick(hit == index || hit == ramp.todayIndex ? nil : hit)
            })
            .simultaneousGesture(DragGesture(minimumDistance: 14)
                .onChanged { drag in
                    guard abs(drag.translation.width) > abs(drag.translation.height) || picked != nil else { return }
                    pick(g.index(at: drag.location.x))
                }
                .onEnded { _ in pick(nil) })
        }
        .onAppear {
            if reduceMotion { drawn = 1 } else { withAnimation(.easeOut(duration: 0.8)) { drawn = 1 } }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("ramp.label"))
        .accessibilityValue(valueText(picked ?? ramp.todayIndex))
        .accessibilityAdjustableAction { direction in
            let index = picked ?? ramp.todayIndex
            switch direction {
            case .increment: pick(index + 1 >= ramp.todayIndex ? nil : index + 1)
            case .decrement: pick(max(0, index - 1))
            @unknown default: break
            }
        }
    }

    private func pick(_ index: Int?) {
        guard index != picked else { return }
        picked = index
        Haptics.tick()
    }
}

/// Fläche, Linie bis heute und die Tage, die noch kommen (eigene Ansicht, damit der Compiler den Ausdruck schnell prüft).
struct RampDrawing: View {
    let geometry: RampGeometry
    var drawn: CGFloat = 1

    var body: some View {
        let line = geometry.line
        let zero = geometry.y(0)
        ZStack(alignment: .topLeading) {
            Polyline(points: line, floor: zero).fill(MR.tint).opacity(Double(drawn))
            Polyline(points: [CGPoint(x: 0, y: zero), CGPoint(x: geometry.size.width, y: zero)]).stroke(MR.hair, lineWidth: 1)
            RampAhead(from: line.last, points: geometry.ahead).opacity(drawn > 0.95 ? 1 : 0)
            Polyline(points: line).trim(from: 0, to: drawn)
                .stroke(MR.ac, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
        }
        .accessibilityHidden(true)
    }
}

/// Gestrichelt vom Heute-Punkt bis null, je Tag ein offener Kreis.
struct RampAhead: View {
    let from: CGPoint?
    let points: [CGPoint]
    /// Letzte Punkte ohne Kreis (die Linie läuft dort aus dem Bild).
    var open = 0

    static let dash = StrokeStyle(lineWidth: 2, lineCap: .round, dash: [2, 6])

    var body: some View {
        if let from, !points.isEmpty {
            ZStack(alignment: .topLeading) {
                Polyline(points: [from] + points).stroke(MR.ac, style: Self.dash)
                ForEach(points.indices.dropLast(open), id: \.self) { i in
                    Circle().fill(MR.bg).overlay(Circle().strokeBorder(MR.ac, lineWidth: 1.5))
                        .frame(width: 8, height: 8)
                        .position(points[i])
                }
            }
        }
    }
}

struct RampDot: View {
    var color: Color?

    var body: some View {
        Circle().fill(color ?? MR.ac).frame(width: 14, height: 14)
            .overlay(Circle().strokeBorder(MR.bg, lineWidth: 2))
            .frame(width: 18, height: 18)
            .background(Circle().fill(MR.bg))
            .accessibilityHidden(true)
    }
}

/// Achse unter der Rampe: erster Tag, heute genau unter seinem Punkt, letzter Tag. Was näher als 48 pt an „Heute“ liegt, entfällt.
struct RampAxis: View {
    let ramp: MonthRamp
    let picked: Int?
    let isCurrent: Bool

    private var index: Int { picked ?? ramp.todayIndex }

    var body: some View {
        RampAxisLayout(days: max(ramp.days.count, 1), today: index >= ramp.todayIndex ? ramp.todayIndex - 1 : index, lead: RampGeometry.lead) {
            Text(verbatim: day(ramp.days.first)).mr(.axis).foregroundStyle(MR.sub)
            Text(marked).mr(.axisStrong).foregroundStyle(MR.ac)
            Text(verbatim: day(ramp.days.last)).mr(.axis).foregroundStyle(MR.sub)
        }
        .lineLimit(1)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityHidden(true)
    }

    private var marked: String {
        guard isCurrent || picked != nil, ramp.days.indices.contains(index) else { return "" }
        return picked == nil ? T("month.today") : ramp.days[index].dayMonth
    }

    private func day(_ date: Date?) -> String { date.map { "\($0.dayNumber)." } ?? "" }
}

/// Setzt die drei Beschriftungen der Achse: links erster Tag, mittig unter dem Punkt „Heute“, rechts bündig der letzte Tag.
struct RampAxisLayout: Layout {
    let days: Int
    /// Tag, an dessen Ende der Punkt steht; für „Heute“ also gestern (−1 am ersten Tag).
    let today: Int
    var margin: CGFloat = 24
    var edge: CGFloat = RampGeometry.edge
    var lead: CGFloat = 0

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        CGSize(width: proposal.width ?? 320, height: subviews.map { $0.sizeThatFits(.unspecified).height }.max() ?? 0)
    }

    /// Mitte von „Heute“: unter dem Punkt, nur am äußersten Rand so weit eingerückt, dass das Wort ganz zu sehen ist.
    func todayX(width: CGFloat, label: CGFloat) -> CGFloat {
        let point = lead + (width - edge - lead) * CGFloat(today + 1) / CGFloat(days)
        return min(max(point, label / 2 + 6), width - label / 2 - 6)
    }

    func showsFirst(todayX x: CGFloat) -> Bool { x - margin >= 48 }
    func showsLast(todayX x: CGFloat, width: CGFloat) -> Bool { width - edge - x >= 48 }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 3 else { return }
        let label = subviews[1].sizeThatFits(.unspecified).width
        let x = todayX(width: bounds.width, label: label)
        // Was entfällt, liegt weit außerhalb des Bildschirms.
        let away = CGPoint(x: bounds.minX - 4000, y: bounds.midY)
        let named = label > 0
        let first = CGPoint(x: bounds.minX + margin, y: bounds.midY)
        let last = CGPoint(x: bounds.maxX - margin, y: bounds.midY)
        subviews[0].place(at: !named || showsFirst(todayX: x) ? first : away, anchor: .leading, proposal: .unspecified)
        subviews[1].place(at: CGPoint(x: bounds.minX + x, y: bounds.midY), anchor: .center, proposal: .unspecified)
        subviews[2].place(at: !named || showsLast(todayX: x, width: bounds.width) ? last : away, anchor: .trailing, proposal: .unspecified)
    }
}

/// Beispiel-Rampe für Begrüßung, Bezahlseite und Sperrbild: nur eine Zeichnung, ohne Zahlen.
struct RampSketch: View {
    private static let steps = [1, 0.97, 0.95, 0.86, 0.84, 0.8, 0.79, 0.68, 0.66, 0.63, 0.61, 0.57, 0.56, 0.49, 0.47, 0.45, 0.43, 0.4]

    private static let ramp: MonthRamp = {
        let day = Date(timeIntervalSince1970: 0)
        return MonthRamp(days: (0..<30).map { day.addingTimeInterval(Double($0) * 86_400) }, start: 1000,
                         rest: steps.map { Decimal(Int($0 * 1000)) })
    }()

    var body: some View {
        GeometryReader { geo in
            let g = RampGeometry(ramp: Self.ramp, size: geo.size, trailing: RampGeometry.edge, leading: RampGeometry.lead)
            ZStack(alignment: .topLeading) {
                RampDrawing(geometry: g)
                RampDot().position(g.point(Self.ramp.todayIndex))
            }
        }
        .accessibilityHidden(true)
    }
}
