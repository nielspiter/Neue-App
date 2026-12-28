import ImageIO
import UIKit

/// Bereitet Fotos vor: verkleinert, entfernt Standort- und Kameradaten (durch Neuzeichnen).
public enum ImagePrep {
    /// Für die Analyse: lange Seite max. 1280 px.
    public static func uploadJPEG(_ image: UIImage) -> Data? {
        uploadJPEG(image, fine: false)
    }

    /// `fine`: für Fotos mit kleiner Schrift (Briefe, Schularbeiten, Etiketten): lange Seite max. 2048 px,
    /// damit die KI jedes Wort lesen kann. Braucht etwas länger zum Hochladen.
    public static func uploadJPEG(_ image: UIImage, fine: Bool) -> Data? {
        fine
            ? resized(image, maxSide: 2048).jpegData(compressionQuality: 0.8)
            : resized(image, maxSide: 1280).jpegData(compressionQuality: 0.72)
    }

    /// Für den Verlauf auf dem Gerät: kleine Vorschau.
    public static func thumbnailJPEG(_ image: UIImage) -> Data? {
        resized(image, maxSide: 640).jpegData(compressionQuality: 0.7)
    }

    /// Lädt ein Bild aus Rohdaten speicherschonend (z. B. 48-Megapixel-Fotos aus der Mediathek),
    /// richtig gedreht und auf `maxSide` verkleinert.
    public static func downsampled(data: Data, maxSide: CGFloat = 2048) -> UIImage? {
        let sourceOptions = [kCGImageSourceShouldCache: false] as CFDictionary
        guard let source = CGImageSourceCreateWithData(data as CFData, sourceOptions) else { return nil }
        let options = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: maxSide
        ] as CFDictionary
        guard let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, options) else { return nil }
        return UIImage(cgImage: cgImage)
    }

    /// Aufnahmezeit, wie sie im Foto steht, mit der Zeitzone des Fotos, wenn es eine nennt. `nil` = keine Angabe
    /// oder eine in der Zukunft. Nur die Aufnahmezeit selbst zählt, nicht der Zeitpunkt einer Bearbeitung oder des Speicherns.
    /// Auch für Apps, die ein Foto selbst aus der Mediathek laden. Bleibt auf dem iPhone, nie an den KI-Dienst senden.
    public static func captureDate(data: Data, fallback: TimeZone = .current, now: Date = Date()) -> Date? {
        guard let source = CGImageSourceCreateWithData(data as CFData, [kCGImageSourceShouldCache: false] as CFDictionary),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let exif = properties[kCGImagePropertyExifDictionary] as? [CFString: Any] else { return nil }
        return CaptureDate.parse(
            original: exif[kCGImagePropertyExifDateTimeOriginal] as? String,
            offset: exif[kCGImagePropertyExifOffsetTimeOriginal] as? String, fallback: fallback, now: now
        )
    }

    /// Einfarbiges Platzhalter-Bild (für Vorschau und automatische Bildschirmfotos).
    public static func placeholder(color: UIColor, size: CGSize = CGSize(width: 900, height: 1200)) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            color.setFill()
            context.fill(CGRect(origin: .zero, size: size))
            UIColor.white.withAlphaComponent(0.25).setFill()
            context.cgContext.fillEllipse(in: CGRect(x: size.width * 0.2, y: size.height * 0.25, width: size.width * 0.6, height: size.width * 0.6))
        }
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
