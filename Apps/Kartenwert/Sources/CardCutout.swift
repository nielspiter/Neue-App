import CoreImage
import UIKit
import Vision

/// Schneidet die Karte aus dem Foto und richtet sie gerade (Vision auf dem iPhone, nichts wird verschickt). Ohne sicher
/// erkannte Kanten bleibt das Foto, wie es ist.
enum CardCutout {
    static func cut(_ image: UIImage) async -> UIImage? {
        await Task.detached(priority: .userInitiated) { cutNow(image) }.value
    }

    private static func cutNow(_ image: UIImage) -> UIImage? {
        guard let source = straightened(image)?.cgImage else { return nil }
        let request = VNDetectRectanglesRequest()
        // Karte 63 × 88 mm (0,72), mit etwas Spielraum für schräge Aufnahmen.
        request.minimumAspectRatio = 0.6
        request.maximumAspectRatio = 0.82
        request.minimumSize = 0.35
        request.minimumConfidence = 0.7
        request.quadratureTolerance = 20
        request.maximumObservations = 3
        try? VNImageRequestHandler(cgImage: source, options: [:]).perform([request])
        guard let card = (request.results ?? []).max(by: { area($0.boundingBox) < area($1.boundingBox) }) else { return nil }
        let size = CGSize(width: source.width, height: source.height)
        func vector(_ point: CGPoint) -> CIVector { CIVector(x: point.x * size.width, y: point.y * size.height) }
        guard let filter = CIFilter(name: "CIPerspectiveCorrection") else { return nil }
        filter.setValue(CIImage(cgImage: source), forKey: kCIInputImageKey)
        filter.setValue(vector(card.topLeft), forKey: "inputTopLeft")
        filter.setValue(vector(card.topRight), forKey: "inputTopRight")
        filter.setValue(vector(card.bottomLeft), forKey: "inputBottomLeft")
        filter.setValue(vector(card.bottomRight), forKey: "inputBottomRight")
        guard let output = filter.outputImage, output.extent.width >= 100, output.extent.height > output.extent.width,
              let result = CIContext().createCGImage(output, from: output.extent) else { return nil }
        return UIImage(cgImage: result)
    }

    private static func area(_ box: CGRect) -> CGFloat { box.width * box.height }

    /// Drehung des Fotos einrechnen und auf höchstens 1.600 Pixel verkleinern.
    private static func straightened(_ image: UIImage) -> UIImage? {
        let longest = max(image.size.width, image.size.height) * image.scale
        guard longest > 0 else { return nil }
        let factor = min(1_600 / longest, 1) * image.scale
        let target = CGSize(width: image.size.width * factor, height: image.size.height * factor)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: target, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: target))
        }
    }
}
