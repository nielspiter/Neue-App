import SwiftUI
import PhotoCore

/// Die Blätter eines Buchs (oder die Tage eines Plans) als schmale Reihe: golden = gelesen, das Bändchen steckt an der
/// aktuellen Stelle, kleine Marken oben zeigen eigene Markierungen.
struct LeafStrip: View {
    let count: Int
    /// Gelesene Blätter (0-basiert).
    let filled: Set<Int>
    let current: Int?
    /// Blatt → Farbe der Markierung (-1 = ohne Farbe).
    var tabs: [Int: Int] = [:]
    var height: CGFloat = 16
    /// Abstand der Blätter; ohne Angabe nach Anzahl.
    var spacing: CGFloat?
    /// Eine durchgehende Leiste ohne Lücken: So sehen Bücher mit 21 und 150 Kapiteln untereinander gleich aus.
    var isSolid = false

    var body: some View {
        Canvas { context, size in draw(&context, width: size.width) }
            .frame(height: height + 13)
            .frame(maxWidth: .infinity)
            .accessibilityHidden(true)
    }

    private func draw(_ context: inout GraphicsContext, width: CGFloat) {
        guard count > 0 else { return }
        let usual: CGFloat = count <= 40 ? 1.5 : (count <= 90 ? 0.6 : 0)
        let gap = isSolid || count > 90 ? 0 : (count > 40 ? min(spacing ?? usual, 1.2) : spacing ?? usual)
        let leaf = (width - gap * CGFloat(count - 1)) / CGFloat(count)
        let top: CGFloat = 4
        let pitch = leaf + gap
        if gap == 0 {
            // Durchgehend oder sehr viele Blätter: eine Fläche, Gelesenes als zusammenhängende Stücke.
            let whole = CGRect(x: 0, y: top, width: width, height: height)
            context.fill(Path(roundedRect: whole, cornerRadius: 1.5), with: .color(Palette.track))
            for run in LeafStrip.runs(filled, count: count) {
                let x = CGFloat(run.lowerBound) * pitch
                let part = CGRect(x: x, y: top, width: max(1.4, CGFloat(run.count) * pitch), height: height)
                context.fill(Path(part), with: .color(Palette.gold))
            }
        } else {
            // Das Blatt, in dem das Bändchen steckt, bleibt weg: Sonst schaut links und rechts davon ein grauer Rest hervor.
            for i in 0..<count where i != current {
                let rect = CGRect(x: CGFloat(i) * pitch, y: top, width: leaf, height: height)
                let color = filled.contains(i) ? Palette.gold : Palette.track
                context.fill(Path(roundedRect: rect, cornerRadius: min(1.5, leaf / 3)), with: .color(color))
            }
        }
        for (i, color) in tabs where i >= 0 && i < count && i != current {
            let rect = CGRect(x: CGFloat(i) * pitch + leaf / 2 - 1.5, y: 0, width: 3, height: 8)
            context.fill(Path(roundedRect: rect, cornerRadius: 1), with: .color(MarkColor.tab(color)))
        }
        if let current, current >= 0, current < count, gap > 0, leaf > 12 {
            // Wenige breite Blätter: Das ganze Blatt ist blau, ein schmales Bändchen ließe eine Lücke.
            let rect = CGRect(x: CGFloat(current) * pitch, y: top, width: leaf, height: height)
            context.fill(Path(roundedRect: rect, cornerRadius: 1.5), with: .color(Palette.accent))
        } else if let current, current >= 0, current < count {
            let middle = CGFloat(current) * pitch + leaf / 2
            let wide = min(8, max(6, leaf))
            let x = min(max(0, middle - wide / 2), width - wide)
            let rect = CGRect(x: x, y: top - 2, width: wide, height: height + 11)
            context.fill(Ribbon().path(in: rect.insetBy(dx: -1.2, dy: 0)), with: .color(Palette.paper))
            context.fill(Ribbon().path(in: rect), with: .color(Palette.accent))
        }
    }

    /// Gelesenes als zusammenhängende Stücke.
    nonisolated static func runs(_ filled: Set<Int>, count: Int) -> [Range<Int>] {
        var result: [Range<Int>] = []
        for i in filled.sorted() where i >= 0 && i < count {
            if let last = result.last, last.upperBound == i {
                result[result.count - 1] = last.lowerBound..<(i + 1)
            } else {
                result.append(i..<(i + 1))
            }
        }
        return result
    }
}

/// Ein Blatt zum Abhaken: offen nur umrandet, heute kräftig blau umrandet, gelesen golden mit Haken.
struct LeafMark: View {
    let done: Bool
    var isToday = false
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1

    var body: some View {
        let factor = min(scale, 1.6)
        let shape = RoundedRectangle(cornerRadius: 2.5, style: .continuous)
        ZStack {
            shape.fill(done ? Palette.gold : Color.clear)
            shape.strokeBorder(done ? Palette.gold : (isToday ? Palette.accent : Palette.ring), lineWidth: isToday && !done ? 2.5 : 1.5)
            if done {
                Image(systemName: "checkmark")
                    .font(.system(size: 9 * factor, weight: .bold))
                    .foregroundStyle(Palette.onGold)
            }
        }
        .frame(width: 16 * factor, height: 22 * factor)
        .accessibilityHidden(true)
    }
}

/// Farbpunkt einer Markierung (in Listen und in der Übersicht der 66 Bücher).
struct ColorTab: View {
    let index: Int
    var size: CGFloat = 8

    var body: some View {
        Circle().fill(MarkColor.tab(index)).frame(width: size, height: size)
    }
}

/// Ein Blatt mit Zahl (Tag eines Plans, Kapitel eines Tages oder Buchs). Überall dieselbe Sprache: Gold = gelesen, Blau = jetzt dran,
/// hell = offen.
struct LeafCell: View {
    let text: String
    let isDone: Bool
    let isCurrent: Bool
    /// Von früher noch offen: blau umrandet, wie die offenen Blätter im Planbuch.
    var isOverdue = false
    var height: CGFloat = 50
    var size: CGFloat = 17
    /// Haken neben der Zahl, wo das Blatt breit genug ist: Gelesenes ist dann nicht nur an der Farbe zu erkennen.
    var showsCheck = false
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1

    private var pointSize: CGFloat { min(size * scale, size * 1.5) }
    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: 5, style: .continuous) }

    private var ground: Color {
        if isCurrent { return Palette.accent }
        return isDone ? Palette.gold : Palette.leaf
    }

    private var ink: Color {
        if isCurrent { return Palette.onAccent }
        if isDone { return Palette.onGold }
        return isOverdue ? Palette.ink : Palette.muted
    }

    var body: some View {
        label
            .font(.system(size: pointSize, weight: isCurrent ? .bold : .medium))
            .monospacedDigit()
            .lineLimit(1)
            .foregroundStyle(ink)
            .padding(.horizontal, 2)
            .frame(maxWidth: .infinity, minHeight: height)
            .background(ground, in: shape)
            .overlay {
                if isOverdue && !isCurrent && !isDone { shape.strokeBorder(Palette.accent, lineWidth: 2) }
            }
            .contentShape(Rectangle())
    }

    @ViewBuilder
    private var label: some View {
        if showsCheck && isDone && !isCurrent {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 5) {
                    Text(text)
                    Image(systemName: "checkmark").font(.system(size: 11, weight: .bold)).accessibilityHidden(true)
                }
                .fixedSize()
                Text(text).minimumScaleFactor(min(1, 11 / pointSize))
            }
        } else {
            Text(text).minimumScaleFactor(min(1, 11 / pointSize))
        }
    }
}
