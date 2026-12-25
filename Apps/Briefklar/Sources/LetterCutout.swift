import UIKit

/// Ausschnitt des Briefs für das Ergebnis: gerade gerichtet, aufgehellt, der Fristsatz steht in den letzten Zeilen.
struct LetterCutout {
    let image: UIImage
    /// Zeilen des Fristsatzes als Anteile des Ausschnitts (0 bis 1), von oben nach unten.
    let lines: [CGRect]
    /// Heller, gleichmäßiger Rand: Das Papier geht in die weiße Seite über. Sonst bekommt der Ausschnitt einen Rahmen.
    let isEven: Bool

    var ratio: CGFloat { image.size.width > 0 ? image.size.height / image.size.width : LetterCrop.ratio }
}

enum LetterCrop {
    /// Höhe durch Breite im Normalfall.
    static let ratio: CGFloat = 0.4

    /// Wo ausgeschnitten wird: um `angle` gedreht, dann das Rechteck `rect` (in Bildpunkten).
    struct Frame: Equatable {
        var angle: CGFloat
        var rect: CGRect
        /// Zeilen als Anteile von `rect`.
        var lines: [CGRect]
    }

    /// Drehung um den Ursprung, gegen die Schräglage der Zeile.
    static func turned(_ point: CGPoint, by angle: CGFloat) -> CGPoint {
        CGPoint(x: point.x * cos(angle) + point.y * sin(angle), y: point.y * cos(angle) - point.x * sin(angle))
    }

    static func frame(image: CGSize, spot: QuoteSpot) -> Frame? {
        guard image.width > 0, image.height > 0, !spot.quads.isEmpty else { return nil }
        func pixel(_ point: CGPoint) -> CGPoint { CGPoint(x: point.x * image.width, y: point.y * image.height) }
        // Die längste Zeile gibt die Richtung am genauesten an.
        let longest = spot.quads.max { $0.maxX - $0.minX < $1.maxX - $1.minX } ?? spot.quads[0]
        let from = pixel(longest.topLeft), to = pixel(longest.topRight)
        let angle: CGFloat = atan2(to.y - from.y, to.x - from.x)

        func box(_ points: [CGPoint]) -> CGRect {
            let turnedPoints = points.map { turned($0, by: angle) }
            let xs = turnedPoints.map(\.x), ys = turnedPoints.map(\.y)
            let left = xs.min() ?? 0, right = xs.max() ?? 0, top = ys.min() ?? 0, bottom = ys.max() ?? 0
            return CGRect(x: left, y: top, width: right - left, height: bottom - top)
        }
        let page = box([.zero, CGPoint(x: image.width, y: 0), CGPoint(x: 0, y: image.height), CGPoint(x: image.width, y: image.height)])
        let lines = spot.quads.map { box([$0.topLeft, $0.topRight, $0.bottomRight, $0.bottomLeft].map(pixel)) }.sorted { $0.midY < $1.midY }
        guard let last = lines.last, let left = lines.map(\.minX).min(), let right = lines.map(\.maxX).max(), last.height > 0 else { return nil }

        // Breit genug, dass auch Beträge am rechten Rand zu sehen sind.
        let width: CGFloat = min(max(page.width * 0.77, right - left + page.width * 0.06), page.width)
        let x: CGFloat = min(max(left - page.width * 0.012, page.minX), page.maxX - width)
        // Der Ausschnitt endet unter der letzten Fundzeile, damit der Strich keinen Text darunter kreuzt.
        let bottom: CGFloat = min(last.maxY + last.height * 0.45, page.maxY)
        let wanted: CGFloat = max(width * ratio, bottom - (lines.first?.minY ?? bottom) + last.height)
        let top: CGFloat = max(bottom - min(wanted, width * 0.8), page.minY)
        let rect = CGRect(x: x, y: top, width: width, height: bottom - top)
        guard rect.width > 1, rect.height > 1 else { return nil }
        let shares = lines.map {
            CGRect(x: ($0.minX - x) / width, y: ($0.minY - top) / rect.height, width: $0.width / width, height: $0.height / rect.height)
        }
        return Frame(angle: angle, rect: rect, lines: shares)
    }

    /// Rechnet im Hintergrund: ausschneiden, gerade richten, Papier aufhellen.
    static func make(_ image: UIImage, spot: QuoteSpot) async -> LetterCutout? {
        await Task.detached(priority: .userInitiated) { () -> LetterCutout? in
            guard let frame = LetterCrop.frame(image: image.size, spot: spot) else { return nil }
            let scale: CGFloat = min(1, 1180 / frame.rect.width)
            let size = CGSize(width: (frame.rect.width * scale).rounded(), height: (frame.rect.height * scale).rounded())
            guard size.width >= 2, size.height >= 2 else { return nil }
            let format = UIGraphicsImageRendererFormat()
            format.scale = 1
            format.opaque = true
            let cut = UIGraphicsImageRenderer(size: size, format: format).image { renderer in
                UIColor.white.setFill()
                renderer.fill(CGRect(origin: .zero, size: size))
                let context = renderer.cgContext
                context.scaleBy(x: scale, y: scale)
                context.translateBy(x: -frame.rect.minX, y: -frame.rect.minY)
                context.rotate(by: -frame.angle)
                image.draw(in: CGRect(origin: .zero, size: image.size))
            }
            guard let clean = PaperCleaner.clean(cut) else { return LetterCutout(image: cut, lines: frame.lines, isEven: false) }
            return LetterCutout(image: clean.image, lines: frame.lines, isEven: clean.isEven)
        }.value
    }
}

/// Macht aus grauem, ungleich beleuchtetem Papier weißes, ohne die Schrift anzufassen. Nur für die Anzeige:
/// Gespeichert und ausgewertet wird immer das unveränderte Foto.
enum PaperCleaner {
    static func clean(_ image: UIImage) -> (image: UIImage, isEven: Bool)? {
        guard let source = image.cgImage else { return nil }
        let width = source.width, height = source.height
        var pixels = [UInt8](repeating: 255, count: width * height)
        let isDrawn = pixels.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = gray(buffer.baseAddress, width, height) else { return false }
            context.draw(source, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard isDrawn else { return nil }
        let isEven = flatten(&pixels, width: width, height: height)
        let result = pixels.withUnsafeMutableBytes { buffer in gray(buffer.baseAddress, width, height)?.makeImage() }
        return result.map { (UIImage(cgImage: $0), isEven) }
    }

    private static func gray(_ data: UnsafeMutableRawPointer?, _ width: Int, _ height: Int) -> CGContext? {
        CGContext(data: data, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width,
                  space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue)
    }

    /// Teilt jeden Bildpunkt durch die Helligkeit des Papiers ringsum. Meldet, ob der Rand überall Papier ist.
    static func flatten(_ pixels: inout [UInt8], width: Int, height: Int, block: Int = 32) -> Bool {
        guard width > 1, height > 1, pixels.count == width * height else { return false }
        let columns = (width + block - 1) / block, rows = (height + block - 1) / block
        var levels = [Float](repeating: 0, count: columns * rows)
        for row in 0..<rows {
            for column in 0..<columns {
                var counts = [Int](repeating: 0, count: 256)
                var total = 0
                for y in (row * block)..<min((row + 1) * block, height) {
                    for x in (column * block)..<min((column + 1) * block, width) {
                        counts[Int(pixels[y * width + x])] += 1
                        total += 1
                    }
                }
                levels[row * columns + column] = Float(brightness(counts, total: total, share: 0.85))
            }
        }
        let paper = levels.sorted()[levels.count * 4 / 5]
        let floor: Float = max(paper * 0.55, 1)
        var isEven = true
        for row in 0..<rows {
            for column in 0..<columns where row == 0 || column == 0 || row == rows - 1 || column == columns - 1 {
                if levels[row * columns + column] < floor { isEven = false }
            }
        }
        levels = levels.map { max($0, floor) }
        for y in 0..<height {
            let fy: Float = min(max((Float(y) + 0.5) / Float(block) - 0.5, 0), Float(rows - 1))
            let y0 = Int(fy), y1 = min(y0 + 1, rows - 1)
            let wy: Float = fy - Float(y0)
            for x in 0..<width {
                let fx: Float = min(max((Float(x) + 0.5) / Float(block) - 0.5, 0), Float(columns - 1))
                let x0 = Int(fx), x1 = min(x0 + 1, columns - 1)
                let wx: Float = fx - Float(x0)
                let upper: Float = levels[y0 * columns + x0] * (1 - wx) + levels[y0 * columns + x1] * wx
                let lower: Float = levels[y1 * columns + x0] * (1 - wx) + levels[y1 * columns + x1] * wx
                let level: Float = upper * (1 - wy) + lower * wy
                let share: Float = (Float(pixels[y * width + x]) / level - 0.08) / 0.84
                pixels[y * width + x] = UInt8(min(max(share, 0), 1) * 255)
            }
        }
        return isEven
    }

    private static func brightness(_ counts: [Int], total: Int, share: Double) -> Int {
        let wanted = Int(Double(total) * share)
        var seen = 0
        for value in 0..<256 {
            seen += counts[value]
            if seen > wanted { return value }
        }
        return 255
    }
}
