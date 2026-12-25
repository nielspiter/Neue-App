import SwiftUI
import PhotoCore

/// Maße der Zeichnung (getestet): 1 = Kopfhöhe, Ursprung am Kinn, x nach rechts, y nach unten.
struct FigureLayout: Equatable {
    let center: CGFloat
    let chin: CGFloat
    let head: CGFloat

    init(_ size: CGSize) {
        center = size.width / 2
        chin = size.height * 0.64
        head = min(size.height, size.width) * 0.56
    }

    func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
        CGPoint(x: center + x * head, y: chin + y * head)
    }
}

/// Eine Linie mit zwei Griffen; zwischen zwei solchen Linien liegen die Haare.
private struct Strand {
    /// Start, erster Griff, zweiter Griff, Ende, je x und y.
    let values: [CGFloat]

    /// Innen und außen treffen sich hinter dem Ohr in einer Spitze, sonst endet das Haar in einer Schnittkante.
    static let parting = (inner: Strand(values: [-0.07, -0.845, 0.10, -0.85, 0.285, -0.77, 0.375, -0.41]),
                          outer: Strand(values: [-0.045, -1.0, 0.22, -1.05, 0.455, -0.90, 0.375, -0.41]))
    static let partingLeft = (inner: Strand(values: [-0.07, -0.845, -0.20, -0.82, -0.315, -0.72, -0.375, -0.41]),
                              outer: Strand(values: [-0.045, -1.0, -0.24, -1.03, -0.45, -0.88, -0.375, -0.41]))

    /// Haar hinter dem Ohr bis auf die Schulter; `side` 1 = rechts, -1 = links.
    static func behind(_ side: CGFloat) -> (inner: Strand, outer: Strand) {
        (Strand(values: [0.30 * side, -0.44, 0.26 * side, -0.26, 0.19 * side, -0.12, 0.18 * side, 0.10]),
         Strand(values: [0.385 * side, -0.44, 0.45 * side, -0.22, 0.41 * side, -0.02, 0.27 * side, 0.13]))
    }

    func mixed(with other: Strand, _ share: CGFloat) -> Strand {
        Strand(values: zip(values, other.values).map { $0 + ($1 - $0) * share })
    }

    private func point(_ index: Int, _ layout: FigureLayout) -> CGPoint {
        layout.point(values[index * 2], values[index * 2 + 1])
    }

    func line(_ layout: FigureLayout) -> Path {
        var path = Path()
        path.move(to: point(0, layout))
        path.addCurve(to: point(3, layout), control1: point(1, layout), control2: point(2, layout))
        return path
    }

    /// Fläche zwischen dieser und der äußeren Linie.
    func area(to outer: Strand, _ layout: FigureLayout) -> Path {
        var path = line(layout)
        path.addLine(to: outer.point(3, layout))
        path.addCurve(to: outer.point(0, layout), control1: outer.point(2, layout), control2: outer.point(1, layout))
        path.closeSubpath()
        return path
    }
}

/// Ruhige Zeichnung ohne Gesichtszüge: Haaransatz, Hals und Schultern, darüber liegt das Tuch in der gewählten Farbe.
/// Sie zeigt, wo das eigene Foto hinkommt, und stellt niemanden dar. Das Haar hat die im Fragebogen angegebene Farbe.
struct FigureStage: View {
    /// Eine Farbe oder mehrere nebeneinander.
    let colors: [UInt32]
    let size: CGSize
    var hair: UInt32 = FigureStage.ownHair

    /// Heller Grund, auch in der dunklen Ansicht: Farben beurteilt man vor hellem Grau.
    static let ground: UInt32 = 0xECEEF1
    private static let skin = Color(hex: 0xF6F0EC)
    private static let ink = Color(hex: 0x16161A)

    static var ownHair: UInt32 { SelfHints(answers: OnboardingStore.load()).hair?.swatch ?? 0xB3A698 }

    var body: some View {
        let layout = FigureLayout(size)
        ZStack(alignment: .topLeading) {
            Color(hex: Self.ground)
            Canvas { context, _ in
                Self.drawBack(context, layout, hair: Color(hex: hair))
                Self.drawNeck(context, layout)
                Self.drawHead(context, layout)
                Self.drawHair(context, layout, hair: Color(hex: hair))
            }
            ShawlCloth(colors: colors, layout: layout)
        }
        .frame(width: size.width, height: size.height)
        .accessibilityHidden(true)
    }

    // MARK: Zeichnen

    private static func outline(_ width: CGFloat) -> StrokeStyle {
        StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round)
    }

    private static func drawBack(_ context: GraphicsContext, _ layout: FigureLayout, hair: Color) {
        for side in [CGFloat(1), CGFloat(-1)] {
            let bundle = Strand.behind(side)
            let area = bundle.inner.area(to: bundle.outer, layout)
            context.fill(area, with: .color(hair))
            context.fill(area, with: .color(.black.opacity(0.12)))
            for index in 1..<7 {
                let isLight = index % 3 == 0
                let line = bundle.inner.mixed(with: bundle.outer, CGFloat(index) / 7).line(layout)
                context.stroke(line, with: .color(isLight ? .white.opacity(0.22) : .black.opacity(0.18)), style: outline(0.9))
            }
            context.stroke(bundle.outer.line(layout), with: .color(ink.opacity(0.3)), style: outline(1))
        }
    }

    private static func drawNeck(_ context: GraphicsContext, _ layout: FigureLayout) {
        var neck = Path()
        neck.move(to: layout.point(-0.195, -0.16))
        neck.addCurve(to: layout.point(-0.20, 0.10), control1: layout.point(-0.185, -0.02), control2: layout.point(-0.185, 0.05))
        neck.addCurve(to: layout.point(-0.62, 0.28), control1: layout.point(-0.23, 0.17), control2: layout.point(-0.42, 0.22))
        neck.addLine(to: layout.point(-0.62, 0.5))
        neck.addLine(to: layout.point(0.62, 0.5))
        neck.addLine(to: layout.point(0.62, 0.28))
        neck.addCurve(to: layout.point(0.20, 0.10), control1: layout.point(0.42, 0.22), control2: layout.point(0.23, 0.17))
        neck.addCurve(to: layout.point(0.195, -0.16), control1: layout.point(0.185, 0.05), control2: layout.point(0.185, -0.02))
        neck.closeSubpath()
        context.fill(neck, with: .color(skin))
        context.stroke(neck, with: .color(ink.opacity(0.5)), style: outline(1.3))

        var shade = Path()
        shade.move(to: layout.point(-0.195, -0.13))
        shade.addCurve(to: layout.point(0.195, -0.13), control1: layout.point(-0.10, 0.02), control2: layout.point(0.10, 0.02))
        shade.addLine(to: layout.point(0.19, -0.01))
        shade.addCurve(to: layout.point(-0.19, 0.03), control1: layout.point(0.10, 0.09), control2: layout.point(-0.08, 0.10))
        shade.closeSubpath()
        context.fill(shade, with: .color(ink.opacity(0.06)))

        for side in [CGFloat(1), CGFloat(-1)] {
            var tendon = Path()
            tendon.move(to: layout.point(0.13 * side, 0.05))
            tendon.addCurve(to: layout.point(0.03 * side, 0.24), control1: layout.point(0.10 * side, 0.14), control2: layout.point(0.06 * side, 0.20))
            context.stroke(tendon, with: .color(ink.opacity(0.2)), style: outline(1.2))
        }
    }

    private static func drawHead(_ context: GraphicsContext, _ layout: FigureLayout) {
        for side in [CGFloat(1), CGFloat(-1)] {
            var ear = Path()
            ear.move(to: layout.point(0.325 * side, -0.50))
            ear.addCurve(to: layout.point(0.375 * side, -0.36), control1: layout.point(0.40 * side, -0.56), control2: layout.point(0.41 * side, -0.44))
            ear.addCurve(to: layout.point(0.305 * side, -0.29), control1: layout.point(0.36 * side, -0.31), control2: layout.point(0.335 * side, -0.28))
            context.fill(ear, with: .color(skin))
            context.stroke(ear, with: .color(ink.opacity(0.5)), style: outline(1.3))
        }
        var face = Path()
        face.move(to: layout.point(-0.335, -0.50))
        face.addCurve(to: layout.point(-0.225, -0.135), control1: layout.point(-0.335, -0.36), control2: layout.point(-0.30, -0.24))
        face.addCurve(to: layout.point(0, 0), control1: layout.point(-0.16, -0.05), control2: layout.point(-0.08, 0))
        face.addCurve(to: layout.point(0.225, -0.135), control1: layout.point(0.08, 0), control2: layout.point(0.16, -0.05))
        face.addCurve(to: layout.point(0.335, -0.50), control1: layout.point(0.30, -0.24), control2: layout.point(0.335, -0.36))
        face.addCurve(to: layout.point(-0.07, -0.86), control1: layout.point(0.33, -0.76), control2: layout.point(0.14, -0.88))
        face.addCurve(to: layout.point(-0.335, -0.50), control1: layout.point(-0.24, -0.84), control2: layout.point(-0.335, -0.70))
        face.closeSubpath()
        context.fill(face, with: .color(skin))
        context.stroke(face, with: .color(ink.opacity(0.55)), style: outline(1.4))
    }

    private static func drawHair(_ context: GraphicsContext, _ layout: FigureLayout, hair: Color) {
        for bundle in [Strand.parting, Strand.partingLeft] {
            context.fill(bundle.inner.area(to: bundle.outer, layout), with: .color(hair))
            for index in 1..<15 {
                let isLight = index % 4 == 0
                let dark = [0.10, 0.20, 0.14][index % 3]
                let line = bundle.inner.mixed(with: bundle.outer, CGFloat(index) / 15).line(layout)
                context.stroke(line, with: .color(isLight ? .white.opacity(0.34) : .black.opacity(dark)), style: outline(isLight ? 1.1 : 0.9))
            }
            context.stroke(bundle.outer.line(layout), with: .color(ink.opacity(0.3)), style: outline(1))
        }
    }
}

/// Umriss des Tuchs: liegt auf den Schultern und fällt vorn unter dem Hals.
struct ShawlShape: Shape {
    let layout: FigureLayout

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: layout.point(0, 0.36).y))
        path.addCurve(to: layout.point(-0.265, 0.035), control1: layout.point(-0.72, 0.27), control2: layout.point(-0.42, 0.20))
        path.addCurve(to: layout.point(0.265, 0.035), control1: layout.point(-0.20, 0.30), control2: layout.point(0.20, 0.30))
        path.addCurve(to: CGPoint(x: rect.maxX, y: layout.point(0, 0.36).y),
                      control1: layout.point(0.42, 0.20), control2: layout.point(0.72, 0.27))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// Das Tuch der Zeichnung: Farbe, weicher Fall vom Hals nach unten und dasselbe Gewebe wie die Streifen.
private struct ShawlCloth: View {
    let colors: [UInt32]
    let layout: FigureLayout

    var body: some View {
        let shape = ShawlShape(layout: layout)
        HStack(spacing: 0) {
            ForEach(Array(colors.enumerated()), id: \.offset) { _, color in Color(hex: color) }
        }
        .overlay {
            Canvas { context, _ in Self.drawFolds(context, layout) }
        }
        .overlay { Weave() }
        .clipShape(shape)
        .shadow(color: .black.opacity(0.25), radius: 5, y: -1)
        .animation(.easeInOut(duration: 0.2), value: colors)
    }

    private static func drawFolds(_ context: GraphicsContext, _ layout: FigureLayout) {
        var soft = context
        soft.addFilter(.blur(radius: 3.5))
        for index in 0..<4 {
            let step = CGFloat(index)
            let x = 0.30 + 0.13 * step
            let y = 0.09 + 0.045 * step
            let sag = 0.41 + 0.15 * step
            let light = sagging(layout, x: x, y: y, sag: sag)
            let dark = sagging(layout, x: x, y: y + 0.012, sag: sag + 0.05)
            soft.stroke(light, with: .color(.white.opacity(0.20 - 0.03 * Double(index))), lineWidth: layout.head * 0.045)
            soft.stroke(dark, with: .color(.black.opacity(0.26 - 0.04 * Double(index))), lineWidth: layout.head * 0.035)
        }
        for side in [CGFloat(1), CGFloat(-1)] {
            for index in 0..<3 {
                let step = CGFloat(index)
                var fold = Path()
                fold.move(to: layout.point(side * (0.36 + 0.12 * step), 0.13 + 0.05 * step))
                fold.addQuadCurve(to: layout.point(side * (0.70 + 0.2 * step), 0.95), control: layout.point(side * (0.62 + 0.12 * step), 0.34))
                let shade: Color = index == 1 ? .white : .black
                soft.stroke(fold, with: .color(shade.opacity(0.13)), lineWidth: layout.head * 0.06)
            }
        }
        // Helle Kante am Hals, damit der Stoff eine Dicke hat.
        var edge = Path()
        edge.move(to: layout.point(-0.265, 0.035))
        edge.addCurve(to: layout.point(0.265, 0.035), control1: layout.point(-0.20, 0.30), control2: layout.point(0.20, 0.30))
        context.stroke(edge, with: .color(.white.opacity(0.35)), lineWidth: 3)
    }

    private static func sagging(_ layout: FigureLayout, x: CGFloat, y: CGFloat, sag: CGFloat) -> Path {
        var path = Path()
        path.move(to: layout.point(-x, y))
        path.addCurve(to: layout.point(x, y), control1: layout.point(-x * 0.72, sag), control2: layout.point(x * 0.72, sag))
        return path
    }
}
