import SwiftUI
import PhotoCore

/// Umrechnung Tage und Beträge → Punkte der Monatsrampe. Ohne Ansicht, damit sie prüfbar ist.
struct RampGeometry {
    let ramp: MonthRamp
    let size: CGSize
    /// Platz oben und unten, damit Linie und Punkt nicht anstoßen.
    var inset: CGFloat = 10
    /// Rechts bleibt Platz, damit der Punkt am letzten Tag ganz zu sehen ist.
    var trailing: CGFloat = 14

    var width: CGFloat { max(size.width - trailing, 1) }

    private var values: [Double] { [ramp.start.double] + ramp.rest.map(\.double) }
    private var top: Double { max(values.max() ?? 1, 1) }
    private var bottom: Double { min(values.min() ?? 0, 0) }

    func x(_ index: Int) -> CGFloat {
        width * CGFloat(index + 1) / CGFloat(max(ramp.days.count, 1))
    }

    func y(_ value: Double) -> CGFloat {
        let share = (top - value) / max(top - bottom, 1)
        return inset + CGFloat(share) * (size.height - 2 * inset)
    }

    /// Vom Monatsanfang bis heute: ein Punkt je Tag.
    var line: [CGPoint] {
        [CGPoint(x: 0, y: y(ramp.start.double))] + ramp.rest.enumerated().map { CGPoint(x: x($0.offset), y: y($0.element.double)) }
    }

    func point(_ index: Int) -> CGPoint {
        CGPoint(x: x(index), y: y(ramp.rest.indices.contains(index) ? ramp.rest[index].double : 0))
    }

    /// Welcher Tag liegt unter dem Finger? Nie später als heute.
    func index(at x: CGFloat) -> Int {
        let raw = Int((x / width * CGFloat(ramp.days.count)).rounded(.down))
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

/// Die Monatsrampe, das Zeichen von Quedo: Die Fläche fällt vom Monatsanfang bis heute, die feine Linie zeigt gleichmäßigen
/// Verbrauch bis zum letzten Tag. Mit dem Finger lässt sich jeder vergangene Tag ansehen.
struct RampView: View {
    let ramp: MonthRamp
    @Binding var picked: Int?
    /// Für VoiceOver: „12. Dezember: 1.100,00 €“.
    let valueText: (Int) -> String
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drawn: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            let g = RampGeometry(ramp: ramp, size: geo.size)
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

/// Fläche, gleichmäßiger Verbrauch und Linie (eigene Ansicht, damit der Compiler den Ausdruck schnell prüft).
struct RampDrawing: View {
    let geometry: RampGeometry
    var drawn: CGFloat = 1

    var body: some View {
        let line = geometry.line
        let zero = geometry.y(0)
        let plan = [CGPoint(x: 0, y: geometry.y(max(0, geometry.ramp.start.double))), CGPoint(x: geometry.width, y: zero)]
        ZStack(alignment: .topLeading) {
            Polyline(points: line, floor: zero).fill(MR.tint).opacity(Double(drawn))
            Polyline(points: [CGPoint(x: 0, y: zero), CGPoint(x: geometry.size.width, y: zero)]).stroke(MR.hair, lineWidth: 1)
            Polyline(points: plan).stroke(MR.bar, lineWidth: 1.5)
            Polyline(points: line).trim(from: 0, to: drawn)
                .stroke(MR.ac, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
        }
        .accessibilityHidden(true)
    }
}

struct RampDot: View {
    var body: some View {
        Circle().fill(MR.ac).frame(width: 14, height: 14)
            .overlay(Circle().strokeBorder(MR.bg, lineWidth: 2))
            .frame(width: 18, height: 18)
            .background(Circle().fill(MR.bg))
            .accessibilityHidden(true)
    }
}

/// Achse unter der Rampe: erster Tag, heute, letzter Tag. Was zu nah an „Heute“ liegt, entfällt.
struct RampAxis: View {
    let ramp: MonthRamp
    let picked: Int?
    let isCurrent: Bool
    @ScaledMetric(relativeTo: .caption2) private var height: CGFloat = 18

    var body: some View {
        GeometryReader { geo in
            let count = max(ramp.days.count, 1)
            let index = picked ?? ramp.todayIndex
            let share = CGFloat(index + 1) / CGFloat(count)
            let x = min(max(geo.size.width * share, 52), geo.size.width - 52)
            ZStack {
                if share > 0.3 { mark(ramp.days.first, x: 24 + 10, width: geo.size.width) }
                if share < 0.72 { mark(ramp.days.last, x: geo.size.width - 24 - 10, width: geo.size.width) }
                if isCurrent || picked != nil, ramp.days.indices.contains(index) {
                    Text(picked == nil ? T("month.today") : ramp.days[index].dayMonth)
                        .mr(.captionStrong).foregroundStyle(MR.ac).fixedSize()
                        .position(x: x, y: height / 2)
                }
            }
        }
        .frame(height: height)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private func mark(_ day: Date?, x: CGFloat, width: CGFloat) -> some View {
        if let day {
            Text(verbatim: "\(day.dayNumber).").mr(.caption).foregroundStyle(MR.sub).fixedSize()
                .position(x: x, y: height / 2)
        }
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
            let g = RampGeometry(ramp: Self.ramp, size: geo.size)
            ZStack(alignment: .topLeading) {
                RampDrawing(geometry: g)
                RampDot().position(g.point(Self.ramp.todayIndex))
            }
        }
        .accessibilityHidden(true)
    }
}
