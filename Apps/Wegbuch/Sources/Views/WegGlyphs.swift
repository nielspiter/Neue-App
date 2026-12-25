import SwiftUI

/// Eigene Zeichen der Leiste, abgeleitet vom Bild der App: Zählwerk, Fahrt zwischen zwei Ständen, Blatt, Zeilen.
/// Gezeichnet auf einem 24er-Raster.
enum WegGlyphKind: Sendable {
    /// Eingang: Fenster des Zählwerks.
    case inbox
    /// Fahrten: Stand, Strecke, Stand.
    case trips
    case plus
    /// Bericht: Blatt mit Eselsohr.
    case report
    case more
}

struct WegGlyph: Shape {
    let kind: WegGlyphKind

    func path(in rect: CGRect) -> Path {
        let s: CGFloat = min(rect.width, rect.height) / 24
        let ox: CGFloat = rect.midX - 12 * s
        let oy: CGFloat = rect.midY - 12 * s
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: ox + x * s, y: oy + y * s) }
        var p = Path()
        func line(_ points: [(CGFloat, CGFloat)], closed: Bool = false) {
            guard let first = points.first else { return }
            p.move(to: pt(first.0, first.1))
            for point in points.dropFirst() { p.addLine(to: pt(point.0, point.1)) }
            if closed { p.closeSubpath() }
        }
        func box(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) {
            let frame = CGRect(x: ox + x * s, y: oy + y * s, width: w * s, height: h * s)
            p.addRoundedRect(in: frame, cornerSize: CGSize(width: 1.6 * s, height: 1.6 * s))
        }
        switch kind {
        case .inbox:
            box(2.5, 6, 19, 12)
            line([(8.8, 6), (8.8, 18)])
            line([(15.2, 6), (15.2, 18)])
        case .trips:
            box(4, 3, 16, 5)
            box(4, 16, 16, 5)
            line([(12, 8), (12, 16)])
        case .plus:
            line([(12, 4), (12, 20)])
            line([(4, 12), (20, 12)])
        case .report:
            line([(5, 3), (14, 3), (19, 8), (19, 21), (5, 21)], closed: true)
            line([(14, 3), (14, 8), (19, 8)])
            line([(8.5, 13), (15.5, 13)])
            line([(8.5, 17), (12.5, 17)])
        case .more:
            line([(4, 7), (20, 7)])
            line([(4, 12), (20, 12)])
            line([(4, 17), (14, 17)])
        }
        return p
    }
}

struct WegIcon: View {
    let kind: WegGlyphKind
    var size: CGFloat = 24
    var strong = false

    var body: some View {
        WegGlyph(kind: kind)
            .stroke(style: StrokeStyle(lineWidth: strong ? 2.4 : 1.8, lineCap: .round, lineJoin: .round))
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}
