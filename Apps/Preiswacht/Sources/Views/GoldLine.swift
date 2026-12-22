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
    /// Unter dem tiefsten Wert nur Platz für den Punkt, damit das Datum dicht unter der Linie steht.
    static let bottomInset: CGFloat = 5
    /// So weit lässt sich die Goldlinie beim Ziehen unter das Bild schieben.
    static let below: CGFloat = 60

    init(steps: [Step], target: Double?, size: CGSize, now: Date = Date()) {
        self.steps = steps
        end = max(now, steps.last?.date ?? now)
        let all = steps.map(\.price) + (target.map { [$0] } ?? [])
        let top = all.max() ?? 1, bottom = all.min() ?? 0
        let span = max(top - bottom, top * 0.12, 1)
        high = target == nil ? top : max(top, bottom + span)
        low = target == nil ? bottom - span * 0.08 : bottom
        self.size = size
    }

    func x(_ date: Date) -> CGFloat {
        guard let first = steps.first?.date, end > first else { return 0 }
        return CGFloat(date.timeIntervalSince(first) / end.timeIntervalSince(first)) * size.width
    }

    func y(_ price: Double) -> CGFloat {
        guard high > low else { return size.height / 2 }
        return Self.inset + CGFloat((high - price) / (high - low)) * plotHeight
    }

    private var plotHeight: CGFloat { max(1, size.height - Self.inset - Self.bottomInset) }

    /// Tiefster Preis, der sich durch Ziehen erreichen lässt.
    var floor: Double { max(0, low - (high - low) * Double(Self.below / plotHeight)) }

    /// Preis an einer Höhe, auf die Schrittweite gerundet und im sichtbaren Bereich gehalten.
    func price(atY y: CGFloat) -> Double {
        let raw = high - Double((y - Self.inset) / plotHeight) * (high - low)
        let step = Self.step(raw)
        return max(step, (min(high, max(floor, raw)) / step).rounded() * step)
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
    var height: CGFloat = 200
    /// Früherer Wunschpreis als Strichlinie (nur Bildschirmfoto; sonst merkt ihn sich das Ziehen).
    var before: Double? = nil
    /// Beim ersten Öffnen einmal wippen, damit man sieht, dass sich die Linie bewegen lässt.
    var showsHint = false
    let onType: () -> Void

    /// Während des Ziehens bleibt der Maßstab stehen, sonst liefe die Linie dem Finger davon.
    @State private var frozen: StairGeometry?
    @State private var dragStart: CGFloat = 0
    @State private var wobble: CGFloat = 0
    @AppStorage(Prefs.goldHintKey) private var hintSeen = false
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var big: Bool { typeSize.isAccessibilitySize }
    private var grip: CGSize { big ? CGSize(width: 136, height: 56) : CGSize(width: typeSize > .large ? 118 : 104, height: 44) }
    /// Beim Ziehen wächst das Bild nach unten, danach passt sich der Maßstab an.
    private var extra: CGFloat { frozen == nil ? 0 : StairGeometry.below }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if big { gapLine }
            HStack(alignment: .top, spacing: 8) {
                if !big { axis.frame(width: 64, height: height + extra, alignment: .topLeading) }
                GeometryReader { geo in plot(CGSize(width: max(1, geo.size.width - grip.width - 6), height: height), full: geo.size.width) }
                    .frame(height: height + extra)
            }
            HStack(spacing: 8) {
                Text(steps.first?.date.formatted(.dateTime.day().month(.abbreviated).locale(AppLang.locale)) ?? "")
                Spacer(minLength: 0)
                Text(T("day.today"))
            }
            .font(Typo.label).foregroundStyle(Palette.muted)
            .lineLimit(1).minimumScaleFactor(0.7)
            .padding(.leading, big ? 0 : 72)
            .padding(.trailing, grip.width + 6)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            if !big { gapLine }
        }
        .task { await wobbleOnce() }
    }

    private var gapLine: some View {
        Text(gapText).font(Typo.text(17, .medium).monospacedDigit()).foregroundStyle(reached ? Palette.down : Palette.ink)
            .contentTransition(.numericText())
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Einmal 8 pt auf und ab.
    private func wobbleOnce() async {
        guard showsHint, !hintSeen, !reduceMotion, !ShotDemo.isOn else { return }
        try? await Task.sleep(for: .milliseconds(700))
        guard !Task.isCancelled else { return }
        hintSeen = true
        for step: CGFloat in [-8, 8, 0] {
            withAnimation(.easeInOut(duration: 0.22)) { wobble = step }
            try? await Task.sleep(for: .milliseconds(220))
        }
    }

    private var current: Double? { steps.last?.price }
    private var reached: Bool { PriceRules.gap(current: current, target: target) == 0 }
    private var gapText: String {
        guard let gap = PriceRules.gap(current: current, target: target) else { return T("target.none") }
        return gap == 0 ? T("status.reached") : T(big ? "status.left" : "target.left", gap.money(currency))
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
        let oldY: CGFloat? = frozen == nil ? before.map { g.y($0) } : dragStart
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
            if let oldY, abs(oldY - lineY) > 2 {
                Path { p in
                    p.move(to: CGPoint(x: 0, y: oldY))
                    p.addLine(to: CGPoint(x: size.width, y: oldY))
                }
                .stroke(Palette.dash, style: StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
            }
            Path { p in
                p.move(to: CGPoint(x: 0, y: lineY))
                p.addLine(to: CGPoint(x: full - grip.width, y: lineY))
            }
            .stroke(Palette.mark, lineWidth: 3)
            .offset(y: wobble)
            Path { p in p.addLines(corners) }
                .stroke(Palette.accent, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
            if let last = corners.last {
                Circle().fill(Palette.accent).frame(width: 9, height: 9).position(last)
            }
            handle(g, lineY: lineY, size: size)
                .position(x: full - grip.width / 2, y: lineY)
                .offset(y: wobble)
        }
        .animation(frozen == nil ? .snappy : nil, value: target)
    }

    private func handle(_ g: StairGeometry, lineY: CGFloat, size: CGSize) -> some View {
        HStack(spacing: 4) {
            Text(target.map { $0.money(currency) } ?? "–")
                .font(Typo.text(17, .medium).monospacedDigit())
                .lineLimit(1).minimumScaleFactor(0.6)
            Image(systemName: "chevron.up.chevron.down").font(.system(size: big ? 14 : 10, weight: .bold))
        }
            .foregroundStyle(Palette.onMark)
            // Griff im Bild: über 24 pt Schrift verdeckt er die Treppe.
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .padding(.horizontal, 10)
            .frame(width: grip.width, height: grip.height)
            .background(Palette.mark, in: Capsule())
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

/// Nach dem Kauf: dieselbe Treppe ohne Goldlinie. Bezahlter und heutiger Preis stehen direkt an ihrem Punkt.
struct BoughtStairs: View {
    let watch: Watch

    /// Oben Platz für das Wort am Kaufpunkt.
    private static let head: CGFloat = 26

    var body: some View {
        GeometryReader { geo in
            let steps = watch.sortedMarks.map { StairGeometry.Step(date: $0.date, price: $0.price) }
            let g = StairGeometry(steps: steps, target: nil, size: CGSize(width: geo.size.width - 6, height: geo.size.height - Self.head))
            let corners = g.corners
            ZStack(alignment: .topLeading) {
                Path { p in p.addLines(corners) }
                    .stroke(Palette.accent, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                if let day = watch.purchasedAt, let paid = watch.purchasePrice {
                    let x = min(max(7, g.x(max(day, steps.first?.date ?? day))), g.size.width)
                    let y = g.y(min(g.high, max(g.low, paid)))
                    Circle().fill(Palette.mark).frame(width: 13, height: 13).position(x: x, y: y)
                    label(T("bought.point") + " " + short(paid), at: x, y: y - 18, width: geo.size.width)
                }
                if let last = corners.last {
                    Circle().fill(Palette.accent).frame(width: 9, height: 9).position(last)
                    if let now = watch.current, watch.marks.count > 1 {
                        // Links neben der letzten Stufe ist die Fläche frei; bei früher Stufe steht der Preis über der Linie.
                        let edge = corners.count > 2 ? corners[corners.count - 2].x : last.x
                        if edge > 90 {
                            label(short(now), at: edge - 38, y: last.y - 6, width: geo.size.width)
                        } else {
                            label(short(now), at: last.x - 30, y: last.y - 16, width: geo.size.width)
                        }
                    }
                }
            }
            .offset(y: Self.head)
        }
        // Beschriftung im Bild: größer verdeckt sie die Linie.
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityHidden(true)
    }

    private func label(_ text: String, at x: CGFloat, y: CGFloat, width: CGFloat) -> some View {
        Text(text).font(Typo.text(14, .medium, .caption).monospacedDigit()).foregroundStyle(Palette.muted)
            .lineLimit(1).fixedSize()
            .frame(width: 130)
            .position(x: min(max(56, x), width - 56), y: y)
    }

    /// Runde Beträge ohne Nachkommastellen, sonst passt es nicht an den Punkt.
    private func short(_ value: Double) -> String {
        abs(value - value.rounded()) < 0.005
            ? value.formatted(.currency(code: watch.currency).precision(.fractionLength(0)).locale(AppLang.locale))
            : value.money(watch.currency)
    }
}
