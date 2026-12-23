import SwiftUI

/// Eigene Linien-Symbole (1,5 pt, runde Enden), gezeichnet im 24×24-Raster (Formen aus `entwuerfe/gen.py → P`).
enum MRGlyph {
    case month, bookings, pots, fixed
    case plus, camera, pencil, person, close
    case chevronRight, chevronLeft, chevronDown
    case lock, backspace, search, check, share, doc, eye, eyeOff
}

struct MRGlyphShape: Shape {
    let glyph: MRGlyph

    func path(in rect: CGRect) -> Path {
        let s = min(rect.width, rect.height) / 24
        let ox = rect.midX - 12 * s
        let oy = rect.midY - 12 * s
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: ox + x * s, y: oy + y * s) }
        func r(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> CGRect {
            CGRect(x: ox + x * s, y: oy + y * s, width: w * s, height: h * s)
        }
        var p = Path()
        func line(_ pts: [(CGFloat, CGFloat)], closed: Bool = false) {
            guard let first = pts.first else { return }
            p.move(to: pt(first.0, first.1))
            for q in pts.dropFirst() { p.addLine(to: pt(q.0, q.1)) }
            if closed { p.closeSubpath() }
        }
        func circle(_ cx: CGFloat, _ cy: CGFloat, _ radius: CGFloat) {
            p.addEllipse(in: r(cx - radius, cy - radius, radius * 2, radius * 2))
        }
        switch glyph {
        case .month:
            // Die Monatsrampe: fallende Linie mit Punkt für heute
            line([(4, 6), (10, 9.5), (14.5, 14)])
            circle(16.3, 15.6, 2.2)
            line([(4, 19.5), (20, 19.5)])
        case .bookings:
            line([(5, 7), (19, 7)])
            line([(5, 12), (19, 12)])
            line([(5, 17), (14, 17)])
        case .pots:
            // Glas mit Hals und runden Schultern
            line([(8, 4), (16, 4)])
            p.move(to: pt(9, 4))
            p.addLine(to: pt(9, 7))
            p.addLine(to: pt(7, 9.5))
            p.addLine(to: pt(7, 19))
            p.addQuadCurve(to: pt(8, 20), control: pt(7, 20))
            p.addLine(to: pt(16, 20))
            p.addQuadCurve(to: pt(17, 19), control: pt(17, 20))
            p.addLine(to: pt(17, 9.5))
            p.addLine(to: pt(15, 7))
            p.addLine(to: pt(15, 4))
            line([(7, 14), (17, 14)])
        case .fixed:
            // Kalenderblatt
            p.addRoundedRect(in: r(5, 6, 14, 13), cornerSize: CGSize(width: 1.5 * s, height: 1.5 * s))
            line([(5, 10), (19, 10)])
            line([(9, 3.5), (9, 7.5)])
            line([(15, 3.5), (15, 7.5)])
        case .plus:
            line([(12, 5), (12, 19)])
            line([(5, 12), (19, 12)])
        case .camera:
            line([(4, 8.5), (7.2, 8.5), (9, 6), (15, 6), (16.8, 8.5), (20, 8.5), (20, 19), (4, 19)], closed: true)
            circle(12, 13.3, 3.2)
        case .pencil:
            line([(5, 19), (8.5, 19), (18, 9.5), (14.5, 6), (5, 15.5)], closed: true)
        case .person:
            circle(12, 8, 3.5)
            p.move(to: pt(5.5, 20))
            p.addQuadCurve(to: pt(12, 15), control: pt(6.6, 15))
            p.addQuadCurve(to: pt(18.5, 20), control: pt(17.4, 15))
        case .close:
            line([(7, 7), (17, 17)])
            line([(17, 7), (7, 17)])
        case .chevronRight:
            line([(10, 7), (15, 12), (10, 17)])
        case .chevronLeft:
            line([(14.5, 6.5), (9, 12), (14.5, 17.5)])
        case .chevronDown:
            line([(7, 10), (12, 15), (17, 10)])
        case .lock:
            p.addRoundedRect(in: r(7, 11, 10, 8), cornerSize: CGSize(width: 1.5 * s, height: 1.5 * s))
            p.move(to: pt(9.5, 11))
            p.addLine(to: pt(9.5, 8.5))
            p.addQuadCurve(to: pt(12, 6), control: pt(9.5, 6))
            p.addQuadCurve(to: pt(14.5, 8.5), control: pt(14.5, 6))
            p.addLine(to: pt(14.5, 11))
        case .backspace:
            line([(20, 7), (9.5, 7), (5, 12), (9.5, 17), (20, 17)], closed: true)
            line([(12, 10), (16, 14)])
            line([(16, 10), (12, 14)])
        case .search:
            circle(10.8, 10.8, 6.2)
            line([(19.5, 19.5), (15.2, 15.2)])
        case .check:
            line([(6, 12.5), (10, 16.5), (18, 8)])
        case .share:
            line([(12, 4), (12, 15)])
            line([(8, 8), (12, 4), (16, 8)])
            line([(6, 13), (6, 19), (18, 19), (18, 13)])
        case .doc:
            line([(7, 4), (14, 4), (18, 8), (18, 20), (7, 20)], closed: true)
            line([(14, 4), (14, 8), (18, 8)])
        case .eye, .eyeOff:
            p.move(to: pt(3, 12))
            p.addQuadCurve(to: pt(21, 12), control: pt(12, 1.5))
            p.addQuadCurve(to: pt(3, 12), control: pt(12, 22.5))
            circle(12, 12, 2.8)
            if glyph == .eyeOff { line([(5, 19.5), (19, 4.5)]) }
        }
        return p
    }
}

/// Symbol in Textfarbe; Größe skaliert mit Dynamic Type.
struct MRIcon: View {
    let glyph: MRGlyph
    var size: CGFloat = 22
    var lineWidth: CGFloat?
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1

    var body: some View {
        let side = size * min(scale, 1.5)
        MRGlyphShape(glyph: glyph)
            .stroke(style: StrokeStyle(lineWidth: (lineWidth ?? MR.glyphStroke) * side / 24 * 1.1, lineCap: .round, lineJoin: .round))
            .frame(width: side, height: side)
            .accessibilityHidden(true)
    }
}
