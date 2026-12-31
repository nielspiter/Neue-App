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
    let width: CGFloat
    let scale: Massstab
    /// So viele Punkte bewegt sich die Linie je Euro. Wie die Treppe; fast am Ziel höchstens so viel, dass sie sich noch ziehen lässt.
    let pull: CGFloat
    /// Unter der Linie des Wunschpreises nur Platz für den Punkt.
    static let bottomInset: CGFloat = 5
    /// So weit lässt sich die Goldlinie beim Ziehen unter das Bild schieben.
    static let below: CGFloat = 160

    init(steps: [Step], target: Double?, size: CGSize, inset: CGFloat = 26, now: Date = Date()) {
        self.steps = steps
        self.now = now
        width = size.width
        let prices = steps.map(\.price), line = size.height - Self.bottomInset
        scale = Massstab(prices, ziel: target ?? prices.min() ?? 0, oben: inset, linie: line)
        let most = max(1, line - inset) / CGFloat(max(scale.hoch * 0.02, 1))
        pull = scale.k > 0 ? min(scale.k, most) : most
    }

    func x(_ date: Date) -> CGFloat { StairLine.share(date, of: steps, now: now) * width }

    /// Höhe der Goldlinie für einen Wunschpreis.
    func y(_ price: Double) -> CGFloat { scale.linie - CGFloat(price - scale.ziel) * pull }

    /// Tiefster und höchster Preis, die sich durch Ziehen erreichen lassen.
    var floor: Double { max(0, scale.ziel - Double(Self.below / pull)) }
    var high: Double { max(scale.hoch, scale.ziel + max(scale.hoch * 0.02, 1)) }

    /// Preis an einer Höhe, auf die Schrittweite gerundet und im sichtbaren Bereich gehalten.
    func price(atY y: CGFloat) -> Double {
        let raw = scale.ziel + Double((scale.linie - y) / pull)
        let step = Self.step(raw)
        return max(step, (min(high, max(floor, raw)) / step).rounded() * step)
    }

    /// Ganze Euro; bei kleinen Preisen zehn Cent.
    static func step(_ price: Double) -> Double { price < 20 ? 0.1 : 1 }

    /// Eckpunkte der Treppe bis heute.
    var corners: [CGPoint] {
        guard let first = steps.first else { return [] }
        var level = scale.y(first.price)
        var out = [CGPoint(x: 0, y: level)]
        for s in steps.dropFirst() {
            out.append(CGPoint(x: x(s.date), y: level))
            level = scale.y(s.price)
            out.append(CGPoint(x: x(s.date), y: level))
        }
        out.append(CGPoint(x: width, y: level))
        return out
    }
}

/// Wo die Goldlinie steht: in der Wache mit allen Preisen, im Formular nur mit dem heutigen.
enum LinienOrt { case wache, formular }

enum Griff {
    /// Innen 14, Zahl, 4, Doppelpfeil, innen 14. Mit Nullen gemessen, damit er beim Ziehen nicht zittert.
    static func breite(_ text: String, size: CGFloat = 17, arrow: CGFloat = 15) -> CGFloat {
        let nullen = String(text.map { $0.isNumber ? "0" : $0 })
        let zahl = max(Typo.width(nullen, size, .medium), Typo.width(text, size, .medium))
        return (28 + 4 + arrow + zahl).rounded(.up)
    }
}

/// Markenzeichen „Goldlinie ziehen“: Die Preistreppe und die Linie des Wunschpreises. Am Griff hoch- und runterziehen ändert den
/// Wunschpreis, der Satz über dem Bild zählt mit. Tippen auf den Griff öffnet die Zifferneingabe.
struct GoldLine<Unten: View>: View {
    let steps: [StairGeometry.Step]
    @Binding var target: Double?
    let currency: String
    let now: Date
    let ort: LinienOrt
    /// Punkte, die das Bild höher ist, weil darüber eine Zeile fehlt: So steht die Linie auf jeder Wache an derselben Stelle.
    var mehr: CGFloat = 0
    /// Der Wunschpreis ist erreicht: Die Linie gibt unter dem Punkt nach, dieselbe Mulde wie auf dem Start.
    var trifft = false
    /// Neue Gestaltung: So weit steht das Schild vom Rand weg, die Linie läuft dahinter weiter und darunter steht, was es ist.
    var einzug: CGFloat = 0
    /// Früherer Wunschpreis als Strichlinie (nur Bildschirmfoto; sonst merkt ihn sich das Ziehen).
    var before: Double? = nil
    let onType: () -> Void
    /// Links unter der Linie: der Zeitraum.
    @ViewBuilder let unten: () -> Unten

    /// Während des Ziehens bleibt der Maßstab stehen, sonst liefe die Linie dem Finger davon.
    @State private var frozen: StairGeometry?
    @State private var dragStart: CGFloat = 0
    @State private var wobble: CGFloat = 0
    @AppStorage(Prefs.goldHintKey) private var hintSeen = false
    @AppStorage(Prefs.goldDraggedKey) private var everDragged = false
    var mass = Mass()
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var big: Bool { typeSize.isAccessibilitySize }
    private var compact: Bool { ort == .formular }
    /// Auf dem kleinen iPhone steht der höchste Preis nur im Preisverlauf.
    private var namesHighest: Bool { !compact && (big || !Screen.isSmall) }
    /// Höhe der Linie, wenn der Wunschpreis dort steht, wo er gespeichert ist.
    private var lineAt: CGFloat { compact ? (Screen.isSmall ? 60 : 84) : big ? 96 : Screen.isSmall ? 61 : 106 + mehr }
    private var top: CGFloat { compact ? 14 : namesHighest ? mass.line(.bild) + 8 : 2 }
    /// Bei sehr großer Schrift steht „Wunschpreis ziehen“ unter dem Zeitraum, daneben ist kein Platz.
    private var tail: CGFloat {
        if big { return compact ? 14 + mass.line(.bild) + 8 : unterMulde + unterZeitraum + (teaches ? 4 + mass.line(.bild) : 0) }
        return compact ? (Screen.isSmall ? 40 : 42) : unterMulde + 50
    }
    /// Alles unter der Linie rückt unter die tiefste Stelle der Mulde.
    private var unterMulde: CGFloat { trifft ? StringGeometry.depth : 0 }
    private var unterZeitraum: CGFloat { 14 + mass.line(.neben) }
    private var gripText: String { target.map { $0.money(currency) } ?? "–" }
    private var grip: CGSize { CGSize(width: Griff.breite(gripText, size: mass.size(.griff), arrow: 15), height: big ? 56 : 44) }
    /// „Wunschpreis ziehen“ steht nur, bis man es einmal getan hat.
    private var teaches: Bool { ShotDemo.isOn ? compact || ShotDemo.dragged : !everDragged }

    private func geometry(_ width: CGFloat) -> StairGeometry {
        frozen ?? StairGeometry(steps: steps, target: before ?? target ?? current,
                                size: CGSize(width: width, height: lineAt + StairGeometry.bottomInset), inset: top, now: now)
    }

    private var current: Double? { steps.last?.price }
    private var lineY: CGFloat { geometry(1).y(target ?? current ?? 0) }

    var body: some View {
        // Zieht man die Linie nach unten, rückt alles darunter mit.
        GeometryReader { geo in plot(full: geo.size.width) }
            .frame(height: max(lineAt, lineY) + tail)
            .task { await wobbleOnce() }
    }

    /// Einmal 8 pt auf und ab.
    private func wobbleOnce() async {
        guard !compact, !trifft, !hintSeen, !reduceMotion, !ShotDemo.isOn else { return }
        try? await Task.sleep(for: .milliseconds(700))
        guard !Task.isCancelled else { return }
        hintSeen = true
        for step: CGFloat in [-8, 8, 0] {
            withAnimation(.easeInOut(duration: 0.22)) { wobble = step }
            try? await Task.sleep(for: .milliseconds(220))
        }
    }

    private func plot(full: CGFloat) -> some View {
        let width = max(1, full - einzug - grip.width - 20)
        let ende: CGFloat = full - einzug - grip.width
        let g = geometry(width)
        let corners = g.corners, y = lineY
        return ZStack(alignment: .topLeading) {
            highest
            oldLine(g, lineY: y, width: width)
            if einzug > 0 { auslauf(ab: ende, bis: full, lineY: y) }
            if trifft { mulde(bis: ende, lineY: y) } else { gespannt(corners, bis: ende, lineY: y) }
            unten().offset(y: y + 14 + unterMulde)
            if einzug > 0, !big { schildname(bis: full).offset(y: y + 28) } else if teaches { lesson.offset(y: y + unterMulde + (compact ? 14 : big ? unterZeitraum + 4 : 28)) }
            handle(g, lineY: y)
                .position(x: ende + grip.width / 2, y: y)
                .offset(y: wobble)
        }
        .animation(frozen == nil && !reduceMotion ? .snappy : nil, value: target)
    }

    /// Es fehlt noch etwas: Die Linie liegt gerade, die Treppe endet darüber.
    @ViewBuilder private func gespannt(_ corners: [CGPoint], bis ende: CGFloat, lineY y: CGFloat) -> some View {
        Path { p in
            p.move(to: CGPoint(x: 0, y: y))
            p.addLine(to: CGPoint(x: ende + 4, y: y))
        }
        .stroke(Palette.mark, lineWidth: 3)
        .offset(y: wobble)
        Path { p in p.addLines(corners) }
            .stroke(Palette.accent, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
        if let last = corners.last {
            rest(from: last, to: y)
            Circle().fill(Palette.accent).frame(width: 9, height: 9).position(last)
        }
    }

    /// Treffer: das Endbild der angeschlagenen Saite, ohne Bewegung. Die Mulde endet vor dem Griff, der auf der geraden Linie bleibt.
    @ViewBuilder private func mulde(bis ende: CGFloat, lineY y: CGFloat) -> some View {
        let ort = StringGeometry.vorDemGriff(ende)
        let g = StringGeometry(steps: steps, target: target ?? 0, line: y, hitX: ort.hitX, mal: ort.mal, start: 0, top: top)
        GoldString(geometry: g, ring: 1)
            .stroke(Palette.mark, style: StrokeStyle(lineWidth: StringGeometry.thick, lineJoin: .round))
            .frame(width: ende + 4)
        FallingStairs(geometry: g, fall: 1, ring: 1)
            .stroke(Palette.accent, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
        FallingStairs(geometry: g, fall: 1, ring: 1, dot: true).fill(Palette.accent)
    }

    /// Die gelbe Linie hinter dem eingerückten Schild bis zum Rand.
    private func auslauf(ab start: CGFloat, bis ende: CGFloat, lineY y: CGFloat) -> some View {
        Path { p in
            p.move(to: CGPoint(x: start, y: y))
            p.addLine(to: CGPoint(x: ende, y: y))
        }
        .stroke(Palette.mark, lineWidth: 3)
        .offset(y: wobble)
    }

    /// Mittig unter dem Schild; ein langes Wort rückt nach links, statt über den Rand zu laufen.
    private func schildname(bis ende: CGFloat) -> some View {
        let text: String = teaches ? T("target.drag") : T("detail.target")
        let breit: CGFloat = Typo.width(text, mass.size(.bild), .medium) * 1.06
        let mitte: CGFloat = ende - einzug - grip.width / 2
        let links: CGFloat = max(0, min(mitte - breit / 2, ende - breit))
        return Text(text).schrift(.bild, .medium).foregroundStyle(Palette.muted).lineLimit(1).fixedSize()
            .frame(width: breit).offset(x: links).accessibilityHidden(true)
    }

    private var lesson: some View {
        Text(T("target.drag")).schrift(.bild).foregroundStyle(Palette.muted).lineLimit(1)
            .frame(maxWidth: .infinity, alignment: compact || big ? .leading : .trailing)
            .accessibilityHidden(true)
    }

    /// Nur der höchste Preis, über seiner Stufe; der heutige steht schon groß darüber.
    @ViewBuilder private var highest: some View {
        if namesHighest, let price = steps.map(\.price).max() {
            Text(price.money(currency)).schrift(.bild).foregroundStyle(Palette.muted).lineLimit(1).fixedSize().accessibilityHidden(true)
        }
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
        HStack(spacing: 4) {
            Text(gripText).schrift(.griff, .medium).lineLimit(1).fixedSize()
            Zeichen(art: .beides, size: 15, dick: 2.4)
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

/// Was bis zum Wunschpreis noch fehlt, als ein Satz: „noch 1,90 € bis 75 €“. Der Zielbetrag steht in der Zielfarbe.
struct GapLine: View {
    let current: Double?
    let target: Double?
    let currency: String
    /// In den Zeilen der Liste: kleiner und ruhiger.
    var small = false
    var mass = Mass()

    private var gap: Double? { PriceRules.gap(current: current, target: target) }

    /// Der Satz für einen echten Abstand.
    static func sentence(gap: Double, target: Double, currency: String) -> String {
        T("gap.until", gap.money(currency), target.money(currency))
    }

    private func styled(_ gap: Double, _ target: Double) -> AttributedString {
        var text = AttributedString(Self.sentence(gap: gap, target: target, currency: currency))
        // Der Zielbetrag steht in jeder Sprache hinten.
        if let range = text.range(of: target.money(currency), options: .backwards) {
            text[range].swiftUI.foregroundColor = Palette.markInk
            if small { text[range].swiftUI.font = .custom(Typo.face(.medium), fixedSize: mass.size(.neben)) }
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
        .schrift(small ? .neben : .text, small ? (gap == 0 ? .medium : .regular) : .semibold)
        .contentTransition(.numericText())
        .fixedSize(horizontal: false, vertical: true)
    }
}
