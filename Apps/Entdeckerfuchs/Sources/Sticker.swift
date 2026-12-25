import CoreImage
import SwiftUI
import UIKit
import Vision
import PhotoCore

/// Markenzeichen der App: Jeder Fund wird am Motiv ausgeschnitten, bekommt einen weißen Schnittrand und klebt leicht schief
/// im Album. Alles geschieht auf dem iPhone (Apple Vision), nichts wird dafür verschickt.
enum StickerMaker {
    struct Result {
        let image: UIImage
        /// `false` = kein sauberes Motiv gefunden, dann runder Ausschnitt mit gleichem Rand.
        let isCutout: Bool
    }

    /// Längste Seite des fertigen Stickers in Pixeln, darin der weiße Rand (bei 104 Punkt Anzeige etwa 5 Punkt).
    static let side: CGFloat = 440
    static let border: CGFloat = 21

    static func make(from photo: UIImage) async -> Result {
        await Task.detached(priority: .userInitiated) { () -> Result in
            if let subject = StickerMaker.subject(of: photo) {
                return Result(image: StickerMaker.outlined(subject), isCutout: true)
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
                  let main = mainInstance(in: found.instanceMask, candidates: found.allInstances) else { return nil }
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

    /// Weißer Schnittrand rund um das Motiv.
    static func outlined(_ subject: UIImage) -> UIImage {
        let longest = max(subject.size.width, subject.size.height, 1)
        let scale = (side - 2 * border) / longest
        let size = CGSize(width: (subject.size.width * scale).rounded(), height: (subject.size.height * scale).rounded())
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        let silhouette = UIGraphicsImageRenderer(size: size, format: format).image { context in
            let area = CGRect(origin: .zero, size: size)
            subject.draw(in: area)
            UIColor.white.setFill()
            context.fill(area, blendMode: .sourceIn)
        }
        let canvas = CGSize(width: size.width + 2 * border, height: size.height + 2 * border)
        return UIGraphicsImageRenderer(size: canvas, format: format).image { _ in
            let place = CGRect(origin: CGPoint(x: border, y: border), size: size)
            for (radius, steps) in [(border - 1, 48), (border * 0.5, 16)] {
                for step in 0..<steps {
                    let angle = CGFloat(step) / CGFloat(steps) * 2 * .pi
                    silhouette.draw(in: place.offsetBy(dx: cos(angle) * radius, dy: sin(angle) * radius))
                }
            }
            subject.draw(in: place)
        }
    }

    /// Runder Ausschnitt aus der Mitte mit demselben weißen Rand.
    static func round(_ photo: UIImage) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        let area = CGRect(x: 0, y: 0, width: side, height: side)
        return UIGraphicsImageRenderer(size: area.size, format: format).image { _ in
            UIColor.white.setFill()
            UIBezierPath(ovalIn: area).fill()
            UIBezierPath(ovalIn: area.insetBy(dx: border, dy: border)).addClip()
            let factor = side / max(min(photo.size.width, photo.size.height), 1)
            let size = CGSize(width: photo.size.width * factor, height: photo.size.height * factor)
            photo.draw(in: CGRect(x: (side - size.width) / 2, y: (side - size.height) / 2, width: size.width, height: size.height))
        }
    }

    /// Gezeichneter Sticker, wenn die Eltern keine Bilder im Album möchten.
    static func drawn(symbol: String, color: UIColor) -> UIImage {
        let setup = UIImage.SymbolConfiguration(pointSize: 220, weight: .heavy)
        guard let base = UIImage(systemName: symbol, withConfiguration: setup)?.withTintColor(color, renderingMode: .alwaysOriginal) else {
            return UIImage()
        }
        return outlined(base)
    }

    /// Fester kleiner Winkel je Sticker, zwischen -6 und +6 Grad, nie ganz gerade.
    static func tilt(seed: Int) -> Double {
        let angles: [Double] = [-6, 4, -3, 5, -5, 2, 6, -2, 3, -4]
        return angles[abs(seed % angles.count)]
    }
}

/// Fertige Bilder im Speicher behalten, damit das Album beim Blättern nicht ruckelt.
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

/// Ein aufgeklebter Sticker: leicht gedreht, mit zartem Schatten.
struct StickerImage: View {
    let image: UIImage
    var size: CGFloat = 104
    var tilt: Double = 0

    var body: some View {
        Image(uiImage: image)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .rotationEffect(.degrees(tilt))
            .shadow(color: Color(uiColor: UIColor(rgb: 0x1B1F3B)).opacity(0.18), radius: 4, x: 0, y: 2)
            .accessibilityHidden(true)
    }
}

struct FindSticker: View {
    let find: Find
    var size: CGFloat = 104

    var body: some View {
        StickerImage(image: StickerCache.image(for: find), size: size, tilt: StickerMaker.tilt(seed: find.stickerSeed))
    }
}

/// Noch freier Platz: gestrichelter Umriss.
struct EmptySlot: View {
    var size: CGFloat = 104
    var color = Color.foxLine

    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.3, style: .continuous)
            .strokeBorder(color, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: [7, 7]))
            .frame(width: size * 0.86, height: size * 0.86)
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}
