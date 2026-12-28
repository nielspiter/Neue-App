import SwiftUI

/// Maßstab eines Prüfungsbilds: überall gleich viele Punkt Weg je Fehlerpunkt. Die Ziellinie liegt zwischen der letzten erlaubten und
/// der ersten verbotenen Zahl; je weniger Fehlerpunkte, desto weiter dahinter steht das Auto.
struct LaneScale: Equatable {
    /// Weg je Fehlerpunkt.
    let step: CGFloat
    /// Abstand der Ziellinie vom vorderen Ende der Fahrbahn.
    let line: CGFloat
    /// So weit bleibt die Automitte mindestens von der Linie weg: Kein Auto steht darauf (betrifft nur die Zahlen direkt an der Grenze).
    let gap: CGFloat

    /// Größter Maßstab der drei Spuren auf „Prüfung“: So passt auch 19 zu 9 Fehlerpunkten auf die niedrige Fahrbahn.
    static let fullStep: CGFloat = 14.7

    /// Alle Prüfungen müssen auf die Fahrbahn passen; sind sie weit auseinander, wird der Maßstab für alle gleich kleiner.
    static func fit(_ lanes: [ExamLanes.Lane], length: CGFloat, minLine: CGFloat, gap: CGFloat, full: CGFloat = fullStep) -> LaneScale {
        let room = gap + 3
        let ahead = lanes.filter(\.passed).map { CGFloat($0.limit - $0.points) + 0.5 }.max() ?? 0
        let behind = lanes.filter { $0.points > $0.limit }.map { CGFloat($0.points - $0.limit) - 0.5 }.max() ?? 0
        var step = min(full, (length - 2 * room) / max(1, ahead + behind))
        // Auch direkt vor der Linie bleibt ein ganzes Auto (halbe Länge 17) auf der Fahrbahn.
        step = min(step, (length - room - gap - 17) / max(1, ahead))
        let line = max(minLine, ahead * step + room)
        if behind > 0 { step = min(step, (length - line - room) / behind) }
        return LaneScale(step: step, line: line, gap: gap)
    }

    /// Automitte: + = hinter der Ziellinie (bestanden), − = davor. Zwei falsche Fragen mit 5 Punkten: immer davor.
    func distance(_ l: ExamLanes.Lane) -> CGFloat {
        let way = (CGFloat(l.limit - l.points) + 0.5) * step
        if l.passed { return max(gap, way) }
        return l.points > l.limit ? min(-gap, way) : -gap
    }
}

/// Die letzten Übungsprüfungen als drei Fahrspuren, von unten nach oben gefahren: Die Ziellinie ist die erlaubte Grenze, bestanden liegt
/// dahinter. Unter jeder Spur stehen Fehlerpunkte und Tag.
struct ExamLanes: View {
    struct Lane: Identifiable, Equatable {
        let id: UUID
        let date: Date
        let points: Int
        let limit: Int
        let passed: Bool
        /// Nur an zwei falschen Fragen mit 5 Punkten gescheitert, die Punkte hätten gereicht.
        let fives: Bool

        init(_ r: ExamRecord) {
            id = r.id
            date = r.date
            points = r.errorPoints
            limit = r.rules.maxPoints
            passed = r.passed
            fives = r.failedByFives
        }

        /// Für Vorlesehilfen und Tests.
        var spoken: String {
            let day = date.formatted(.dateTime.day().month(.wide).locale(AppLang.locale))
            return day + ": " + (passed ? T("exam.passedShort") : T("exam.failedShort")) + ", " + T("result.ruler.a11y", points, limit) + (fives ? ", " + T("exam.fivesLine") : "")
        }
    }

    let lanes: [Lane]
    /// nil = die gezeigten Prüfungen haben verschiedene Grenzen, dann steht keine Zahl an der Linie.
    let limit: Int?
    let onTap: (UUID) -> Void

    /// Maße auf einer Breite von 393 pt.
    static let slots = 3
    /// Niedrig genug, dass darunter beide Knöpfe ganz über der Menüleiste stehen.
    static let height: CGFloat = 200
    /// Fehlerpunkte und Tag unter den Spuren.
    static let numbers: CGFloat = 74
    static let left: CGFloat = 105
    static let laneWidth: CGFloat = 88
    static let carScale: CGFloat = 0.55
    static func scale(_ lanes: [Lane]) -> LaneScale { .fit(lanes, length: height, minLine: 48, gap: 22) }

    var body: some View {
        let scale = Self.scale(lanes)
        ZStack(alignment: .top) {
            road(scale).frame(height: Self.height)
            GeometryReader { geo in
                let k = geo.size.width / 393
                Text(limit.map { T("exam.passLine", $0) } ?? T("exam.passed"))
                    .font(AppFont.text(13, weight: .semibold, relativeTo: .footnote)).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading).lineLimit(2).minimumScaleFactor(0.7)
                    .frame(width: 70 * k, height: 40, alignment: .bottomLeading)
                    .offset(x: 24 * k, y: scale.line - 45)
                    .accessibilityHidden(true)
                // Einmal links für alle drei Zahlen, auf deren Grundlinie.
                if !lanes.isEmpty {
                    Text(T("exam.lanes"))
                        .font(AppFont.text(13, relativeTo: .footnote)).foregroundStyle(Palette.muted)
                        .multilineTextAlignment(.leading).lineLimit(2).minimumScaleFactor(0.8)
                        .frame(width: 80 * k, height: 46, alignment: .leading)
                        .offset(x: 24 * k, y: Self.height + 10)
                        .accessibilityHidden(true)
                }
                HStack(alignment: .top, spacing: 0) {
                    ForEach(lanes) { l in
                        Button { onTap(l.id) } label: { column(l) }
                            .buttonStyle(QuietPress())
                            .frame(width: Self.laneWidth * k)
                            .accessibilityElement(children: .ignore)
                            .accessibilityLabel(l.spoken)
                            .accessibilityAddTraits(.isButton)
                    }
                }
                .offset(x: Self.left * k)
            }
        }
        .frame(height: Self.height + (lanes.isEmpty ? 0 : Self.numbers), alignment: .top)
        .frame(maxWidth: .infinity)
        .dynamicTypeSize(...DynamicTypeSize.large)
    }

    private func column(_ l: Lane) -> some View {
        VStack(spacing: 0) {
            Color.clear.frame(height: Self.height + 8)
            Text(verbatim: "\(l.points)")
                .font(l.passed ? AppFont.head(40) : AppFont.number(40)).tracking(-1.2).foregroundStyle(Palette.ink)
                .lineLimit(1).minimumScaleFactor(0.6).frame(height: 46)
            Text(l.date.formatted(.dateTime.day().month(.abbreviated).locale(AppLang.locale)))
                .font(AppFont.text(13, relativeTo: .footnote)).foregroundStyle(Palette.muted).lineLimit(1).minimumScaleFactor(0.7)
        }
        .padding(.horizontal, 2)
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
    }

    private func road(_ scale: LaneScale) -> some View {
        Canvas { base, size in
            var ctx = base
            ctx.scaleBy(x: size.width / 393, y: 1)
            let left = Self.left, wide = 393 - left, high = size.height
            ctx.fill(Path(CGRect(x: left - 6, y: 0, width: 6, height: high)), with: .color(Palette.shoulder))
            ctx.fill(Path(CGRect(x: left, y: 0, width: wide, height: high)), with: Asphalt.shading)
            ctx.fill(Path(CGRect(x: left + 5, y: 0, width: 1.8, height: high)), with: .color(.white.opacity(0.9)))
            for i in 1..<Self.slots { drawDashes(ctx, x: left + Self.laneWidth * CGFloat(i), line: scale.line, height: high) }
            Checker.draw(ctx, in: CGRect(x: left + 7, y: scale.line - 5, width: wide - 7, height: 10), rows: 2, columns: 56)
            ctx.fill(Path(CGRect(x: 24, y: scale.line - 0.5, width: left - 30, height: 1)), with: .color(Palette.outline))
            for (i, l) in lanes.enumerated() {
                let at = CGPoint(x: left + Self.laneWidth * (CGFloat(i) + 0.5), y: scale.line - scale.distance(l))
                CarArt.draw(ctx, at: at, angle: -.pi / 2, scale: Self.carScale)
            }
        }
        .accessibilityHidden(true)
    }

    /// Spurstriche in gleichen Abständen von der Ziellinie.
    private func drawDashes(_ ctx: GraphicsContext, x: CGFloat, line: CGFloat, height: CGFloat) {
        for n in -10...10 where n != 0 {
            let middle = line + CGFloat(n) * 28 - (n > 0 ? 14 : -14)
            guard middle > -7, middle < height + 7 else { continue }
            ctx.fill(Path(CGRect(x: x - 1.5, y: middle - 7, width: 3, height: 14)), with: .color(.white))
        }
    }
}

/// Eine einzelne Prüfung auf der Ergebnis-Seite: dieselbe Rechnung, das Auto fährt nach rechts über die Ziellinie.
struct ResultLane: View {
    let lane: ExamLanes.Lane

    static let height: CGFloat = 92
    static let carScale: CGFloat = 0.92
    static func scale(_ lane: ExamLanes.Lane) -> LaneScale { .fit([lane], length: 393, minLine: 130, gap: 37, full: 17) }

    /// Beschriftung der Ziellinie. Wer an zwei Fünfern scheitert, hätte nach Punkten bestanden: Dann steht hier der wahre Grund.
    static func caption(_ lane: ExamLanes.Lane) -> String { lane.fives ? T("exam.fivesLine") : T("exam.passLine", lane.limit) }

    var body: some View {
        let scale = Self.scale(lane)
        VStack(alignment: .trailing, spacing: 6) {
            Text(Self.caption(lane)).font(AppFont.text(14, weight: .semibold, relativeTo: .footnote)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true).padding(.horizontal, 24)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            Canvas { base, size in
                var ctx = base
                ctx.scaleBy(x: size.width / 393, y: 1)
                let h = size.height, x = 393 - scale.line
                ctx.fill(Path(CGRect(x: 0, y: 0, width: 393, height: h)), with: .color(Palette.shoulder))
                ctx.fill(Path(CGRect(x: 0, y: 6, width: 393, height: h - 12)), with: Asphalt.shading)
                for y in [CGFloat(11), h - 13] {
                    ctx.fill(Path(CGRect(x: 0, y: y, width: 393, height: 2)), with: .color(.white.opacity(0.9)))
                }
                Checker.draw(ctx, in: CGRect(x: x - 7, y: 13, width: 14, height: h - 26), rows: 10, columns: 2)
                // Haltebalken: Das Auto darf nicht über die Linie, obwohl die Punkte gereicht hätten.
                if lane.fives { ctx.fill(Path(CGRect(x: x - 11, y: 13, width: 4, height: h - 26)), with: .color(Palette.bad)) }
                CarArt.draw(ctx, at: CGPoint(x: x + scale.distance(lane) - (lane.fives ? 8 : 0), y: h / 2), angle: 0, scale: Self.carScale)
            }
            .frame(height: Self.height)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(lane.spoken)
    }
}
