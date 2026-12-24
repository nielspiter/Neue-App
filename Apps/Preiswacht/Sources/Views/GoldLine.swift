import SwiftUI
import UIKit
import PhotoCore

/// Rechnet zwischen Datum/Preis und Punkten auf dem Schirm. Rein, damit die Wirkung des Ziehens prüfbar ist.
struct StairGeometry: Equatable {
    struct Step: Equatable {
        let date: Date
        /// Preis mit Versand, wie der Wunschpreis.
        let price: Double
    }

    let steps: [Step]
    let now: Date
    let target: Double?
    let low: Double
    let high: Double
    let size: CGSize
    /// Höhe des höchsten Preises.
    let inset: CGFloat
    /// Unter dem tiefsten Wert nur Platz für den Punkt.
    static let bottomInset: CGFloat = 5
    /// So weit lässt sich die Goldlinie beim Ziehen unter das Bild schieben.
    static let below: CGFloat = 160

    init(steps: [Step], target: Double?, size: CGSize, inset: CGFloat = 26, now: Date = Date()) {
        self.steps = steps
        self.now = now
        self.target = target
        let all = steps.map(\.price) + (target.map { [$0] } ?? [])
        let top = all.max() ?? 1, bottom = all.min() ?? 0
        // Fast am Ziel: Ein Cent darf nicht die ganze Höhe füllen, sonst ließe sich die Linie kaum bewegen.
        let span = max(top - bottom, top * 0.02, 1)
        low = bottom
        high = bottom + span
        self.size = size
        self.inset = inset
    }

    func x(_ date: Date) -> CGFloat { StairLine.share(date, of: steps, now: now) * size.width }

    func y(_ price: Double) -> CGFloat { inset + CGFloat((high - price) / (high - low)) * plotHeight }

    /// Höhe einer Stufe: Solange etwas fehlt, bleibt Weiß zwischen Punkt und Linie.
    func stairY(_ price: Double) -> CGFloat {
        guard let target, price > target + 0.004 else { return y(price) }
        return max(1, min(y(price), y(target) - StairLine.clearance))
    }

    private var plotHeight: CGFloat { max(1, size.height - inset - Self.bottomInset) }

    /// Tiefster Preis, der sich durch Ziehen erreichen lässt.
    var floor: Double { max(0, low - (high - low) * Double(Self.below / plotHeight)) }

    /// Preis an einer Höhe, auf die Schrittweite gerundet und im sichtbaren Bereich gehalten.
    func price(atY y: CGFloat) -> Double {
        let raw = high - Double((y - inset) / plotHeight) * (high - low)
        let step = Self.step(raw)
        return max(step, (min(high, max(floor, raw)) / step).rounded() * step)
    }

    /// Ganze Euro; bei kleinen Preisen zehn Cent.
    static func step(_ price: Double) -> Double { price < 20 ? 0.1 : 1 }

    /// Eckpunkte der Treppe bis heute.
    var corners: [CGPoint] {
        guard let first = steps.first else { return [] }
        var level = stairY(first.price)
        var out = [CGPoint(x: 0, y: level)]
        for s in steps.dropFirst() {
            out.append(CGPoint(x: x(s.date), y: level))
            level = stairY(s.price)
            out.append(CGPoint(x: x(s.date), y: level))
        }
        out.append(CGPoint(x: size.width, y: level))
        return out
    }
}

/// Markenzeichen „Goldlinie ziehen“: Die Preistreppe und die Linie des Wunschpreises. Am Griff hoch- und runterziehen ändert den
/// Wunschpreis, der Satz über dem Bild zählt mit. Tippen auf den Griff öffnet die Zifferneingabe.
struct GoldLine: View {
    let steps: [StairGeometry.Step]
    @Binding var target: Double?
    let currency: String
    let now: Date
    /// Höhe der Linie, wenn der Wunschpreis der tiefste Wert ist.
    var lineAt: CGFloat = 136
    /// Früherer Wunschpreis als Strichlinie (nur Bildschirmfoto; sonst merkt ihn sich das Ziehen).
    var before: Double? = nil
    /// Beim ersten Öffnen einmal wippen, damit man sieht, dass sich die Linie bewegen lässt.
    var showsHint = false
    /// Im Formular: nur der heutige Preis, ohne Achse und Datum.
    var compact = false
    let onType: () -> Void

    /// Während des Ziehens bleibt der Maßstab stehen, sonst liefe die Linie dem Finger davon.
    @State private var frozen: StairGeometry?
    @State private var dragStart: CGFloat = 0
    @State private var wobble: CGFloat = 0
    @AppStorage(Prefs.goldHintKey) private var hintSeen = false
    @AppStorage(Prefs.goldDraggedKey) private var everDragged = false
    @ScaledMetric(relativeTo: .body) private var bodyUnit: CGFloat = 1
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var big: Bool { typeSize.isAccessibilitySize }
    /// Bei sehr großer Schrift braucht der höchste Preis über seiner Stufe mehr Platz.
    private var extra: CGFloat { big && !compact ? 20 : 0 }
    /// Der Griff wächst mit der Schrift bis 24 pt, größer verdeckt er die Treppe.
    private var unit: CGFloat { min(max(bodyUnit, 1), 1.4) }
    private var gripText: String { target.map { $0.money(currency) } ?? "–" }
    private var grip: CGSize { CGSize(width: Self.gripWidth(gripText, unit: unit), height: big ? 56 : 44) }
    /// „Wunschpreis ziehen“ steht nur, bis man es einmal getan hat.
    private var teaches: Bool { ShotDemo.isOn ? compact : !everDragged }

    /// Breite des Griffs nach der Zahl: innen 14, Zahl, 3, Pfeile 14, innen 14.
    static func gripWidth(_ text: String, unit: CGFloat = 1) -> CGFloat {
        let font = UIFont(name: "Onest-Medium", size: 17 * unit) ?? .systemFont(ofSize: 17 * unit, weight: .medium)
        let digit = ("0" as NSString).size(withAttributes: [.font: font]).width
        // Alle Ziffern sind so breit wie die Null.
        let rest = (text.filter { !$0.isNumber } as NSString).size(withAttributes: [.font: font]).width
        let digits = CGFloat(text.filter(\.isNumber).count) * max(digit, 10.6 * unit)
        return (28 + 3 + 14 * unit + digits + rest + 2).rounded(.up)
    }

    private func geometry(_ width: CGFloat) -> StairGeometry {
        frozen ?? StairGeometry(steps: steps, target: before ?? target ?? current,
                                size: CGSize(width: width, height: lineAt + extra + StairGeometry.bottomInset), inset: compact ? 14 : 26 + extra, now: now)
    }

    private var current: Double? { steps.last?.price }
    private var lineY: CGFloat { geometry(1).y(target ?? current ?? 0) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Zieht man die Linie nach unten, rückt alles darunter mit.
            GeometryReader { geo in plot(full: geo.size.width) }
                .frame(height: max(lineAt + extra, lineY) + 14)
            caption.frame(minHeight: 18, alignment: .top)
        }
        .task { await wobbleOnce() }
    }

    /// Unter der Linie steht genau ein kurzer Text: das Datum des ersten Messpunkts oder einmalig, was man tun kann.
    @ViewBuilder private var caption: some View {
        Group {
            if teaches {
                Text(T("target.drag"))
            } else if !compact, let first = steps.first {
                Text(first.date.formatted(.dateTime.day().month(.abbreviated).locale(AppLang.locale)))
            } else {
                Text(verbatim: " ")
            }
        }
        .font(Typo.label).foregroundStyle(Palette.muted).lineLimit(1)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityHidden(true)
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

    /// Nur der höchste Preis, über seiner Stufe; der heutige steht schon groß darüber.
    @ViewBuilder private var highest: some View {
        let top = steps.map(\.price).max() ?? 0
        if !compact, top > (current ?? top) + 0.004 {
            Text(top.money(currency)).font(Typo.text(13, .regular, .caption).monospacedDigit()).foregroundStyle(Palette.muted)
                .lineLimit(1).fixedSize()
                // So groß wie das Datum unter der Linie.
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .accessibilityHidden(true)
        }
    }

    private func plot(full: CGFloat) -> some View {
        let width = max(1, full - grip.width - 20)
        let g = geometry(width)
        let corners = g.corners, y = lineY
        return ZStack(alignment: .topLeading) {
            highest
            oldLine(g, lineY: y, width: width)
            Path { p in
                p.move(to: CGPoint(x: 0, y: y))
                p.addLine(to: CGPoint(x: full - grip.width + 4, y: y))
            }
            .stroke(Palette.mark, lineWidth: 3)
            .offset(y: wobble)
            Path { p in p.addLines(corners) }
                .stroke(Palette.accent, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
            if let last = corners.last {
                rest(from: last, to: y)
                Circle().fill(Palette.accent).frame(width: 9, height: 9).position(last)
            }
            handle(g, lineY: y)
                .position(x: full - grip.width / 2, y: y)
                .offset(y: wobble)
        }
        .animation(frozen == nil && !reduceMotion ? .snappy : nil, value: target)
    }

    @ViewBuilder private func oldLine(_ g: StairGeometry, lineY: CGFloat, width: CGFloat) -> some View {
        let old: CGFloat? = frozen == nil ? before.map { g.y($0) } : dragStart
        if let old, abs(old - lineY) > 2 {
            Path { p in
                p.move(to: CGPoint(x: 0, y: old))
                p.addLine(to: CGPoint(x: width, y: old))
            }
            .stroke(Palette.ghost, style: StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
        }
    }

    /// Der offene Rest: gestrichelt vom heutigen Punkt zur Goldlinie. Wie viel es ist, sagt der Satz unter dem Preis.
    @ViewBuilder private func rest(from last: CGPoint, to lineY: CGFloat) -> some View {
        if lineY - last.y >= 16 {
            Path { p in
                p.move(to: CGPoint(x: last.x, y: last.y + 6))
                p.addLine(to: CGPoint(x: last.x, y: lineY - 2))
            }
            .stroke(Palette.mark, style: StrokeStyle(lineWidth: 2, dash: [3, 3]))
        }
    }

    private func handle(_ g: StairGeometry, lineY: CGFloat) -> some View {
        HStack(spacing: 3) {
            Text(gripText)
                .font(.custom(Typo.face(.medium), fixedSize: 17 * unit).monospacedDigit())
                .lineLimit(1).fixedSize()
            Image(systemName: "chevron.up.chevron.down").font(.system(size: 11 * unit, weight: .bold)).frame(width: 14 * unit)
        }
            .foregroundStyle(Palette.onMark)
            .frame(width: grip.width, height: grip.height)
            .background(Palette.mark, in: Capsule())
            .contentShape(Rectangle())
            .onTapGesture(perform: onType)
            .highPriorityGesture(DragGesture(minimumDistance: 3, coordinateSpace: .global)
                .onChanged { move in
                    if frozen == nil {
                        dragStart = lineY
                        frozen = g
                    }
                    let new = (frozen ?? g).price(atY: dragStart + move.translation.height)
                    if abs(new - (target ?? -1)) > 0.004 {
                        target = new
                        Haptics.tick()
                    }
                }
                .onEnded { _ in
                    everDragged = true
                    withAnimation(reduceMotion ? nil : .snappy) { frozen = nil }
                })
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

/// Was bis zum Wunschpreis noch fehlt, als ein Satz: „noch 1,90 € bis 75,00 €“. Der Zielbetrag steht in der Zielfarbe.
struct GapLine: View {
    let current: Double?
    let target: Double?
    let currency: String
    /// In den Zeilen der Liste: kleiner, ruhiger, glatte Zielbeträge ohne Nachkommastellen.
    var small = false
    @Environment(\.dynamicTypeSize) private var typeSize

    private var gap: Double? { PriceRules.gap(current: current, target: target) }

    /// Der Satz für einen echten Abstand.
    static func sentence(gap: Double, target: Double, currency: String, short: Bool = false) -> String {
        T("gap.until", gap.money(currency), short ? target.shortMoney(currency) : target.money(currency))
    }

    private func styled(_ gap: Double, _ target: Double) -> AttributedString {
        var text = AttributedString(Self.sentence(gap: gap, target: target, currency: currency, short: small))
        // Der Zielbetrag steht in jeder Sprache hinten.
        if let range = text.range(of: small ? target.shortMoney(currency) : target.money(currency), options: .backwards) {
            text[range].swiftUI.foregroundColor = Palette.markInk
            if small { text[range].swiftUI.font = Typo.text(13, .medium, .caption).monospacedDigit() }
        }
        return text
    }

    var body: some View {
        Group {
            if let gap, let target {
                if gap == 0 {
                    Text(T("status.reached")).foregroundStyle(Palette.accent)
                } else {
                    Text(styled(gap, target)).foregroundStyle(small ? Palette.muted : Palette.ink)
                }
            } else if target == nil {
                Text(T("target.none")).foregroundStyle(Palette.muted)
            }
        }
        .font(small ? Typo.text(13, gap == 0 ? .medium : .regular, .caption).monospacedDigit() : Typo.text(15, .semibold).monospacedDigit())
        .contentTransition(.numericText())
        .lineLimit(typeSize.isAccessibilitySize ? nil : 1)
        .fixedSize(horizontal: false, vertical: true)
    }
}
