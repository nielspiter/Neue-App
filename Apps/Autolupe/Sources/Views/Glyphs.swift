import SwiftUI

/// Eigene Liniensymbole im 24er-Raster mit runden Enden.
enum GlyphKind {
    case garage, reports, checklist, profile, walk, camera, close, check, dash, chevron, back, link, plus
}

struct Glyph: View {
    let kind: GlyphKind
    var size: CGFloat = 24
    var lineWidth: CGFloat?

    var body: some View {
        GlyphShape(kind: kind)
            .stroke(style: StrokeStyle(lineWidth: lineWidth ?? 2 * size / 24, lineCap: .round, lineJoin: .round))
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
            line([(3.5, 20), (3.5, 9.5), (12, 4), (20.5, 9.5), (20.5, 20)])
            line([(7.5, 20), (7.5, 12), (16.5, 12), (16.5, 20)])
            line([(7.5, 16), (16.5, 16)])
        case .reports:
            path.addRoundedRect(in: CGRect(origin: p(4.5, 3.5), size: CGSize(width: 15 * s, height: 17 * s)),
                                cornerSize: CGSize(width: 2.5 * s, height: 2.5 * s))
            line([(8.5, 8.5), (15.5, 8.5)])
            line([(8.5, 12.5), (15.5, 12.5)])
            line([(8.5, 16.5), (12.5, 16.5)])
        case .checklist:
            line([(3.5, 6.5), (5.3, 8.3), (8.5, 5)])
            line([(3.5, 16.5), (5.3, 18.3), (8.5, 15)])
            line([(12, 7), (20.5, 7)])
            line([(12, 17), (20.5, 17)])
        case .profile:
            path.addEllipse(in: CGRect(origin: p(8, 4.5), size: CGSize(width: 8 * s, height: 8 * s)))
            path.move(to: p(4.5, 20.5))
            path.addCurve(to: p(19.5, 20.5), control1: p(5.5, 13), control2: p(18.5, 13))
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
        case .back:
            line([(15, 5), (8, 12), (15, 19)])
        case .link:
            line([(10, 14), (14, 10)])
            line([(8, 11), (5, 14), (5, 16), (8, 19), (10, 19), (13, 16)])
            line([(11, 8), (14, 5), (16, 5), (19, 8), (19, 10), (16, 13)])
        }
        return path
    }
}
