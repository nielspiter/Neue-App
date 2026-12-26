import SwiftUI

/// Eigene Linien-Symbole (runde Enden), gezeichnet im 24×24-Raster.
enum MRGlyph {
    case month, bookings, pots, fixed
    case plus, camera, pencil, person, close
    case chevronRight, chevronLeft, chevronDown
    case backspace, search, check, doc, eye, eyeOff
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
            line([(6, 6), (18, 18)])
            line([(18, 6), (6, 18)])
        case .chevronRight:
            line([(10, 7), (15, 12), (10, 17)])
        case .chevronLeft:
            line([(14.5, 6.5), (9, 12), (14.5, 17.5)])
        case .chevronDown:
            line([(7, 10), (12, 15), (17, 10)])
        case .backspace:
            line([(20, 7), (9.5, 7), (5, 12), (9.5, 17), (20, 17)], closed: true)
            line([(12, 10), (16, 14)])
            line([(16, 10), (12, 14)])
        case .search:
            circle(10.8, 10.8, 6.2)
            line([(19.5, 19.5), (15.2, 15.2)])
        case .check:
            line([(6, 12.5), (10, 16.5), (18, 8)])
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

/// Symbol in Textfarbe, feste Größe, bei sehr großer Schrift eine zweite.
struct MRIcon: View {
    let glyph: MRGlyph
    var size: CGFloat = 24
    var large: CGFloat?
    /// Strichstärke im 24er-Raster.
    var lineWidth: CGFloat = 1.65
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let side = typeSize.isAccessibilitySize ? large ?? size : size
        MRGlyphShape(glyph: glyph)
            .stroke(style: StrokeStyle(lineWidth: lineWidth * side / 24, lineCap: .round, lineJoin: .round))
            .frame(width: side, height: side)
            .accessibilityHidden(true)
    }
}

/// Symbol als Teil eines Textes („Ist das dein Gehalt? ⌄“): bricht mit dem letzten Wort um und nimmt dessen Farbe an.
@MainActor
enum MRInline {
    static func chevron(_ typeSize: DynamicTypeSize) -> Text {
        let side: CGFloat = typeSize.isAccessibilitySize ? 24 : 14
        return Text(verbatim: "\u{00A0}") + Text(Image(uiImage: image(side)))
    }

    /// Drei Punkte statt eines großen Betrags am Anfang eines Satzes: auf der Mitte der Kleinbuchstaben, ab derselben Kante wie die
    /// Punkte der großen Zahl. Das Leerzeichen hält die Zeile so hoch wie mit dem Betrag.
    static func mask(words: MRType, amount: MRType, _ typeSize: DynamicTypeSize) -> Text {
        let font = words.face.ui(words.metrics(typeSize).size)
        let side = (font.pointSize * 0.375).rounded()
        let size = CGSize(width: MRMask.lead + 5 * side, height: (font.xHeight + side) / 2)
        let dots = UIGraphicsImageRenderer(size: size).image { context in
            for i in 0..<3 { context.cgContext.fillEllipse(in: CGRect(x: MRMask.lead + CGFloat(2 * i) * side, y: 0, width: side, height: side)) }
        }
        .withRenderingMode(.alwaysTemplate)
        return Text(Image(uiImage: dots)) + Text(verbatim: "\u{00A0}").font(amount.font(typeSize))
    }

    /// Nur so hoch wie der Pfeil über der Grundlinie: Ein volles Quadrat machte die Textzeile höher.
    private static func image(_ side: CGFloat) -> UIImage {
        let box = CGRect(x: 0, y: 0, width: side, height: side)
        let unit = side / 14
        return UIGraphicsImageRenderer(size: CGSize(width: side, height: 8 * unit)).image { context in
            context.cgContext.translateBy(x: 0, y: -4 * unit)
            context.cgContext.addPath(MRGlyphShape(glyph: .chevronDown).path(in: box).cgPath)
            context.cgContext.setLineWidth(2 * side / 24)
            context.cgContext.setLineCap(.round)
            context.cgContext.setLineJoin(.round)
            context.cgContext.strokePath()
        }
        .withRenderingMode(.alwaysTemplate)
    }
}
