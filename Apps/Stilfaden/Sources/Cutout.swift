import UIKit
import Vision
import CoreImage

/// Freistellen eines Einzelteils auf dem iPhone (Apple Vision, nichts verlässt das Gerät).
/// Ergebnis: das Teil allein mit durchsichtigem Grund. Bei Fehlern `nil`.
enum Cutout {
    static func make(from image: UIImage) -> UIImage? {
        // Erst aufrecht zeichnen, damit das freigestellte Teil nicht gedreht im Schrank landet. Ein Bildpunkt je Punkt,
        // sonst entstünde auf dem iPhone ein dreifach so großes Bild.
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let upright = UIGraphicsImageRenderer(size: image.size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: image.size))
        }
        guard let cgImage = upright.cgImage else { return nil }
        let request = VNGenerateForegroundInstanceMaskRequest()
        let handler = VNImageRequestHandler(cgImage: cgImage, orientation: .up)
        do {
            try handler.perform([request])
            guard let result = request.results?.first, !result.allInstances.isEmpty else { return nil }
            let masked = try result.generateMaskedImage(ofInstances: result.allInstances, from: handler, croppedToInstancesExtent: true)
            let foreground = CIImage(cvPixelBuffer: masked)
            guard let output = CIContext().createCGImage(foreground, from: foreground.extent) else { return nil }
            return UIImage(cgImage: output)
        } catch {
            return nil
        }
    }

    struct Prepared: Sendable {
        let photo: Data?
        let hex: String?
        /// Auf dem Foto ist ein Mensch: nicht ausgeschnitten, damit nie Beine oder Gesicht als Teil erscheinen.
        var person = false
    }

    /// Ab diesem Anteil am ganzen Foto ist der „Ausschnitt“ eher der Untergrund als ein Teil.
    static let groundShare = 0.92

    /// Darf der Ausschnitt als Bild des Teils dienen? `share` = Anteil sichtbarer Punkte, bezogen auf das ganze Foto.
    static func keeps(person: Bool, share: Double) -> Bool { !person && share <= groundShare }

    /// Ist ein Mensch zu sehen (Gesicht, Gestalt oder Knie und Füße)? Läuft auf dem iPhone. Jede Prüfung für sich,
    /// damit eine, die nicht geht, die anderen nicht aufhält.
    static func showsPerson(_ image: UIImage) -> Bool {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let upright = UIGraphicsImageRenderer(size: image.size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: image.size))
        }
        guard let cgImage = upright.cgImage else { return false }
        let handler = VNImageRequestHandler(cgImage: cgImage, orientation: .up)
        let faces = VNDetectFaceRectanglesRequest()
        try? handler.perform([faces])
        if (faces.results ?? []).contains(where: { $0.confidence > 0.6 }) { return true }
        let humans = VNDetectHumanRectanglesRequest()
        humans.upperBodyOnly = false
        try? handler.perform([humans])
        if (humans.results ?? []).contains(where: { $0.confidence > 0.7 }) { return true }
        let poses = VNDetectHumanBodyPoseRequest()
        try? handler.perform([poses])
        let joints: [VNHumanBodyPoseObservation.JointName] = [.leftKnee, .rightKnee, .leftAnkle, .rightAnkle]
        return (poses.results ?? []).contains { body in
            let found = joints.filter { joint in
                let point = try? body.recognizedPoint(joint)
                return (point?.confidence ?? 0) > 0.5
            }
            return found.count >= 2
        }
    }

    /// Anteil sichtbarer Punkte eines Ausschnitts, bezogen auf die Fläche des ganzen Fotos.
    static func share(of cut: UIImage, in source: CGSize) -> Double {
        guard let cg = cut.cgImage, source.width > 0, source.height > 0 else { return 0 }
        let side = 32
        var pixels = [UInt8](repeating: 0, count: side * side * 4)
        guard let ctx = CGContext(data: &pixels, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side * 4,
                                  space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return 0 }
        ctx.draw(cg, in: CGRect(x: 0, y: 0, width: side, height: side))
        let solid = stride(from: 3, to: pixels.count, by: 4).filter { pixels[$0] > 127 }.count
        let box = Double(cut.size.width * cut.size.height) / Double(source.width * source.height)
        return Double(solid) / Double(side * side) * min(box, 1)
    }

    /// Foto für den Schrank vorbereiten: freistellen, klein rechnen, Farbe schätzen. Läuft im Hintergrund.
    static func prepare(_ image: UIImage) async -> Prepared {
        await Task.detached(priority: .userInitiated) { () -> Prepared in
            let small = shrink(image, to: 1200)
            // Ein schon freigestelltes Bild bleibt, wie es ist; sonst zuerst nach Menschen sehen.
            let person = !PhotoCache.isCutout(image) && showsPerson(small)
            if !person, let cut = make(from: small), keeps(person: person, share: share(of: cut, in: small.size)) {
                return Prepared(photo: shrink(cut, to: 520).pngData(), hex: SeriesColor.averageHex(of: cut))
            }
            // Schon freigestellte Bilder (durchsichtiger Grund) bleiben es, sonst würde der Grund schwarz.
            if PhotoCache.isCutout(image) {
                return Prepared(photo: shrink(image, to: 520).pngData(), hex: SeriesColor.averageHex(of: small))
            }
            return Prepared(photo: shrink(small, to: 640).jpegData(compressionQuality: 0.8), hex: SeriesColor.averageHex(of: small),
                            person: person)
        }.value
    }

    /// Verkleinert ohne Verzerren und behält durchsichtigen Grund.
    static func shrink(_ image: UIImage, to side: CGFloat, opaque: Bool = false) -> UIImage {
        let longest = max(image.size.width, image.size.height)
        guard longest > 0 else { return image }
        let factor = min(side / longest, 1)
        let size = CGSize(width: max(image.size.width * factor, 1), height: max(image.size.height * factor, 1))
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = opaque
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
    }
}
