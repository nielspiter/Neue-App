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
    }

    /// Foto für den Schrank vorbereiten: freistellen, klein rechnen, Farbe schätzen. Läuft im Hintergrund.
    static func prepare(_ image: UIImage) async -> Prepared {
        await Task.detached(priority: .userInitiated) { () -> Prepared in
            let small = shrink(image, to: 1200)
            if let cut = make(from: small) {
                return Prepared(photo: shrink(cut, to: 520).pngData(), hex: SeriesColor.averageHex(of: cut))
            }
            // Schon freigestellte Bilder (durchsichtiger Grund) bleiben es, sonst würde der Grund schwarz.
            if PhotoCache.isCutout(image) {
                return Prepared(photo: shrink(image, to: 520).pngData(), hex: SeriesColor.averageHex(of: small))
            }
            return Prepared(photo: shrink(small, to: 640).jpegData(compressionQuality: 0.8), hex: SeriesColor.averageHex(of: small))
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
