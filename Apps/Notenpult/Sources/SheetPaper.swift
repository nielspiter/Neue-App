import Accelerate
import UIKit

/// Macht aus dem fotografierten Papier eine reine Druckseite, nur für die Anzeige: Grund wie die Seite der App, Noten kräftig,
/// im dunklen Modus umgekehrt. Das gespeicherte Foto bleibt, wie es ist. Ist nicht sicher, dass jede Notenlinie erhalten bleibt
/// (Druck kaum dunkler als das Papier, starkes Bildrauschen), gibt es keine Druckseite, und die App zeigt das Foto.
enum SheetPaper {
    struct Page {
        let light: UIImage
        let dark: UIImage
    }

    static func page(_ photo: UIImage) -> Page? {
        guard let cg = photo.cgImage, let map = GrayMap(cg, width: 2400), let values = clean(map),
              let light = tinted(values, map, ink: (0x11, 0x18, 0x27), paper: (0xFF, 0xFF, 0xFF)),
              let dark = tinted(values, map, ink: (0xE8, 0xEC, 0xF3), paper: (0x0D, 0x11, 0x17)) else { return nil }
        return Page(light: light, dark: dark)
    }

    /// 0 = Druck, 255 = Papier. `nil` = lieber das Foto zeigen.
    static func clean(_ map: GrayMap) -> [UInt8]? {
        guard map.width >= 40, map.height >= 12, let paper = background(map) else { return nil }
        // Durch das Papier daneben geteilt: Schatten und Farbstich verschwinden, der Druck bleibt.
        let below = vDSP.clip(vDSP.integerToFloatingPoint(paper, floatingPointType: Float.self), to: 5...255)
        let share = vDSP.divide(vDSP.integerToFloatingPoint(map.pixels, floatingPointType: Float.self), below)
        let even = vDSP.clip(vDSP.multiply(255, share), to: 0...255)
        guard let level = Level(bytes(even), width: map.width) else { return nil }
        let stretched = vDSP.multiply(255 / (level.white - level.ink), vDSP.add(-level.ink, even))
        return bytes(vDSP.clip(stretched, to: 0...255))
    }

    /// Ab welcher Helligkeit etwas Papier ist und wo der Druck am dunkelsten ist.
    struct Level: Equatable {
        let ink: Float
        let white: Float

        /// Das Korn des Papiers misst sich an den ruhigsten Kacheln des Blatts, dort steht sicher kein Druck. Ein Durchschnitt über
        /// alles ginge bei eng bedruckten Zeilen schief.
        private static let tile = 12

        init?(_ values: [UInt8], width: Int) {
            var counts = [Int](repeating: 0, count: 256)
            values.withUnsafeBufferPointer { for value in $0 { counts[Int(value)] += 1 } }
            func level(_ share: Double) -> Float {
                var left = Int(Double(values.count) * share)
                for (value, count) in counts.enumerated() {
                    left -= count
                    if left < 0 { return Float(value) }
                }
                return 255
            }
            let middle = level(0.5), ink = level(0.005), grain = Self.grain(values, width)
            // Alles, was heller ist als das Papier mit seinem Korn, wird Weiß.
            let dead = max(5, 1.5 * grain + 2)
            // Das Korn darf nur einen kleinen Teil des Abstands zum Druck schlucken und nie mehr als 8 von 255 Stufen: Der dunkelste
            // Druck sind die Notenköpfe, die Linien und Bleistift-Einträge daneben können viel blasser sein.
            guard dead <= 8, dead <= 0.15 * (middle - ink) else { return nil }
            self.ink = ink
            white = middle - dead
        }

        /// Unterschied zwischen hellstem und dunkelstem Punkt einer ruhigen Kachel.
        private static func grain(_ values: [UInt8], _ width: Int) -> Float {
            let height = values.count / max(1, width)
            var spans: [UInt8] = []
            values.withUnsafeBufferPointer { all in
                for top in stride(from: 0, to: height - tile + 1, by: tile) {
                    for left in stride(from: 0, to: width - tile + 1, by: tile) {
                        var low: UInt8 = 255, high: UInt8 = 0
                        for y in top..<(top + tile) {
                            for x in left..<(left + tile) {
                                let value = all[y * width + x]
                                if value < low { low = value }
                                if value > high { high = value }
                            }
                        }
                        spans.append(high - low)
                    }
                }
            }
            // Mitte des ruhigsten Zehntels. Zu klein für eine Kachel: keine Aussage, also volles Korn.
            guard !spans.isEmpty else { return 255 }
            return Float(spans.sorted()[spans.count / 20])
        }
    }

    private static func bytes(_ values: [Float]) -> [UInt8] {
        vDSP.floatingPointToInteger(values, integerType: UInt8.self, rounding: .towardNearestInteger)
    }

    /// Helligkeit des Papiers an jeder Stelle: verkleinert, jeweils das Hellste der Umgebung, weich gezeichnet.
    private static func background(_ map: GrayMap) -> [UInt8]? {
        let step = max(2, min(12, map.width / 180))
        let w = max(8, map.width / step), h = max(4, map.height / step)
        guard let source = image(map.pixels, map.width, map.height), let small = draw(source, w, h) else { return nil }
        let wide = window(small, w, h, radius: 4) { $0.max() ?? 0 }
        let soft = window(wide, w, h, radius: 3) { UInt8($0.reduce(0) { $0 + Int($1) } / max(1, $0.count)) }
        guard let smooth = image(soft, w, h) else { return nil }
        return draw(smooth, map.width, map.height)
    }

    /// Fasst je Punkt seine Nachbarn zusammen, erst waagerecht, dann senkrecht.
    private static func window(_ values: [UInt8], _ w: Int, _ h: Int, radius: Int, _ join: (ArraySlice<UInt8>) -> UInt8) -> [UInt8] {
        var rows = values
        for y in 0..<h {
            for x in 0..<w { rows[y * w + x] = join(values[(y * w + max(0, x - radius))...(y * w + min(w - 1, x + radius))]) }
        }
        var out = rows
        for x in 0..<w {
            let column = (0..<h).map { rows[$0 * w + x] }
            for y in 0..<h { out[y * w + x] = join(column[max(0, y - radius)...min(h - 1, y + radius)]) }
        }
        return out
    }

    private static func image(_ values: [UInt8], _ width: Int, _ height: Int, space: CGColorSpace = CGColorSpaceCreateDeviceGray()) -> CGImage? {
        guard let provider = CGDataProvider(data: Data(values) as CFData) else { return nil }
        return CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 8, bytesPerRow: width, space: space,
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue), provider: provider, decode: nil,
                       shouldInterpolate: true, intent: .defaultIntent)
    }

    private static func draw(_ image: CGImage, _ width: Int, _ height: Int) -> [UInt8]? {
        var out = [UInt8](repeating: 0, count: width * height)
        let drawn = out.withUnsafeMutableBytes { raw -> Bool in
            guard let context = CGContext(data: raw.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width,
                                          space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return false }
            context.interpolationQuality = .high
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        return drawn ? out : nil
    }

    /// Farben über eine Farbtafel: 0 = Druck, 255 = Papier.
    private static func tinted(_ values: [UInt8], _ map: GrayMap, ink: (Int, Int, Int), paper: (Int, Int, Int)) -> UIImage? {
        func mix(_ a: Int, _ b: Int, _ share: Int) -> UInt8 { UInt8((a * (255 - share) + b * share) / 255) }
        let table = (0...255).flatMap { [mix(ink.0, paper.0, $0), mix(ink.1, paper.1, $0), mix(ink.2, paper.2, $0)] }
        guard let base = CGColorSpace(name: CGColorSpace.sRGB), let space = CGColorSpace(indexedBaseSpace: base, last: 255, colorTable: table),
              let cg = image(values, map.width, map.height, space: space) else { return nil }
        // Einmal ausgerechnet, danach ein gewöhnliches Bild.
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        let size = CGSize(width: map.width, height: map.height)
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in UIImage(cgImage: cg).draw(in: CGRect(origin: .zero, size: size)) }
    }
}

/// Ein Notenfoto und, wenn es sicher geht, seine Druckseite.
struct SheetPicture {
    let photo: UIImage
    let page: SheetPaper.Page?
    /// Wo die Notenzeilen stehen.
    let staves: SheetStaves

    init(_ photo: UIImage) {
        self.photo = photo
        page = SheetPaper.page(photo)
        staves = photo.cgImage.flatMap { GrayMap($0, width: 1200) }.map { SheetStaves($0) } ?? SheetStaves(systems: [0...1], left: 0, right: 1)
    }

    var size: CGSize { photo.size }

    static func all(_ photos: [UIImage]) async -> [SheetPicture] {
        await Task.detached(priority: .userInitiated) { photos.map { SheetPicture($0) } }.value
    }
}
