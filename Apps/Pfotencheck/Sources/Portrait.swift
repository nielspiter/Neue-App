import CoreGraphics
import CoreVideo
import Foundation
import UIKit
import Vision
import PhotoCore

/// Punkt in einem Foto, 0…1 von links oben.
struct PhotoPoint: Codable, Equatable {
    var x: Double
    var y: Double
}

/// Rechteck in einem Foto, 0…1 von links oben.
struct PhotoBox: Codable, Equatable {
    var x: Double
    var y: Double
    var width: Double
    var height: Double

    static let full = PhotoBox(x: 0, y: 0, width: 1, height: 1)
    var midX: Double { x + width / 2 }
    var midY: Double { y + height / 2 }
    var maxX: Double { x + width }
    var maxY: Double { y + height }

    func contains(_ point: PhotoPoint) -> Bool {
        point.x >= x && point.x <= maxX && point.y >= y && point.y <= maxY
    }
}

/// Was auf dem Foto des Tiers erkannt wurde. Links und rechts sind immer aus Sicht des Tiers.
/// Punkte: „eye.left“, „eye.right“, „ear.left“, „ear.right“, „mouth“, „paw.left“, „paw.right“, „paw.left.back“, „paw.right.back“,
/// dazu „nose“, „belly“ und „leg“ für die Notfall-Seite. Was nicht sicher erkannt ist, fehlt; geraten wird nichts.
struct PetAnchors: Codable, Equatable {
    /// Breite geteilt durch Höhe des Fotos.
    var aspect: Double
    var subject: PhotoBox
    var head: PhotoBox?
    var points: [String: PhotoPoint]

    /// Punkt eines Bereichs. Ohne Seite: beim Auge das im Bild rechte, sonst das im Bild linke, damit die Punkte weit auseinanderliegen.
    func point(_ area: BodyArea, side: BodySide?) -> PhotoPoint? {
        switch area {
        case .mouth: return points["mouth"]
        case .eye, .ear, .paw:
            if let side { return points["\(area.rawValue).\(side.rawValue)"] }
            let both = BodySide.allCases.compactMap { points["\(area.rawValue).\($0.rawValue)"] }
            return area == .eye ? both.max { $0.x < $1.x } : both.min { $0.x < $1.x }
        case .skin, .coat, .figure, .other: return nil
        }
    }

    /// Punkte mit eigenem Namen: Auge, Ohr und Pfote je Seite, dazu das Maul. Die Hinterpfote nur, wenn die vordere fehlt.
    var named: [NamedPoint] {
        var result: [NamedPoint] = []
        for area in [BodyArea.ear, .eye, .paw] {
            for side in BodySide.allCases {
                let key = "\(area.rawValue).\(side.rawValue)"
                if let point = points[key] ?? points[key + ".back"] { result.append(NamedPoint(area: area, side: side, point: point)) }
            }
        }
        if let mouth = points["mouth"] { result.append(NamedPoint(area: .mouth, side: nil, point: mouth)) }
        return result
    }

    /// Abstand zweier Punkte, gemessen in Höhen des Tiers.
    func distance(_ a: PhotoPoint, _ b: PhotoPoint) -> Double {
        hypot((a.x - b.x) * unitX, (a.y - b.y) * unitY)
    }

    var unitX: Double { aspect * unitY }
    var unitY: Double { 1 / max(subject.height, 0.05) }

    /// Gegend nur dort, wo sie eindeutig ist.
    func region(_ point: PhotoPoint) -> String? {
        if let head, head.contains(point) { return "head" }
        let paws = points.filter { $0.key.hasPrefix("paw") }.values
        return paws.contains { distance($0, point) <= 0.12 } ? "leg" : nil
    }
}

/// Ein erkannter Punkt mit Bereich und Seite.
struct NamedPoint: Equatable {
    let area: BodyArea
    let side: BodySide?
    let point: PhotoPoint
}

/// Eine angetippte Stelle auf dem Foto des Tiers. Gilt nur für genau dieses Foto; bleibt auf dem iPhone.
struct PhotoSpot: Codable, Equatable {
    var x: Double
    var y: Double
    /// Kennung des Fotos, auf dem getippt wurde.
    var portrait: String
    /// Maßstab: ein Schritt in Höhen des Tiers.
    var unitX: Double
    var unitY: Double
    var region: String?

    init(_ point: PhotoPoint, portrait: String, anchors: PetAnchors) {
        x = point.x
        y = point.y
        self.portrait = portrait
        unitX = anchors.unitX
        unitY = anchors.unitY
        region = anchors.region(point)
    }

    var point: PhotoPoint { PhotoPoint(x: x, y: y) }

    /// Abstand in Höhen des Tiers; `nil` bei verschiedenen Fotos (nicht vergleichbar).
    func distance(to other: PhotoSpot) -> Double? {
        guard portrait == other.portrait else { return nil }
        return hypot((x - other.x) * unitX, (y - other.y) * unitY)
    }
}

/// Fertiges Foto des Tiers mit Ausschnitt und Punkten.
struct Portrait: Equatable {
    var photo: Data
    /// PNG mit durchsichtigem Hintergrund, gleiche Seitenverhältnisse wie `photo`. `nil` = Freistellen hat nicht geklappt.
    var cutout: Data?
    var anchors: PetAnchors
}

/// Macht aus einem Foto das Bild des Tiers: freistellen und Augen, Ohren, Pfoten finden. Alles auf dem iPhone, nichts wird verschickt.
enum PortraitMaker {
    static func make(from image: UIImage, species: Species) async -> Portrait? {
        await Task.detached(priority: .userInitiated) { build(image, species: species) }.value
    }

    private static func build(_ image: UIImage, species: Species) -> Portrait? {
        let picture = ImagePrep.resized(image, maxSide: 1600)
        guard let source = picture.cgImage, let photo = picture.jpegData(compressionQuality: 0.85) else { return nil }
        let aspect = Double(source.width) / Double(max(source.height, 1))
        let handler = VNImageRequestHandler(cgImage: source, options: [:])
        var joints: [VNAnimalBodyPoseObservation.JointName: PhotoPoint] = [:]
        // Gelenkpunkte kennt iOS nur bei Hund und Katze.
        if species == .dog || species == .cat {
            let request = VNDetectAnimalBodyPoseRequest()
            try? handler.perform([request])
            if let best = (request.results ?? []).max(by: { $0.confidence < $1.confidence }),
               let found = try? best.recognizedPoints(.all) {
                for (name, point) in found where point.confidence > 0.3 {
                    joints[name] = PhotoPoint(x: Double(point.location.x), y: 1 - Double(point.location.y))
                }
            }
        }
        let mask = subjectMask(handler, joints: Array(joints.values))
        let subject = mask?.bounds ?? .full
        return Portrait(photo: photo, cutout: mask.flatMap { cut(source, mask: $0) },
                        anchors: anchors(joints, aspect: aspect, subject: subject))
    }

    // MARK: Punkte

    static func anchors(_ joints: [VNAnimalBodyPoseObservation.JointName: PhotoPoint], aspect: Double, subject: PhotoBox) -> PetAnchors {
        var points: [String: PhotoPoint] = [:]
        points["eye.left"] = joints[.leftEye]
        points["eye.right"] = joints[.rightEye]
        points["ear.left"] = joints[.leftEarMiddle] ?? joints[.leftEarTop]
        points["ear.right"] = joints[.rightEarMiddle] ?? joints[.rightEarTop]
        points["paw.left"] = joints[.leftFrontPaw]
        points["paw.right"] = joints[.rightFrontPaw]
        points["paw.left.back"] = joints[.leftBackPaw]
        points["paw.right.back"] = joints[.rightBackPaw]
        points["leg"] = [joints[.leftFrontKnee], joints[.rightFrontKnee]].compactMap { $0 }.min { $0.x < $1.x }
        points["belly"] = middle(joints[.leftFrontElbow], joints[.leftBackElbow]) ?? middle(joints[.rightFrontElbow], joints[.rightBackElbow])
        let nose = joints[.nose]
        points["nose"] = nose
        points["mouth"] = nose.map { mouth(nose: $0, eyes: [joints[.leftEye], joints[.rightEye]].compactMap { $0 }, subject: subject) }
        let face = ["eye.left", "eye.right", "ear.left", "ear.right"].compactMap { points[$0] } + [nose].compactMap { $0 }
        return PetAnchors(aspect: aspect, subject: subject, head: headBox(face, aspect: aspect, subject: subject), points: points)
    }

    private static func middle(_ a: PhotoPoint?, _ b: PhotoPoint?) -> PhotoPoint? {
        guard let a, let b else { return nil }
        return PhotoPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
    }

    /// Das Maul kennt iOS nicht: ein Stück hinter der Nase, von den Augen aus gesehen. Der Nutzer kann den Punkt verschieben.
    static func mouth(nose: PhotoPoint, eyes: [PhotoPoint], subject: PhotoBox) -> PhotoPoint {
        guard !eyes.isEmpty else { return PhotoPoint(x: nose.x, y: min(nose.y + subject.height * 0.03, 1)) }
        let eyeX = eyes.map(\.x).reduce(0, +) / Double(eyes.count), eyeY = eyes.map(\.y).reduce(0, +) / Double(eyes.count)
        return PhotoPoint(x: min(max(nose.x + (nose.x - eyeX) * 0.2, 0), 1), y: min(max(nose.y + abs(nose.y - eyeY) * 0.45, 0), 1))
    }

    /// Kopf: alle Gesichtspunkte mit Luft drumherum. Zu wenige Punkte = kein Kopf.
    static func headBox(_ face: [PhotoPoint], aspect: Double, subject: PhotoBox) -> PhotoBox? {
        guard face.count >= 2, let left = face.map(\.x).min(), let right = face.map(\.x).max(),
              let top = face.map(\.y).min(), let bottom = face.map(\.y).max() else { return nil }
        // Mindestens ein Fünftel der Höhe des Tiers, sonst wird eine Seitenansicht viel zu groß gezeigt.
        let least = subject.height * 0.2
        let height = max((bottom - top) * 1.7, least), width = max((right - left) * 1.3, least / max(aspect, 0.1))
        let x = max((left + right) / 2 - width / 2, 0), y = max((top + bottom) / 2 - height / 2, 0)
        return PhotoBox(x: x, y: y, width: min(width, 1 - x), height: min(height, 1 - y))
    }

    // MARK: Freistellen

    /// Maske mit einem Byte je Bildpunkt, Zeile 0 ist oben.
    struct Mask {
        var pixels: [UInt8]
        let width: Int
        let height: Int
        let bounds: PhotoBox
        let share: Double

        init?(pixels: [UInt8], width: Int, height: Int) {
            var left = width, right = -1, top = height, bottom = -1, count = 0
            for y in 0..<height {
                for x in 0..<width where pixels[y * width + x] > 127 {
                    count += 1
                    if x < left { left = x }
                    if x > right { right = x }
                    if y < top { top = y }
                    if y > bottom { bottom = y }
                }
            }
            guard count > 0 else { return nil }
            self.pixels = pixels
            self.width = width
            self.height = height
            share = Double(count) / Double(width * height)
            bounds = PhotoBox(x: Double(left) / Double(width), y: Double(top) / Double(height),
                              width: Double(right - left + 1) / Double(width), height: Double(bottom - top + 1) / Double(height))
        }

        func covers(_ point: PhotoPoint) -> Bool {
            let x = Int(point.x * Double(width)), y = Int(point.y * Double(height))
            guard x >= 0, y >= 0, x < width, y < height else { return false }
            return pixels[y * width + x] > 127
        }
    }

    private static func subjectMask(_ handler: VNImageRequestHandler, joints: [PhotoPoint]) -> Mask? {
        let request = VNGenerateForegroundInstanceMaskRequest()
        guard (try? handler.perform([request])) != nil, let found = request.results?.first else { return nil }
        let masks = found.allInstances.compactMap { index -> Mask? in
            guard let buffer = try? found.generateScaledMaskForImage(forInstances: IndexSet(integer: index), from: handler) else { return nil }
            return read(buffer)
        }
        return pick(masks, joints: joints)
    }

    /// Mehrere Motive im Bild: das mit den meisten Gelenkpunkten, sonst das größte. Winzig oder das ganze Foto heißt: misslungen.
    static func pick(_ masks: [Mask], joints: [PhotoPoint]) -> Mask? {
        let best = masks.max { a, b in
            let left = joints.filter(a.covers).count, right = joints.filter(b.covers).count
            return left == right ? a.share < b.share : left < right
        }
        guard let best, best.share > 0.03, best.share < 0.97 else { return nil }
        return best
    }

    private static func read(_ buffer: CVPixelBuffer) -> Mask? {
        guard CVPixelBufferGetPixelFormatType(buffer) == kCVPixelFormatType_OneComponent32Float else { return nil }
        CVPixelBufferLockBaseAddress(buffer, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(buffer, .readOnly) }
        guard let base = CVPixelBufferGetBaseAddress(buffer) else { return nil }
        let width = CVPixelBufferGetWidth(buffer), height = CVPixelBufferGetHeight(buffer), row = CVPixelBufferGetBytesPerRow(buffer)
        var pixels = [UInt8](repeating: 0, count: width * height)
        for y in 0..<height {
            let line = base.advanced(by: y * row).assumingMemoryBound(to: Float32.self)
            for x in 0..<width { pixels[y * width + x] = UInt8(min(max(line[x], 0), 1) * 255) }
        }
        return Mask(pixels: pixels, width: width, height: height)
    }

    /// Schneidet das Tier aus und lässt unter den Pfoten ein weich auslaufendes Stück Boden stehen.
    static func cut(_ source: CGImage, mask: Mask) -> Data? {
        let scale = min(1, 1200 / Double(max(source.width, source.height)))
        let width = Int(Double(source.width) * scale), height = Int(Double(source.height) * scale)
        let area = CGRect(x: 0, y: 0, width: width, height: height)
        let gray = CGColorSpaceCreateDeviceGray()
        guard let provider = CGDataProvider(data: Data(mask.pixels) as CFData),
              let raw = CGImage(width: mask.width, height: mask.height, bitsPerComponent: 8, bitsPerPixel: 8, bytesPerRow: mask.width, space: gray,
                                bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue), provider: provider, decode: nil,
                                shouldInterpolate: true, intent: .defaultIntent),
              let shape = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: gray,
                                    bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return nil }
        shape.draw(raw, in: area)
        // Boden nur, wenn das Tier nicht vom unteren Bildrand abgeschnitten ist.
        if mask.bounds.maxY < 0.97 {
            let colors = [CGColor(gray: 1, alpha: 1), CGColor(gray: 1, alpha: 0.9), CGColor(gray: 1, alpha: 0)] as CFArray
            if let fade = CGGradient(colorsSpace: gray, colors: colors, locations: [0, 0.6, 1]) {
                shape.saveGState()
                // CoreGraphics zählt von unten.
                shape.translateBy(x: mask.bounds.midX * Double(width), y: (1 - mask.bounds.maxY + 0.012) * Double(height))
                shape.scaleBy(x: mask.bounds.width * 0.62 * Double(width), y: mask.bounds.height * 0.06 * Double(height))
                shape.drawRadialGradient(fade, startCenter: .zero, startRadius: 0, endCenter: .zero, endRadius: 1, options: [])
                shape.restoreGState()
            }
        }
        guard let alpha = shape.makeImage(), let color = CGColorSpace(name: CGColorSpace.sRGB),
              let canvas = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: color,
                                     bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        canvas.clip(to: area, mask: alpha)
        canvas.interpolationQuality = .high
        canvas.draw(source, in: area)
        return canvas.makeImage().flatMap { UIImage(cgImage: $0).pngData() }
    }
}
