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
    static func preview(of image: PixelImage, draft: PaintDraft, field: WallField? = nil) -> PixelImage? {
        guard !draft.points.isEmpty, let color = rgb(draft.hex) else { return nil }
        let area = mask(in: field ?? WallField(image), points: draft.points, tolerance: draft.tolerance)
        return painted(image, mask: area, red: color.red, green: color.green, blue: color.blue)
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
    /// Unterschied über sechs Bildpunkte Abstand: groß an Möbelkanten, klein auf einer glatten Wand.
    private let edge: [Float]
    /// Unterschied zum direkten Nachbarn: Hier sitzt am Ende der Farbrand.
    private let fine: [Float]
    /// Lange gerade Knicke der Helligkeit, in halber Auflösung.
    private let crease: [Float]
    /// Übliche Stärke zufälliger Knicke in diesem Foto (Rauschen, Raufaser).
    private let noise: Float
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
        for values in [y, b, r] {
            let soft = Self.box(values, width: w, height: h, radius: 1)
            Self.addSlope(of: soft, width: w, height: h, distance: 1, to: &fine, squared: false)
        }
        width = w
        height = h
        halfWidth = w / 2
        halfHeight = h / 2
        let small = Self.box(Self.halved(y, width: w, height: h), width: w / 2, height: h / 2, radius: 1)
        let crease = Self.creases(small, edge: Self.halved(edge, width: w, height: h), width: w / 2, height: h / 2)
        let found = crease.filter { $0 > 0 }.sorted()
        noise = found.isEmpty ? 0 : min(found[found.count / 2], 0.7)
        self.crease = crease
        self.light = light
        self.blue = blue
        self.red = red
        self.edge = edge
        self.fine = fine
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
        let open = openArea(tolerance, colour: colour(at: seeds[0]))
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
        // Alles Übrige, was eine eigene Fläche ist, hält dagegen: Decke, Nachbarwand, Möbel, Boden.
        var rest = [Bool](repeating: false, count: count)
        for index in 0..<count { rest[index] = open[index] && mark[index] == 0 }
        for start in 0..<count where rest[start] {
            let part = Self.connected(from: start, in: &rest, width: width)
            if part.count >= count / 1250 { for index in part { mark[index] = Self.other } }
        }
        for index in 0..<count where mark[index] == 0 && !similar[index] { mark[index] = Self.other }
        flood(&mark)
        let area = Self.box(mark.map { $0 == Self.paint ? 1 : 0 }, width: width, height: height, radius: 1)
        return area.map { UInt8(min(max($0 * 255, 0), 255)) }
    }

    /// Glatte Stellen ohne Möbelkante und ohne langen Knick.
    private func openArea(_ tolerance: Float, colour: Float) -> [Bool] {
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
        var open = [Bool](repeating: false, count: width * height)
        for y in 0..<height {
            for x in 0..<width { open[y * width + x] = edge[y * width + x] < limit && !line[halfIndex(x, y)] }
        }
        return open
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
        for index in Self.connected(from: seed, in: &wide, width: width) { core[index] = true }
        var area = Self.spread(core, width: width, height: height, radius: neck, all: false)
        for index in 0..<count where !fits[index] { area[index] = false }
        return (area, similar)
    }

    /// „Ausnehmen“: die Fläche um den Punkt, notfalls enger gefasst, damit nicht die ganze Wand verschwindet; mindestens ein Punkt.
    private func leaveOut(_ point: Int, seeds: [Int], open: [Bool], tolerance: Float, mark: inout [UInt8]) {
        for share: Float in [1, 0.6, 0.35, 0.2] {
            let area = grow(from: point, open: share == 1 ? open : openArea(tolerance * share, colour: colour(at: seeds[0])), tolerance: tolerance * share).area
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
    private static func spread(_ values: [Bool], width: Int, height: Int, radius: Int, all: Bool) -> [Bool] {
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
    private static func box(_ values: [Float], width: Int, height: Int, radius: Int) -> [Float] {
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
