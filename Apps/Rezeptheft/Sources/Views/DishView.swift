import SwiftUI
import UIKit

// Gezeichnete Gerichte (Bildwelt Runde 2, entwuerfe/v3/theme-werte.md §7): flache Draufsicht, Gefäß mit feiner Kontur,
// 3–5 Formen je Gericht, Ränder leicht unregelmäßig. Keine Verläufe, kein Glanz, keine Schatten, keine Umrisse um Lebensmittel.
// Zuordnung (Motiv, Farbe, Zufallswert): Sources/Logic/DishArt.swift.

extension SavedRecipe {
    /// Zeichnung dieses Rezepts: beim Prüfen festgelegtes Motiv, sonst aus Titel und Zutaten, sonst fest aus der Kennung.
    var dishStyle: DishStyle {
        DishArt.style(key: id.uuidString, fixed: dishMotif, title: title, ingredients: ingredients)
    }
}

extension Array where Element == SavedRecipe {
    /// Zeichnungen für eine Liste: benachbarte Rezepte bekommen nie dieselbe Zeichnung.
    var dishStyles: [UUID: DishStyle] {
        let styles = DishArt.avoidingRepeats(map(\.dishStyle))
        var out: [UUID: DishStyle] = [:]
        for (recipe, style) in zip(self, styles) { out[recipe.id] = style }
        return out
    }
}

/// Die Zeichnung selbst, quadratisch, füllt ihren Rahmen.
struct DishDrawing: View {
    let style: DishStyle
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let dark = scheme == .dark
        let current = self.style
        Canvas { context, size in
            DishPainter.draw(current, in: &context, size: size, dark: dark)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }
}

/// Kleines Bild in Listen (34–50 pt): Kachel #EEF0F3, Zeichnung 108 % der Kachel; mit echtem Foto das Foto.
struct DishThumb: View {
    let style: DishStyle
    var photo: Data?
    var size: CGFloat = 44
    var radius: CGFloat = 12

    var body: some View {
        ZStack {
            Palette.soft
            if let photo, let image = UIImage(data: photo) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                DishDrawing(style: style)
                    .frame(width: size * 1.08, height: size * 1.08)
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
        .accessibilityHidden(true)
    }
}

/// Großes Bild (Start, Rezept, Prüfen, Kochmodus-Kopf): Zeichnung ohne Kachel; ein echtes Foto als Kreis-Ausschnitt.
struct DishPlate: View {
    let style: DishStyle
    var photo: Data?
    var size: CGFloat

    var body: some View {
        Group {
            if let photo, let image = UIImage(data: photo) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size * 0.92, height: size * 0.92)
                    .clipShape(Circle())
                    .overlay(Circle().strokeBorder(Palette.card, lineWidth: max(2, size * 0.03)))
                    .frame(width: size, height: size)
            } else {
                DishDrawing(style: style)
                    .frame(width: size, height: size)
            }
        }
        .accessibilityHidden(true)
    }
}

/// Stapel aus zwei Gerichten (Kochbücher): 50 pt, das zweite 24 pt versetzt, dazwischen 2 pt Rand in Grundfarbe.
struct DishStack: View {
    let styles: [DishStyle]
    var size: CGFloat = 50

    var body: some View {
        ZStack(alignment: .leading) {
            if styles.count > 1 {
                DishThumb(style: styles[1], size: size, radius: 13)
                    .offset(x: 24)
            }
            if let first = styles.first {
                DishThumb(style: first, size: size, radius: 13)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(Palette.bg, lineWidth: 2)
                            .padding(-2)
                    )
            } else {
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .fill(Palette.soft)
                    .frame(width: size, height: size)
            }
        }
        .frame(width: size + (styles.count > 1 ? 24 : 0), height: size, alignment: .leading)
        .accessibilityHidden(true)
    }
}

// MARK: - Zeichnen

/// Malt ein Gericht in ein Feld von 100 × 100 Einheiten (wird auf die echte Größe skaliert).
enum DishPainter {
    private static func hex(_ v: UInt32) -> Color {
        Color(.sRGB, red: Double((v >> 16) & 0xFF) / 255, green: Double((v >> 8) & 0xFF) / 255,
              blue: Double(v & 0xFF) / 255, opacity: 1)
    }

    // Farben laut §7 (flach).
    private static let white = hex(0xFFFFFF)
    private static let rim = hex(0xE3E5E9)
    private static let rimDark = hex(0x34363F)
    private static let innerRim = hex(0xEEF0F3)
    private static let bowlInside = hex(0xF3F4F6)
    private static let pan = hex(0x2E3036)
    private static let panInner = hex(0x3A3C43)
    private static let trayInside = hex(0xF1F2F4)
    private static let tomato = hex(0xD9472F)
    private static let tomatoDark = hex(0xB83526)
    private static let yolk = hex(0xF5A21B)
    private static let risotto = hex(0xF2E2B0)
    private static let grain = hex(0xFFF7DD)
    private static let lemon = hex(0xF7D23E)
    private static let lemonLight = hex(0xFBE98A)
    private static let dal = hex(0xE99A2E)
    private static let spinach = hex(0x3F7D38)
    private static let spinachLight = hex(0x4E8B3E)
    private static let herb = hex(0x5E9E4A)
    private static let paprika = hex(0xE04B32)
    private static let zucchini = hex(0x8DBF5A)
    private static let zucchiniLight = hex(0xE3EFC5)
    private static let sweetPotato = hex(0xF08A2E)
    private static let dough = hex(0xE2AE5E)
    private static let doughLight = hex(0xF0CF84)
    private static let cocoa = hex(0x7A4E35)
    private static let berry = hex(0xB8324F)
    private static let mushroom = hex(0xC9A97A)
    private static let pea = hex(0x9CC46A)

    static func draw(_ style: DishStyle, in context: inout GraphicsContext, size: CGSize, dark: Bool) {
        let side = min(size.width, size.height)
        guard side > 0 else { return }
        var c = context
        c.translateBy(x: (size.width - side) / 2, y: (size.height - side) / 2)
        c.scaleBy(x: side / 100, y: side / 100)
        var rng = SplitMix64(seed: style.seed)
        let v = min(max(style.variant, 0), DishArt.variantCount - 1)
        let contour = dark ? rimDark : rim

        switch style.motif {
        case .skillet:
            panVessel(&c)
            var food = rotated(c, rng: &rng)
            skillet(&food, v: v, rng: &rng)
        case .risotto:
            plate(&c, contour: contour)
            var food = rotated(c, rng: &rng)
            risottoFood(&food, v: v, rng: &rng)
        case .dal:
            bowlVessel(&c, contour: contour)
            var food = rotated(c, rng: &rng)
            dalFood(&food, v: v, rng: &rng)
        case .traybake:
            tray(&c, contour: contour)
            traybakeFood(&c, v: v, rng: &rng)
        case .salad:
            plate(&c, contour: contour)
            var food = rotated(c, rng: &rng)
            saladFood(&food, v: v, rng: &rng)
        case .pasta:
            plate(&c, contour: contour)
            var food = rotated(c, rng: &rng)
            pastaFood(&food, v: v, rng: &rng)
        case .soup:
            bowlVessel(&c, contour: contour)
            var food = rotated(c, rng: &rng)
            soupFood(&food, v: v, rng: &rng)
        case .cake:
            plate(&c, contour: contour)
            var food = rotated(c, rng: &rng)
            cakeFood(&food, v: v, rng: &rng)
        case .bread:
            board(&c, contour: contour)
            var food = rotated(c, rng: &rng, range: -25...25)
            breadFood(&food, v: v, rng: &rng)
        case .bowl:
            bowlVessel(&c, contour: contour)
            var food = rotated(c, rng: &rng)
            bowlFood(&food, v: v, rng: &rng)
        case .plain:
            plate(&c, contour: contour)
            cutlery(&c, v: v)
        }
    }

    /// Neutraler Teller: Gabel und Messer liegen gekreuzt, nichts wird als Gericht vorgetäuscht.
    private static func cutlery(_ c: inout GraphicsContext, v: Int) {
        let metal = hex(0xB4BAC4)
        let line = StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round)
        var fork = c
        fork.translateBy(x: 50, y: 50)
        fork.rotate(by: .degrees(-32 - Double(v) * 6))
        var f = Path()
        f.move(to: CGPoint(x: 0, y: 24))
        f.addLine(to: CGPoint(x: 0, y: -6))
        f.move(to: CGPoint(x: -6, y: -22))
        f.addLine(to: CGPoint(x: -6, y: -12))
        f.addQuadCurve(to: CGPoint(x: 6, y: -12), control: CGPoint(x: 0, y: -2))
        f.addLine(to: CGPoint(x: 6, y: -22))
        f.move(to: CGPoint(x: 0, y: -22))
        f.addLine(to: CGPoint(x: 0, y: -8))
        fork.stroke(f, with: .color(metal), style: line)
        var knife = c
        knife.translateBy(x: 50, y: 50)
        knife.rotate(by: .degrees(32 + Double(v) * 6))
        var k = Path()
        k.move(to: CGPoint(x: 0, y: 24))
        k.addLine(to: CGPoint(x: 0, y: -22))
        knife.stroke(k, with: .color(metal), style: line)
        var blade = Path()
        blade.move(to: CGPoint(x: 0, y: -22))
        blade.addQuadCurve(to: CGPoint(x: 0, y: 2), control: CGPoint(x: 9, y: -10))
        blade.closeSubpath()
        knife.fill(blade, with: .color(metal))
    }

    /// Kopie des Zeichenfelds, um die Mitte gedreht (jedes Gericht liegt etwas anders).
    private static func rotated(_ c: GraphicsContext, rng: inout SplitMix64,
                                range: ClosedRange<Double> = 0...360) -> GraphicsContext {
        var copy = c
        copy.translateBy(x: 50, y: 50)
        copy.rotate(by: .degrees(rng.between(range.lowerBound, range.upperBound)))
        copy.translateBy(x: -50, y: -50)
        return copy
    }

    // MARK: Gefäße

    private static func circle(_ x: Double, _ y: Double, _ r: Double) -> Path {
        Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2))
    }

    private static func plate(_ c: inout GraphicsContext, contour: Color) {
        c.fill(circle(50, 50, 48), with: .color(white))
        c.stroke(circle(50, 50, 48), with: .color(contour), lineWidth: 1.2)
        c.stroke(circle(50, 50, 39), with: .color(innerRim), lineWidth: 1.2)
    }

    private static func bowlVessel(_ c: inout GraphicsContext, contour: Color) {
        c.fill(circle(50, 50, 48), with: .color(white))
        c.stroke(circle(50, 50, 48), with: .color(contour), lineWidth: 1.2)
        c.fill(circle(50, 50, 40), with: .color(bowlInside))
    }

    private static func panVessel(_ c: inout GraphicsContext) {
        c.fill(circle(50, 50, 48), with: .color(pan))
        c.fill(circle(50, 50, 42), with: .color(panInner))
    }

    private static func tray(_ c: inout GraphicsContext, contour: Color) {
        let outer = Path(roundedRect: CGRect(x: 4, y: 14, width: 92, height: 72), cornerRadius: 12, style: .continuous)
        c.fill(outer, with: .color(white))
        c.stroke(outer, with: .color(contour), lineWidth: 1.2)
        let inner = Path(roundedRect: CGRect(x: 10, y: 20, width: 80, height: 60), cornerRadius: 8, style: .continuous)
        c.fill(inner, with: .color(trayInside))
    }

    private static func board(_ c: inout GraphicsContext, contour: Color) {
        c.fill(circle(50, 50, 48), with: .color(white))
        c.stroke(circle(50, 50, 48), with: .color(contour), lineWidth: 1.2)
    }

    // MARK: Formen

    /// „Von Hand“: Kreis aus 7–11 Punkten, Radius je Punkt leicht verschoben, mit quadratischen Kurven geglättet.
    private static func blob(_ x: Double, _ y: Double, _ r: Double, jitter: Double = 0.12, points: Int = 9,
                             stretch: Double = 1, rng: inout SplitMix64) -> Path {
        let n = max(7, min(11, points))
        var pts: [CGPoint] = []
        let turn = rng.between(0, Double.pi * 2)
        for i in 0..<n {
            let a = turn + Double(i) / Double(n) * Double.pi * 2
            let rr = r * (1 + rng.between(-jitter, jitter))
            pts.append(CGPoint(x: x + cos(a) * rr * stretch, y: y + sin(a) * rr))
        }
        func mid(_ p: CGPoint, _ q: CGPoint) -> CGPoint { CGPoint(x: (p.x + q.x) / 2, y: (p.y + q.y) / 2) }
        var path = Path()
        path.move(to: mid(pts[n - 1], pts[0]))
        for i in 0..<n {
            path.addQuadCurve(to: mid(pts[i], pts[(i + 1) % n]), control: pts[i])
        }
        path.closeSubpath()
        return path
    }

    /// Blatt (Kräuter, Spinat, Salat): zwei Bögen zwischen zwei Spitzen.
    private static func leaf(_ x: Double, _ y: Double, length: Double, width: Double, angle: Double) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: -length / 2, y: 0))
        p.addQuadCurve(to: CGPoint(x: length / 2, y: 0), control: CGPoint(x: 0, y: -width))
        p.addQuadCurve(to: CGPoint(x: -length / 2, y: 0), control: CGPoint(x: 0, y: width))
        p.closeSubpath()
        let t = CGAffineTransform(translationX: x, y: y).rotated(by: angle)
        return p.applying(t)
    }

    /// Kleines abgerundetes Rechteck (Würfel, Körner), gedreht.
    private static func piece(_ x: Double, _ y: Double, w: Double, h: Double, corner: Double, angle: Double) -> Path {
        let p = Path(roundedRect: CGRect(x: -w / 2, y: -h / 2, width: w, height: h), cornerRadius: corner, style: .continuous)
        return p.applying(CGAffineTransform(translationX: x, y: y).rotated(by: angle))
    }

    /// Punkt auf einem Ring um die Mitte.
    private static func around(_ index: Int, of count: Int, radius: Double, offset: Double = 0) -> (Double, Double) {
        let a = offset + Double(index) / Double(max(1, count)) * Double.pi * 2
        return (50 + cos(a) * radius, 50 + sin(a) * radius)
    }

    private static func herbs(_ c: inout GraphicsContext, count: Int, radius: Double, color: Color, rng: inout SplitMix64) {
        for i in 0..<count {
            let (x, y) = around(i, of: count, radius: radius * rng.between(0.6, 1), offset: rng.between(0, 6.28))
            c.fill(leaf(x, y, length: 6.5, width: 2.6, angle: rng.between(0, 6.28)), with: .color(color))
        }
    }

    private static func lemonSlice(_ c: inout GraphicsContext, _ x: Double, _ y: Double, _ r: Double) {
        c.fill(circle(x, y, r), with: .color(lemon))
        c.fill(circle(x, y, r * 0.8), with: .color(lemonLight))
        var seg = Path()
        for i in 0..<8 {
            let a = Double(i) / 8 * Double.pi * 2
            seg.move(to: CGPoint(x: x, y: y))
            seg.addLine(to: CGPoint(x: x + cos(a) * r * 0.8, y: y + sin(a) * r * 0.8))
        }
        c.stroke(seg, with: .color(lemon), lineWidth: 0.9)
    }

    // MARK: Gerichte

    private static func skillet(_ c: inout GraphicsContext, v: Int, rng: inout SplitMix64) {
        let sauce = [tomato, tomato, spinach][v]
        let spots = [tomatoDark, paprika, spinachLight][v]
        c.fill(blob(50, 50, 36, jitter: 0.06, points: 11, rng: &rng), with: .color(sauce))
        for i in 0..<5 {
            let (x, y) = around(i, of: 5, radius: 24, offset: rng.between(0, 6.28))
            c.fill(blob(x, y, rng.between(3, 5), jitter: 0.2, points: 7, rng: &rng), with: .color(spots))
        }
        let eggs = v == 2 ? 2 : 3
        for i in 0..<eggs {
            let (x, y) = around(i, of: eggs, radius: eggs == 2 ? 13 : 15, offset: rng.between(0, 6.28))
            c.fill(blob(x, y, 10, jitter: 0.14, points: 9, rng: &rng), with: .color(white))
            c.fill(circle(x + rng.between(-1, 1), y + rng.between(-1, 1), 4.4), with: .color(yolk))
        }
        herbs(&c, count: 4, radius: 30, color: herb, rng: &rng)
    }

    private static func risottoFood(_ c: inout GraphicsContext, v: Int, rng: inout SplitMix64) {
        let base = [risotto, hex(0xF5D27A), mushroom][v]
        c.fill(blob(50, 51, 32, jitter: 0.07, points: 11, rng: &rng), with: .color(base))
        // Cremiger Rand: ein zweiter, hellerer Fleck in der Mitte.
        c.fill(blob(49, 51, 23, jitter: 0.12, points: 9, rng: &rng), with: .color(grain.opacity(0.45)))
        // Körner auf vier Ringen, dicht und in alle Richtungen: als Reis erkennbar, nicht als Klecks.
        for ring in 0..<4 {
            let radius = 5.0 + Double(ring) * 7.2
            let count = 5 + ring * 6
            for i in 0..<count {
                let (x, y) = around(i, of: count, radius: radius + rng.between(-1.8, 1.8), offset: rng.between(-0.12, 0.12))
                c.fill(piece(x, y, w: 5.0, h: 2.1, corner: 1.05, angle: rng.between(0, 3.14)), with: .color(grain))
            }
        }
        // Parmesanspäne
        for i in 0..<3 {
            let (x, y) = around(i, of: 3, radius: 15, offset: 1.2 + rng.between(-0.3, 0.3))
            c.fill(leaf(x, y, length: 9, width: 2.6, angle: rng.between(0, 3.14)), with: .color(doughLight))
        }
        if v == 2 {
            for i in 0..<3 {
                let (x, y) = around(i, of: 3, radius: 14, offset: rng.between(0, 6.28))
                c.fill(blob(x, y, 4.5, jitter: 0.15, points: 7, rng: &rng), with: .color(hex(0x8C6A45)))
            }
        } else {
            lemonSlice(&c, 66, 36, 9)
        }
        herbs(&c, count: 3, radius: 22, color: herb, rng: &rng)
    }

    private static func dalFood(_ c: inout GraphicsContext, v: Int, rng: inout SplitMix64) {
        let base = [dal, hex(0xF2C14E), tomato][v]
        c.fill(blob(50, 50, 34, jitter: 0.05, points: 11, rng: &rng), with: .color(base))
        c.fill(blob(43, 45, 7, jitter: 0.2, points: 8, rng: &rng), with: .color(white))
        for i in 0..<3 {
            let (x, y) = around(i, of: 3, radius: 18, offset: rng.between(0, 6.28))
            c.fill(leaf(x, y, length: 13, width: 5, angle: rng.between(0, 6.28)), with: .color(i == 1 ? spinachLight : spinach))
        }
        herbs(&c, count: 4, radius: 26, color: herb, rng: &rng)
    }

    private static func traybakeFood(_ c: inout GraphicsContext, v: Int, rng: inout SplitMix64) {
        // Feste Reihen, leicht verrückt: Süßkartoffel, Zucchini, Paprika, Feta.
        let cubes = [sweetPotato, hex(0xF2C14E), sweetPotato][v]
        for i in 0..<6 {
            let x = 20 + Double(i % 3) * 22 + rng.between(-3, 3)
            let y = 32 + Double(i / 3) * 30 + rng.between(-3, 3)
            c.fill(piece(x, y, w: 9, h: 8, corner: 2.4, angle: rng.between(-0.5, 0.5)), with: .color(cubes))
        }
        for i in 0..<4 {
            let x = 30 + Double(i % 2) * 24 + rng.between(-3, 3)
            let y = 44 + Double(i / 2) * 14 + rng.between(-2, 2)
            c.fill(circle(x, y, 6), with: .color(zucchini))
            c.fill(circle(x, y, 4.2), with: .color(zucchiniLight))
        }
        for i in 0..<3 {
            let x = 26 + Double(i) * 24 + rng.between(-3, 3)
            c.fill(piece(x, 72 + rng.between(-2, 2), w: 12, h: 3.6, corner: 1.8, angle: rng.between(-0.6, 0.6)),
                   with: .color(v == 2 ? tomato : paprika))
        }
        if v != 1 {
            c.fill(piece(50 + rng.between(-4, 4), 50, w: 14, h: 11, corner: 2, angle: rng.between(-0.3, 0.3)), with: .color(white))
        }
        for i in 0..<4 {
            c.fill(leaf(18 + Double(i) * 20 + rng.between(-2, 2), 26 + rng.between(0, 46), length: 6, width: 2.4,
                        angle: rng.between(0, 6.28)), with: .color(herb))
        }
    }

    private static func saladFood(_ c: inout GraphicsContext, v: Int, rng: inout SplitMix64) {
        let greens = [[spinachLight, zucchini, spinach], [zucchini, pea, spinachLight], [spinach, spinachLight, zucchini]][v]
        for i in 0..<9 {
            let (x, y) = around(i, of: 9, radius: rng.between(8, 24), offset: rng.between(0, 6.28))
            c.fill(leaf(x, y, length: rng.between(16, 22), width: rng.between(6, 8), angle: rng.between(0, 6.28)),
                   with: .color(greens[i % 3]))
        }
        for i in 0..<4 {
            let (x, y) = around(i, of: 4, radius: 16, offset: rng.between(0, 6.28))
            c.fill(circle(x, y, 4.6), with: .color(v == 1 ? sweetPotato : tomato))
        }
        for i in 0..<3 {
            let (x, y) = around(i, of: 3, radius: 9, offset: rng.between(0, 6.28))
            c.fill(piece(x, y, w: 6, h: 6, corner: 1.2, angle: rng.between(0, 1.5)), with: .color(white))
        }
    }

    private static func pastaFood(_ c: inout GraphicsContext, v: Int, rng: inout SplitMix64) {
        let noodle = doughLight
        let noodleDark = hex(0xE9C46A)
        c.fill(blob(50, 50, 28, jitter: 0.1, points: 10, rng: &rng), with: .color(hex(0xF4DC9C)))
        for i in 0..<9 {
            var p = Path()
            let r = rng.between(8, 24)
            let start = rng.between(0, 6.28)
            p.addArc(center: CGPoint(x: 50 + rng.between(-3, 3), y: 50 + rng.between(-3, 3)), radius: r,
                     startAngle: .radians(start), endAngle: .radians(start + rng.between(1.6, 3.2)), clockwise: false)
            c.stroke(p, with: .color(i % 2 == 0 ? noodle : noodleDark),
                     style: StrokeStyle(lineWidth: 3.2, lineCap: .round))
        }
        switch v {
        case 0:
            c.fill(blob(50, 48, 10, jitter: 0.2, points: 8, rng: &rng), with: .color(tomato))
            herbs(&c, count: 3, radius: 14, color: herb, rng: &rng)
        case 1:
            c.fill(blob(50, 48, 9, jitter: 0.2, points: 8, rng: &rng), with: .color(spinachLight))
            herbs(&c, count: 2, radius: 18, color: herb, rng: &rng)
        default:
            lemonSlice(&c, 64, 38, 8)
            herbs(&c, count: 3, radius: 18, color: herb, rng: &rng)
        }
    }

    private static func soupFood(_ c: inout GraphicsContext, v: Int, rng: inout SplitMix64) {
        let base = [tomato, sweetPotato, pea][v]
        c.fill(blob(50, 50, 35, jitter: 0.03, points: 11, rng: &rng), with: .color(base))
        var swirl = Path()
        swirl.addArc(center: CGPoint(x: 50, y: 50), radius: 12, startAngle: .degrees(0), endAngle: .degrees(250), clockwise: false)
        swirl.addArc(center: CGPoint(x: 50, y: 50), radius: 6, startAngle: .degrees(250), endAngle: .degrees(40), clockwise: false)
        c.stroke(swirl, with: .color(white), style: StrokeStyle(lineWidth: 2.6, lineCap: .round))
        herbs(&c, count: 4, radius: 22, color: herb, rng: &rng)
    }

    private static func cakeFood(_ c: inout GraphicsContext, v: Int, rng: inout SplitMix64) {
        let crust = [dough, dough, cocoa][v]
        let top = [doughLight, lemonLight, hex(0x9A6B4D)][v]
        c.fill(circle(50, 50, 33), with: .color(crust))
        c.fill(circle(50, 50, 28), with: .color(top))
        // Fehlendes Stück: ein Keil in Tellerfarbe.
        var wedge = Path()
        wedge.move(to: CGPoint(x: 50, y: 50))
        wedge.addArc(center: CGPoint(x: 50, y: 50), radius: 34, startAngle: .degrees(-20), endAngle: .degrees(30), clockwise: false)
        wedge.closeSubpath()
        c.fill(wedge, with: .color(white))
        let dots = v == 1 ? lemon : berry
        for i in 0..<7 {
            let (x, y) = around(i, of: 7, radius: rng.between(9, 20), offset: rng.between(0, 6.28))
            let (sx, sy) = (x - 50, y - 50)
            let angle = atan2(sy, sx) * 180 / Double.pi
            if angle > -26 && angle < 36 { continue }
            c.fill(circle(x, y, 2.8), with: .color(dots))
        }
        if v == 0 { herbs(&c, count: 2, radius: 12, color: herb, rng: &rng) }
    }

    private static func breadFood(_ c: inout GraphicsContext, v: Int, rng: inout SplitMix64) {
        if v == 1 {
            // Pizza / Flammkuchen: runder Boden mit Belag.
            c.fill(blob(50, 50, 38, jitter: 0.04, points: 11, rng: &rng), with: .color(dough))
            c.fill(blob(50, 50, 32, jitter: 0.05, points: 11, rng: &rng), with: .color(tomato))
            for i in 0..<5 {
                let (x, y) = around(i, of: 5, radius: 18, offset: rng.between(0, 6.28))
                c.fill(blob(x, y, 5, jitter: 0.2, points: 7, rng: &rng), with: .color(white))
            }
            herbs(&c, count: 4, radius: 12, color: herb, rng: &rng)
            return
        }
        let crust = v == 2 ? hex(0xC98B47) : dough
        c.fill(blob(50, 50, 24, jitter: 0.06, points: 10, stretch: 1.45, rng: &rng), with: .color(crust))
        for i in 0..<3 {
            let x = 36 + Double(i) * 14
            c.fill(piece(x, 50, w: 4, h: 22, corner: 2, angle: 0.45), with: .color(doughLight))
        }
    }

    private static func bowlFood(_ c: inout GraphicsContext, v: Int, rng: inout SplitMix64) {
        // Fächer: Reis, Grünes, Süßkartoffel, Tomate, halbes Ei.
        c.fill(blob(50, 50, 34, jitter: 0.04, points: 11, rng: &rng), with: .color(v == 2 ? hex(0xEFE3C8) : grain))
        let groups: [Color] = v == 2 ? [berry, lemon, zucchini] : [zucchini, sweetPotato, v == 0 ? tomato : paprika]
        for (i, color) in groups.enumerated() {
            let (cx, cy) = around(i, of: 4, radius: 17, offset: 0.4)
            for _ in 0..<4 {
                c.fill(blob(cx + rng.between(-5, 5), cy + rng.between(-5, 5), rng.between(3.4, 5), jitter: 0.18, points: 7,
                            rng: &rng), with: .color(color))
            }
        }
        let (ex, ey) = around(3, of: 4, radius: 17, offset: 0.4)
        if v == 2 {
            herbs(&c, count: 3, radius: 10, color: herb, rng: &rng)
        } else {
            c.fill(blob(ex, ey, 8, jitter: 0.08, points: 9, rng: &rng), with: .color(white))
            c.fill(circle(ex, ey, 4), with: .color(yolk))
        }
    }
}

/// Willkommen: drei Gerichte nebeneinander, das mittlere vorn. Zeigt sofort, worum es geht.
struct WelcomeDishes: View {
    var body: some View {
        ZStack {
            DishDrawing(style: DishStyle(motif: .skillet, variant: 0, seed: 11))
                .frame(width: 118, height: 118)
                .offset(x: -92, y: 14)
            DishDrawing(style: DishStyle(motif: .salad, variant: 0, seed: 23))
                .frame(width: 118, height: 118)
                .offset(x: 92, y: 14)
            DishDrawing(style: DishStyle(motif: .risotto, variant: 0, seed: 5))
                .frame(width: 164, height: 164)
                .background(Circle().fill(Palette.bg).padding(-5))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 176)
        .accessibilityHidden(true)
    }
}
