import SwiftUI
import PhotoCore

/// Rechnet zwischen Datum/Preis und Punkten auf dem Schirm. Rein, damit die Wirkung des Ziehens prüfbar ist.
struct StairGeometry: Equatable {
    struct Step: Equatable {
        let date: Date
        /// Preis mit Versand, wie der Wunschpreis.
        let price: Double
    }

    let steps: [Step]
    let end: Date
    let low: Double
    let high: Double
    let size: CGSize
    static let inset: CGFloat = 14

    /// Unter dem tiefsten Wert bleibt Platz, damit sich die Goldlinie weiter nach unten ziehen lässt.
    init(steps: [Step], target: Double?, size: CGSize, now: Date = Date()) {
        self.steps = steps
        end = max(now, steps.last?.date ?? now)
        let all = steps.map(\.price) + (target.map { [$0] } ?? [])
        let top = all.max() ?? 1, bottom = all.min() ?? 0
        let span = max(top - bottom, top * 0.12, 1)
        high = target == nil ? top : max(top, bottom + span)
        low = target == nil ? bottom - span * 0.08 : max(0, bottom - span * 0.45)
        self.size = size
    }

    func x(_ date: Date) -> CGFloat {
        guard let first = steps.first?.date, end > first else { return 0 }
        return CGFloat(date.timeIntervalSince(first) / end.timeIntervalSince(first)) * size.width
    }

    func y(_ price: Double) -> CGFloat {
        guard high > low else { return size.height / 2 }
        return Self.inset + CGFloat((high - price) / (high - low)) * (size.height - 2 * Self.inset)
    }

    /// Preis an einer Höhe, auf die Schrittweite gerundet und im sichtbaren Bereich gehalten.
    func price(atY y: CGFloat) -> Double {
        let raw = high - Double((y - Self.inset) / max(1, size.height - 2 * Self.inset)) * (high - low)
        let step = Self.step(raw)
        return max(step, (min(high, max(low, raw)) / step).rounded() * step)
    }

    /// Ganze Euro; bei kleinen Preisen zehn Cent.
    static func step(_ price: Double) -> Double { price < 20 ? 0.1 : 1 }

    /// Eckpunkte der Treppe bis heute.
    var corners: [CGPoint] {
        guard let first = steps.first else { return [] }
        var out = [CGPoint(x: x(first.date), y: y(first.price))]
        for s in steps.dropFirst() {
            if let last = out.last { out.append(CGPoint(x: x(s.date), y: last.y)) }
            out.append(CGPoint(x: x(s.date), y: y(s.price)))
        }
        if let last = out.last { out.append(CGPoint(x: size.width, y: last.y)) }
        return out
    }
}

/// Markenzeichen „Goldlinie ziehen“: Die Preistreppe und die Linie des Wunschpreises. Am Griff hoch- und runterziehen ändert den
/// Wunschpreis, die Fläche dazwischen zeigt, was noch fehlt. Tippen auf den Griff öffnet die Zifferneingabe.
struct GoldLine: View {
    let steps: [StairGeometry.Step]
    @Binding var target: Double?
    let currency: String
    var height: CGFloat = 170
    let onType: () -> Void

    /// Während des Ziehens bleibt der Maßstab stehen, sonst liefe die Linie dem Finger davon.
    @State private var frozen: StairGeometry?
    @State private var dragStart: CGFloat = 0
    @Environment(\.dynamicTypeSize) private var typeSize

    private static let grip = CGSize(width: 88, height: 36)

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 8) {
                if !typeSize.isAccessibilitySize { axis.frame(width: 64, height: height, alignment: .topLeading) }
                GeometryReader { geo in plot(CGSize(width: max(1, geo.size.width - Self.grip.width - 6), height: height), full: geo.size.width) }
                    .frame(height: height)
            }
            HStack {
                Text(steps.first?.date.formatted(.dateTime.day().month(.abbreviated).locale(AppLang.locale)) ?? "")
                Spacer()
                Text(T("day.today"))
            }
            .font(Typo.label).foregroundStyle(Palette.muted)
            .padding(.leading, typeSize.isAccessibilitySize ? 0 : 72)
            .padding(.trailing, typeSize.isAccessibilitySize ? 0 : Self.grip.width + 6)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            Text(gapText).font(Typo.text(17, .medium)).foregroundStyle(reached ? Palette.down : Palette.ink)
                .contentTransition(.numericText())
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var current: Double? { steps.last?.price }
    private var reached: Bool { PriceRules.gap(current: current, target: target) == 0 }
    private var gapText: String {
        guard let gap = PriceRules.gap(current: current, target: target) else { return T("target.none") }
        return gap == 0 ? T("status.reached") : T("target.left", gap.money(currency))
    }

    private func geometry(_ size: CGSize) -> StairGeometry { frozen ?? StairGeometry(steps: steps, target: target ?? current, size: size) }

    /// Nur zwei Preise an der Achse: der höchste und der jetzige.
    private var axis: some View {
        let g = geometry(CGSize(width: 1, height: height))
        let top = steps.map(\.price).max() ?? 0, now = current ?? 0
        return ZStack(alignment: .topLeading) {
            label(top).offset(y: g.y(top) - 9)
            if abs(g.y(top) - g.y(now)) > 20 { label(now).offset(y: g.y(now) - 9) }
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityHidden(true)
    }

    private func label(_ price: Double) -> some View {
        Text(price.money(currency)).font(Typo.text(13, .regular, .caption).monospacedDigit()).foregroundStyle(Palette.muted)
            .lineLimit(1).minimumScaleFactor(0.6)
    }

    private func plot(_ size: CGSize, full: CGFloat) -> some View {
        let g = geometry(size)
        let corners = g.corners
        let lineY = g.y(target ?? current ?? 0)
        return ZStack(alignment: .topLeading) {
            // Fläche zwischen Treppe und Goldlinie.
            Path { p in
                guard let first = corners.first, let last = corners.last else { return }
                p.move(to: CGPoint(x: first.x, y: lineY))
                for c in corners { p.addLine(to: CGPoint(x: c.x, y: min(c.y, lineY))) }
                p.addLine(to: CGPoint(x: last.x, y: lineY))
                p.closeSubpath()
            }
            .fill(Palette.gapFill)
            Path { p in
                p.move(to: CGPoint(x: 0, y: lineY))
                p.addLine(to: CGPoint(x: full - Self.grip.width, y: lineY))
            }
            .stroke(Palette.mark, lineWidth: 3)
            Path { p in p.addLines(corners) }
                .stroke(Palette.accent, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
            if let last = corners.last {
                Circle().fill(Palette.accent).frame(width: 9, height: 9).position(last)
            }
            handle(g, lineY: lineY, size: size)
                .position(x: full - Self.grip.width / 2, y: lineY)
        }
        .animation(frozen == nil ? .snappy : nil, value: target)
    }

    private func handle(_ g: StairGeometry, lineY: CGFloat, size: CGSize) -> some View {
        Text(target.map { $0.money(currency) } ?? "–")
            .font(Typo.text(17, .medium).monospacedDigit()).foregroundStyle(Palette.onMark)
            .lineLimit(1).minimumScaleFactor(0.6)
            .dynamicTypeSize(...DynamicTypeSize.large)
            .padding(.horizontal, 6)
            .frame(width: Self.grip.width, height: Self.grip.height)
            .background(Palette.mark, in: Capsule())
            .frame(height: 44)
            .contentShape(Rectangle())
            .onTapGesture(perform: onType)
            .highPriorityGesture(DragGesture(minimumDistance: 3, coordinateSpace: .global)
                .onChanged { move in
                    if frozen == nil {
                        frozen = g
                        dragStart = lineY
                    }
                    let new = (frozen ?? g).price(atY: dragStart + move.translation.height)
                    if abs(new - (target ?? -1)) > 0.004 {
                        target = new
                        Haptics.tick()
                    }
                }
                .onEnded { _ in withAnimation(.snappy) { frozen = nil } })
            .accessibilityElement()
            .accessibilityLabel(T("detail.target"))
            .accessibilityValue(target.map { $0.money(currency) } ?? "")
            .accessibilityHint(T("target.edit.hint"))
            .accessibilityAdjustableAction { direction in
                guard let base = target ?? current else { return }
                let step = StairGeometry.step(base)
                target = max(step, base + (direction == .increment ? step : -step))
            }
            .accessibilityAction(.default, onType)
            .accessibilityIdentifier("targetHandle")
    }
}

/// Nach dem Kauf: dieselbe Treppe ohne Goldlinie, mit einem Punkt am Kauftag.
struct BoughtStairs: View {
    let watch: Watch

    var body: some View {
        GeometryReader { geo in
            let steps = watch.sortedMarks.map { StairGeometry.Step(date: $0.date, price: $0.price) }
            // Oben bleibt Platz für das Wort am Kaufpunkt.
            let g = StairGeometry(steps: steps, target: nil, size: CGSize(width: geo.size.width - 6, height: geo.size.height - 22))
            ZStack(alignment: .topLeading) {
                Path { p in p.addLines(g.corners) }
                    .stroke(Palette.accent, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                if let last = g.corners.last { Circle().fill(Palette.accent).frame(width: 9, height: 9).position(last) }
                if let day = watch.purchasedAt, let paid = watch.purchasePrice {
                    let x = min(max(0, g.x(max(day, steps.first?.date ?? day))), g.size.width)
                    Circle().fill(Palette.mark).frame(width: 13, height: 13).position(x: x, y: g.y(min(g.high, max(g.low, paid))))
                    Text(T("bought.point")).font(Typo.label).foregroundStyle(Palette.muted).fixedSize()
                        // Beschriftung im Bild: größer verdeckt sie die Linie.
                        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                        .position(x: min(max(34, x), geo.size.width - 40), y: g.y(min(g.high, max(g.low, paid))) - 16)
                }
            }
            .offset(y: 22)
        }
        .accessibilityHidden(true)
    }
}
