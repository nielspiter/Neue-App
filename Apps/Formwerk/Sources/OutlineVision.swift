import CoreVideo
import UIKit
import Vision
import PhotoCore

/// Zieht die Körperlinie auf dem iPhone aus einem Foto (Apples Personen-Erkennung in Vision). Nichts wird übertragen.
enum OutlineVision {
    /// So hoch darf die Maske höchstens sein; mehr bringt keine genauere Linie, kostet aber Zeit.
    static let maxRows = 1024

    static func outline(from image: UIImage) async -> BodyOutline? {
        let prepared = ImagePrep.resized(image, maxSide: 1536)
        return await Task.detached(priority: .userInitiated) {
            OutlineVision.mask(from: prepared).flatMap { BodyOutline.trace($0) }
        }.value
    }

    static func mask(from image: UIImage) -> BodyMask? {
        guard let source = image.cgImage else { return nil }
        let request = VNGeneratePersonSegmentationRequest()
        request.qualityLevel = .accurate
        request.outputPixelFormat = kCVPixelFormatType_OneComponent8
        let handler = VNImageRequestHandler(cgImage: source, orientation: .up, options: [:])
        guard (try? handler.perform([request])) != nil, let buffer = request.results?.first?.pixelBuffer else { return nil }
        return mask(from: buffer, aspect: Double(source.width) / Double(max(source.height, 1)))
    }

    /// Liest die Graustufen-Maske aus dem Puffer (mit Zeilenabstand) und verkleinert sie, wenn sie sehr groß ist.
    static func mask(from buffer: CVPixelBuffer, aspect: Double) -> BodyMask? {
        guard CVPixelBufferGetPixelFormatType(buffer) == kCVPixelFormatType_OneComponent8 else { return nil }
        CVPixelBufferLockBaseAddress(buffer, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(buffer, .readOnly) }
        guard let base = CVPixelBufferGetBaseAddress(buffer) else { return nil }
        let width = CVPixelBufferGetWidth(buffer), height = CVPixelBufferGetHeight(buffer)
        let stride = CVPixelBufferGetBytesPerRow(buffer)
        let step = max(1, Int((Double(height) / Double(maxRows)).rounded(.up)))
        let columns = width / step, rows = height / step
        guard columns > 2, rows > 2 else { return nil }
        let bytes = base.assumingMemoryBound(to: UInt8.self)
        var pixels = [UInt8](repeating: 0, count: columns * rows)
        for y in 0..<rows {
            for x in 0..<columns {
                pixels[y * columns + x] = bytes[y * step * stride + x * step]
            }
        }
        return BodyMask(width: columns, height: rows, pixels: pixels, aspect: aspect)
    }
}
