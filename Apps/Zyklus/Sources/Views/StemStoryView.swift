import SwiftUI
import PhotoCore

/// Der Stiel mit seinen Zeichen, rechts daneben je Zeichen die Worte. Wächst mit der Schrift, weil jede Zeile ihr Stück Stiel
/// selbst zeichnet.
struct StemStoryView: View {
    let story: StemStory
    /// Gesetzt = unter „Heute“ steht „Eintragen“, weil der Knopf unten etwas anderes tut.
    var onAdd: (() -> Void)?

    var body: some View {
        let rows = Array(story.rows.enumerated())
        VStack(alignment: .leading, spacing: 0) {
            ForEach(rows, id: \.element.id) { index, row in
                StemStoryRow(row: row, above: line(after: index - 1), below: line(after: index),
                             onAdd: row.sign == .today ? onAdd : nil)
            }
        }
    }

    /// Der Stiel zwischen dieser Zeile und der nächsten.
    private func line(after index: Int) -> StemStoryRow.Line {
        guard index >= 0, index < story.rows.count - 1 else { return .none }
        return story.isBroken || story.rows[index].sign == .paused ? .dotted : .solid
    }
}

struct StemStoryRow: View {
    enum Line { case none, solid, dotted }

    let row: StemStory.Row
    let above: Line
    let below: Line
    let onAdd: (() -> Void)?
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Halbe Höhe der ersten Textzeile: Dort sitzt das Zeichen.
    @ScaledMetric(relativeTo: .body) private var halfLine: CGFloat = 11

    private static let top: CGFloat = 18
    private static let column: CGFloat = 72
    private static let stemX: CGFloat = 30

    /// Auf großen iPhones hat der Stiel mehr Luft.
    private var minHeight: CGFloat {
        typeSize.isAccessibilitySize || UIScreen.main.bounds.height < 800 ? 76 : 104
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                Text(row.title).font(Typo.bodyStrong).foregroundStyle(Palette.ink)
                Text(row.detail).font(Typo.body).foregroundStyle(Palette.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)
            if let onAdd { LinkButton(title: T("entry.add"), action: onAdd) }
        }
        .padding(.top, Self.top)
        .padding(.bottom, onAdd == nil ? 12 : 4)
        .padding(.leading, Self.column)
        .frame(maxWidth: .infinity, minHeight: minHeight, alignment: .topLeading)
        .background(alignment: .leading) {
            Canvas { context, size in draw(context, height: size.height) }
                .frame(width: Self.column)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, Metrics.gutter)
    }

    private var radius: CGFloat {
        switch row.sign {
        case .paused, .estimated: return 23
        case .period: return 20
        case .today: return 11
        case .entry: return 0
        }
    }

    private func draw(_ c: GraphicsContext, height: CGFloat) {
        let center = CGPoint(x: Self.stemX, y: Self.top + halfLine)
        let gap: CGFloat = radius > 0 ? radius + 5 : 0
        stem(c, from: 0, to: center.y - gap, above)
        stem(c, from: center.y + gap, to: height, below)
        switch row.sign {
        case .paused: c.bloom(center, radius, color: Palette.passed, outline: true)
        case .estimated: c.bloom(center, radius, outline: true)
        case .period: c.bloom(center, radius)
        case .today: c.dot(center, radius, color: Palette.ink, ring: 3)
        case .entry: c.leaf(CGPoint(x: center.x - 1, y: center.y + 3), degrees: 170, length: 28)
        }
    }

    private func stem(_ c: GraphicsContext, from top: CGFloat, to bottom: CGFloat, _ line: Line) {
        guard line != .none, bottom > top else { return }
        var path = Path()
        path.move(to: CGPoint(x: Self.stemX, y: top))
        path.addLine(to: CGPoint(x: Self.stemX, y: bottom))
        let dash: [CGFloat] = line == .dotted ? [1, 9] : []
        let color: Color = line == .dotted ? Palette.passed : Palette.stem
        c.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: 4, lineCap: .round, dash: dash))
    }
}
