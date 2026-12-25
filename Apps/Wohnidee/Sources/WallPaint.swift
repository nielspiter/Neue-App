import CoreGraphics
import UIKit
import PhotoCore

/// Punkt im Foto, in Anteilen der Breite und Höhe (0 bis 1).
struct PaintPoint: Codable, Equatable, Hashable, Sendable {
    var x: Double
    var y: Double
    /// `true`: Diese Fläche soll ihre alte Farbe behalten (z. B. ein Schrank, der mitgefärbt wurde).
    var keeps = false
}

/// Eine Farbprobe: gewählte Farbe, angetippte Wandstellen und wie weit die Fläche reicht.
struct PaintDraft: Codable, Equatable, Sendable {
    var hex: String
    var name: String
    var points: [PaintPoint] = []
    var tolerance: Double = WallPaint.defaultTolerance
    /// Ausgerechneter Bedarf; nur gesetzt, wenn der Nutzer seine Wände wirklich angegeben hat.
    var litres: Double?

    /// Merkzettel für den Einkauf, z. B. „Salbei · #9DAA8F · 6,5 l“.
    var stepNote: String {
        var parts = [name, hex.uppercased()].filter { !$0.isEmpty }
        if let litres, litres > 0 { parts.append(T("unit.litres", litres.short)) }
        return parts.joined(separator: " · ")
    }
}

/// Bildpunkte eines Fotos (RGBA, je 8 Bit). Rechnet ohne iOS-Bildklassen, damit es prüfbar bleibt.
struct PixelImage: Equatable, Sendable {
    let width: Int
    let height: Int
    var rgba: [UInt8]

    init(width: Int, height: Int, rgba: [UInt8]) {
        self.width = width
        self.height = height
        self.rgba = rgba
    }

    /// Foto verkleinern, aufrecht drehen und einlesen.
    init?(_ image: UIImage, maxSide: CGFloat = 1000) {
        guard let source = ImagePrep.resized(image, maxSide: maxSide).cgImage,
              let space = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
        let w = source.width
        let h = source.height
        var data = [UInt8](repeating: 0, count: w * h * 4)
        let drawn: Bool = data.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(data: buffer.baseAddress, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
                                          space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            context.draw(source, in: CGRect(x: 0, y: 0, width: w, height: h))
            return true
        }
        guard drawn else { return nil }
        self.init(width: w, height: h, rgba: data)
    }

    var uiImage: UIImage? {
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let provider = CGDataProvider(data: Data(rgba) as CFData),
              let image = CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: width * 4,
                                  space: space, bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                                  provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent) else { return nil }
        return UIImage(cgImage: image)
    }
}

/// Wandfarbe im eigenen Foto ausprobieren. Läuft ganz auf dem iPhone, ohne KI und ohne Netz.
/// Von jeder angetippten Stelle wächst die Fläche, solange die Farbe ähnlich bleibt und keine Kante kommt.
/// Licht und Schatten der Wand bleiben erhalten.
enum WallPaint {
    static let defaultTolerance = 30.0
    static let toleranceRange = 12.0...70.0

    /// Deckkraft je Bildpunkt (0 bis 255) für die Flächen um die angetippten Stellen, mit weichem Rand.
    static func mask(in image: PixelImage, points: [PaintPoint], tolerance: Double) -> [UInt8] {
        let w = image.width
        let h = image.height
        guard w > 0, h > 0, points.contains(where: { !$0.keeps }) else { return [UInt8](repeating: 0, count: max(w * h, 0)) }
        let field = ToneField(image)
        var painted = [Float](repeating: 0, count: w * h)
        var kept = [Float](repeating: 0, count: w * h)
        for point in points {
            let sx = min(max(Int(point.x * Double(w)), 0), w - 1)
            let sy = min(max(Int(point.y * Double(h)), 0), h - 1)
            if point.keeps {
                field.grow(from: sy * w + sx, tolerance: Float(tolerance), into: &kept)
            } else {
                field.grow(from: sy * w + sx, tolerance: Float(tolerance), into: &painted)
            }
        }
        for index in painted.indices where kept[index] > 0 { painted[index] = 0 }
        // Die Fläche hält vor jeder Kante etwas Abstand: bis an die Kante ausdehnen, kleine Löcher schließen, Rand weich.
        let wide = ToneField.box(painted, width: w, height: h, radius: 4)
        let filled = wide.map { $0 > 0.12 ? Float(1) : Float(0) }
        return ToneField.box(filled, width: w, height: h, radius: 1).map { UInt8(min(max($0 * 255, 0), 255)) }
    }

    /// Foto mit neuer Farbe auf der Fläche.
    static func painted(_ image: PixelImage, mask: [UInt8], red: UInt8, green: UInt8, blue: UInt8) -> PixelImage {
        guard mask.count == image.width * image.height else { return image }
        var sum = 0.0
        var weight = 0.0
        for index in mask.indices where mask[index] > 127 {
            sum += Double(luma(image.rgba, index))
            weight += 1
        }
        guard weight > 0 else { return image }
        let mean = Float(max(sum / weight, 1))
        let target = [Float(red), Float(green), Float(blue)]
        var out = image
        for index in mask.indices where mask[index] > 0 {
            let light = min(max(luma(image.rgba, index) / mean, 0.3), 1.5)
            let alpha = Float(mask[index]) / 255
            for channel in 0..<3 {
                let position = index * 4 + channel
                let old = Float(image.rgba[position])
                let new = min(target[channel] * light, 255)
                out.rgba[position] = UInt8(min(max(old + (new - old) * alpha, 0), 255))
            }
        }
        return out
    }

    /// „#A1B2C3“ → Farbanteile; `nil`, wenn der Code nicht stimmt.
    static func rgb(_ hex: String) -> (red: UInt8, green: UInt8, blue: UInt8)? {
        let cleaned = hex.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: "#", with: "")
        guard cleaned.count == 6, let value = UInt32(cleaned, radix: 16) else { return nil }
        return (UInt8((value >> 16) & 0xFF), UInt8((value >> 8) & 0xFF), UInt8(value & 0xFF))
    }

    /// Fertige Farbprobe; `nil` ohne gültige Farbe oder ohne angetippte Stelle.
    static func preview(of image: PixelImage, draft: PaintDraft) -> PixelImage? {
        guard !draft.points.isEmpty, let color = rgb(draft.hex) else { return nil }
        let area = mask(in: image, points: draft.points, tolerance: draft.tolerance)
        return painted(image, mask: area, red: color.red, green: color.green, blue: color.blue)
    }

    // MARK: Rechnen

    private static func luma(_ data: [UInt8], _ index: Int) -> Float {
        let i = index * 4
        return 0.299 * Float(data[i]) + 0.587 * Float(data[i + 1]) + 0.114 * Float(data[i + 2])
    }
}

/// Helligkeit und Farbton eines Fotos, geglättet, dazu die Stärke der Kanten.
private struct ToneField {
    let width: Int
    let height: Int
    let light: [Float]
    let blue: [Float]
    let red: [Float]
    /// Unterschied über sechs Bildpunkte Abstand: groß an Möbelkanten, klein auf einer glatten Wand.
    let edge: [Float]

    init(_ image: PixelImage) {
        let w = image.width
        let h = image.height
        let count = w * h
        var y = [Float](repeating: 0, count: count)
        var b = [Float](repeating: 0, count: count)
        var r = [Float](repeating: 0, count: count)
        image.rgba.withUnsafeBufferPointer { data in
            for index in 0..<count {
                let i = index * 4
                let value = 0.299 * Float(data[i]) + 0.587 * Float(data[i + 1]) + 0.114 * Float(data[i + 2])
                y[index] = value
                b[index] = Float(data[i + 2]) - value
                r[index] = Float(data[i]) - value
            }
        }
        // Bildrauschen glätten, sonst sieht jede Wand nach lauter Kanten aus.
        let light = Self.box(y, width: w, height: h, radius: 2)
        let blue = Self.box(b, width: w, height: h, radius: 2)
        let red = Self.box(r, width: w, height: h, radius: 2)
        var edge = [Float](repeating: 0, count: count)
        for row in 0..<h {
            let up = max(row - 3, 0) * w
            let down = min(row + 3, h - 1) * w
            for column in 0..<w {
                let left = row * w + max(column - 3, 0)
                let right = row * w + min(column + 3, w - 1)
                let above = up + column
                let below = down + column
                var sum: Float = 0
                sum += Self.square(light[right] - light[left]) + Self.square(light[below] - light[above])
                sum += Self.square(blue[right] - blue[left]) + Self.square(blue[below] - blue[above])
                sum += Self.square(red[right] - red[left]) + Self.square(red[below] - red[above])
                edge[row * w + column] = sum.squareRoot()
            }
        }
        self.width = w
        self.height = h
        self.light = light
        self.blue = blue
        self.red = red
        self.edge = edge
    }

    private static func square(_ value: Float) -> Float { value * value }

    /// Fläche um `start` füllen, bis der Farbton zu weit abweicht oder eine Kante kommt.
    func grow(from start: Int, tolerance: Float, into selected: inout [Float]) {
        let limit = tolerance * tolerance
        let maxEdge = 3 + tolerance * 0.18
        let l0 = light[start]
        let b0 = blue[start]
        let r0 = red[start]
        var seen = [Bool](repeating: false, count: width * height)
        var stack = [start]
        seen[start] = true

        func fits(_ index: Int) -> Bool {
            guard edge[index] < maxEdge else { return false }
            // Helligkeit zählt weniger als der Farbton: Schatten auf der Wand gehören zur Wand.
            let dl = Self.square(light[index] - l0) * 0.2
            let db = Self.square(blue[index] - b0) * 1.7
            let dr = Self.square(red[index] - r0) * 1.7
            return dl + db + dr < limit
        }

        while let index = stack.popLast() {
            selected[index] = 1
            let column = index % width
            if column > 0, !seen[index - 1], fits(index - 1) { seen[index - 1] = true; stack.append(index - 1) }
            if column < width - 1, !seen[index + 1], fits(index + 1) { seen[index + 1] = true; stack.append(index + 1) }
            if index >= width, !seen[index - width], fits(index - width) { seen[index - width] = true; stack.append(index - width) }
            if index + width < seen.count, !seen[index + width], fits(index + width) { seen[index + width] = true; stack.append(index + width) }
        }
    }

    /// Mittelwert über ein Quadrat, erst waagerecht, dann senkrecht; am Rand zählt der letzte Bildpunkt weiter.
    static func box(_ values: [Float], width: Int, height: Int, radius: Int) -> [Float] {
        let share = 1 / Float(2 * radius + 1)
        var rows = [Float](repeating: 0, count: values.count)
        var out = [Float](repeating: 0, count: values.count)
        // Laufende Summe: Aufwand bleibt gleich, egal wie groß das Quadrat ist.
        values.withUnsafeBufferPointer { source in
            rows.withUnsafeMutableBufferPointer { target in
                for y in 0..<height { slide(source, target, start: y * width, stride: 1, count: width, radius: radius, share: share) }
            }
        }
        rows.withUnsafeBufferPointer { source in
            out.withUnsafeMutableBufferPointer { target in
                for x in 0..<width { slide(source, target, start: x, stride: width, count: height, radius: radius, share: share) }
            }
        }
        return out
    }

    private static func slide(_ source: UnsafeBufferPointer<Float>, _ target: UnsafeMutableBufferPointer<Float>,
                              start: Int, stride: Int, count: Int, radius: Int, share: Float) {
        let last = count - 1
        var sum: Float = 0
        for step in -radius...radius { sum += source[start + min(max(step, 0), last) * stride] }
        for index in 0..<count {
            target[start + index * stride] = max(sum * share, 0)
            sum += source[start + min(index + radius + 1, last) * stride]
            sum -= source[start + max(index - radius, 0) * stride]
        }
    }
}

/// Farbbedarf: Wandfläche minus Fenster und Türen, mal Anstriche, geteilt durch die Reichweite vom Eimer.
struct PaintNeed: Equatable, Sendable {
    /// Länge aller Wände, die gestrichen werden, in cm.
    var wallLength: Int
    /// Raumhöhe in cm.
    var height: Int
    /// Fenster und Türen in halben Quadratmetern (3 = 1,5 m²).
    var halfOpenings: Int = 0
    var coats: Int = 2
    /// Reichweite in m² je Liter und Anstrich, steht auf dem Eimer.
    var coverage: Int = 7

    var area: Double { max(0, Double(wallLength) * Double(height) / 10_000 - Double(halfOpenings) / 2) }
    /// Liter, aufgerundet auf halbe Liter.
    var litres: Double {
        guard coverage > 0 else { return 0 }
        return (area * Double(coats) / Double(coverage) * 2).rounded(.up) / 2
    }
}
