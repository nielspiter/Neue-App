import SwiftUI

/// Eigene Zeichen der Leiste, abgeleitet vom Band der Kilometer. Gezeichnet auf einem 24er-Raster.
enum WegGlyphKind: Sendable {
    /// Eingang: ein Stück, links gefüllt.
    case inbox
    /// Fahrten: zwei Stücke untereinander mit ihren Zeilen.
    case trips
    case plus
    /// Bericht: drei verschieden lange Balken.
    case report
    case more
}

struct WegGlyph: Shape {
    let kind: WegGlyphKind

    func path(in rect: CGRect) -> Path {
        let s: CGFloat = min(rect.width, rect.height) / 24
        let ox: CGFloat = rect.midX - 12 * s
        let oy: CGFloat = rect.midY - 12 * s
        var p = Path()
        func line(_ x1: CGFloat, _ y1: CGFloat, _ x2: CGFloat, _ y2: CGFloat) {
            p.move(to: CGPoint(x: ox + x1 * s, y: oy + y1 * s))
            p.addLine(to: CGPoint(x: ox + x2 * s, y: oy + y2 * s))
        }
        func box(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ r: CGFloat) {
            let frame = CGRect(x: ox + x * s, y: oy + y * s, width: w * s, height: h * s)
            p.addRoundedRect(in: frame, cornerSize: CGSize(width: r * s, height: r * s))
        }
        switch kind {
        case .inbox:
            box(2.5, 6.5, 19, 11, 3)
        case .trips:
            box(3.5, 3, 6.5, 7.5, 2.2)
            box(3.5, 13.5, 6.5, 7.5, 2.2)
            line(14, 6.8, 21, 6.8)
            line(14, 17.2, 21, 17.2)
        case .plus:
            line(12, 4.5, 12, 19.5)
            line(4.5, 12, 19.5, 12)
        case .report:
            box(3, 4, 18, 4, 1.8)
            box(3, 10, 11, 4, 1.8)
            box(3, 16, 15, 4, 1.8)
        case .more:
            for x in [5.5, 12, 18.5] as [CGFloat] { box(x - 1.3, 10.7, 2.6, 2.6, 1.3) }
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
            .stroke(style: StrokeStyle(lineWidth: strong ? 2.2 : 1.7, lineCap: .round, lineJoin: .round))
            .frame(width: size, height: size)
            .overlay {
                if kind == .inbox {
                    // Gefüllter Anfang des Stücks.
                    RoundedRectangle(cornerRadius: size / 24, style: .continuous)
                        .frame(width: size * 7 / 24, height: size * 5.4 / 24)
                        .offset(x: -size * 3.2 / 24)
                }
            }
            .accessibilityHidden(true)
    }
}
