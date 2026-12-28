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
    /// Eigene Angaben zu den Wänden, damit sie beim nächsten Öffnen wieder dastehen. Fehlt in älteren Räumen.
    var need: PaintNeed?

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
/// Bei weißen Wänden ist die Ecke zur Decke oder zur Nachbarwand kaum heller oder dunkler: Dafür sucht `WallField`
/// lange gerade Knicke in der Helligkeit. Licht und Schatten der Wand bleiben erhalten.
enum WallPaint {
    static let defaultTolerance = 30.0
    static let toleranceRange = 12.0...70.0

    /// Deckkraft je Bildpunkt (0 bis 255) für die Flächen um die angetippten Stellen, mit schmalem weichem Rand.
    static func mask(in image: PixelImage, points: [PaintPoint], tolerance: Double) -> [UInt8] {
        mask(in: WallField(image), points: points, tolerance: tolerance)
    }

    /// Wie oben, aber mit schon untersuchtem Foto: So bleibt jedes weitere Antippen schnell.
    static func mask(in field: WallField, points: [PaintPoint], tolerance: Double) -> [UInt8] {
        let empty = [UInt8](repeating: 0, count: field.width * field.height)
        guard field.width > 1, field.height > 1 else { return empty }
        let kept = points.filter(\.keeps).map { field.index(of: $0) }
        // „Ausnehmen“ auf einer gefärbten Stelle nimmt genau diese Stelle zurück.
        let seeds = points.filter { !$0.keeps }.map { field.index(of: $0) }
            .filter { seed in !kept.contains { field.isNear($0, seed, distance: field.dotRadius / 2) } }
        guard !seeds.isEmpty else { return empty }
        return field.mask(seeds: seeds, kept: kept, tolerance: Float(tolerance))
    }

    /// Foto mit neuer Farbe auf der Fläche. Am Rand mischen sich im Foto Wand und Gegenstand in einem Bildpunkt: Dort wird nur
    /// der Anteil der alten Wandfarbe durch die neue ersetzt. So bleibt kein Saum, und nichts färbt auf Möbel ab.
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
        let inside = mask.map { $0 > 127 }
        let wall = WallField.spread(inside, width: image.width, height: image.height, radius: 2, all: true)
        let other = WallField.spread(inside.map { !$0 }, width: image.width, height: image.height, radius: 2, all: true)
        let lights = evened(image, wall: wall, other: other)
        var out = image
        for index in mask.indices where !other[index] {
            if !wall[index], let edge = edgeShare(at: index, in: image, wall: wall, other: other, mask: mask[index]) {
                let light = min(max(edge.light / mean, 0.3), 1.5)
                for channel in 0..<3 {
                    let position = index * 4 + channel
                    let change = (min(target[channel] * light, 255) - edge.wall[channel]) * edge.share
                    out.rgba[position] = UInt8(min(max(Float(image.rgba[position]) + change, 0), 255))
                }
                continue
            }
            let light = min(max(lights[index] / mean, 0.3), 1.5)
            let alpha: Float = wall[index] ? 1 : Float(mask[index]) / 255
            for channel in 0..<3 {
                let position = index * 4 + channel
                let old = Float(image.rgba[position])
                let new = min(target[channel] * light, 255)
                out.rgba[position] = UInt8(min(max(old + (new - old) * alpha, 0), 255))
            }
        }
        return out
    }

    /// Helligkeit der Wand, wie sie frisch gestrichen aussieht: Der neue Anstrich deckt alte Flecken und Dübelstellen, weiche Lichtverläufe
    /// und deutliche Schatten bleiben.
    private static func evened(_ image: PixelImage, wall: [Bool], other: [Bool]) -> [Float] {
        let w = image.width
        let h = image.height
        var lights = wall.indices.map { luma(image.rgba, $0) }
        var sums = [Float](repeating: 0, count: lights.count)
        var parts = sums
        for index in wall.indices where wall[index] {
            sums[index] = lights[index]
            parts[index] = 1
        }
        let near = max(2, max(w, h) / 160)
        let far = max(4, max(w, h) / 16)
        let nearSums = WallField.box(sums, width: w, height: h, radius: near)
        let nearParts = WallField.box(parts, width: w, height: h, radius: near)
        for radius in [far, far / 2] {
            sums = WallField.box(sums, width: w, height: h, radius: radius)
            parts = WallField.box(parts, width: w, height: h, radius: radius)
        }
        for index in wall.indices where !other[index] && parts[index] > 0.02 {
            let base = sums[index] / parts[index]
            let off = lights[index] - base
            // Flecken weichen wenig vom Umfeld ab, Schatten von Möbeln viel.
            let around = nearParts[index] > 0.02 ? nearSums[index] / nearParts[index] - base : off
            let t = min(max((abs(around) - 8) / 14, 0), 1)
            let shadow = t * t * (3 - 2 * t)
            lights[index] = base + off * (0.25 + 0.75 * shadow)
        }
        return lights
    }

    /// Wie viel Wand in einem Bildpunkt am Rand steckt: Vergleich mit der sicheren Wand und dem Gegenstand daneben.
    /// `nil`, wenn keine sichere Wand in der Nähe ist.
    private static func edgeShare(at index: Int, in image: PixelImage, wall: [Bool], other: [Bool],
                                  mask: UInt8) -> (wall: [Float], light: Float, share: Float)? {
        let x = index % image.width
        let y = index / image.width
        var near = [Float](repeating: 0, count: 3)
        var beside = [Float](repeating: 0, count: 3)
        var nearCount: Float = 0
        var besideCount: Float = 0
        for row in max(y - 4, 0)...min(y + 4, image.height - 1) {
            for column in max(x - 4, 0)...min(x + 4, image.width - 1) {
                let i = row * image.width + column
                if wall[i] {
                    nearCount += 1
                    for channel in 0..<3 { near[channel] += Float(image.rgba[i * 4 + channel]) }
                } else if other[i] {
                    besideCount += 1
                    for channel in 0..<3 { beside[channel] += Float(image.rgba[i * 4 + channel]) }
                }
            }
        }
        guard nearCount > 0 else { return nil }
        for channel in 0..<3 { near[channel] /= nearCount }
        if let mixed = tintShare(at: index, in: image, near: near, other: other) { return mixed }
        var share = Float(mask) / 255
        if besideCount > 0 {
            for channel in 0..<3 { beside[channel] /= besideCount }
            var span: Float = 0
            var along: Float = 0
            for channel in 0..<3 {
                let step = near[channel] - beside[channel]
                span += step * step
                along += (Float(image.rgba[index * 4 + channel]) - beside[channel]) * step
            }
            // Sehen Wand und Gegenstand fast gleich aus, bleibt es beim weichen Rand.
            if span > 300 {
                let mix = min(max(along / span, 0), 1)
                var miss: Float = 0
                for channel in 0..<3 {
                    let off = Float(image.rgba[index * 4 + channel]) - beside[channel] - mix * (near[channel] - beside[channel])
                    miss += off * off
                }
                // Passt die Mischung nicht, liegt hier etwas Drittes, z. B. ein schmaler Bilderrahmen.
                if miss < 900 { share = mix } else if share < 0.6 { share = 0 }
            }
        }
        let light: Float = 0.299 * near[0] + 0.587 * near[1] + 0.114 * near[2]
        return (near, light, share)
    }

    /// Dasselbe an farbigen Wänden, nur am Farbton gemessen: Ein dunkler oder heller Strich an der Kante bekommt so keinen blauen Rand, und ein
    /// Rest der alten Wandfarbe verschwindet. `nil`, wenn der Gegenstand daneben fast denselben Farbton hat.
    private static func tintShare(at index: Int, in image: PixelImage, near: [Float], other: [Bool]) -> (wall: [Float], light: Float, share: Float)? {
        func tint(_ color: [Float]) -> (light: Float, tone: [Float]) {
            let light: Float = max(0.299 * color[0] + 0.587 * color[1] + 0.114 * color[2], 1)
            return (light, color.map { $0 / light })
        }
        let wall = tint(near).tone
        var strength: Float = 0
        for channel in 0..<3 { strength += (wall[channel] - 1) * (wall[channel] - 1) }
        guard strength > 0.02 else { return nil }
        let x = index % image.width
        let y = index / image.width
        var beside = [Float](repeating: 0, count: 3)
        var count: Float = 0
        for row in max(y - 4, 0)...min(y + 4, image.height - 1) {
            for column in max(x - 4, 0)...min(x + 4, image.width - 1) {
                let i = row * image.width + column
                guard other[i] else { continue }
                let r = Float(image.rgba[i * 4]), g = Float(image.rgba[i * 4 + 1]), b = Float(image.rgba[i * 4 + 2])
                let light: Float = max(0.299 * r + 0.587 * g + 0.114 * b, 1)
                var like: Float = (r / light - 1) * (wall[0] - 1)
                like += (g / light - 1) * (wall[1] - 1)
                like += (b / light - 1) * (wall[2] - 1)
                // Übersehene Wand zählt nicht zum Gegenstand.
                guard like / strength < 0.6 else { continue }
                beside[0] += r
                beside[1] += g
                beside[2] += b
                count += 1
            }
        }
        guard count > 0 else { return nil }
        let mean: [Float] = beside.map { $0 / count }
        let thing = tint(mean).tone
        let own: [Float] = (0..<3).map { Float(image.rgba[index * 4 + $0]) }
        let here = tint(own)
        var span: Float = 0
        var along: Float = 0
        for channel in 0..<3 {
            let step = wall[channel] - thing[channel]
            span += step * step
            along += (here.tone[channel] - thing[channel]) * step
        }
        guard span > 0.02 else { return nil }
        return (wall.map { $0 * here.light }, here.light, min(max(along / span, 0), 1))
    }

    /// Farbprobe in der Schärfe des Fotos. Gerechnet wird im kleinen Bild; hier kommt nur der Unterschied der Farben auf das größere,
    /// so bleiben Stoff, Holz und Kanten so fein wie aufgenommen.
    static func sharp(_ photo: UIImage, small: PixelImage, painted: PixelImage) -> UIImage? {
        guard small.width > 1, small.height > 1, painted.rgba.count == small.rgba.count,
              var full = PixelImage(photo, maxSide: 1600), full.width > small.width else { return painted.uiImage }
        let w = small.width
        let stepX = Float(w) / Float(full.width)
        let stepY = Float(small.height) / Float(full.height)
        let fullWidth = full.width
        let fullHeight = full.height
        full.rgba.withUnsafeMutableBufferPointer { target in
            small.rgba.withUnsafeBufferPointer { old in
                painted.rgba.withUnsafeBufferPointer { new in
                    for y in 0..<fullHeight {
                        let v = min(max((Float(y) + 0.5) * stepY - 0.5, 0), Float(small.height - 1))
                        let top = min(Int(v), small.height - 2)
                        let down = v - Float(top)
                        for x in 0..<fullWidth {
                            let u = min(max((Float(x) + 0.5) * stepX - 0.5, 0), Float(w - 1))
                            let left = min(Int(u), w - 2)
                            let right = u - Float(left)
                            let first = (top * w + left) * 4
                            let second = first + w * 4
                            let out = (y * fullWidth + x) * 4
                            for channel in 0..<3 {
                                let a = Float(new[first + channel]) - Float(old[first + channel])
                                let b = Float(new[first + 4 + channel]) - Float(old[first + 4 + channel])
                                let c = Float(new[second + channel]) - Float(old[second + channel])
                                let d = Float(new[second + 4 + channel]) - Float(old[second + 4 + channel])
                                let upper = a + (b - a) * right
                                let lower = c + (d - c) * right
                                let change = upper + (lower - upper) * down
                                if change == 0 { continue }
                                let value = Float(target[out + channel]) + change
                                target[out + channel] = UInt8(min(max(value, 0), 255))
                            }
                        }
                    }
                }
            }
        }
        return full.uiImage
    }

    /// „#A1B2C3“ → Farbanteile; `nil`, wenn der Code nicht stimmt.
    static func rgb(_ hex: String) -> (red: UInt8, green: UInt8, blue: UInt8)? {
        let cleaned = hex.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: "#", with: "")
        guard cleaned.count == 6, let value = UInt32(cleaned, radix: 16) else { return nil }
        return (UInt8((value >> 16) & 0xFF), UInt8((value >> 8) & 0xFF), UInt8(value & 0xFF))
    }

    /// Fertige Farbprobe; `nil` ohne gültige Farbe oder ohne angetippte Stelle.
    static func preview(of image: PixelImage, draft: PaintDraft, field: WallField? = nil) -> PixelImage? {
        result(of: image, draft: draft, field: field)?.image
    }

    /// Farbprobe mit dem gefärbten Anteil am Foto (0 bis 1).
    static func result(of image: PixelImage, draft: PaintDraft, field: WallField? = nil) -> (image: PixelImage, share: Double)? {
        guard !draft.points.isEmpty, let color = rgb(draft.hex) else { return nil }
        let area = mask(in: field ?? WallField(image), points: draft.points, tolerance: draft.tolerance)
        return (painted(image, mask: area, red: color.red, green: color.green, blue: color.blue), share(of: area))
    }

    /// Anteil der gefärbten Bildpunkte.
    static func share(of mask: [UInt8]) -> Double {
        Double(mask.reduce(0) { $0 + ($1 > 127 ? 1 : 0) }) / Double(max(mask.count, 1))
    }

    /// Farbprobe ohne Antippen für den fertigen Vorschlag: die Wand an der Stelle des Streich-Schritts in der vorgeschlagenen Farbe.
    /// Nur bei farbigen Wänden, dort ist die Fläche sicher zu finden; sonst `nil`, und der Nutzer tippt die Wand selbst an.
    static func automatic(for proposal: InteriorProposal, photo: UIImage) -> (draft: PaintDraft, image: UIImage)? {
        guard let draft = proposal.wallDraft, let point = draft.points.first, let color = rgb(draft.hex),
              let pixels = PixelImage(photo) else { return nil }
        let field = WallField(pixels)
        guard field.isColoured(at: field.index(of: point)) else { return nil }
        let area = mask(in: field, points: draft.points, tolerance: draft.tolerance)
        guard (0.05...0.5).contains(share(of: area)),
              let image = sharp(photo, small: pixels, painted: painted(pixels, mask: area, red: color.red, green: color.green, blue: color.blue))
        else { return nil }
        return (draft, image)
    }

    // MARK: Rechnen

    private static func luma(_ data: [UInt8], _ index: Int) -> Float {
        let i = index * 4
        return 0.299 * Float(data[i]) + 0.587 * Float(data[i + 1]) + 0.114 * Float(data[i + 2])
    }
}

/// Untersuchtes Foto: Helligkeit und Farbton, geglättet, dazu Möbelkanten und die feinen Knicke zwischen zwei Wänden.
struct WallField: Sendable {
    let width: Int
    let height: Int
    private let light: [Float]
    private let blue: [Float]
    private let red: [Float]
    /// Dasselbe schwächer geglättet: So bleiben schmale Gegenstände vor der Wand erkennbar.
    private let sharpLight: [Float]
    private let sharpBlue: [Float]
    private let sharpRed: [Float]
    /// Unterschied über sechs Bildpunkte Abstand: groß an Möbelkanten, klein auf einer glatten Wand.
    private let edge: [Float]
    /// Unterschied zum direkten Nachbarn: Hier sitzt am Ende der Farbrand.
    private let fine: [Float]
    /// Lange gerade Knicke der Helligkeit, in halber Auflösung.
    private let crease: [Float]
    /// Übliche Stärke zufälliger Knicke in diesem Foto (Rauschen, Raufaser).
    private let noise: Float
    /// Lange scharfe Kanten, auch schwache: Deckenkante, Wandecke, Fensterrahmen, Heizkörper, Schrankseite.
    private let ridge: [Bool]
    private let halfWidth: Int
    private let halfHeight: Int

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
                let value: Float = 0.299 * Float(data[i]) + 0.587 * Float(data[i + 1]) + 0.114 * Float(data[i + 2])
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
        var fine = [Float](repeating: 0, count: count)
        for values in [light, blue, red] { Self.addSlope(of: values, width: w, height: h, distance: 3, to: &edge, squared: true) }
        for index in 0..<count { edge[index] = edge[index].squareRoot() }
        let sharpLight = Self.box(y, width: w, height: h, radius: 1)
        let sharpBlue = Self.box(b, width: w, height: h, radius: 1)
        let sharpRed = Self.box(r, width: w, height: h, radius: 1)
        for values in [sharpLight, sharpBlue, sharpRed] {
            Self.addSlope(of: values, width: w, height: h, distance: 1, to: &fine, squared: false)
        }
        width = w
        height = h
        halfWidth = w / 2
        halfHeight = h / 2
        let small = Self.box(Self.halved(y, width: w, height: h), width: w / 2, height: h / 2, radius: 1)
        let crease = Self.creases(small, edge: Self.halved(edge, width: w, height: h), width: w / 2, height: h / 2)
        let found = crease.filter { $0 > 0 }.sorted()
        noise = found.isEmpty ? 0 : min(found[found.count / 2], 0.7)
        ridge = Self.ridges(edge: edge, layers: [light, blue, red], width: w, height: h)
        self.crease = crease
        self.light = light
        self.blue = blue
        self.red = red
        self.edge = edge
        self.fine = fine
        self.sharpLight = sharpLight
        self.sharpBlue = sharpBlue
        self.sharpRed = sharpRed
    }

    /// So groß ist der Punkt, den „Ausnehmen“ mindestens freilässt.
    var dotRadius: Int { max(3, max(width, height) / 36) }

    func index(of point: PaintPoint) -> Int {
        let x = min(max(Int(point.x * Double(width)), 0), width - 1)
        let y = min(max(Int(point.y * Double(height)), 0), height - 1)
        return y * width + x
    }

    func isNear(_ first: Int, _ second: Int, distance: Int) -> Bool {
        let dx = first % width - second % width
        let dy = first / width - second / width
        return dx * dx + dy * dy <= distance * distance
    }

    // MARK: Fläche

    private static let paint: UInt8 = 1
    private static let other: UInt8 = 2

    /// Gefärbte Fläche: erst sichere Kerne für „Wand“ und „alles andere“, dann treffen sich beide an der stärksten Kante.
    func mask(seeds: [Int], kept: [Int], tolerance: Float) -> [UInt8] {
        let count = width * height
        let (open, line) = openArea(tolerance, seed: seeds[0])
        var mark = [UInt8](repeating: 0, count: count)
        var similar = [Bool](repeating: false, count: count)
        for seed in seeds {
            let grown = grow(from: seed, open: open, tolerance: tolerance)
            for index in 0..<count {
                if grown.area[index] { mark[index] = Self.paint }
                if grown.similar[index] { similar[index] = true }
            }
        }
        for seed in kept { leaveOut(seed, seeds: seeds, open: open, tolerance: tolerance, mark: &mark) }
        let excluded = mark.map { $0 == Self.other }
        // Alles Übrige, was eine eigene Fläche ist, hält dagegen: Decke, Nachbarwand, Möbel, Boden.
        var rest = [Bool](repeating: false, count: count)
        for index in 0..<count { rest[index] = open[index] && mark[index] == 0 }
        for start in 0..<count where rest[start] {
            let part = Self.connected(from: start, in: &rest, width: width)
            if part.count >= count / 1250 { for index in part { mark[index] = Self.other } }
        }
        for index in 0..<count where mark[index] == 0 && !similar[index] { mark[index] = Self.other }
        let core = mark
        flood(&mark)
        sortByColour(&mark, core: core, line: line, excluded: excluded, tolerance: tolerance)
        let area = Self.box(mark.map { $0 == Self.paint ? 1 : 0 }, width: width, height: height, radius: 1)
        return area.map { UInt8(min(max($0 * 255, 0), 255)) }
    }

    /// Hat die Wand hier einen deutlichen Farbton, also weder Weiß noch Grau?
    func isColoured(at index: Int) -> Bool {
        let y = max(light[index], 20)
        let b = blue[index] / y
        let r = red[index] / y
        return b * b + r * r > Self.colouredFrom
    }

    /// Ab diesem Farbanteil (0,2 im Quadrat) gilt eine Wand als farbig. Weiße Wände im warmen Licht liegen darunter.
    private static let colouredFrom: Float = 0.04

    /// Letzte Stufe: Der Farbton im Verhältnis zur Helligkeit bleibt auf der Wand auch im Schatten gleich. Was anders gefärbt ist
    /// (Bücher, Steckdose, Decke auf dem Bett), fällt heraus; bei farbigen Wänden kommt dazu, was bis an die Möbel noch fehlt.
    /// `core`: sichere Flächen vor dem Füllen der Lücken, `line`: Kanten, über die nichts wächst.
    private func sortByColour(_ mark: inout [UInt8], core: [UInt8], line: [Bool], excluded: [Bool], tolerance: Float) {
        let count = width * height
        var blues: [Float] = []
        var reds: [Float] = []
        var lights: [Float] = []
        // Eine Stichprobe reicht für den mittleren Wert.
        for index in stride(from: 0, to: count, by: count > 100_000 ? 7 : 1) where mark[index] == Self.paint {
            let y = max(sharpLight[index], 20)
            blues.append(sharpBlue[index] / y)
            reds.append(sharpRed[index] / y)
            lights.append(sharpLight[index])
        }
        guard !blues.isEmpty else { return }
        blues.sort()
        reds.sort()
        lights.sort()
        let b0 = blues[blues.count / 2]
        let r0 = reds[reds.count / 2]
        let dark = lights[lights.count / 2] * 0.22
        let strength = b0 * b0 + r0 * r0
        let isColoured = strength > Self.colouredFrom
        // Bei blassen Wänden schwankt der Farbton durch das Bildrauschen stärker.
        let slack = 0.02 / strength.squareRoot()
        var fits = [Bool](repeating: false, count: count)
        var joins = [Bool](repeating: false, count: count)
        for index in 0..<count where !excluded[index] {
            if isColoured {
                let y = max(sharpLight[index], 20)
                let b = sharpBlue[index] / y
                let r = sharpRed[index] / y
                let along = (b * b0 + r * r0) / strength
                let across = abs(b * r0 - r * b0) / strength
                // `across` im Verhältnis zu `along` ist der Farbton: Holzboden und Korb sind orange, nicht gelb wie die Wand.
                fits[index] = along > 0.5 && along < 3 && across < max(0.2 * along, slack) && sharpLight[index] > dark
                joins[index] = fits[index] && along > 0.55 && across < max(0.17 * along, slack) && sharpLight[index] > dark * 1.2
            } else {
                let y = max(light[index], 20)
                let db = blue[index] / y - b0
                let dr = red[index] / y - r0
                fits[index] = db * db + dr * dr < 0.0012
            }
        }
        var area = [Bool](repeating: false, count: count)
        if isColoured {
            for index in 0..<count where core[index] == Self.paint && fits[index] { area[index] = true }
            extendColoured(&area, joins: joins, blue: b0, red: r0, tolerance: tolerance)
        } else {
            // Bei blassen Wänden sagt die Farbe wenig: Nur dicht an der sicheren Fläche darf überhaupt etwas dazukommen.
            let close = Self.spread(core.map { $0 == Self.paint }, width: width, height: height, radius: 7, all: false)
            for index in 0..<count where mark[index] == Self.paint && close[index] && !excluded[index] {
                area[index] = fits[index] || core[index] == Self.paint
            }
            if tolerance >= 24 { extendPale(&area, core: core, line: line, excluded: excluded, blue: b0, red: r0) }
        }
        // Einzelne Punkte in der Wand schließen, einzelne Flecken daneben entfernen.
        var holes = area.map { !$0 }
        for start in 0..<count where holes[start] {
            let part = Self.connected(from: start, in: &holes, width: width)
            if part.count < count / 25_000 { for index in part where !excluded[index] { area[index] = true } }
        }
        var spots = area
        for start in 0..<count where spots[start] {
            let part = Self.connected(from: start, in: &spots, width: width)
            if part.count < count / 8_000 { for index in part { area[index] = false } }
        }
        if isColoured {
            removeLeaks(from: &area, blue: b0 / strength, red: r0 / strength)
            removeStrips(from: &area)
            // Steht der Regler weit links, soll die Fläche klein bleiben.
            if tolerance >= 24 { addPockets(to: &area, joins: joins, blue: b0 / strength, red: r0 / strength) }
        }
        for index in 0..<count { mark[index] = area[index] ? Self.paint : Self.other }
    }

    /// Nachbarn oben, unten, links und rechts.
    @inline(__always)
    private func forEachNeighbour(of index: Int, _ body: (Int) -> Void) {
        let x = index % width
        if x > 0 { body(index - 1) }
        if x < width - 1 { body(index + 1) }
        if index >= width { body(index - width) }
        if index + width < width * height { body(index + width) }
    }

    /// Farbige Wand bis an die Möbel wachsen lassen. Jeder Punkt vergleicht sich mit der Wand dicht daneben, nicht mit der ganzen Wand:
    /// Ein weicher Schatten geht durch, die dunkle Schrankseite, eine Steckdose oder eine lange Kante hält auf.
    private func extendColoured(_ area: inout [Bool], joins: [Bool], blue b0: Float, red r0: Float, tolerance: Float) {
        let count = width * height
        let strength = b0 * b0 + r0 * r0
        var nearLight = [Float](repeating: 0, count: count)
        var nearTone = [Float](repeating: 0, count: count)
        var front: [Int] = []
        for index in 0..<count where area[index] {
            let y = max(light[index], 20)
            nearLight[index] = light[index]
            nearTone[index] = (blue[index] / y * b0 + red[index] / y * r0) / strength
            front.append(index)
        }
        // Steht der Regler weit links, nur ein paar Bildpunkte. Weit weg von der sicheren Fläche muss die Farbe genau stimmen.
        let steps = tolerance < 24 ? 6 : count
        let corner = cornerEnds()
        let close = Int(Float(max(width, height)) * 0.09)
        var step = 0
        while step < steps, !front.isEmpty {
            step += 1
            let isFar = step > close
            var next: [Int] = []
            for index in front {
                let wallLight = nearLight[index]
                let wallTone = nearTone[index]
                forEachNeighbour(of: index) { near in
                    guard joins[near], !area[near], !ridge[near], !corner[near] else { return }
                    let value = sharpLight[near]
                    let y = max(value, 20)
                    let b = sharpBlue[near] / y
                    let r = sharpRed[near] / y
                    let tone = (b * b0 + r * r0) / strength
                    if isFar, tone < 0.85 || tone > 1.3 || abs(b * r0 - r * b0) / strength > 0.1 { return }
                    guard value >= 0.8 * wallLight, value <= 1.25 * wallLight,
                          tone >= 0.75 * wallTone, tone <= 1.35 * wallTone else { return }
                    area[near] = true
                    nearLight[near] = wallLight + 0.05 * (value - wallLight)
                    nearTone[near] = wallTone + 0.05 * (tone - wallTone)
                    next.append(near)
                }
            }
            front = next
        }
        // Liegt auf beiden Seiten der gedachten Linie Wand, gehört auch sie dazu.
        for index in 0..<count where corner[index] && joins[index] && !area[index] {
            let x = index % width
            if x >= 3, x + 3 < width, area[index - 3] || area[index - 2], area[index + 3] || area[index + 2] { area[index] = true }
        }
        // Der scharfe Schatten neben einem Bild gehört zur Wand.
        var left = [Bool](repeating: false, count: count)
        var all = area
        for index in 0..<count where joins[index] && !area[index] {
            left[index] = true
            all[index] = true
        }
        let hanging = enclosed(by: all)
        for start in 0..<count where left[start] {
            let part = Self.connected(from: start, in: &left, width: width)
            if part.count < count / 200, isShadow(part, wall: all, hanging: hanging) { for index in part { area[index] = true } }
        }
    }

    /// Senkrechte Wandecken reißen kurz vor Boden oder Decke oft ab. Sie werden gerade ein Stück verlängert, sonst läuft die Farbe durch
    /// die Lücke auf die Nachbarwand.
    private func cornerEnds() -> [Bool] {
        var result = [Bool](repeating: false, count: width * height)
        let run = max(20, height / 15)
        let reach = max(12, height / 18)
        for index in ridge.indices where ridge[index] {
            let x = index % width
            let y = index / width
            guard x >= 3, x < width - 3 else { continue }
            for down in [1, -1] {
                // Nur am Ende der Kante: Die nächsten drei Zeilen sind leer.
                if (1...3).contains(where: { ahead in
                    let row = y + ahead * down
                    return row >= 0 && row < height && (x - 2...x + 2).contains { ridge[row * width + $0] }
                }) { continue }
                var at = x
                var length = 0
                while length < run {
                    let row = y - (length + 1) * down
                    guard row >= 0, row < height, at >= 1, at < width - 1,
                          let next = [at, at - 1, at + 1].first(where: { ridge[row * width + $0] }) else { break }
                    at = next
                    length += 1
                }
                guard length >= run else { continue }
                let slope = Double(x - at) / Double(length)
                guard abs(slope) < 0.2 else { continue }
                for step in 1...reach {
                    let row = y + step * down
                    let column = x + Int((slope * Double(step)).rounded())
                    guard row >= 0, row < height, column >= 0, column < width - 1 else { break }
                    result[row * width + column] = true
                    result[row * width + column + 1] = true
                }
            }
        }
        return result
    }

    /// Blasse Wand noch ein kurzes Stück weiter, bis eine Kante kommt: Neben Möbeln liegt oft ein Schatten oder ein Farbschein.
    private func extendPale(_ area: inout [Bool], core: [UInt8], line: [Bool], excluded: [Bool], blue b0: Float, red r0: Float) {
        let count = width * height
        var nearLight = [Float](repeating: 0, count: count)
        var nearBlue = nearLight
        var nearRed = nearLight
        var front: [Int] = []
        for index in 0..<count where area[index] {
            let y = max(sharpLight[index], 20)
            nearLight[index] = y
            nearBlue[index] = sharpBlue[index] / y
            nearRed[index] = sharpRed[index] / y
            front.append(index)
        }
        var left = 26
        while left > 0, !front.isEmpty {
            left -= 1
            var next: [Int] = []
            for index in front {
                let wallLight = nearLight[index]
                let wallBlue = nearBlue[index]
                let wallRed = nearRed[index]
                forEachNeighbour(of: index) { near in
                    guard !area[near], !line[near], !excluded[near], core[near] != Self.other else { return }
                    let y = max(sharpLight[near], 20)
                    let b = sharpBlue[near] / y
                    let r = sharpRed[near] / y
                    let db = b - wallBlue
                    let dr = r - wallRed
                    guard abs(y - wallLight) <= 0.07 * wallLight, db * db + dr * dr <= 0.0009,
                          (b - b0) * (b - b0) + (r - r0) * (r - r0) <= 0.006 else { return }
                    area[near] = true
                    nearLight[near] = wallLight + 0.1 * (y - wallLight)
                    nearBlue[near] = wallBlue + 0.1 * db
                    nearRed[near] = wallRed + 0.1 * dr
                    next.append(near)
                }
            }
            front = next
        }
    }

    /// Kleine Reste der alten Farbe zwischen Kissen, Decke oder Fußleiste und der Wand dazunehmen: Sie grenzen an die Fläche und sind so
    /// hell und so satt wie die Wand direkt daneben. Schmale Dinge wie ein Lampenkabel bleiben, wie sie sind.
    private func addPockets(to area: inout [Bool], joins: [Bool], blue toneBlue: Float, red toneRed: Float) {
        let count = width * height
        let radius = max(6, max(width, height) / 80)
        var inside = [Float](repeating: 0, count: count)
        var lights = inside
        var tones = inside
        var tone = inside
        for index in 0..<count {
            let y = max(sharpLight[index], 20)
            tone[index] = (sharpBlue[index] * toneBlue + sharpRed[index] * toneRed) / y
            guard area[index] else { continue }
            inside[index] = 1
            lights[index] = sharpLight[index]
            tones[index] = tone[index]
        }
        inside = Self.box(inside, width: width, height: height, radius: radius)
        lights = Self.box(lights, width: width, height: height, radius: radius)
        tones = Self.box(tones, width: width, height: height, radius: radius)
        var left = [Bool](repeating: false, count: count)
        for index in 0..<count where joins[index] && !area[index] && inside[index] > 0.15 {
            let offLight = abs(sharpLight[index] * inside[index] - lights[index])
            let offTone = abs(tone[index] * inside[index] - tones[index])
            left[index] = offLight < 0.1 * lights[index] && offTone < 0.16 * tones[index]
        }
        let before = area
        let narrow = max(5, max(width, height) / 160)
        for start in 0..<count where left[start] {
            let part = Self.connected(from: start, in: &left, width: width)
            guard part.count <= count / 1500 else { continue }
            var minX = width, maxX = 0, minY = height, maxY = 0
            var touching = 0
            for index in part {
                minX = min(minX, index % width)
                maxX = max(maxX, index % width)
                minY = min(minY, index / width)
                maxY = max(maxY, index / width)
                var touches = false
                forEachNeighbour(of: index) { near in if before[near] { touches = true } }
                if touches { touching += 1 }
            }
            guard min(maxX - minX, maxY - minY) + 1 >= narrow, touching * 6 >= part.count else { continue }
            for index in part { area[index] = true }
        }
    }

    /// Schmale lange Ausläufer zurücknehmen, z. B. einen gelben Buchrücken vor der gelben Wand.
    private func removeStrips(from area: inout [Bool]) {
        let small = Self.spread(area, width: width, height: height, radius: 3, all: true)
        let wide = Self.spread(small, width: width, height: height, radius: 5, all: false)
        var thin = area
        for index in thin.indices where wide[index] { thin[index] = false }
        for start in thin.indices where thin[start] {
            let part = Self.connected(from: start, in: &thin, width: width)
            var left = width, right = 0, top = height, bottom = 0
            for index in part {
                left = min(left, index % width)
                right = max(right, index % width)
                top = min(top, index / width)
                bottom = max(bottom, index / width)
            }
            if max(right - left, bottom - top) + 1 >= max(width, height) / 40 { for index in part { area[index] = false } }
        }
    }

    /// Gegenstände in fast derselben Farbe (Korbrand, Buchrücken, Decke) zurücknehmen: Sie sind deutlich dunkler, satter oder blasser
    /// als die Wand direkt daneben und liegen am Rand der Fläche. Schatten mitten auf der Wand bleiben gefärbt.
    private func removeLeaks(from area: inout [Bool], blue toneBlue: Float, red toneRed: Float) {
        let count = width * height
        let radius = max(6, max(width, height) / 42)
        var inside = [Float](repeating: 0, count: count)
        var lights = [Float](repeating: 0, count: count)
        var tones = [Float](repeating: 0, count: count)
        var tone = [Float](repeating: 0, count: count)
        for index in 0..<count {
            let y = max(sharpLight[index], 20)
            tone[index] = (sharpBlue[index] * toneBlue + sharpRed[index] * toneRed) / y
            guard area[index] else { continue }
            inside[index] = 1
            lights[index] = sharpLight[index]
            tones[index] = tone[index]
        }
        inside = Self.box(inside, width: width, height: height, radius: radius)
        lights = Self.box(lights, width: width, height: height, radius: radius)
        tones = Self.box(tones, width: width, height: height, radius: radius)
        var odd = [Bool](repeating: false, count: count)
        for index in 0..<count where area[index] {
            let isDarker = sharpLight[index] * inside[index] < 0.62 * lights[index]
            let isRicher = tone[index] * inside[index] > 1.45 * tones[index]
            let isPaler = tone[index] * inside[index] < 0.72 * tones[index]
            odd[index] = isDarker || isRicher || isPaler
        }
        let before = area
        let hanging = enclosed(by: before)
        for start in 0..<count where odd[start] {
            let part = Self.connected(from: start, in: &odd, width: width)
            var atEdge = 0
            for index in part {
                let x = index % width
                let left = x > 0 && !before[index - 1]
                let right = x < width - 1 && !before[index + 1]
                let above = index >= width && !before[index - width]
                let below = index + width < count && !before[index + width]
                if left || right || above || below { atEdge += 1 }
            }
            if atEdge * 7 >= part.count, !isShadow(part, wall: before, hanging: hanging) { for index in part { area[index] = false } }
        }
    }

    /// Kleine Dinge, die ringsum von Wand umgeben sind: ein Bild, eine Steckdose, eine Uhr.
    private func enclosed(by wall: [Bool]) -> [Bool] {
        let count = width * height
        var gaps = wall.map { !$0 }
        var result = [Bool](repeating: false, count: count)
        for start in 0..<count where gaps[start] {
            let part = Self.connected(from: start, in: &gaps, width: width)
            guard part.count < count / 40 else { continue }
            let touchesBorder = part.contains { index in
                let x = index % width
                return x == 0 || x == width - 1 || index < width || index + width >= count
            }
            if !touchesBorder { for index in part { result[index] = true } }
        }
        return result
    }

    /// Der Schattenstreifen neben einem Bild an der Wand ist auch dunkler und satter, gehört aber zur Wand: ein gerader Streifen,
    /// der nur an diesen Gegenstand grenzt. Ein Rahmen in der Farbe der Wand läuft ringsum und zählt nicht dazu.
    private func isShadow(_ part: [Int], wall: [Bool], hanging: [Bool]) -> Bool {
        let count = width * height
        var left = width, right = 0, top = height, bottom = 0
        var touches = false
        for index in part {
            let x = index % width
            let y = index / width
            left = min(left, x)
            right = max(right, x)
            top = min(top, y)
            bottom = max(bottom, y)
            for near in [x > 0 ? index - 1 : -1, x < width - 1 ? index + 1 : -1, index - width, index + width]
            where near >= 0 && near < count && !wall[near] {
                guard hanging[near] else { return false }
                touches = true
            }
        }
        guard touches else { return false }
        if part.count * 2 >= (right - left + 1) * (bottom - top + 1) { return true }
        // Seitliches Licht wirft den Schatten um eine Ecke. Ein Rahmen füllt alle vier Seiten, der Schatten lässt mindestens eine frei.
        guard right - left >= 8, bottom - top >= 8 else { return false }
        let depth = max(2, min(right - left, bottom - top) / 10)
        var rowsLeft = Set<Int>(), rowsRight = Set<Int>(), columnsTop = Set<Int>(), columnsBottom = Set<Int>()
        for index in part {
            let x = index % width
            let y = index / width
            if x < left + depth { rowsLeft.insert(y) }
            if x > right - depth { rowsRight.insert(y) }
            if y < top + depth { columnsTop.insert(x) }
            if y > bottom - depth { columnsBottom.insert(x) }
        }
        let rows = [rowsLeft, rowsRight].map { Double($0.count) / Double(bottom - top + 1) }
        let columns = [columnsTop, columnsBottom].map { Double($0.count) / Double(right - left + 1) }
        return (rows + columns).min() ?? 1 < 0.5 && (rows + columns).max() ?? 0 > 0.8
    }

    /// Glatte Stellen ohne Möbelkante und ohne langen Knick; `line` sind die Kanten und Knicke, über die nichts wächst.
    private func openArea(_ tolerance: Float, seed: Int) -> (open: [Bool], line: [Bool]) {
        let colour = self.colour(at: seed)
        // Eine bunte Wand hebt sich schon durch ihre Farbe ab: Knicke zählen dort weniger.
        let share = tolerance / 30 * (1 + max(colour - 12, 0) / 27)
        let weakest = max(0.55, 1.8 * noise) * share
        let clear = max(0.9, 2.8 * noise) * share
        let limit = 3 + tolerance * 0.18
        let small = halfWidth * halfHeight
        var faint = crease.map { $0 > weakest }
        var line = [Bool](repeating: false, count: small)
        var extensions: [Int] = []
        let shortest = max(6, max(halfWidth, halfHeight) * 12 / 100)
        for start in 0..<small where faint[start] {
            faint[start] = false
            var part = [start]
            var next = 0
            var strongest: Float = 0
            var left = halfWidth, right = 0, top = halfHeight, bottom = 0
            while next < part.count {
                let index = part[next]
                next += 1
                strongest = max(strongest, crease[index])
                let x = index % halfWidth
                let y = index / halfWidth
                left = min(left, x)
                right = max(right, x)
                top = min(top, y)
                bottom = max(bottom, y)
                for row in max(y - 1, 0)...min(y + 1, halfHeight - 1) {
                    for column in max(x - 1, 0)...min(x + 1, halfWidth - 1) where faint[row * halfWidth + column] {
                        faint[row * halfWidth + column] = false
                        part.append(row * halfWidth + column)
                    }
                }
            }
            if strongest > clear, max(right - left, bottom - top) + 1 >= shortest {
                for index in part { line[index] = true }
                extensions += extended(part, shortest: shortest, limit: limit)
            }
        }
        for index in extensions {
            line[index] = true
            if index % halfWidth + 1 < halfWidth { line[index + 1] = true }
        }
        // Farbige Wände trennt schon die Farbe; dort sollen Zierleisten die Fläche nicht zerteilen.
        let usesRidges = !isColoured(at: seed)
        var open = [Bool](repeating: false, count: width * height)
        var stops = ridge
        for y in 0..<height {
            for x in 0..<width {
                let index = y * width + x
                let isLine = line[halfIndex(x, y)]
                open[index] = edge[index] < limit && !isLine
                if isLine { stops[index] = true }
            }
        }
        if usesRidges {
            for index in 0..<(width * height) where ridge[index] {
                open[index] = false
                let hasRight = index % width + 1 < width
                let hasBelow = index + width < width * height
                if hasRight { open[index + 1] = false }
                if hasBelow { open[index + width] = false }
                if hasRight, hasBelow { open[index + width + 1] = false }
            }
        }
        return (open, stops)
    }

    /// Eine gerade Wandecke, die nur teilweise zu sehen ist, an beiden Enden verlängern, bis ein Möbel kommt.
    private func extended(_ part: [Int], shortest: Int, limit: Float) -> [Int] {
        let count = Double(part.count)
        var mx = 0.0
        var my = 0.0
        for index in part {
            mx += Double(index % halfWidth)
            my += Double(index / halfWidth)
        }
        mx /= count
        my /= count
        var xx = 0.0
        var xy = 0.0
        var yy = 0.0
        for index in part {
            let dx = Double(index % halfWidth) - mx
            let dy = Double(index / halfWidth) - my
            xx += dx * dx
            xy += dx * dy
            yy += dy * dy
        }
        let angle = 0.5 * atan2(2 * xy, xx - yy)
        let ux = cos(angle)
        let uy = sin(angle)
        var first = Double.infinity
        var last = -Double.infinity
        var spread = 0.0
        for index in part {
            let dx = Double(index % halfWidth) - mx
            let dy = Double(index / halfWidth) - my
            first = min(first, dx * ux + dy * uy)
            last = max(last, dx * ux + dy * uy)
            let off = dx * uy - dy * ux
            spread += off * off
        }
        guard (spread / count).squareRoot() <= 2, last - first >= Double(shortest) else { return [] }
        let reach = min(last - first, Double(max(halfWidth, halfHeight)) * 0.3)
        var result: [Int] = []
        for forward in [false, true] {
            for half in 0...Int(reach * 2) {
                let t = forward ? last + Double(half) / 2 : first - Double(half) / 2
                let x = Int((mx + ux * t).rounded())
                let y = Int((my + uy * t).rounded())
                guard x >= 0, y >= 0, x < halfWidth, y < halfHeight, edge[2 * y * width + 2 * x] < limit else { break }
                result.append(y * halfWidth + x)
            }
        }
        return result
    }

    private func colour(at index: Int) -> Float { (blue[index] * blue[index] + red[index] * red[index]).squareRoot() }

    private func halfIndex(_ x: Int, _ y: Int) -> Int {
        min(y / 2, halfHeight - 1) * halfWidth + min(x / 2, halfWidth - 1)
    }

    /// Fläche um `seed` in ähnlicher Farbe. Durch Engstellen (z. B. an einer Fußleiste entlang) läuft sie nicht weiter.
    private func grow(from seed: Int, open: [Bool], tolerance: Float) -> (area: [Bool], similar: [Bool]) {
        let count = width * height
        let neck = 5
        let l0 = light[seed]
        let b0 = blue[seed]
        let r0 = red[seed]
        // Bunte Wände ändern im Schatten auch den Farbton, weiße nicht: danach richtet sich der Spielraum.
        let colour = self.colour(at: seed)
        let reach = tolerance * (1 + colour / 27)
        let limit = reach * reach
        let wider = limit * (1 + 1.25 / (1 + colour / 20))
        let weight: Float = 5 / (1 + colour / 10) + 1.7
        var fits = [Bool](repeating: false, count: count)
        var similar = [Bool](repeating: false, count: count)
        for index in 0..<count {
            // Helligkeit zählt weniger als der Farbton: Schatten auf der Wand gehören zur Wand.
            let dl = light[index] - l0
            let db = blue[index] - b0
            let dr = red[index] - r0
            let distance: Float = dl * dl * 0.2 + (db * db + dr * dr) * weight
            fits[index] = distance < limit && open[index]
            similar[index] = distance <= wider
        }
        fits[seed] = true
        var wide = Self.spread(fits, width: width, height: height, radius: neck, all: true)
        let sx = seed % width
        let sy = seed / width
        for y in max(sy - neck, 0)...min(sy + neck, height - 1) {
            for x in max(sx - neck, 0)...min(sx + neck, width - 1) where fits[y * width + x] { wide[y * width + x] = true }
        }
        var core = [Bool](repeating: false, count: count)
        let first = Self.connected(from: seed, in: &wide, width: width)
        for index in first { core[index] = true }
        for index in follow(first, core: &core, open: open, seed: seed, limit: limit * 4, weight: weight, neck: neck) {
            fits[index] = true
            similar[index] = true
        }
        var area = Self.spread(core, width: width, height: height, radius: neck, all: false)
        for index in 0..<count where !fits[index] { area[index] = false }
        return (area, similar)
    }

    /// Weiter über weiche Schatten: Es zählt der Unterschied zur Wand direkt daneben. Kanten und Engstellen halten weiterhin auf.
    /// Ergänzt `core` und nennt alle Punkte, die danach zur Wand gehören dürfen.
    private func follow(_ start: [Int], core: inout [Bool], open: [Bool], seed: Int, limit: Float, weight: Float, neck: Int) -> [Int] {
        let count = width * height
        let room = Self.spread(open, width: width, height: height, radius: neck, all: true)
        var nearLight = [Float](repeating: 0, count: count)
        var nearBlue = nearLight
        var nearRed = nearLight
        for index in start {
            let y = max(light[index], 20)
            nearLight[index] = y
            nearBlue[index] = blue[index] / y
            nearRed[index] = red[index] / y
        }
        var grown = core
        var front = start
        while !front.isEmpty {
            var next: [Int] = []
            for index in front {
                let wallLight = nearLight[index]
                let wallBlue = nearBlue[index]
                let wallRed = nearRed[index]
                forEachNeighbour(of: index) { near in
                    guard room[near], !grown[near] else { return }
                    let y = max(light[near], 20)
                    let db = blue[near] / y - wallBlue
                    let dr = red[near] / y - wallRed
                    guard abs(y - wallLight) <= 0.07 * wallLight, db * db + dr * dr <= 0.001225 else { return }
                    let dl = light[near] - light[seed]
                    let fromBlue = blue[near] - blue[seed]
                    let fromRed = red[near] - red[seed]
                    let distance: Float = dl * dl * 0.2 + (fromBlue * fromBlue + fromRed * fromRed) * weight
                    guard distance <= limit else { return }
                    grown[near] = true
                    nearLight[near] = wallLight + 0.05 * (y - wallLight)
                    nearBlue[near] = wallBlue + 0.05 * db
                    nearRed[near] = wallRed + 0.05 * dr
                    next.append(near)
                }
            }
            front = next
        }
        core = grown
        let around = Self.spread(grown, width: width, height: height, radius: neck, all: false)
        return around.indices.filter { around[$0] && open[$0] }
    }

    /// „Ausnehmen“: die Fläche um den Punkt, notfalls enger gefasst, damit nicht die ganze Wand verschwindet; mindestens ein Punkt.
    private func leaveOut(_ point: Int, seeds: [Int], open: [Bool], tolerance: Float, mark: inout [UInt8]) {
        for share: Float in [1, 0.6, 0.35, 0.2] {
            let area = grow(from: point, open: share == 1 ? open : openArea(tolerance * share, seed: seeds[0]).open, tolerance: tolerance * share).area
            if seeds.contains(where: { area[$0] }) { continue }
            var size = 0
            for index in area.indices where area[index] {
                mark[index] = Self.other
                size += 1
            }
            if size > dotRadius * dotRadius { return }
            break
        }
        let px = point % width
        let py = point / width
        for y in max(py - dotRadius, 0)...min(py + dotRadius, height - 1) {
            for x in max(px - dotRadius, 0)...min(px + dotRadius, width - 1) where isNear(point, y * width + x, distance: dotRadius) {
                mark[y * width + x] = Self.other
            }
        }
    }

    /// Lücken füllen, schwache Kanten zuerst: Beide Seiten treffen sich dort, wo die Kante am stärksten ist.
    private func flood(_ mark: inout [UInt8]) {
        let levels = 256
        var queue = [[Int]](repeating: [], count: levels)

        func spread(from index: Int, level: Int) {
            let side = mark[index]
            let x = index % width
            for next in [x > 0 ? index - 1 : -1, x < width - 1 ? index + 1 : -1, index - width, index + width]
            where next >= 0 && next < mark.count && mark[next] == 0 {
                mark[next] = side
                let strength: Float = max(fine[next] - 3, 0) + crease[halfIndex(next % width, next / width)] * 2
                queue[max(level, min(levels - 1, Int(strength * 4)))].append(next)
            }
        }

        let start = mark.indices.filter { mark[$0] != 0 }
        for index in start { spread(from: index, level: 0) }
        for level in 0..<levels {
            var next = 0
            while next < queue[level].count {
                let index = queue[level][next]
                next += 1
                spread(from: index, level: level)
            }
        }
    }

    // MARK: Kanten

    /// Sucht den Kamm jeder Kante, auch schwacher, und behält nur scharfe Kanten, die lang genug sind. Ein weicher Schatten steigt
    /// über eine breite Strecke an und zählt nicht. Kleine Lücken schließen sich geradeaus, wenn dort eine andere Kante folgt.
    private static func ridges(edge: [Float], layers: [[Float]], width w: Int, height h: Int) -> [Bool] {
        let count = w * h
        var result = [Bool](repeating: false, count: count)
        guard w > 6, h > 6 else { return result }

        func slope(_ values: [Float], _ x: Int, _ y: Int, _ dx: Int, _ dy: Int) -> Float {
            values[min(max(y + dy, 0), h - 1) * w + min(max(x + dx, 0), w - 1)]
                - values[min(max(y - dy, 0), h - 1) * w + min(max(x - dx, 0), w - 1)]
        }

        var peak = [Bool](repeating: false, count: count)
        for y in 3..<(h - 3) {
            for x in 3..<(w - 3) where edge[y * w + x] >= 3.2 {
                let index = y * w + x
                var gx: Float = 0
                var gy: Float = 0
                var best: Float = -1
                for layer in layers {
                    let a = slope(layer, x, y, 3, 0)
                    let b = slope(layer, x, y, 0, 3)
                    if a * a + b * b > best {
                        best = a * a + b * b
                        gx = a
                        gy = b
                    }
                }
                guard best > 0 else { continue }
                let length = best.squareRoot()
                let ux = gx / length
                let uy = gy / length
                let step = Int(uy.rounded()) * w + Int(ux.rounded())
                guard edge[index] >= edge[index + step], edge[index] >= edge[index - step] else { continue }
                var far: Float = 0
                for layer in layers {
                    let a = slope(layer, x, y, Int((9 * ux).rounded()), Int((9 * uy).rounded()))
                    far += a * a
                }
                peak[index] = edge[index] >= 0.55 * far.squareRoot()
            }
        }

        let longest = max(w, h)
        let shortest = max(12, Int(Float(longest) * 0.06))
        let back = max(10, longest / 40)
        var ends: [(x: Double, y: Double, ux: Double, uy: Double)] = []
        for start in 0..<count where peak[start] {
            peak[start] = false
            var part = [start]
            var next = 0
            var left = w, right = 0, top = h, bottom = 0
            while next < part.count {
                let x = part[next] % w
                let y = part[next] / w
                next += 1
                left = min(left, x)
                right = max(right, x)
                top = min(top, y)
                bottom = max(bottom, y)
                for row in max(y - 1, 0)...min(y + 1, h - 1) {
                    for column in max(x - 1, 0)...min(x + 1, w - 1) where peak[row * w + column] {
                        peak[row * w + column] = false
                        part.append(row * w + column)
                    }
                }
            }
            guard max(right - left, bottom - top) + 1 >= shortest else { continue }
            for index in part { result[index] = true }
            // Beide Enden mit ihrer Richtung merken.
            let isFlat = right - left >= bottom - top
            for limit in isFlat ? [left, right] : [top, bottom] {
                var tip = (x: 0.0, y: 0.0, count: 0.0)
                var behind = tip
                for index in part {
                    let x = index % w
                    let y = index / w
                    let away = abs((isFlat ? x : y) - limit)
                    if away <= 2 {
                        tip = (tip.x + Double(x), tip.y + Double(y), tip.count + 1)
                    } else if abs(away - back) <= 2 {
                        behind = (behind.x + Double(x), behind.y + Double(y), behind.count + 1)
                    }
                }
                guard tip.count > 0, behind.count > 0 else { continue }
                let x = tip.x / tip.count
                let y = tip.y / tip.count
                let dx = x - behind.x / behind.count
                let dy = y - behind.y / behind.count
                let length = (dx * dx + dy * dy).squareRoot()
                if length >= 1 { ends.append((x, y, dx / length, dy / length)) }
            }
        }

        let found = result
        for end in ends {
            var bridge: [Int] = []
            var arrives = false
            for step in 1...max(1, longest / 10) {
                let x = Int((end.x + end.ux * Double(step)).rounded())
                let y = Int((end.y + end.uy * Double(step)).rounded())
                guard x >= 0, y >= 0, x < w, y < h else {
                    arrives = true
                    break
                }
                let index = y * w + x
                let hitsRight = x + 1 < w && found[index + 1]
                let hitsBelow = y + 1 < h && found[index + w]
                if step > 4, found[index] || edge[index] > 8.4 || hitsRight || hitsBelow {
                    arrives = true
                    break
                }
                bridge.append(index)
                if x + 1 < w { bridge.append(index + 1) }
            }
            if arrives { for index in bridge { result[index] = true } }
        }
        return result
    }

    // MARK: Knicke

    /// Sucht in 24 Richtungen Linien, an denen die Helligkeit auf ganzer Länge in dieselbe Richtung springt
    /// oder eine schmale dunkle Fuge hat. Der gleichmäßige Lichtverlauf einer Wand zählt nicht.
    private static func creases(_ values: [Float], edge: [Float], width w: Int, height h: Int) -> [Float] {
        let count = w * h
        var result = [Float](repeating: 0, count: count)
        guard w > 14, h > 14 else { return result }
        let reach = max(4, Int((Float(max(w, h)) * 0.078).rounded()))
        // Dicht an Möbelkanten sagt die Helligkeit nichts über Wandecken.
        let solid = spread(edge.map { $0 > 8.4 }, width: w, height: h, radius: 1, all: false)
        var step = [Float](repeating: 0, count: count)
        var groove = [Float](repeating: 0, count: count)
        var valid = [Bool](repeating: false, count: count)
        for direction in 0..<24 {
            let angle = Double.pi * Double(direction) / 24
            let ux = cos(angle)
            let uy = sin(angle)
            let ix = Int((-uy * 2).rounded())
            let iy = Int((ux * 2).rounded())
            let near = iy * w + ix
            let marginX = 3 * abs(ix)
            let marginY = 3 * abs(iy)
            for index in 0..<count { valid[index] = false }
            for y in marginY..<(h - marginY) {
                for x in marginX..<(w - marginX) {
                    let i = y * w + x
                    if solid[i] || solid[i + near] || solid[i - near] || solid[i + 3 * near] || solid[i - 3 * near] { continue }
                    let after = values[i + near]
                    let before = values[i - near]
                    let slope: Float = (values[i + 3 * near] - after) + (before - values[i - 3 * near])
                    valid[i] = true
                    step[i] = min(max((after - before) - 0.5 * slope, -3), 3)
                    groove[i] = min(max((after + before) * 0.5 - values[i], -3), 3)
                }
            }
            for source in [step, groove] {
                let strength = alongLines(source, valid: valid, width: w, height: h, ux: ux, uy: uy, reach: reach)
                for y in abs(iy)..<(h - abs(iy)) {
                    for x in abs(ix)..<(w - abs(ix)) {
                        let i = y * w + x
                        let value = strength[i]
                        if value > result[i], value >= strength[i + near], value >= strength[i - near] { result[i] = value }
                    }
                }
            }
        }
        return result
    }

    /// Mittelwert entlang einer Geraden durch jeden Punkt; 0, wenn zu wenig Stellen zählen oder die Richtung wechselt.
    private static func alongLines(_ source: [Float], valid: [Bool], width w: Int, height h: Int,
                                   ux: Double, uy: Double, reach: Int) -> [Float] {
        var result = [Float](repeating: 0, count: source.count)
        let flat = abs(ux) >= abs(uy)
        let length = flat ? w : h
        let across = flat ? h : w
        let slope = flat ? uy / ux : ux / uy
        let half = max(3, Int((Double(reach) * max(abs(ux), abs(uy))).rounded()))
        let shift = (0..<length).map { Int((Double($0) * slope + 0.5).rounded(.down)) }
        let low = min(shift[0], shift[length - 1])
        let high = max(shift[0], shift[length - 1])

        func position(_ line: Int, _ t: Int) -> Int {
            guard t >= 0, t < length else { return -1 }
            let c = line + shift[t]
            guard c >= 0, c < across else { return -1 }
            return flat ? c * w + t : t * w + c
        }

        for line in -high..<(across - low) {
            var sum: Float = 0
            var used = 0
            var sign = 0
            for t in -half..<length {
                let entering = position(line, t + half)
                if entering >= 0, valid[entering] {
                    let value = source[entering]
                    sum += value
                    used += 1
                    sign += value > 0 ? 1 : (value < 0 ? -1 : 0)
                }
                let leaving = position(line, t - half - 1)
                if leaving >= 0, valid[leaving] {
                    let value = source[leaving]
                    sum -= value
                    used -= 1
                    sign -= value > 0 ? 1 : (value < 0 ? -1 : 0)
                }
                let here = position(line, t)
                if here >= 0, used * 10 >= (2 * half + 1) * 6, abs(sign) * 10 >= used * 4 { result[here] = abs(sum) / Float(used) }
            }
        }
        return result
    }

    // MARK: Bausteine

    /// Halbe Auflösung: Mittel aus je vier Bildpunkten.
    private static func halved(_ values: [Float], width: Int, height: Int) -> [Float] {
        let w = width / 2
        var out = [Float](repeating: 0, count: w * (height / 2))
        for y in 0..<(height / 2) {
            for x in 0..<w {
                let i = 2 * y * width + 2 * x
                out[y * w + x] = (values[i] + values[i + 1] + values[i + width] + values[i + width + 1]) / 4
            }
        }
        return out
    }

    /// Steigung in beide Richtungen; `squared` sammelt Quadrate (Wurzel zieht der Aufrufer), sonst die halbe Steigung.
    private static func addSlope(of values: [Float], width: Int, height: Int, distance: Int, to sum: inout [Float], squared: Bool) {
        for y in 0..<height {
            let up = max(y - distance, 0) * width
            let down = min(y + distance, height - 1) * width
            for x in 0..<width {
                let dx = values[y * width + min(x + distance, width - 1)] - values[y * width + max(x - distance, 0)]
                let dy = values[down + x] - values[up + x]
                let square = dx * dx + dy * dy
                sum[y * width + x] += squared ? square : square.squareRoot() / 2
            }
        }
    }

    /// Zusammenhängende Punkte ab `start`; gefundene Punkte werden in `open` gelöscht.
    private static func connected(from start: Int, in open: inout [Bool], width: Int) -> [Int] {
        guard open[start] else { return [] }
        open[start] = false
        var part = [start]
        var next = 0
        while next < part.count {
            let index = part[next]
            next += 1
            let x = index % width
            if x > 0, open[index - 1] { open[index - 1] = false; part.append(index - 1) }
            if x < width - 1, open[index + 1] { open[index + 1] = false; part.append(index + 1) }
            if index >= width, open[index - width] { open[index - width] = false; part.append(index - width) }
            if index + width < open.count, open[index + width] { open[index + width] = false; part.append(index + width) }
        }
        return part
    }

    /// `all`: nur Punkte, deren ganzer Umkreis gilt (schrumpfen); sonst alle, in deren Umkreis einer gilt (wachsen).
    fileprivate static func spread(_ values: [Bool], width: Int, height: Int, radius: Int, all: Bool) -> [Bool] {
        var rows = [Bool](repeating: false, count: values.count)
        var out = rows
        func run(_ source: [Bool], _ target: inout [Bool], start: Int, stride: Int, count: Int) {
            var sum = 0
            for step in 0..<min(radius, count) where source[start + step * stride] { sum += 1 }
            for index in 0..<count {
                if index + radius < count, source[start + (index + radius) * stride] { sum += 1 }
                if index - radius - 1 >= 0, source[start + (index - radius - 1) * stride] { sum -= 1 }
                let span = min(index + radius, count - 1) - max(index - radius, 0) + 1
                target[start + index * stride] = all ? sum == span : sum > 0
            }
        }
        for y in 0..<height { run(values, &rows, start: y * width, stride: 1, count: width) }
        for x in 0..<width { run(rows, &out, start: x, stride: width, count: height) }
        return out
    }

    /// Mittelwert über ein Quadrat, erst waagerecht, dann senkrecht; am Rand zählt der letzte Bildpunkt weiter.
    fileprivate static func box(_ values: [Float], width: Int, height: Int, radius: Int) -> [Float] {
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
            target[start + index * stride] = sum * share
            sum += source[start + min(index + radius + 1, last) * stride]
            sum -= source[start + max(index - radius, 0) * stride]
        }
    }
}

/// Farbbedarf: Wandfläche minus Fenster und Türen, mal Anstriche, geteilt durch die Reichweite vom Eimer.
struct PaintNeed: Codable, Equatable, Sendable {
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
