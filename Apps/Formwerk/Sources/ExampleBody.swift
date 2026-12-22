import CoreGraphics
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

    private static let rightSide: [Double] = [
        0.004, 0, 0.022, 0.003, 0.037, 0.014, 0.044, 0.033, 0.0445, 0.052, 0.0475, 0.056, 0.049, 0.066, 0.0455, 0.078,
        0.0425, 0.082, 0.04, 0.097, 0.034, 0.112, 0.0335, 0.128, 0.036, 0.142, 0.052, 0.154, 0.08, 0.164, 0.106, 0.173,
        0.124, 0.187, 0.134, 0.208, 0.139, 0.236, 0.141, 0.268, 0.147, 0.3, 0.151, 0.328, 0.158, 0.352, 0.168, 0.384,
        0.175, 0.418, 0.18, 0.448, 0.183, 0.466, 0.192, 0.482, 0.197, 0.503, 0.196, 0.526, 0.19, 0.543, 0.183, 0.545,
        0.18, 0.532, 0.176, 0.518, 0.17, 0.508, 0.168, 0.494, 0.169, 0.474, 0.165, 0.452, 0.155, 0.42, 0.143, 0.39,
        0.134, 0.362, 0.127, 0.334, 0.121, 0.304, 0.114, 0.274, 0.109, 0.25, 0.1055, 0.243, 0.1035, 0.256, 0.101, 0.284,
        0.096, 0.316, 0.089, 0.346, 0.085, 0.372, 0.086, 0.398, 0.0925, 0.43, 0.099, 0.462, 0.104, 0.498, 0.106, 0.54,
        0.104, 0.585, 0.099, 0.63, 0.092, 0.672, 0.085, 0.706, 0.083, 0.732, 0.0865, 0.76, 0.09, 0.792, 0.087, 0.83,
        0.078, 0.872, 0.069, 0.912, 0.066, 0.94, 0.071, 0.96, 0.084, 0.978, 0.089, 0.99, 0.08, 0.998, 0.06, 0.999,
        0.047, 0.991, 0.043, 0.972, 0.044, 0.945, 0.043, 0.91, 0.041, 0.872, 0.04, 0.83, 0.043, 0.792, 0.043, 0.756,
        0.04, 0.724, 0.035, 0.69, 0.028, 0.645, 0.019, 0.598, 0.01, 0.562, 0.002, 0.543
    ]

    private static let leftSide: [Double] = [
        -0.006, 0.556, -0.01, 0.6, -0.015, 0.65, -0.018, 0.694, -0.019, 0.728, -0.017, 0.758, -0.02, 0.794, -0.022, 0.832,
        -0.019, 0.876, -0.015, 0.916, -0.013, 0.948, -0.012, 0.974, -0.017, 0.992, -0.031, 1, -0.05, 0.998, -0.057, 0.988,
        -0.053, 0.972, -0.043, 0.954, -0.04, 0.934, -0.045, 0.9, -0.056, 0.858, -0.066, 0.818, -0.069, 0.784, -0.065, 0.752,
        -0.063, 0.728, -0.068, 0.7, -0.08, 0.66, -0.092, 0.612, -0.1, 0.566, -0.104, 0.52, -0.102, 0.48, -0.096, 0.446,
        -0.089, 0.414, -0.086, 0.386, -0.088, 0.358, -0.094, 0.328, -0.1, 0.296, -0.104, 0.264, -0.1065, 0.248, -0.111, 0.254,
        -0.117, 0.28, -0.124, 0.312, -0.13, 0.342, -0.138, 0.372, -0.149, 0.402, -0.16, 0.434, -0.168, 0.462, -0.17, 0.482,
        -0.169, 0.5, -0.173, 0.512, -0.178, 0.524, -0.182, 0.54, -0.189, 0.55, -0.196, 0.544, -0.201, 0.524, -0.2, 0.5,
        -0.193, 0.48, -0.185, 0.462, -0.181, 0.44, -0.176, 0.408, -0.168, 0.374, -0.158, 0.346, -0.152, 0.322, -0.147, 0.294,
        -0.142, 0.264, -0.14, 0.234, -0.135, 0.208, -0.125, 0.189, -0.107, 0.176, -0.081, 0.167, -0.052, 0.156, -0.036, 0.143,
        -0.0335, 0.129, -0.033, 0.112, -0.038, 0.097, -0.0405, 0.082, -0.044, 0.078, -0.0475, 0.066, -0.046, 0.056, -0.043, 0.052,
        -0.0425, 0.033, -0.035, 0.014, -0.018, 0.003
    ]

    /// Stützpunkte der Linie, im Uhrzeigersinn ab dem Scheitel.
    static func anchors(_ variation: Variation = Variation()) -> [CGPoint] {
        let flat = rightSide + leftSide
        let angle: Double = variation.lean * Double.pi / 180
        let cosine: Double = cos(angle), sine: Double = sin(angle)
        var result: [CGPoint] = []
        for index in stride(from: 0, to: flat.count, by: 2) {
            let y: Double = flat[index + 1]
            let x: Double = shifted(flat[index], y, variation)
            let fromMiddle: Double = y - 0.5
            let turnedX: Double = x * cosine - fromMiddle * sine
            let turnedY: Double = x * sine + fromMiddle * cosine
            result.append(CGPoint(x: turnedX, y: turnedY + 0.5))
        }
        return result
    }

    private static func shifted(_ x: Double, _ y: Double, _ variation: Variation) -> Double {
        guard y > 0.1, y < 0.56 else { return x }
        let side: Double = x > 0 ? 1 : -1
        let distance = abs(x)
        let isTorso = y < 0.24 || distance < 0.107
        if y < 0.24 {
            return distance > 0.05 ? x + side * variation.shoulders * min(1, (distance - 0.05) / 0.06) : x
        }
        if !isTorso {
            return x + side * (variation.shoulders + variation.arms * (y - 0.24) / 0.3)
        }
        let bell = exp(-pow((y - 0.385) / 0.065, 2))
        return x + side * (variation.shoulders * max(0, 1 - (y - 0.24) / 0.08) + variation.waist * bell)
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

    /// Neutrales Beispiel-Bild statt eines Körperfotos: Fläche in Grau auf hellem Grau, kein Gesicht, kein echter Mensch.
    static func picture(_ variation: Variation = Variation(), size: CGSize = CGSize(width: 900, height: 1200), scale: Double = 0.86, center: Double = 0.5) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            UIColor(red: 0.86, green: 0.88, blue: 0.91, alpha: 1).setFill()
            context.fill(CGRect(origin: .zero, size: size))
            UIColor(red: 0.62, green: 0.66, blue: 0.73, alpha: 1).setFill()
            context.cgContext.addPath(path(in: size, variation: variation, scale: scale, center: center))
            context.cgContext.fillPath()
        }
    }
}
