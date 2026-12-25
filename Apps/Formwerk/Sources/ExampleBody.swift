import CoreGraphics
import SwiftUI
import UIKit

/// Von Hand gezeichnete Körperlinie: Vorlage im leeren Zustand und Beispiel für Bildschirmfotos und Tests.
/// Kein Foto und kein echter Mensch. Zahlen paarweise (x, y) in Körperhöhen, 0 = Körpermitte bzw. Scheitel.
enum ExampleBody {
    /// Kleine, bekannte Abweichungen der Beispiel-Linie.
    struct Variation {
        /// Schultern je Seite breiter.
        var shoulders: Double = 0
        /// Taille je Seite breiter.
        var waist: Double = 0
        /// Arme weiter vom Körper.
        var arms: Double = 0
        /// Neigung in Grad.
        var lean: Double = 0
    }

    /// Außenseite rechts: Scheitel, Hals, Schulter, Hand, zurück bis in die Achsel.
    private static let outer: [Double] = [
        0.004, 0, 0.022, 0.003, 0.036, 0.013, 0.0435, 0.031, 0.0445, 0.05, 0.0475, 0.056, 0.0485, 0.066,
        0.0455, 0.07594, 0.04238, 0.08594, 0.03903, 0.09763, 0.03606, 0.11138, 0.034, 0.126, 0.0385, 0.138, 0.052, 0.1485,
        0.071, 0.156, 0.092, 0.162, 0.11, 0.1695, 0.1235, 0.181, 0.1318, 0.196, 0.1365, 0.214, 0.1382, 0.233,
        0.1378, 0.252, 0.13899, 0.27275, 0.14133, 0.294, 0.14466, 0.31512, 0.14848, 0.33537, 0.15301, 0.3555, 0.15836, 0.37712,
        0.16366, 0.40075, 0.16809, 0.425, 0.17222, 0.44738, 0.17741, 0.46613, 0.184, 0.482, 0.1895, 0.5, 0.19, 0.522,
        0.1855, 0.54, 0.179, 0.545, 0.1755, 0.534, 0.173, 0.52, 0.1665, 0.51, 0.1625, 0.497, 0.1625, 0.478,
        0.15713, 0.45206, 0.14944, 0.424, 0.13987, 0.39481, 0.13037, 0.36613, 0.12206, 0.33813, 0.115, 0.31088, 0.10894, 0.28487,
        0.1035, 0.26, 0.1005, 0.247
    ]
    /// Ab hier liegt die Innenseite des Arms (Punkt-Nummer in `outer`).
    private static let innerArm = 42

    /// Rumpf und Bein rechts: Achsel, Taille, Hüfte, Fuß, Schritt.
    private static let inner: [Double] = [
        0.0985, 0.2495, 0.0985, 0.262, 0.09709, 0.28281, 0.09474, 0.3045, 0.09136, 0.32706, 0.08783, 0.34994, 0.08547, 0.37269,
        0.08536, 0.39538, 0.08776, 0.41856, 0.09184, 0.443, 0.09631, 0.46925, 0.1005, 0.497, 0.1025, 0.53, 0.1022, 0.565,
        0.0992, 0.605, 0.0938, 0.648, 0.0925, 0.659, 0.0915, 0.666, 0.0878, 0.688, 0.0838, 0.718, 0.0832, 0.742, 0.0862, 0.768, 0.0885, 0.798,
        0.086, 0.834, 0.0785, 0.874, 0.07, 0.912, 0.0668, 0.94, 0.072, 0.962, 0.085, 0.98, 0.089, 0.991,
        0.08, 0.999, 0.06, 1, 0.047, 0.992, 0.043, 0.972, 0.044, 0.945, 0.043, 0.91, 0.0405, 0.872,
        0.0395, 0.832, 0.0425, 0.795, 0.0425, 0.757, 0.0395, 0.724, 0.0345, 0.69, 0.0275, 0.645, 0.0185, 0.6,
        0.0105, 0.568, 0.002, 0.55
    ]

    /// Stützpunkte der Linie, im Uhrzeigersinn ab dem Scheitel. Die linke Seite ist das Spiegelbild mit kleinen
    /// Abweichungen: Kein Körper ist genau gleich.
    static func anchors(_ variation: Variation = Variation()) -> [CGPoint] {
        let half = side(variation)
        let right: [CGPoint] = half.enumerated().map { index, point in human(point, piece(index), isLeft: false) }
        let left: [CGPoint] = half.enumerated().reversed().map { index, point in
            let y = Double(point.y)
            let wider: Double = y > 0.3 && Double(point.x) > 0.107 ? 0.008 * (y - 0.3) : 0
            let lower: Double = y > 0.14 && y < 0.3 ? 0.0015 : 0
            return human(CGPoint(x: -(Double(point.x) + wider), y: y * 0.9985 + lower), piece(index), isLeft: true)
        }
        let angle: Double = variation.lean * Double.pi / 180
        let cosine: Double = cos(angle), sine: Double = sin(angle)
        return (right + left).map { point in
            let x = Double(point.x)
            let fromMiddle: Double = Double(point.y) - 0.5
            let turnedX: Double = x * cosine - fromMiddle * sine
            let turnedY: Double = x * sine + fromMiddle * cosine
            return CGPoint(x: turnedX, y: turnedY + 0.5)
        }
    }

    private enum Piece { case outerArm, innerArm, trunk }

    private static func piece(_ index: Int) -> Piece {
        if index < innerArm { return .outerArm }
        return index < outer.count / 2 ? .innerArm : .trunk
    }

    /// Mensch statt Schablone: eine Schulter tiefer, Kopf leicht geneigt, Muskeln, Ellenbogen und Armhaltung je Seite anders,
    /// Saum einer kurzen Hose. Gilt für jede Beispiel-Linie gleich, die gemessenen Unterschiede bleiben also dieselben.
    private static func human(_ point: CGPoint, _ piece: Piece, isLeft: Bool) -> CGPoint {
        let x = Double(point.x), y = Double(point.y)
        let force: Double = isLeft ? 0.8 : 1
        let lower: Double = isLeft ? 0.008 : 0
        var out: Double
        switch piece {
        case .outerArm:
            let shoulder: Double = 0.003 * bell(y, 0.258 + lower, 0.022) - 0.0045 * bell(y, 0.312 + lower, 0.018)
            let forearm: Double = 0.0045 * bell(y, 0.392 + lower, 0.03) - 0.003 * bell(y, 0.462 + lower, 0.014)
            out = shoulder + forearm
        case .innerArm:
            let upper: Double = 0.003 * bell(y, 0.372 + lower, 0.014) - 0.004 * bell(y, 0.325 + lower, 0.026)
            out = upper - 0.0035 * bell(y, 0.41 + lower, 0.022)
        case .trunk:
            let ribs: Double = 0.0035 * bell(y, 0.285 + lower, 0.02) - 0.002 * bell(y, 0.325 + lower, 0.012)
            out = ribs + 0.0025 * bell(y, 0.475, 0.016)
        }
        out *= force
        if piece == .trunk, y > 0.55, y < 0.662, abs(x) > 0.05 { out += 0.006 }
        if piece != .trunk, y > 0.24 {
            // Der linke Arm hängt weiter vom Körper weg und ist leicht gebeugt.
            let away: Double = ramp(y, 0.26, 0.44)
            let bend: Double = isLeft ? ramp(y, 0.40, 0.52) : 0
            out += (isLeft ? 0.012 : -0.002) * away - 0.016 * bend
        }
        var newX: Double = isLeft ? x - out : x + out
        var newY: Double = y
        if y > 0.13, y < 0.5 { newY += 0.05 * x * (1 - ramp(y, 0.3, 0.5)) * ramp(y, 0.12, 0.17) }
        if y < 0.13 { newX -= 0.002 * (1 - ramp(y, 0.06, 0.13)) }
        newX += 0.001 * ramp(y, 0.3, 0.5) * (1 - ramp(y, 0.62, 0.95))
        return CGPoint(x: newX, y: newY)
    }

    private static func bell(_ y: Double, _ middle: Double, _ width: Double) -> Double {
        let distance: Double = (y - middle) / width
        return exp(-distance * distance)
    }

    /// Weicher Übergang von 0 nach 1.
    private static func ramp(_ y: Double, _ from: Double, _ to: Double) -> Double {
        let share: Double = min(max((y - from) / (to - from), 0), 1)
        return share * share * (3 - 2 * share)
    }

    // MARK: Kleidung im gezeichneten Beispiel

    /// Trägerhemd; `place` rechnet Körper-Maße in Punkte um. Vom Körper abgeschnitten wird beim Zeichnen.
    static func shirt(_ place: (CGPoint) -> CGPoint, bottom: CGFloat = 0.6) -> Path {
        func at(_ x: CGFloat, _ y: CGFloat) -> CGPoint { place(CGPoint(x: x, y: y)) }
        var path = Path()
        path.move(to: at(-0.074, 0.13))
        path.addCurve(to: at(-0.105, 0.262), control1: at(-0.072, 0.2), control2: at(-0.082, 0.235))
        path.addLine(to: at(-0.125, bottom))
        path.addLine(to: at(0.125, bottom))
        path.addLine(to: at(0.105, 0.258))
        path.addCurve(to: at(0.074, 0.13), control1: at(0.082, 0.235), control2: at(0.072, 0.2))
        path.addLine(to: at(0.043, 0.13))
        path.addCurve(to: at(0, 0.214), control1: at(0.042, 0.2), control2: at(0.024, 0.214))
        path.addCurve(to: at(-0.043, 0.13), control1: at(-0.024, 0.214), control2: at(-0.042, 0.2))
        path.closeSubpath()
        return path
    }

    static func collarbones(_ place: (CGPoint) -> CGPoint) -> Path {
        func at(_ x: CGFloat, _ y: CGFloat) -> CGPoint { place(CGPoint(x: x, y: y)) }
        var path = Path()
        path.move(to: at(-0.028, 0.171))
        path.addCurve(to: at(-0.005, 0.181), control1: at(-0.014, 0.172), control2: at(-0.008, 0.176))
        path.move(to: at(0.03, 0.172))
        path.addCurve(to: at(0.006, 0.182), control1: at(0.016, 0.173), control2: at(0.009, 0.177))
        return path
    }

    /// Kurze Hose, Haare und Schuhe für das Beispielfoto.
    private static func shorts(_ place: (CGPoint) -> CGPoint) -> Path {
        polygon([(-0.112, 0.462), (0.115, 0.462), (0.115, 0.662), (0, 0.655), (-0.115, 0.662)], place)
    }

    private static func shoes(_ place: (CGPoint) -> CGPoint) -> Path {
        polygon([(-0.12, 0.955), (0.12, 0.955), (0.12, 1.01), (-0.12, 1.01)], place)
    }

    private static func hair(_ place: (CGPoint) -> CGPoint) -> Path {
        func at(_ x: CGFloat, _ y: CGFloat) -> CGPoint { place(CGPoint(x: x, y: y)) }
        var path = Path()
        path.addLines([at(-0.08, -0.02), at(0.07, -0.02), at(0.06, 0.052), at(0.034, 0.046)])
        path.addCurve(to: at(-0.042, 0.05), control1: at(0.03, 0.026), control2: at(-0.02, 0.018))
        path.addLine(to: at(-0.07, 0.052))
        path.closeSubpath()
        return path
    }

    private static func polygon(_ corners: [(CGFloat, CGFloat)], _ place: (CGPoint) -> CGPoint) -> Path {
        var path = Path()
        path.addLines(corners.map { place(CGPoint(x: $0.0, y: $0.1)) })
        path.closeSubpath()
        return path
    }

    /// Rechte Hälfte. Schulter und Taille ändern sich weich um ihre Mitte herum, alles andere bleibt gleich.
    private static func side(_ variation: Variation) -> [CGPoint] {
        var points: [CGPoint] = []
        for index in 0..<(outer.count / 2) {
            var x = outer[index * 2]
            let y = outer[index * 2 + 1]
            if index < innerArm, x > 0.05, y > 0.145, y < 0.36 {
                x += variation.shoulders * bump(y, middle: 0.215, above: 0.03, below: 0.06) * min(1, (x - 0.05) / 0.05)
            }
            if y > 0.24, x > 0.1 { x += variation.arms * (y - 0.24) / 0.3 }
            points.append(CGPoint(x: x, y: y))
        }
        for index in 0..<(inner.count / 2) {
            let y = inner[index * 2 + 1]
            let change: Double = y < 0.54 ? variation.waist * bump(y, middle: 0.378, above: 0.062, below: 0.055) : 0
            points.append(CGPoint(x: inner[index * 2] + change, y: y))
        }
        return points
    }

    private static func bump(_ y: Double, middle: Double, above: Double, below: Double) -> Double {
        exp(-pow((y - middle) / (y < middle ? above : below), 2))
    }

    /// Weiche, geschlossene Kurve durch alle Stützpunkte (Catmull-Rom), in Körperhöhen.
    static func curve(_ variation: Variation = Variation(), steps: Int = 6) -> [CGPoint] {
        let points = anchors(variation)
        let count = points.count
        var result: [CGPoint] = []
        for index in 0..<count {
            let a = points[(index + count - 1) % count], b = points[index]
            let c = points[(index + 1) % count], d = points[(index + 2) % count]
            for step in 0..<steps {
                let t = CGFloat(step) / CGFloat(steps)
                result.append(CGPoint(x: spline(a.x, b.x, c.x, d.x, t), y: spline(a.y, b.y, c.y, d.y, t)))
            }
        }
        return result
    }

    private static func spline(_ a: CGFloat, _ b: CGFloat, _ c: CGFloat, _ d: CGFloat, _ t: CGFloat) -> CGFloat {
        let first: CGFloat = c - a
        let left: CGFloat = 2 * a - 5 * b
        let right: CGFloat = 4 * c - d
        let inner: CGFloat = 3 * (b - c)
        let cube: CGFloat = inner - a + d
        // Horner-Form von ((cube · t + left + right) · t + first) · t + 2b.
        let high: CGFloat = cube * t + left + right
        let sum: CGFloat = (high * t + first) * t
        return b + sum / 2
    }

    /// Die Linie als Fläche in einem Bild: `scale` = Körperhöhe im Verhältnis zur Bildhöhe.
    static func path(in size: CGSize, variation: Variation = Variation(), scale: Double = 0.86, center: Double = 0.5) -> CGPath {
        let height = Double(size.height) * scale
        let top = Double(size.height) * (1 - scale) / 2
        let path = CGMutablePath()
        let middle = Double(size.width) * center
        let points: [CGPoint] = curve(variation).map { point in
            let x: Double = middle + Double(point.x) * height
            let y: Double = top + Double(point.y) * height
            return CGPoint(x: x, y: y)
        }
        path.addLines(between: points)
        path.closeSubpath()
        return path
    }

    /// Dieselbe Fläche als Maske, wie sie sonst aus Vision kommt.
    static func mask(width: Int = 600, height: Int = 800, variation: Variation = Variation(), scale: Double = 0.86, center: Double = 0.5) -> BodyMask {
        var pixels = [UInt8](repeating: 0, count: width * height)
        let figure = Self.path(in: CGSize(width: width, height: height), variation: variation, scale: scale, center: center)
        pixels.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width,
                                          space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return }
            // Zeile 0 der Maske ist oben; Core Graphics zählt von unten.
            context.translateBy(x: 0, y: CGFloat(height))
            context.scaleBy(x: 1, y: -1)
            context.setFillColor(gray: 1, alpha: 1)
            context.addPath(figure)
            context.fillPath()
        }
        return BodyMask(width: width, height: height, pixels: pixels)
    }

    /// Linie, die im leeren Zustand gestrichelt steht („Hier entsteht deine Linie“).
    static let template: BodyOutline? = BodyOutline.trace(mask())

    /// Gezeichnetes Beispiel-Bild statt eines Körperfotos: Figur in Sportkleidung in einem leeren Raum, kein Gesicht, kein echter Mensch.
    static func picture(_ variation: Variation = Variation(), size: CGSize = CGSize(width: 900, height: 1200), scale: Double = 0.86, center: Double = 0.5) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            drawRoom(in: context, size: size)
            let body = path(in: size, variation: variation, scale: scale, center: center)
            let height: CGFloat = size.height * CGFloat(scale)
            let place = FigurePlace(height: height, axisX: size.width * CGFloat(center), crownY: (size.height - height) / 2)
            func paint(_ shape: CGPath, _ red: CGFloat, _ green: CGFloat, _ blue: CGFloat) {
                UIColor(red: red, green: green, blue: blue, alpha: 1).setFill()
                context.cgContext.addPath(shape)
                context.cgContext.fillPath()
            }
            context.cgContext.saveGState()
            paint(body, 0.79, 0.60, 0.49)
            context.cgContext.addPath(body)
            context.cgContext.clip()
            paint(shorts(place.point).cgPath, 0.17, 0.19, 0.24)
            paint(shirt(place.point, bottom: 0.47).cgPath, 0.37, 0.43, 0.53)
            paint(hair(place.point).cgPath, 0.23, 0.18, 0.16)
            paint(shoes(place.point).cgPath, 0.96, 0.96, 0.97)
            context.cgContext.restoreGState()
        }
    }

    /// Derselbe Raum ohne Figur: steht in Bildschirmfotos anstelle des Kamerabilds.
    static func room(size: CGSize = CGSize(width: 900, height: 1200)) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: size, format: format).image { drawRoom(in: $0, size: size) }
    }

    /// Wand mit Türrahmen, Fußleiste, Boden.
    private static func drawRoom(in context: UIGraphicsImageRendererContext, size: CGSize) {
        func fill(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat, _ rect: CGRect) {
            UIColor(red: red, green: green, blue: blue, alpha: 1).setFill()
            context.fill(CGRect(x: rect.minX * size.width, y: rect.minY * size.height, width: rect.width * size.width, height: rect.height * size.height))
        }
        fill(0.88, 0.89, 0.92, CGRect(x: 0, y: 0, width: 1, height: 1))
        fill(0.76, 0.78, 0.83, CGRect(x: 0, y: 0, width: 0.103, height: 0.548))
        fill(0.94, 0.95, 0.96, CGRect(x: 0, y: 0, width: 0.095, height: 0.542))
        fill(0.96, 0.96, 0.97, CGRect(x: 0, y: 0.717, width: 1, height: 0.017))
        fill(0.68, 0.71, 0.77, CGRect(x: 0, y: 0.734, width: 1, height: 0.266))
    }
}
