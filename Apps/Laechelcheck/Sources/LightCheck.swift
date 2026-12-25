import UIKit

/// Misst auf dem iPhone die Lichtfarbe am hellsten Bereich des Fotos (meist das weiße Blatt).
/// Weißes Papier sollte neutral grau-weiß sein. Ist es deutlich gelblich oder bläulich, hatte das Licht einen
/// Farbstich, und die Zahnfarbe ist weniger vergleichbar. Nur Rechnung, keine KI.
enum LightCheck {
    enum Cast: String, Sendable { case neutral, warm, cool }

    struct Result: Equatable, Sendable {
        /// Rot minus Blau der hellsten Pixel, -1 bis 1. Über 0,08 warm, unter -0,08 kühl.
        var warmth: Double
        var cast: Cast
    }

    static let threshold = 0.08

    static func cast(of warmth: Double) -> Cast {
        if warmth > threshold { return .warm }
        if warmth < -threshold { return .cool }
        return .neutral
    }

    /// Wertet die hellsten 3 % der Pixel eines verkleinerten Bildes aus.
    static func measure(_ image: UIImage) -> Result? {
        guard let cg = image.cgImage else { return nil }
        let side = 64
        var pixels = [UInt8](repeating: 0, count: side * side * 4)
        guard let ctx = CGContext(data: &pixels, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side * 4,
                                  space: CGColorSpaceCreateDeviceRGB(),
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        ctx.interpolationQuality = .medium
        ctx.draw(cg, in: CGRect(x: 0, y: 0, width: side, height: side))
        var samples: [(lum: Double, r: Double, b: Double)] = []
        samples.reserveCapacity(side * side)
        for i in stride(from: 0, to: pixels.count, by: 4) {
            let r = Double(pixels[i]) / 255, g = Double(pixels[i + 1]) / 255, b = Double(pixels[i + 2]) / 255
            samples.append((0.299 * r + 0.587 * g + 0.114 * b, r, b))
        }
        return measure(samples: samples)
    }

    /// Reine Rechnung, getrennt testbar.
    static func measure(samples: [(lum: Double, r: Double, b: Double)]) -> Result? {
        guard !samples.isEmpty else { return nil }
        let top = samples.sorted { $0.lum > $1.lum }.prefix(max(1, samples.count * 3 / 100))
        // Zu dunkel für einen Weißbezug (kein helles Blatt, kein Licht): keine Aussage.
        guard (top.map(\.lum).reduce(0, +) / Double(top.count)) > 0.55 else { return nil }
        let warmth = top.map { $0.r - $0.b }.reduce(0, +) / Double(top.count)
        return Result(warmth: warmth, cast: cast(of: warmth))
    }
}
