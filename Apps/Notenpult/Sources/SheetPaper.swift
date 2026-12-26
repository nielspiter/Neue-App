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
        let below = vDSP.clip(paper, to: 5...255)
        let share = vDSP.divide(vDSP.integerToFloatingPoint(map.pixels, floatingPointType: Float.self), below)
        let even = vDSP.clip(vDSP.multiply(255, share), to: 0...255)
        guard let level = Level(bytes(even), width: map.width) else { return nil }
        // Knapp unter Weiß liegt nur noch der Hauch zwischen eng stehenden Linien: auch Papier.
        let stretched = vDSP.multiply(272 / (level.white - level.ink), vDSP.add(-level.ink, even))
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

    /// Helligkeit des Papiers an jeder Stelle: Erst das Hellste, dann davon das Dunkelste der Umgebung. Noten sind schmaler als das Fenster
    /// und verschwinden, ein Schatten behält seine Kante genau dort, wo sie ist. Weich gezeichnet nur nach unten: So entsteht an der
    /// Kante kein grauer Saum.
    private static func background(_ map: GrayMap) -> [Float]? {
        let size = 2 * max(6, map.width / 48) + 1, pad = size
        let wide = map.width + 2 * pad, high = map.height + 2 * pad
        // Der Rand setzt sich nach außen fort; sonst bliebe dort, wo ein Schatten die Bildkante schneidet, eine Ecke stehen.
        var source = [UInt8](repeating: 0, count: wide * high)
        source.withUnsafeMutableBytes { out in
            map.pixels.withUnsafeBytes { from in
                guard let out = out.baseAddress, let from = from.baseAddress else { return }
                for y in 0..<high {
                    let row = from + min(max(y - pad, 0), map.height - 1) * map.width, to = out + y * wide
                    memset(to, Int32(row.load(as: UInt8.self)), pad)
                    memcpy(to + pad, row, map.width)
                    memset(to + pad + map.width, Int32(row.load(fromByteOffset: map.width - 1, as: UInt8.self)), pad)
                }
            }
        }
        var bright = [UInt8](repeating: 0, count: source.count), closed = bright, soft = bright
        let isDone = source.withUnsafeMutableBytes { a in
            bright.withUnsafeMutableBytes { b in
                closed.withUnsafeMutableBytes { c in
                    soft.withUnsafeMutableBytes { d -> Bool in
                        func buffer(_ bytes: UnsafeMutableRawBufferPointer) -> vImage_Buffer {
                            vImage_Buffer(data: bytes.baseAddress, height: vImagePixelCount(high), width: vImagePixelCount(wide), rowBytes: wide)
                        }
                        var from = buffer(a), middle = buffer(b), to = buffer(c), blurred = buffer(d)
                        let kernel = UInt32(2 * (size / 8) + 1), none = vImage_Flags(kvImageNoFlags)
                        return vImageMax_Planar8(&from, &middle, nil, 0, 0, numericCast(size), numericCast(size), none) == kvImageNoError
                            && vImageMin_Planar8(&middle, &to, nil, 0, 0, numericCast(size), numericCast(size), none) == kvImageNoError
                            && vImageBoxConvolve_Planar8(&to, &blurred, nil, 0, 0, kernel, kernel, 0, vImage_Flags(kvImageEdgeExtend)) == kvImageNoError
                    }
                }
            }
        }
        guard isDone else { return nil }
        func inner(_ values: [UInt8]) -> [Float] {
            var out = [UInt8]()
            out.reserveCapacity(map.pixels.count)
            for y in 0..<map.height {
                let from = (y + pad) * wide + pad
                out.append(contentsOf: values[from..<(from + map.width)])
            }
            return vDSP.integerToFloatingPoint(out, floatingPointType: Float.self)
        }
        return vDSP.minimum(inner(closed), inner(soft))
    }

    /// Ein Foto ohne sichere Druckseite im dunklen Modus: ohne Farbe und um ein Drittel dunkler, damit es nicht blendet.
    static func dimmed(_ photo: UIImage) -> UIImage? {
        guard let map = photo.cgImage.flatMap({ GrayMap($0, width: 2400) }),
              let cg = image(map.pixels.map { UInt8(Int($0) * 65 / 100) }, map.width, map.height, space: CGColorSpaceCreateDeviceGray()) else { return nil }
        return UIImage(cgImage: cg)
    }

    private static func image(_ values: [UInt8], _ width: Int, _ height: Int, space: CGColorSpace) -> CGImage? {
        guard let provider = CGDataProvider(data: Data(values) as CFData) else { return nil }
        return CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 8, bytesPerRow: width, space: space,
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue), provider: provider, decode: nil,
                       shouldInterpolate: true, intent: .defaultIntent)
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
