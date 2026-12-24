import SwiftUI

/// Säule: außen voller Bogen, innen kleine Ecken. Zwei Säulen fassen die Mitte wie Klammern.
struct Pillar: Shape {
    enum Side { case left, right }
    let side: Side
    /// Ecken außen und innen; ohne Angabe im Verhältnis zur Breite.
    var outer: CGFloat?
    var inner: CGFloat?

    func path(in rect: CGRect) -> Path {
        let o = min(outer ?? rect.width / 2, rect.height / 2), i = inner ?? rect.width * 0.204
        let l = side == .left ? o : i, r = side == .left ? i : o
        return UnevenRoundedRectangle(topLeadingRadius: l, bottomLeadingRadius: l, bottomTrailingRadius: r, topTrailingRadius: r,
                                      style: .circular).path(in: rect)
    }
}

/// Der gezeichnete Fernseher: runde Ecken und zwei Beine, die unter die Fläche reichen.
struct TVOutline: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path(roundedRect: rect, cornerRadius: rect.height * 0.19, style: .continuous)
        let leg = rect.height * 0.10
        let feet: [(x: CGFloat, out: CGFloat)] = [(rect.minX + rect.width * 0.25, -1), (rect.minX + rect.width * 0.75, 1)]
        for (x, out) in feet {
            p.move(to: CGPoint(x: x, y: rect.maxY))
            p.addLine(to: CGPoint(x: x + out * leg * 0.35, y: rect.maxY + leg))
        }
        return p
    }
}

/// Fernseher in fester Größe mit beliebigem Inhalt.
struct TVDrawing<Content: View>: View {
    let size: CGSize
    var line: CGFloat = 2.5
    var color: Color = Palette.ink
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
            .frame(width: size.width, height: size.height)
            .overlay(TVOutline().stroke(color, style: StrokeStyle(lineWidth: line, lineCap: .round)).allowsHitTesting(false))
    }
}

/// Die drei Formen von Zapuno: Säule, Scheibe, Säule. Ruhezeichen im Fernseher und Marke.
struct RestMark: View {
    let height: CGFloat
    /// Farblos, wenn der Fernseher nicht antwortet.
    var still = false
    var gray = Palette.idle

    var body: some View {
        HStack(spacing: 0.13 * height) {
            Pillar(side: .left).fill(still ? gray : Palette.markChannel).frame(width: 0.4 * height, height: height)
            Circle().fill(still ? gray : Palette.blue).frame(width: 0.8 * height, height: 0.8 * height)
            Pillar(side: .right).fill(still ? gray : Palette.markTone).frame(width: 0.4 * height, height: height)
        }
        .accessibilityHidden(true)
    }
}

/// Ein Viertel des Steuerrings als Tippfläche.
struct RingQuarter: Shape {
    let direction: Angle
    let hole: CGFloat

    func path(in rect: CGRect) -> Path {
        let mid = CGPoint(x: rect.midX, y: rect.midY)
        let from = direction - .degrees(45), to = direction + .degrees(45)
        var p = Path()
        p.addArc(center: mid, radius: rect.width / 2, startAngle: from, endAngle: to, clockwise: false)
        p.addArc(center: mid, radius: hole, startAngle: to, endAngle: from, clockwise: true)
        p.closeSubpath()
        return p
    }
}
