import SwiftUI

/// Eigene Liniensymbole im 24er-Raster, eckige Enden (keine SF-Symbole im farbigen Kreis).
enum GlyphKind {
    case garage, reports, checklist, profile, walk, camera, share, close, check, dash, chevron, link, plus
}

struct Glyph: View {
    let kind: GlyphKind
    var size: CGFloat = 24
    var lineWidth: CGFloat?

    var body: some View {
        GlyphShape(kind: kind)
            .stroke(style: StrokeStyle(lineWidth: lineWidth ?? Lupe.glyphStroke * size / 24, lineCap: .square, lineJoin: .miter))
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

struct GlyphShape: Shape {
    let kind: GlyphKind

    func path(in rect: CGRect) -> Path {
        let s = min(rect.width, rect.height) / 24
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * s, y: rect.minY + y * s) }
        var path = Path()
        func line(_ points: [(CGFloat, CGFloat)]) {
            guard let first = points.first else { return }
            path.move(to: p(first.0, first.1))
            for pt in points.dropFirst() { path.addLine(to: p(pt.0, pt.1)) }
        }
        func box(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) {
            path.addRect(CGRect(origin: p(x, y), size: CGSize(width: w * s, height: h * s)))
        }
        switch kind {
        case .garage:
            line([(3, 21), (3, 9), (12, 3), (21, 9), (21, 21)])
            line([(7, 21), (7, 12), (17, 12), (17, 21)])
            line([(7, 15), (17, 15)])
            line([(7, 18), (17, 18)])
        case .reports:
            box(7, 3, 12, 15)
            line([(5, 6), (5, 21), (16, 21)])
            line([(10, 8), (16, 8)])
            line([(10, 11), (16, 11)])
            line([(10, 14), (14, 14)])
        case .checklist:
            box(5, 4, 14, 17)
            line([(9, 4), (9, 2.5), (15, 2.5), (15, 4)])
            line([(8, 12), (11, 15), (16, 9)])
        case .profile:
            box(8, 3, 8, 8)
            line([(4, 21), (4, 15), (20, 15), (20, 21)])
        case .walk:
            box(11, 2, 3, 3)
            line([(12, 7), (10, 13), (7, 15)])
            line([(12, 7), (16, 10), (19, 10)])
            line([(10, 13), (14, 16), (13, 22)])
            line([(10, 13), (8, 22)])
        case .camera:
            box(3, 7, 18, 13)
            line([(8, 7), (9.5, 4), (14.5, 4), (16, 7)])
            path.addEllipse(in: CGRect(origin: p(8.5, 9.5), size: CGSize(width: 7 * s, height: 7 * s)))
        case .share:
            line([(12, 15), (12, 3)])
            line([(8, 7), (12, 3), (16, 7)])
            line([(5, 11), (5, 21), (19, 21), (19, 11)])
        case .close:
            line([(5, 5), (19, 19)])
            line([(19, 5), (5, 19)])
        case .check:
            line([(4, 12), (10, 18), (20, 6)])
        case .dash:
            line([(6, 12), (18, 12)])
        case .plus:
            line([(12, 4), (12, 20)])
            line([(4, 12), (20, 12)])
        case .chevron:
            line([(9, 5), (16, 12), (9, 19)])
        case .link:
            line([(10, 14), (14, 10)])
            line([(8, 11), (5, 14), (5, 16), (8, 19), (10, 19), (13, 16)])
            line([(11, 8), (14, 5), (16, 5), (19, 8), (19, 10), (16, 13)])
        }
        return path
    }
}
