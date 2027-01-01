import CoreImage
import SwiftUI
import UIKit
import Vision

/// Ein Ding entlang seiner Kontur freigestellt. `box` ist seine Lage im ganzen Foto, das Bild füllt sie genau aus.
struct Cutout {
    let image: UIImage
    let box: PhotoBox
}

/// Stellt Dinge auf dem iPhone frei (Vision, nichts wird übertragen). Klappt es nicht, bleibt es beim Ausschnitt des Fotos.
enum Cutouts {
    private final class Entry {
        let cutout: Cutout?
        init(_ cutout: Cutout?) { self.cutout = cutout }
    }

    /// Eins nach dem anderen, damit eine lange Liste das iPhone nicht ausbremst.
    private actor Worker {
        func run(_ photo: CGImage, _ box: PhotoBox) -> Cutout? { Cutouts.cut(photo, box) }
    }

    private static let worker = Worker()
    private static let context = CIContext()
    private static let cache: NSCache<NSString, Entry> = {
        let cache = NSCache<NSString, Entry>()
        cache.countLimit = 80
        return cache
    }()

    /// Mitgelieferter Freisteller der Beispiele.
    static func bundled(_ item: PlanItem) -> Cutout? {
        guard let name = item.cutout, let box = item.box, let image = UIImage(named: name) else { return nil }
        return Cutout(image: image, box: box)
    }

    static func name(_ item: PlanItem, photo: Data?) -> String? {
        name(item.box, photo: photo)
    }

    static func name(_ box: PhotoBox?, photo: Data?) -> String? {
        guard let photo, !photo.isEmpty, let box else { return nil }
        return "\(PhotoStore.key(photo))|\(box.left)|\(box.top)|\(box.width)|\(box.height)"
    }

    static func known(_ name: String?) -> Cutout? {
        name.flatMap { cache.object(forKey: $0 as NSString)?.cutout }
    }

    static func find(_ name: String, box: PhotoBox, photo: UIImage) async -> Cutout? {
        if let entry = cache.object(forKey: name as NSString) { return entry.cutout }
        guard photo.imageOrientation == .up, let pixels = photo.cgImage else { return nil }
        let result = await worker.run(pixels, box)
        cache.setObject(Entry(result), forKey: name as NSString)
        return result
    }

    /// Lassen sich alle Dinge einer Liste sauber freistellen? Nur dann stehen sie dort frei, sonst sind alle rechteckige Kacheln.
    static func allClean(_ things: [(item: PlanItem, photo: Data?)]) async -> Bool {
        for thing in things {
            if Task.isCancelled { return false }
            if bundled(thing.item) != nil { continue }
            guard thing.item.cutout == nil, let box = thing.item.box, let mark = Self.name(thing.item, photo: thing.photo) else { return false }
            if known(mark) != nil { continue }
            guard let photo = PhotoStore.sharp(thing.photo) else { return false }
            let result = await find(mark, box: box, photo: photo)
            if result == nil { return false }
        }
        return !things.isEmpty
    }

    /// Etwas Luft um das Ding, sonst ist seine Kontur schon abgeschnitten.
    static func searchArea(_ box: PhotoBox) -> PhotoBox {
        let x = box.width * 0.12, y = box.height * 0.12
        let left = max(0, box.left - x), top = max(0, box.top - y)
        return PhotoBox(left: left, top: top, width: min(1, box.right + x) - left, height: min(1, box.bottom + y) - top)
    }

    private static func cut(_ photo: CGImage, _ box: PhotoBox) -> Cutout? {
        let area = searchArea(box)
        guard area.width > 0, area.height > 0, let part = photo.cropping(to: pixelRect(area, photo)), part.width >= 32, part.height >= 32 else { return nil }

        let handler = VNImageRequestHandler(cgImage: part)
        let request = VNGenerateForegroundInstanceMaskRequest()
        guard (try? handler.perform([request])) != nil, let seen = request.results?.first, let grid = LabelGrid(seen.instanceMask) else { return nil }
        let inner = PhotoBox(left: (box.left - area.left) / area.width, top: (box.top - area.top) / area.height,
                             width: box.width / area.width, height: box.height / area.height)
        let things = grid.things(in: inner)
        guard !things.isEmpty, let frame = grid.frame(of: things),
              let found = try? seen.generateScaledMaskForImage(forInstances: things, from: handler) else { return nil }
        let longest = max(frame.width * Double(part.width), frame.height * Double(part.height))
        let mask = tight(CIImage(cvPixelBuffer: found), inset: edgeInset(longest: longest))
        let picture = CIImage(cgImage: part)
        let clear = CIImage(color: .clear).cropped(to: picture.extent)
        let whole = picture.applyingFilter("CIBlendWithMask", parameters: [kCIInputBackgroundImageKey: clear, kCIInputMaskImageKey: mask])
        guard let drawn = context.createCGImage(whole, from: picture.extent), let trimmed = drawn.cropping(to: pixelRect(frame, drawn)) else { return nil }
        let place = PhotoBox(left: area.left + frame.left * area.width, top: area.top + frame.top * area.height,
                             width: frame.width * area.width, height: frame.height * area.height)
        return Cutout(image: UIImage(cgImage: trimmed), box: place)
    }

    /// So viele Bildpunkte rückt die Kante nach innen, damit kein Saum vom Hintergrund stehen bleibt: 0,6 % der längeren Seite, 1 bis 4.
    static func edgeInset(longest: Double) -> Double { min(4, max(1, longest * 0.006)) }

    private static func tight(_ mask: CIImage, inset: Double) -> CIImage {
        let area = mask.extent
        let smaller = mask.clampedToExtent().applyingFilter("CIMorphologyMinimum", parameters: [kCIInputRadiusKey: inset])
        let soft = smaller.applyingFilter("CIGaussianBlur", parameters: [kCIInputRadiusKey: 0.5])
        return soft.cropped(to: area)
    }

    private static func pixelRect(_ box: PhotoBox, _ image: CGImage) -> CGRect {
        let width = Double(image.width), height = Double(image.height)
        return CGRect(x: box.left * width, y: box.top * height, width: box.width * width, height: box.height * height).integral
    }
}

/// Welches Bildfeld zu welchem Ding gehört (0 = Hintergrund). Reine Rechnung (getestet).
struct LabelGrid {
    let width: Int
    let height: Int
    let values: [UInt8]

    init(width: Int, height: Int, values: [UInt8]) {
        self.width = width; self.height = height; self.values = values
    }

    init?(_ buffer: CVPixelBuffer) {
        guard CVPixelBufferGetPixelFormatType(buffer) == kCVPixelFormatType_OneComponent8 else { return nil }
        CVPixelBufferLockBaseAddress(buffer, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(buffer, .readOnly) }
        guard let base = CVPixelBufferGetBaseAddress(buffer) else { return nil }
        let wide = CVPixelBufferGetWidth(buffer), tall = CVPixelBufferGetHeight(buffer), row = CVPixelBufferGetBytesPerRow(buffer)
        var all: [UInt8] = []
        all.reserveCapacity(wide * tall)
        for y in 0..<tall {
            let line = base.advanced(by: y * row).assumingMemoryBound(to: UInt8.self)
            all.append(contentsOf: UnsafeBufferPointer(start: line, count: wide))
        }
        self.init(width: wide, height: tall, values: all)
    }

    /// Die Dinge, die überwiegend in `inner` liegen. Leer, wenn das Ergebnis kein sauberer Freisteller wäre:
    /// zu wenig, ein bloßes Rechteck, am Rand abgeschnitten oder nur ein Bruchstück.
    func things(in inner: PhotoBox) -> IndexSet {
        var total = [Int](repeating: 0, count: 256)
        var inside = [Int](repeating: 0, count: 256)
        var edge = [Int](repeating: 0, count: 256)
        var room = 0
        for y in 0..<height {
            let v = (Double(y) + 0.5) / Double(height)
            for x in 0..<width {
                let u = (Double(x) + 0.5) / Double(width)
                let isInside = u >= inner.left && u <= inner.right && v >= inner.top && v <= inner.bottom
                if isInside { room += 1 }
                let label = Int(values[y * width + x])
                guard label > 0 else { continue }
                total[label] += 1
                if isInside { inside[label] += 1 }
                if x == 0 || y == 0 || x == width - 1 || y == height - 1 { edge[label] += 1 }
            }
        }
        guard room > 0 else { return [] }
        let found: [Int] = (1..<256).filter { label in
            guard total[label] > 0 else { return false }
            let share = Double(inside[label]) / Double(total[label])
            let size = Double(inside[label]) / Double(room)
            return share >= 0.6 && size >= 0.08
        }
        let covered: Int = found.map { inside[$0] }.reduce(0, +)
        let touching: Int = found.map { edge[$0] }.reduce(0, +)
        let filled = Double(covered) / Double(room)
        let cutOff = Double(touching) / Double(2 * (width + height))
        guard filled >= 0.15, filled <= 0.95, cutOff <= 0.1 else { return [] }
        let things = IndexSet(found)
        return solidity(of: things) >= Self.wholeThing ? things : []
    }

    /// Ab hier gilt ein Ding als ganz zu sehen. Darunter ist es halb verdeckt oder zerfranst und bleibt ein rechteckiger Fotoausschnitt.
    static let wholeThing = 0.68

    /// Fläche der Dinge geteilt durch die Fläche ihrer straff umspannten Form. Ein Stoffstück, das unter anderem hervorschaut,
    /// zerfällt in Zipfel und liegt unter `wholeThing`.
    func solidity(of things: IndexSet) -> Double {
        var area = 0
        var points: [(x: Int, y: Int)] = []
        for y in 0..<height {
            var first = -1, last = -1
            for x in 0..<width where things.contains(Int(values[y * width + x])) {
                if first < 0 { first = x }
                last = x
                area += 1
            }
            if first >= 0 { points += [(first, y), (first, y + 1), (last + 1, y), (last + 1, y + 1)] }
        }
        guard area > 0 else { return 0 }
        points.sort { a, b in a.x == b.x ? a.y < b.y : a.x < b.x }
        func half(_ list: [(x: Int, y: Int)]) -> [(x: Int, y: Int)] {
            var out: [(x: Int, y: Int)] = []
            for p in list {
                while out.count >= 2 {
                    let a = out[out.count - 2], b = out[out.count - 1]
                    let turn = (b.x - a.x) * (p.y - a.y) - (b.y - a.y) * (p.x - a.x)
                    if turn > 0 { break }
                    out.removeLast()
                }
                out.append(p)
            }
            return out
        }
        let hull = half(points).dropLast() + half(points.reversed()).dropLast()
        let ring = Array(hull)
        var twice = 0
        for (index, a) in ring.enumerated() {
            let b = ring[(index + 1) % ring.count]
            twice += a.x * b.y - b.x * a.y
        }
        return twice == 0 ? 0 : Double(2 * area) / Double(abs(twice))
    }

    /// Rahmen um die gewählten Dinge mit einem Feld Luft.
    func frame(of things: IndexSet) -> PhotoBox? {
        var minX = width, minY = height, maxX = -1, maxY = -1
        for y in 0..<height {
            for x in 0..<width where things.contains(Int(values[y * width + x])) {
                minX = min(minX, x); maxX = max(maxX, x)
                minY = min(minY, y); maxY = max(maxY, y)
            }
        }
        guard maxX >= 0 else { return nil }
        let left = max(0, minX - 1), top = max(0, minY - 1)
        let right = min(width, maxX + 2), bottom = min(height, maxY + 2)
        return PhotoBox(left: Double(left) / Double(width), top: Double(top) / Double(height),
                        width: Double(right - left) / Double(width), height: Double(bottom - top) / Double(height))
    }
}

/// Gibt dem Inhalt den Freisteller eines Dings, sobald er da ist.
struct WithCutout<Content: View>: View {
    let item: PlanItem
    let space: Space
    @ViewBuilder let content: (Cutout?) -> Content
    @State private var found: Cutout?

    var body: some View {
        let ready = Cutouts.bundled(item)
        let name = ready == nil && item.cutout == nil ? Cutouts.name(item, photo: space.beforePhoto) : nil
        content(ready ?? Cutouts.known(name) ?? found)
            .task(id: name) {
                found = nil
                guard !space.isGone, let name, let box = item.box, let photo = PhotoStore.sharp(space.beforePhoto) else { return }
                let result = await Cutouts.find(name, box: box, photo: photo)
                if !Task.isCancelled { withAnimation(.easeInOut(duration: 0.2)) { found = result } }
            }
    }
}
