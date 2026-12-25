import CoreImage
import UIKit
import Vision
import PhotoCore

/// Richtet das Foto der Speisekarte gerade, nur auf dem iPhone. Findet iOS keine Karte, bleibt das Foto, wie es ist.
enum Fotolage {
    static func gerade(_ image: UIImage) async -> UIImage? {
        await Task.detached(priority: .userInitiated) { richte(image) }.value
    }

    private static func richte(_ image: UIImage) -> UIImage? {
        // Neu gezeichnet: Drehung ist eingerechnet, die Größe reicht zum Nachlesen.
        guard let cgImage = ImagePrep.resized(image, maxSide: 1600).cgImage else { return nil }
        let request = VNDetectDocumentSegmentationRequest()
        do { try VNImageRequestHandler(cgImage: cgImage).perform([request]) } catch { return nil }
        guard let found = request.results?.first, found.confidence > 0.7,
              found.boundingBox.width * found.boundingBox.height > 0.3 else { return nil }
        let input = CIImage(cgImage: cgImage)
        let width = input.extent.width, height = input.extent.height
        func corner(_ point: CGPoint) -> CIVector { CIVector(x: point.x * width, y: point.y * height) }
        guard let filter = CIFilter(name: "CIPerspectiveCorrection") else { return nil }
        filter.setValue(input, forKey: kCIInputImageKey)
        filter.setValue(corner(found.topLeft), forKey: "inputTopLeft")
        filter.setValue(corner(found.topRight), forKey: "inputTopRight")
        filter.setValue(corner(found.bottomLeft), forKey: "inputBottomLeft")
        filter.setValue(corner(found.bottomRight), forKey: "inputBottomRight")
        guard let output = filter.outputImage, output.extent.width > 100, output.extent.height > 100,
              let flat = CIContext().createCGImage(output, from: output.extent) else { return nil }
        return UIImage(cgImage: flat)
    }
}
