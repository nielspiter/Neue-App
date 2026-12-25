import UIKit
import Vision
import CoreImage
import CoreImage.CIFilterBuiltins

/// Freistellen eines Einzelteils auf dem iPhone (Apple Vision, nichts verlässt das Gerät).
/// Ergebnis: das Teil auf ruhigem hellem Grund, damit der Schrank aufgeräumt aussieht. Bei Fehlern `nil`.
enum Cutout {
    static func make(from image: UIImage, background: UIColor = UIColor(white: 0.96, alpha: 1)) -> UIImage? {
        // Erst aufrecht zeichnen, damit das freigestellte Teil nicht gedreht im Schrank landet.
        let upright = UIGraphicsImageRenderer(size: image.size).image { _ in image.draw(at: .zero) }
        guard let cgImage = upright.cgImage else { return nil }
        let request = VNGenerateForegroundInstanceMaskRequest()
        let handler = VNImageRequestHandler(cgImage: cgImage, orientation: .up)
        do {
            try handler.perform([request])
            guard let result = request.results?.first, !result.allInstances.isEmpty else { return nil }
            let masked = try result.generateMaskedImage(ofInstances: result.allInstances, from: handler, croppedToInstancesExtent: true)
            let foreground = CIImage(cvPixelBuffer: masked)
            let backdrop = CIImage(color: CIColor(color: background)).cropped(to: foreground.extent.insetBy(dx: -foreground.extent.width * 0.08,
                                                                                                                 dy: -foreground.extent.height * 0.08))
            let composed = foreground.composited(over: backdrop)
            let context = CIContext()
            guard let output = context.createCGImage(composed, from: composed.extent) else { return nil }
            return UIImage(cgImage: output)
        } catch {
            return nil
        }
    }
}
