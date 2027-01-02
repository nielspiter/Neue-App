import UIKit

/// Ein Kleidungsfoto vor glattem, hellem Hintergrund (Online-Shop, heller Tisch) ohne diesen Hintergrund zeigen. Das Kleidungsstück selbst behält
/// jeden Bildpunkt; gespeichert bleibt immer das ganze Foto. Ist der Hintergrund nicht eindeutig, gibt es keinen Ausschnitt (getestet).
enum PieceCut {
    struct Result: Equatable {
        /// RGBA, mit der Deckkraft verrechnet.
        let pixels: [UInt8]
        let width: Int
        let height: Int
        /// Das Teil läuft an dieser Kante aus dem Foto.
        let touchesRight: Bool
        let touchesBottom: Bool
    }

    final class Picture {
        let image: UIImage
        let isCut: Bool
        let touchesRight: Bool
        let touchesBottom: Bool

        init(image: UIImage, isCut: Bool, touchesRight: Bool, touchesBottom: Bool) {
            self.image = image
            self.isCut = isCut
            self.touchesRight = touchesRight
            self.touchesBottom = touchesBottom
        }
    }

    /// So weit darf ein Bildpunkt vom Hintergrund abweichen (0 bis 255).
    private static let tolerance = 12
    /// Prüfsumme über alle Bytes (FNV-1a): `hashValue` sieht bei `Data` nur den Anfang, und der ist bei vielen Fotos gleich.
    static func checksum(_ data: Data) -> UInt64 {
        var sum: UInt64 = 0xcbf2_9ce4_8422_2325
        for byte in data { sum = (sum ^ UInt64(byte)) &* 0x0000_0100_0000_01b3 }
        return sum
    }

    private static let cache = NSCache<NSString, Picture>()

    /// Ausgeschnitten, wenn das Foto es hergibt, sonst das ganze Foto.
    static func picture(_ data: Data, item: UInt32) -> Picture? {
        let key = "\(data.count)-\(checksum(data))-\(item)" as NSString
        if let known = cache.object(forKey: key) { return known }
        guard let image = UIImage(data: data) else { return nil }
        var found = Picture(image: image, isCut: false, touchesRight: false, touchesBottom: false)
        if let source = image.cgImage, let plain = opaqueBytes(of: source),
           let result = cut(plain, width: source.width, height: source.height, item: item), let drawn = draw(result) {
            found = Picture(image: drawn, isCut: true, touchesRight: result.touchesRight, touchesBottom: result.touchesBottom)
        }
        cache.setObject(found, forKey: key)
        return found
    }

    /// `source`: RGBA ohne Durchsicht, Zeile für Zeile von oben. `item`: die gemessene Farbe des Teils.
    static func cut(_ source: [UInt8], width: Int, height: Int, item: UInt32) -> Result? {
        guard width > 8, height > 8, source.count == width * height * 4 else { return nil }
        let ground: [Int] = (0..<3).map { part in
            let row: [Int] = (0..<width).map { Int(source[$0 * 4 + part]) }.sorted()
            return row[width / 2]
        }
        let wanted: [Int] = [Int((item >> 16) & 0xFF), Int((item >> 8) & 0xFF), Int(item & 0xFF)]
        let gap: Int = (0..<3).map { abs(ground[$0] - wanted[$0]) }.max() ?? 0
        // Nur heller Grund, und nie ein Teil in fast derselben Farbe: Sonst fehlte ein Stück vom Hemd.
        guard (ground.min() ?? 0) >= 185, gap >= 40 else { return nil }

        func away(_ place: Int) -> Int {
            let red: Int = abs(Int(source[place * 4]) - ground[0])
            let green: Int = abs(Int(source[place * 4 + 1]) - ground[1])
            let blue: Int = abs(Int(source[place * 4 + 2]) - ground[2])
            return max(red, max(green, blue))
        }
        let calm: Int = (0..<width).filter { away($0) <= tolerance }.count
        guard calm * 10 >= width * 8 else { return nil }

        // Vom Rand her alles wegnehmen, was zusammenhängend Hintergrund ist.
        var isGone = [Bool](repeating: false, count: width * height)
        var open: [Int] = []
        func visit(_ place: Int) {
            guard !isGone[place], away(place) <= tolerance else { return }
            isGone[place] = true
            open.append(place)
        }
        for x in 0..<width {
            visit(x)
            visit((height - 1) * width + x)
        }
        for y in 0..<height {
            visit(y * width)
            visit(y * width + width - 1)
        }
        while let place = open.popLast() {
            let x: Int = place % width
            if x > 0 { visit(place - 1) }
            if x < width - 1 { visit(place + 1) }
            if place >= width { visit(place - width) }
            if place < width * (height - 1) { visit(place + width) }
        }

        // Links muss das Teil frei stehen, sonst bliebe dort eine gerade Kante wie bei einem Kasten.
        let freeLeft: Int = (0..<height).filter { isGone[$0 * width] }.count
        guard freeLeft * 10 >= height * 7 else { return nil }
        var left = width, right = -1, top = height, bottom = -1, kept = 0
        for y in 0..<height {
            for x in 0..<width where !isGone[y * width + x] {
                kept += 1
                left = min(left, x)
                right = max(right, x)
                top = min(top, y)
                bottom = max(bottom, y)
            }
        }
        guard kept * 10 >= width * height, kept * 100 <= width * height * 92, right - left > 8, bottom - top > 8 else { return nil }

        let newWidth: Int = right - left + 1
        let newHeight: Int = bottom - top + 1
        var pixels = [UInt8](repeating: 0, count: newWidth * newHeight * 4)
        for y in top...bottom {
            for x in left...right {
                let place: Int = y * width + x
                if isGone[place] { continue }
                let isEdge: Bool = (x > 0 && isGone[place - 1]) || (x < width - 1 && isGone[place + 1])
                    || (y > 0 && isGone[place - width]) || (y < height - 1 && isGone[place + width])
                let target: Int = ((y - top) * newWidth + x - left) * 4
                // Nur die äußerste Linie wird weich: Dort ist der helle Grund schon eingemischt und wird herausgerechnet.
                let cover: Double = isEdge ? min(1, max(0.15, Double(away(place)) / 60)) : 1
                for part in 0..<3 {
                    let value: Double = Double(source[place * 4 + part]) - (1 - cover) * Double(ground[part])
                    pixels[target + part] = UInt8(min(max(value, 0), cover * 255))
                }
                pixels[target + 3] = UInt8(cover * 255)
            }
        }
        return Result(pixels: pixels, width: newWidth, height: newHeight, touchesRight: right == width - 1, touchesBottom: bottom == height - 1)
    }

    private static func opaqueBytes(of image: CGImage) -> [UInt8]? {
        // Gemerkte Bilder sind klein; ein sehr großes wird nicht ausgeschnitten.
        guard image.width * image.height <= 400_000, let space = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
        let width: Int = image.width, height: Int = image.height
        var data = [UInt8](repeating: 255, count: width * height * 4)
        let isDrawn: Bool = data.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                          space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        return isDrawn ? data : nil
    }

    private static func draw(_ result: Result) -> UIImage? {
        guard let space = CGColorSpace(name: CGColorSpace.sRGB), let provider = CGDataProvider(data: Data(result.pixels) as CFData) else { return nil }
        let info = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue)
        let image = CGImage(width: result.width, height: result.height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: result.width * 4,
                            space: space, bitmapInfo: info, provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
        return image.map { UIImage(cgImage: $0) }
    }
}
