import CoreImage
import UIKit

/// Helligkeit eines Fotos als kleines Raster (0 schwarz, 255 weiß). Ohne Ansicht und ohne Dateien, damit es prüfbar ist.
struct GrayMap {
    let width: Int
    let height: Int
    let pixels: [UInt8]

    init(width: Int, height: Int, pixels: [UInt8]) {
        self.width = width
        self.height = height
        self.pixels = pixels
    }

    init?(_ image: CGImage, width wanted: Int) {
        let width = min(wanted, image.width)
        guard width > 40, image.width > 0 else { return nil }
        let height = max(1, Int((Double(image.height) * Double(width) / Double(image.width)).rounded()))
        var pixels = [UInt8](repeating: 0, count: width * height)
        let drawn = pixels.withUnsafeMutableBytes { raw -> Bool in
            guard let context = CGContext(data: raw.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width,
                                          space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return false }
            context.interpolationQuality = .medium
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard drawn else { return nil }
        self.init(width: width, height: height, pixels: pixels)
    }

    /// Helligkeit, unter der ein Anteil `share` aller Punkte liegt.
    static func level(_ values: [UInt8], _ share: Double) -> Int {
        guard !values.isEmpty else { return 0 }
        var counts = [Int](repeating: 0, count: 256)
        values.withUnsafeBufferPointer { for value in $0 { counts[Int(value)] += 1 } }
        var left = min(values.count - 1, Int(Double(values.count) * share))
        for (value, count) in counts.enumerated() {
            left -= count
            if left < 0 { return value }
        }
        return 255
    }
}

/// Vier Ecken des Blatts auf dem Foto (0 bis 1, Ursprung oben links): oben links, oben rechts, unten rechts, unten links.
struct SheetCorners: Equatable {
    var points: [CGPoint]

    /// Etwas nach innen, damit vom Tisch nichts stehen bleibt.
    func inset(_ share: CGFloat) -> SheetCorners {
        let x = points.map(\.x).reduce(0, +) / 4
        let y = points.map(\.y).reduce(0, +) / 4
        return SheetCorners(points: points.map { CGPoint(x: $0.x + (x - $0.x) * share, y: $0.y + (y - $0.y) * share) })
    }
}

/// Findet das Blatt vor dunklerem Grund. Antwortet nur, wenn alle vier Kanten gerade und eindeutig sind.
enum SheetFinder {
    static func corners(in map: GrayMap) -> SheetCorners? {
        let w = map.width, h = map.height
        guard w >= 60, h >= 60 else { return nil }
        var ring: [UInt8] = []
        for y in 0..<h {
            for x in 0..<w where y < 3 || y >= h - 3 || x < 3 || x >= w - 3 { ring.append(map.pixels[y * w + x]) }
        }
        // Rundum dunkler Tisch, innen helles Papier, dazwischen ein deutlicher Sprung.
        let table = GrayMap.level(ring, 0.9)
        let paper = GrayMap.level(map.pixels, 0.75)
        guard paper - table >= 50 else { return nil }
        let limit = UInt8((paper + table) / 2)

        /// Erster heller Punkt (vier in Folge) einer Zeile oder Spalte, gezählt vom Rand.
        func first(_ count: Int, _ value: (Int) -> UInt8) -> Int? {
            var run = 0
            for i in 0..<count {
                run = value(i) > limit ? run + 1 : 0
                if run == 4 { return i - 3 }
            }
            return nil
        }
        func edge(_ range: Range<Int>, _ find: (Int) -> Double?) -> Edge? {
            var points: [(at: Double, value: Double)] = []
            for k in range {
                if let value = find(k) { points.append((at: Double(k) + 0.5, value: value)) }
            }
            guard Double(points.count) >= 0.9 * Double(range.count) else { return nil }
            return Edge(points)
        }
        let rows = (h * 12 / 100)..<(h * 88 / 100)
        let columns = (w * 12 / 100)..<(w * 88 / 100)
        // Liegt das Papier schon am Bildrand an, ist dort keine Kante: keine Aussage.
        guard let left = edge(rows, { y in first(w) { map.pixels[y * w + $0] }.flatMap { $0 > 0 ? Double($0) : nil } }),
              let right = edge(rows, { y in first(w) { map.pixels[y * w + w - 1 - $0] }.flatMap { $0 > 0 ? Double(w - $0) : nil } }),
              let top = edge(columns, { x in first(h) { map.pixels[$0 * w + x] }.flatMap { $0 > 0 ? Double($0) : nil } }),
              let bottom = edge(columns, { x in first(h) { map.pixels[(h - 1 - $0) * w + x] }.flatMap { $0 > 0 ? Double(h - $0) : nil } }) else { return nil }
        let points = [left.meets(top), right.meets(top), right.meets(bottom), left.meets(bottom)]
        guard isPlausible(points, width: Double(w), height: Double(h)) else { return nil }
        return SheetCorners(points: points.map { CGPoint(x: $0.x / CGFloat(w), y: $0.y / CGFloat(h)) })
    }

    /// Fast rechtwinklig, groß genug und innerhalb des Fotos.
    private static func isPlausible(_ p: [CGPoint], width: Double, height: Double) -> Bool {
        var area = 0.0
        for i in 0..<4 {
            let a = p[i], b = p[(i + 1) % 4], c = p[(i + 3) % 4]
            guard a.x > -0.02 * width, a.x < 1.02 * width, a.y > -0.02 * height, a.y < 1.02 * height else { return false }
            area += Double(a.x * b.y - b.x * a.y) / 2
            let u = CGVector(dx: b.x - a.x, dy: b.y - a.y), v = CGVector(dx: c.x - a.x, dy: c.y - a.y)
            let length = hypot(u.dx, u.dy) * hypot(v.dx, v.dy)
            guard length > 1 else { return false }
            // Abweichung vom rechten Winkel höchstens rund 15 Grad.
            guard abs(u.dx * v.dx + u.dy * v.dy) / length <= 0.26 else { return false }
        }
        return abs(area) >= 0.35 * width * height
    }

    /// Gerade `Wert = a · Stelle + b` durch die Randpunkte; `nil`, wenn mehr als 15 % daneben liegen.
    private struct Edge {
        let a: Double
        let b: Double

        init?(_ all: [(at: Double, value: Double)]) {
            var points = all
            var a = 0.0, b = 0.0
            for _ in 0..<4 {
                guard points.count >= 20 else { return nil }
                let n = Double(points.count)
                let meanAt = points.reduce(0) { $0 + $1.at } / n
                let meanValue = points.reduce(0) { $0 + $1.value } / n
                var top = 0.0, bottom = 0.0
                for p in points {
                    top += (p.at - meanAt) * (p.value - meanValue)
                    bottom += (p.at - meanAt) * (p.at - meanAt)
                }
                guard bottom > 0 else { return nil }
                a = top / bottom
                b = meanValue - a * meanAt
                let slope = a, shift = b
                let mean = points.reduce(0) { $0 + abs($1.value - slope * $1.at - shift) } / n
                let limit = max(1.5, 2 * mean)
                points = points.filter { abs($0.value - slope * $0.at - shift) <= limit }
            }
            let slope = a, shift = b
            let close = all.filter { abs($0.value - slope * $0.at - shift) <= 1.6 }.count
            guard Double(close) >= 0.85 * Double(all.count) else { return nil }
            self.a = slope
            self.b = shift
        }

        /// Schnittpunkt dieser senkrechten Kante (x aus y) mit einer waagerechten (y aus x).
        func meets(_ other: Edge) -> CGPoint {
            let y = (other.a * b + other.b) / (1 - other.a * a)
            return CGPoint(x: a * y + b, y: y)
        }
    }
}

/// Umrechnung zwischen dem Foto und dem gerade gerichteten Blatt (beide 0 bis 1).
struct SheetMapping: Equatable {
    /// Zeilenweise 3 × 3, vom Blatt zum Foto.
    private let m: [Double]

    init?(_ corners: SheetCorners) {
        guard corners.points.count == 4 else { return nil }
        let x: [Double] = corners.points.map { Double($0.x) }
        let y: [Double] = corners.points.map { Double($0.y) }
        let dx1: Double = x[1] - x[2], dx2: Double = x[3] - x[2]
        let dy1: Double = y[1] - y[2], dy2: Double = y[3] - y[2]
        let sx: Double = (x[0] - x[1]) + (x[2] - x[3])
        let sy: Double = (y[0] - y[1]) + (y[2] - y[3])
        let d = dx1 * dy2 - dx2 * dy1
        guard abs(d) > 1e-9 else { return nil }
        let g: Double = (sx * dy2 - dx2 * sy) / d
        let h: Double = (dx1 * sy - sx * dy1) / d
        let xx: Double = x[1] - x[0] + g * x[1]
        let xy: Double = x[3] - x[0] + h * x[3]
        let yx: Double = y[1] - y[0] + g * y[1]
        let yy: Double = y[3] - y[0] + h * y[3]
        m = [xx, xy, x[0], yx, yy, y[0], g, h, 1]
    }

    func toPhoto(_ p: CGPoint) -> CGPoint { Self.apply(m, p) }

    func toSheet(_ p: CGPoint) -> CGPoint {
        // Umkehrung bis auf einen Faktor, der sich beim Teilen aufhebt.
        let a = m[0], b = m[1], c = m[2], d = m[3], e = m[4], f = m[5], g = m[6], h = m[7], k = m[8]
        let first: [Double] = [e * k - f * h, c * h - b * k, b * f - c * e]
        let second: [Double] = [f * g - d * k, a * k - c * g, c * d - a * f]
        let third: [Double] = [d * h - e * g, b * g - a * h, a * e - b * d]
        let i: [Double] = first + second + third
        return Self.apply(i, p)
    }

    private static func apply(_ m: [Double], _ p: CGPoint) -> CGPoint {
        let x = Double(p.x), y = Double(p.y)
        let w = m[6] * x + m[7] * y + m[8]
        guard abs(w) > 1e-9 else { return p }
        let outX: Double = m[0] * x + m[1] * y + m[2]
        let outY: Double = m[3] * x + m[4] * y + m[5]
        return CGPoint(x: outX / w, y: outY / w)
    }

    /// Senkrechter Bereich auf dem Foto → derselbe auf dem geraden Blatt, gemessen in der Blattmitte.
    func area(_ area: PhotoArea) -> PhotoArea {
        func y(_ value: Double) -> Double {
            let middle = toPhoto(CGPoint(x: 0.5, y: toSheet(CGPoint(x: 0.5, y: value)).y)).x
            return min(1, max(0, Double(toSheet(CGPoint(x: middle, y: value)).y)))
        }
        var out = area
        out.top = y(area.top)
        out.bottom = max(out.top + 0.03, y(area.bottom))
        return out
    }
}

/// Wo auf dem Blatt Druck steht: Kanten eines Abschnitts rücken in den weißen Zwischenraum, damit nie ein Notensystem
/// durchgeschnitten wird, und dann bis knapp an die eigenen Noten heran, damit nichts vom Nachbarn hereinragt.
struct SheetInk {
    /// Anteil dunkler Punkte je Zeile.
    let rows: [Double]

    init(rows: [Double]) { self.rows = rows }

    /// `margin`: Rand links und rechts in Prozent, der nicht zählt (Tischkante auf ungeraden Fotos).
    init?(_ image: UIImage, margin: Int = 4) {
        guard let cg = image.cgImage, let map = GrayMap(cg, width: 450) else { return nil }
        let limit = GrayMap.level(map.pixels, 0.75) - 40
        let from = map.width * margin / 100, to = map.width * (100 - margin) / 100
        rows = (0..<map.height).map { y in
            var dark = 0
            for x in from..<to where Int(map.pixels[y * map.width + x]) < limit { dark += 1 }
            return Double(dark) / Double(max(1, to - from))
        }
    }

    func whole(_ area: PhotoArea) -> PhotoArea {
        guard !rows.isEmpty else { return area }
        let count = rows.count, reach = max(1, count * 6 / 100)
        func blank(_ i: Int) -> Bool { i < 0 || i >= count || rows[i] < 0.004 }
        let top = Int((area.top * Double(count)).rounded()), bottom = Int((area.bottom * Double(count)).rounded())
        var out = area
        let air = max(1, count / 100)
        if let step = (0...reach).first(where: { blank(top - $0) }) {
            let free = max(0, top - step)
            // Erste bedruckte Zeile darunter, mit etwas Luft davor.
            if let ink = (free..<max(free + 1, min(count, bottom))).first(where: { !blank($0) }) {
                out.top = Double(max(free, ink - air)) / Double(count)
            } else if step > 0 {
                out.top = Double(free) / Double(count)
            }
        }
        if let step = (0...reach).first(where: { blank(bottom + $0) }) {
            let free = min(count, bottom + step)
            if let ink = (max(0, min(top, free - 1))..<free).last(where: { !blank($0) }) {
                out.bottom = Double(min(free, ink + 1 + air)) / Double(count)
            } else if step > 0 {
                out.bottom = Double(free) / Double(count)
            }
        }
        return out
    }
}

/// Richtet Notenfotos gerade und schneidet den Tisch weg, ganz auf dem iPhone. Ist die Lage des Blatts nicht sicher, bleibt
/// das Foto, wie es ist.
enum SheetStraightener {
    struct Result {
        let image: UIImage
        let mapping: SheetMapping
    }

    static func straighten(_ photo: UIImage) -> Result? {
        // Erst aufrecht drehen: Danach passen Punkte und Anzeige zusammen.
        let upright = photo.imageOrientation == .up ? photo : PieceStore.scaled(photo, maxSide: 2400)
        guard let cg = upright.cgImage, let map = GrayMap(cg, width: 300),
              let corners = SheetFinder.corners(in: map)?.inset(0.014), let mapping = SheetMapping(corners) else { return nil }
        let size = CGSize(width: cg.width, height: cg.height)
        // Core Image zählt von unten.
        func vector(_ i: Int) -> CIVector { CIVector(x: corners.points[i].x * size.width, y: (1 - corners.points[i].y) * size.height) }
        let input = CIImage(cgImage: cg)
        let output = input.applyingFilter("CIPerspectiveCorrection", parameters: [
            "inputTopLeft": vector(0), "inputTopRight": vector(1), "inputBottomRight": vector(2), "inputBottomLeft": vector(3)
        ])
        // Der äußerste Rand ist halb durchsichtig und stünde sonst als dunkler Strich um das Blatt.
        let left = ceil(output.extent.minX) + 2, bottom = ceil(output.extent.minY) + 2
        let inner = CGRect(x: left, y: bottom, width: floor(output.extent.maxX) - 2 - left, height: floor(output.extent.maxY) - 2 - bottom)
        guard output.extent.width > 100, output.extent.height > 100, output.extent.width < 10_000, output.extent.height < 10_000,
              let result = CIContext().createCGImage(output, from: inner) else { return nil }
        return Result(image: UIImage(cgImage: result), mapping: mapping)
    }

    /// Alle Seiten eines Stücks: gerade Fotos und die dazu passenden Bereiche der Abschnitte.
    static func prepare(_ photos: [UIImage], piece: Piece) -> (photos: [UIImage], piece: Piece) {
        var photos = photos, piece = piece
        for page in photos.indices {
            let straight = straighten(photos[page])
            if let straight { photos[page] = straight.image }
            let ink = SheetInk(photos[page], margin: straight == nil ? 4 : 1)
            for i in piece.sections.indices {
                guard var area = piece.sections[i].area, area.pageIndex == page else { continue }
                if let straight { area = straight.mapping.area(area) }
                piece.sections[i].area = ink?.whole(area) ?? area
            }
        }
        return (photos, piece)
    }
}
