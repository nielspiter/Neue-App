import CoreImage
import SwiftUI
import UIKit
import Vision
import PhotoCore

/// Markenzeichen der App: Jeder Fund wird am Motiv ausgeschnitten, und liegt leicht schief
/// im Bau, mit weichem Schatten und ohne Rand. Alles geschieht auf dem iPhone (Apple Vision), nichts wird dafür verschickt.
enum StickerMaker {
    struct Result {
        let image: UIImage
        /// `false` = kein sauberes Motiv gefunden, dann runder Ausschnitt.
        let isCutout: Bool
    }

    /// Längste Seite des fertigen Ausschnitts in Pixeln.
    static let side: CGFloat = 640

    static func make(from photo: UIImage) async -> Result {
        await Task.detached(priority: .userInitiated) { () -> Result in
            if let subject = StickerMaker.subject(of: photo) {
                return Result(image: StickerMaker.fitted(subject), isCutout: true)
            }
            return Result(image: StickerMaker.round(photo), isCutout: false)
        }.value
    }

    /// Hauptmotiv ohne Hintergrund. `nil`, wenn nichts Sauberes zu finden ist (oder im Simulator, der das nicht kann).
    static func subject(of photo: UIImage) -> UIImage? {
        guard let source = ImagePrep.resized(photo, maxSide: 1280).cgImage else { return nil }
        let request = VNGenerateForegroundInstanceMaskRequest()
        let handler = VNImageRequestHandler(cgImage: source, options: [:])
        do {
            try handler.perform([request])
            guard let found = request.results?.first,
                  let main = mainInstance(in: found.instanceMask, candidates: found.allInstances),
                  let form = SubjectForm(mask: found.instanceMask, instance: main), form.isWhole else { return nil }
            let buffer = try found.generateMaskedImage(ofInstances: IndexSet(integer: main), from: handler, croppedToInstancesExtent: true)
            let masked = CIImage(cvPixelBuffer: buffer)
            guard let cut = CIContext().createCGImage(masked, from: masked.extent) else { return nil }
            let size = CGSize(width: cut.width, height: cut.height)
            guard isClean(subject: size, photo: CGSize(width: source.width, height: source.height)) else { return nil }
            return UIImage(cgImage: cut)
        } catch {
            return nil
        }
    }

    /// Füllt das „Motiv“ das ganze Foto oder ist es winzig, sieht der Ausschnitt nicht wie ein Sticker aus.
    static func isClean(subject: CGSize, photo: CGSize) -> Bool {
        guard photo.width > 0, photo.height > 0 else { return false }
        let wide = subject.width / photo.width
        let high = subject.height / photo.height
        if wide > 0.97, high > 0.97 { return false }
        return min(subject.width, subject.height) >= 40 && max(wide, high) >= 0.08
    }

    /// Das größte Motiv, das eher in der Mitte liegt. In der Maske steht je Bildpunkt die Nummer des Motivs (0 = Hintergrund).
    static func mainInstance(in mask: CVPixelBuffer, candidates: IndexSet) -> Int? {
        guard !candidates.isEmpty else { return nil }
        CVPixelBufferLockBaseAddress(mask, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(mask, .readOnly) }
        guard CVPixelBufferGetPixelFormatType(mask) == kCVPixelFormatType_OneComponent8,
              let base = CVPixelBufferGetBaseAddress(mask) else { return candidates.first }
        let width = CVPixelBufferGetWidth(mask)
        let height = CVPixelBufferGetHeight(mask)
        let rowBytes = CVPixelBufferGetBytesPerRow(mask)
        var weights = [Double](repeating: 0, count: 256)
        for y in stride(from: 0, to: height, by: 2) {
            let row = base.advanced(by: y * rowBytes).assumingMemoryBound(to: UInt8.self)
            let dy = Double(y) / Double(height) - 0.5
            for x in stride(from: 0, to: width, by: 2) where row[x] > 0 {
                let dx = Double(x) / Double(width) - 0.5
                weights[Int(row[x])] += 1.2 - min(1, 2 * (dx * dx + dy * dy))
            }
        }
        return candidates.filter { $0 < 256 }.max { weights[$0] < weights[$1] }
    }

    /// Motiv auf die gemeinsame Größe gebracht, der Hintergrund bleibt durchsichtig.
    static func fitted(_ subject: UIImage) -> UIImage {
        let longest = max(subject.size.width, subject.size.height, 1)
        let scale = side / longest
        let size = CGSize(width: max(1, (subject.size.width * scale).rounded()), height: max(1, (subject.size.height * scale).rounded()))
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            subject.draw(in: CGRect(origin: .zero, size: size))
        }
    }

    /// Runde Öffnung mit dem Foto darin, wenn sich kein Motiv sauber freistellen lässt.
    static func round(_ photo: UIImage) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        let area = CGRect(x: 0, y: 0, width: side, height: side)
        return UIGraphicsImageRenderer(size: area.size, format: format).image { _ in
            UIBezierPath(ovalIn: area).addClip()
            let factor = side / max(min(photo.size.width, photo.size.height), 1)
            let size = CGSize(width: photo.size.width * factor, height: photo.size.height * factor)
            photo.draw(in: CGRect(x: (side - size.width) / 2, y: (side - size.height) / 2, width: size.width, height: size.height))
            // Schatten der Öffnung am oberen Rand: Das Foto liegt in der Wand der Kammer.
            let rim = UIBezierPath(rect: area.insetBy(dx: -side, dy: -side))
            rim.append(UIBezierPath(ovalIn: area.offsetBy(dx: 0, dy: side * 0.03)))
            rim.usesEvenOddFillRule = true
            UIColor(rgb: 0x1B1F3B).withAlphaComponent(0.3).setFill()
            rim.fill()
        }
    }

    /// Gezeichnetes Zeichen, wenn die Eltern keine Bilder im Bau möchten.
    static func drawn(symbol: String, color: UIColor) -> UIImage {
        let setup = UIImage.SymbolConfiguration(pointSize: 220, weight: .heavy)
        guard let base = UIImage(systemName: symbol, withConfiguration: setup)?.withTintColor(color, renderingMode: .alwaysOriginal) else {
            return UIImage()
        }
        return fitted(base)
    }

    /// Fester kleiner Winkel je Fund, zwischen -6 und +6 Grad, nie ganz gerade.
    static func tilt(seed: Int) -> Double {
        let angles: [Double] = [-6, 4, -3, 5, -5, 2, 6, -2, 3, -4]
        return angles[abs(seed % angles.count)]
    }
}

/// Form des gefundenen Motivs in einem groben Raster. Angeschnittene, zerfallene oder ausgefranste Motive sehen ausgeschnitten
/// schlecht aus, dafür gibt es die runde Öffnung.
struct SubjectForm {
    let cells: [Bool]
    let width: Int
    let height: Int

    init(cells: [Bool], width: Int, height: Int) {
        self.cells = cells
        self.width = width
        self.height = height
    }

    /// `nil`, wenn die Maske ein unbekanntes Format hat.
    init?(mask: CVPixelBuffer, instance: Int) {
        CVPixelBufferLockBaseAddress(mask, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(mask, .readOnly) }
        guard CVPixelBufferGetPixelFormatType(mask) == kCVPixelFormatType_OneComponent8,
              let base = CVPixelBufferGetBaseAddress(mask) else { return nil }
        let fullWidth = CVPixelBufferGetWidth(mask)
        let fullHeight = CVPixelBufferGetHeight(mask)
        let rowBytes = CVPixelBufferGetBytesPerRow(mask)
        let step = max(1, max(fullWidth, fullHeight) / 160)
        let columns = fullWidth / step
        let rows = fullHeight / step
        guard columns > 2, rows > 2 else { return nil }
        var found = [Bool](repeating: false, count: columns * rows)
        for y in 0..<rows {
            let row = base.advanced(by: y * step * rowBytes).assumingMemoryBound(to: UInt8.self)
            for x in 0..<columns { found[y * columns + x] = Int(row[x * step]) == instance }
        }
        self.init(cells: found, width: columns, height: rows)
    }

    /// Ganz im Bild, aus einem Stück und mit ruhigem Umriss.
    var isWhole: Bool {
        let area = cells.filter { $0 }.count
        guard area > 0 else { return false }
        let touching = cells.indices.filter { index in
            let x = index % width, y = index / width
            return cells[index] && (x == 0 || y == 0 || x == width - 1 || y == height - 1)
        }.count
        if Double(touching) > 0.1 * Double(2 * (width + height)) { return false }
        if Double(largestPiece) < 0.85 * Double(area) { return false }
        return Double(outline) <= 24 * Double(area).squareRoot()
    }

    /// Kanten zwischen Motiv und Hintergrund.
    private var outline: Int {
        var edges = 0
        for y in 0..<height {
            for x in 0..<width where cells[y * width + x] {
                if x == 0 || !cells[y * width + x - 1] { edges += 1 }
                if x == width - 1 || !cells[y * width + x + 1] { edges += 1 }
                if y == 0 || !cells[(y - 1) * width + x] { edges += 1 }
                if y == height - 1 || !cells[(y + 1) * width + x] { edges += 1 }
            }
        }
        return edges
    }

    private var largestPiece: Int {
        var open = cells
        var largest = 0
        for start in cells.indices where open[start] {
            var stack = [start]
            var size = 0
            open[start] = false
            while let index = stack.popLast() {
                size += 1
                let x = index % width, y = index / width
                var next: [Int] = []
                if x > 0 { next.append(index - 1) }
                if x < width - 1 { next.append(index + 1) }
                if y > 0 { next.append(index - width) }
                if y < height - 1 { next.append(index + width) }
                for neighbor in next where open[neighbor] {
                    open[neighbor] = false
                    stack.append(neighbor)
                }
            }
            largest = max(largest, size)
        }
        return largest
    }
}

/// Fertige Bilder im Speicher behalten, damit der Bau beim Blättern nicht ruckelt.
@MainActor
enum StickerCache {
    private static let cache = NSCache<NSString, UIImage>()

    static func image(for find: Find) -> UIImage {
        guard let data = find.photo else { return drawn(for: find.category) }
        let key = "\(find.stickerSeed)-\(data.count)-\(data.hashValue)" as NSString
        if let hit = cache.object(forKey: key) { return hit }
        guard let image = UIImage(data: data) else { return drawn(for: find.category) }
        cache.setObject(image, forKey: key)
        return image
    }

    /// Nach dem Löschen bleibt auch im Arbeitsspeicher kein Bild zurück.
    static func clear() { cache.removeAllObjects() }

    static func drawn(for category: FindCategory) -> UIImage {
        drawn(symbol: category.symbol, color: category.stickerColor)
    }

    static func drawn(symbol: String, color: UIColor) -> UIImage {
        let key = "s-\(symbol)-\(color.description)" as NSString
        if let hit = cache.object(forKey: key) { return hit }
        let image = StickerMaker.drawn(symbol: symbol, color: color)
        cache.setObject(image, forKey: key)
        return image
    }
}

/// Ein Fund: tags rundum derselbe hauchdünne Rand, damit auch Weißes auf Weiß zu sehen ist, nachts keiner. Steht er, liegt unter ihm ein Bodenschatten.
struct StickerImage: View {
    let image: UIImage
    var size: CGFloat = 104
    var tilt: Double = 0
    /// Wo das Motiv in seinem quadratischen Feld liegt, z. B. unten auf dem Gras.
    var alignment: Alignment = .center
    /// Steht auf dem Boden: Unter ihm liegt ein flacher Schatten.
    var grounded = false
    /// Eigene Höhe des Feldes. Dann ist `size` nur die größte Breite, und schmale Dinge dürfen höher sein als breit.
    var tall: CGFloat?
    /// Neue Gestaltung: weicher, breiter Schatten mit dunklem Kern am Boden.
    var softShadow = false
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let night = scheme == .dark
        let edge = Color(uiColor: UIColor(rgb: 0x1B1F3B)).opacity(night ? 0 : 0.22)
        let foot = grounded ? FindFoot.of(image) : .flat
        Image(uiImage: image)
            .resizable()
            .scaledToFit()
            .background { if grounded { GroundShadow(foot: foot, night: night, isSoft: softShadow) } }
            .frame(minWidth: tall == nil ? size : nil, maxWidth: size, alignment: alignment)
            .frame(height: tall ?? size, alignment: alignment)
            .rotationEffect(.degrees(tilt))
            // Ragt nur ein Bein bis ganz nach unten, sinkt der Fund ein Stück: Er steht auf dem Boden, statt zu schweben.
            .offset(y: foot.lift * shownHeight * 0.7)
            .shadow(color: edge, radius: 1.5)
            .accessibilityHidden(true)
    }

    /// Höhe des Motivs in seinem Feld.
    private var shownHeight: CGFloat {
        let wide = size / max(image.size.width, 1)
        let high = (tall ?? size) / max(image.size.height, 1)
        return image.size.height * min(wide, high)
    }
}

/// Wo ein Fund den Boden berührt, als Anteil seines Bildes.
struct FindFoot: Equatable {
    /// Linker und rechter Rand der Standfläche, 0 bis 1.
    var left: CGFloat
    var right: CGFloat
    /// So hoch liegt die Unterseite über dem tiefsten Punkt (z. B. einem Bein).
    var lift: CGFloat

    static let flat = FindFoot(left: 0.1, right: 0.9, lift: 0)
    private static let grid = 64
    private static let cache = NSCache<UIImage, Box>()

    private final class Box {
        let foot: FindFoot
        init(_ foot: FindFoot) { self.foot = foot }
    }

    static func of(_ image: UIImage) -> FindFoot {
        if let hit = cache.object(forKey: image) { return hit.foot }
        let foot = measure(image) ?? .flat
        cache.setObject(Box(foot), forKey: image)
        return foot
    }

    /// Schaut in einem groben Raster nach, welche Spalten bis fast ganz unten reichen.
    private static func measure(_ image: UIImage) -> FindFoot? {
        guard let source = image.cgImage else { return nil }
        let info = CGImageAlphaInfo.premultipliedLast.rawValue
        guard let context = CGContext(data: nil, width: grid, height: grid, bitsPerComponent: 8, bytesPerRow: grid * 4,
                                      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: info) else { return nil }
        context.draw(source, in: CGRect(x: 0, y: 0, width: grid, height: grid))
        guard let data = context.data else { return nil }
        let bytes = data.assumingMemoryBound(to: UInt8.self)
        var columns: [Int] = []
        var gaps: [Int] = []
        for x in 0..<grid {
            // Die letzte Zeile im Speicher ist die unterste des Bildes.
            for gap in 0..<6 where bytes[((grid - 1 - gap) * grid + x) * 4 + 3] > 100 {
                columns.append(x)
                gaps.append(gap)
                break
            }
        }
        guard let first = columns.first, let last = columns.last else { return nil }
        let middle = gaps.sorted()[gaps.count / 2]
        let cells = CGFloat(grid)
        return FindFoot(left: CGFloat(first) / cells, right: CGFloat(last + 1) / cells, lift: CGFloat(middle) / cells)
    }
}

/// Flacher Schatten unter der Standfläche, bei allen Funden gleich gezeichnet.
private struct GroundShadow: View {
    let foot: FindFoot
    let night: Bool
    var isSoft = false

    var body: some View {
        if isSoft { soft } else { flat }
    }

    /// Außen breit und zart, innen schmal und dunkel, wo der Fund den Boden berührt. Dunkles Grün, weil er auf Gras fällt.
    private var soft: some View {
        GeometryReader { place in
            let full: CGFloat = place.size.width
            let width: CGFloat = max((foot.right - foot.left) * full, full * 0.5)
            let high: CGFloat = max(9, min(20, width * 0.12))
            let base: CGFloat = place.size.height * (1 - foot.lift)
            let middle: CGFloat = full * (foot.left + foot.right) / 2
            let color = Color(uiColor: UIColor(rgb: night ? 0x03060A : 0x12331F))
            Ellipse()
                .fill(color.opacity(night ? 0.5 : 0.3))
                .frame(width: width * 1.2, height: high)
                .blur(radius: high * 0.35)
                .position(x: middle, y: base + high * 0.1)
            Ellipse()
                .fill(color.opacity(night ? 0.7 : 0.5))
                .frame(width: width * 0.94, height: high * 0.45)
                .blur(radius: high * 0.14)
                .position(x: middle, y: base - high * 0.05)
        }
    }

    private var flat: some View {
        GeometryReader { place in
            let full = place.size.width
            let width = max((foot.right - foot.left) * full * 1.1, full * 0.34)
            let height = max(4, min(9, width * 0.12))
            let base = place.size.height * (1 - foot.lift)
            Ellipse()
                .fill(Color(uiColor: UIColor(rgb: night ? 0x05070F : 0x1B1F3B)).opacity(night ? 0.55 : 0.3))
                .frame(width: width, height: height)
                .blur(radius: height * 0.22)
                .position(x: full * (foot.left + foot.right) / 2, y: base - height * 0.15)
        }
    }
}

struct FindSticker: View {
    let find: Find
    var size: CGFloat = 104
    /// Steht gerade auf dem Boden der Kammer, statt schief zu liegen.
    var standing = false
    /// Höhe des Feldes, wenn sie von der Breite abweicht.
    var tall: CGFloat?

    var body: some View {
        let tilt = standing ? 0 : StickerMaker.tilt(seed: find.stickerSeed)
        StickerImage(image: StickerCache.image(for: find), size: size, tilt: tilt, alignment: standing ? .bottom : .center,
                     grounded: standing, tall: tall)
    }
}
