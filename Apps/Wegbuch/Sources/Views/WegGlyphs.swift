import SwiftUI

/// Eigene Symbole von Wegbuch (feiner Strich aus dem Stil, im Stil Leicht 1,7 pt mit runden Enden; offene Pfeilspitzen).
/// Keine Systemsymbole im Kreis.
/// Gezeichnet auf einem 24er-Raster und auf die Rahmengröße skaliert.
enum WegGlyphKind: Sendable {
    /// Reiter Eingang: aufgeschlagenes Buch mit Mittelstreifen (Markenzeichen „Straßenbuch“).
    case inbox
    /// Reiter Fahrten: Leitpfosten mit Rückstrahler-Band.
    case trips
    /// Reiter Bericht: Blatt mit Eselsohr und Zeilen.
    case report
    /// Reiter Mehr: drei Striche, unten kürzer.
    case more
    case plus
    case check
    case arrowRight
    case play
    case stop
    case pencil
    case gauge
    case lock
    case close
    case share
}

struct WegGlyph: Shape {
    let kind: WegGlyphKind

    func path(in rect: CGRect) -> Path {
        let s = min(rect.width, rect.height) / 24
        let ox = rect.midX - 12 * s
        let oy = rect.midY - 12 * s
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: ox + x * s, y: oy + y * s) }
        var p = Path()
        func poly(_ points: [(CGFloat, CGFloat)], closed: Bool = false) {
            guard let first = points.first else { return }
            p.move(to: pt(first.0, first.1))
            for point in points.dropFirst() { p.addLine(to: pt(point.0, point.1)) }
            if closed { p.closeSubpath() }
        }
        switch kind {
        case .inbox:
            poly([(3, 5), (10.5, 6), (10, 20), (3, 19)], closed: true)
            poly([(21, 5), (13.5, 6), (14, 20), (21, 19)], closed: true)
            poly([(12, 7), (12, 10)])
            poly([(12, 13), (12, 17.5)])
        case .trips:
            poly([(8.5, 21), (10, 3), (14, 3), (15.5, 21)], closed: true)
            poly([(9.6, 8), (14.4, 8)])
            poly([(4, 21), (20, 21)])
        case .report:
            poly([(5, 3), (14, 3), (19, 8), (19, 21), (5, 21)], closed: true)
            poly([(14, 3), (14, 8), (19, 8)])
            poly([(8, 12), (16, 12)])
            poly([(8, 16), (13, 16)])
        case .more:
            poly([(4, 6), (20, 6)])
            poly([(4, 12), (20, 12)])
            poly([(4, 18), (14, 18)])
        case .plus:
            poly([(12, 4), (12, 20)])
            poly([(4, 12), (20, 12)])
        case .check:
            poly([(4, 12.5), (9.5, 18), (20, 6.5)])
        case .arrowRight:
            poly([(3, 12), (20, 12)])
            poly([(13, 5), (20, 12), (13, 19)])
        case .play:
            poly([(6, 4), (19.5, 12), (6, 20)], closed: true)
        case .stop:
            poly([(6, 6), (18, 6), (18, 18), (6, 18)], closed: true)
        case .pencil:
            poly([(4, 20), (4.5, 16), (15.5, 5), (19, 8.5), (8, 19.5)], closed: true)
            poly([(13, 7.5), (16.5, 11)])
        case .gauge:
            // Halbbogen aus Punkten (kein addArc, damit die Richtung eindeutig bleibt) und Zeiger.
            let steps = 12
            let points: [(CGFloat, CGFloat)] = (0...steps).map { i in
                let angle = Double.pi + Double.pi * Double(i) / Double(steps)
                return (12 + 9 * CGFloat(cos(angle)), 17 + 9 * CGFloat(sin(angle)))
            }
            poly(points)
            poly([(12, 17), (16.5, 10.5)])
        case .lock:
            poly([(5, 11), (19, 11), (19, 21), (5, 21)], closed: true)
            poly([(8, 11), (8, 7), (10, 4), (14, 4), (16, 7), (16, 11)])
        case .close:
            poly([(5, 5), (19, 19)])
            poly([(19, 5), (5, 19)])
        case .share:
            poly([(8, 9), (5, 9), (5, 21), (19, 21), (19, 9), (16, 9)])
            poly([(12, 3), (12, 15)])
            poly([(8, 7), (12, 3), (16, 7)])
        }
        return p
    }
}

/// Symbol in Strichstärke und Größe des Stils.
struct WegIcon: View {
    let kind: WegGlyphKind
    var size: CGFloat = 22
    var lineWidth: CGFloat?

    var body: some View {
        // Stil Leicht: einheitliche Strichstärke (höchstens die Stilstärke), runde Enden.
        let requested: CGFloat = lineWidth ?? W.glyphStroke
        let width: CGFloat = W.isLight ? min(requested, W.glyphStroke) : requested
        let cap: CGLineCap = W.isLight ? .round : .square
        let join: CGLineJoin = W.isLight ? .round : .miter
        return WegGlyph(kind: kind)
            .stroke(style: StrokeStyle(lineWidth: width, lineCap: cap, lineJoin: join))
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}
