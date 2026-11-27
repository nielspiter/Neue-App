import UIKit

/// Bereitet Fotos vor: verkleinert, entfernt Standort- und Kameradaten (durch Neuzeichnen).
public enum ImagePrep {
    /// Für die Analyse: lange Seite max. 1280 px.
    public static func uploadJPEG(_ image: UIImage) -> Data? {
        resized(image, maxSide: 1280).jpegData(compressionQuality: 0.72)
    }

    /// Für den Verlauf auf dem Gerät: kleine Vorschau.
    public static func thumbnailJPEG(_ image: UIImage) -> Data? {
        resized(image, maxSide: 640).jpegData(compressionQuality: 0.7)
    }

    public static func resized(_ image: UIImage, maxSide: CGFloat) -> UIImage {
        let size = image.size
        let longest = max(size.width, size.height)
        let scale = longest > maxSide ? maxSide / longest : 1
        let target = CGSize(width: (size.width * scale).rounded(), height: (size.height * scale).rounded())
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: target, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: target))
        }
    }
}
