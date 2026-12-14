import SwiftUI

/// Eigene Linien-Symbole (1,8 pt, eckige Enden), gezeichnet im 24×24-Raster.
enum MRGlyph {
    case month, bookings, pots, fixed
    case plus, camera, pencil, person, close
    case chevronRight, chevronLeft, chevronDown
    case lock, backspace, search, check, share, doc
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
        func line(_ pts: [(CGFloat, CGFloat)]) {
            guard let first = pts.first else { return }
            p.move(to: pt(first.0, first.1))
            for q in pts.dropFirst() { p.addLine(to: pt(q.0, q.1)) }
        }
        switch glyph {
        case .month:
            // Säulen eines Tagesstreifens
            line([(3, 21), (21, 21)])
            line([(6, 18), (6, 11)])
            line([(10, 18), (10, 5)])
            line([(14, 18), (14, 13)])
            line([(18, 18), (18, 8)])
        case .bookings:
            // Zeilen mit Betragsspalte
            for y in [6.0, 12.0, 18.0] as [CGFloat] {
                line([(3, y), (13, y)])
                line([(16, y), (21, y)])
            }
        case .pots:
            // Glas mit Deckel und Füllstand
            p.addRect(r(7, 2.5, 10, 3))
            line([(8, 5.5), (8, 7.5), (5, 10), (5, 21.5), (19, 21.5), (19, 10), (16, 7.5), (16, 5.5)])
            line([(5, 15), (19, 15)])
        case .fixed:
            // Kalender mit Haken
            p.addRect(r(3, 5, 18, 16))
            line([(3, 9.5), (21, 9.5)])
            line([(8, 2.5), (8, 6.5)])
            line([(16, 2.5), (16, 6.5)])
            line([(8, 15), (11, 18), (16, 12.5)])
        case .plus:
            line([(12, 4), (12, 20)])
            line([(4, 12), (20, 12)])
        case .camera:
            p.addRect(r(2.5, 7, 19, 13))
            line([(8, 7), (9.5, 4), (14.5, 4), (16, 7)])
            p.addEllipse(in: r(8.5, 9.5, 7, 7))
        case .pencil:
            line([(4, 20), (5, 15.5), (16, 4.5), (19.5, 8), (8.5, 19), (4, 20)])
            line([(13.5, 7), (17, 10.5)])
        case .person:
            p.addEllipse(in: r(8, 3.5, 8, 8))
            line([(4, 21), (4, 18), (7, 14.5), (17, 14.5), (20, 18), (20, 21)])
        case .close:
            line([(5, 5), (19, 19)])
            line([(19, 5), (5, 19)])
        case .chevronRight:
            line([(9, 5), (16, 12), (9, 19)])
        case .chevronLeft:
            line([(15, 5), (8, 12), (15, 19)])
        case .chevronDown:
            line([(6, 9), (12, 15), (18, 9)])
        case .lock:
            p.addRect(r(5, 10.5, 14, 10))
            line([(8, 10.5), (8, 7), (10, 4), (14, 4), (16, 7), (16, 10.5)])
        case .backspace:
            line([(8, 5), (21, 5), (21, 19), (8, 19), (2.5, 12), (8, 5)])
            line([(11.5, 9), (17, 15)])
            line([(17, 9), (11.5, 15)])
        case .search:
            p.addEllipse(in: r(3.5, 3.5, 12, 12))
            line([(14, 14), (20.5, 20.5)])
        case .check:
            line([(4, 12.5), (9.5, 18), (20, 6.5)])
        case .share:
            line([(12, 3), (12, 15)])
            line([(7.5, 7.5), (12, 3), (16.5, 7.5)])
            line([(8, 11), (4.5, 11), (4.5, 21), (19.5, 21), (19.5, 11), (16, 11)])
        case .doc:
            line([(5, 2.5), (14.5, 2.5), (19, 7), (19, 21.5), (5, 21.5), (5, 2.5)])
            line([(8.5, 12), (15.5, 12)])
            line([(8.5, 16), (15.5, 16)])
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
            .stroke(style: StrokeStyle(lineWidth: (lineWidth ?? MR.glyphStroke) * side / 24 * 1.2, lineCap: .square, lineJoin: .miter))
            .frame(width: side, height: side)
            .accessibilityHidden(true)
    }
}
