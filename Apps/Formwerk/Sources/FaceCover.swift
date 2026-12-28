import CoreGraphics
import UIKit
import Vision
import PhotoCore

/// Verdeckt den Kopf auf dem iPhone, bevor ein Foto zur Auswertung geht. Die gespeicherten und gezeigten Fotos bleiben, wie sie sind.
enum FaceCover {
    /// Kopie der Fotos mit schwarzer Fläche über dem Kopf. `nil`, wenn sich auf einem Foto kein Kopf finden ließ: Dann wird nichts gesendet.
    static func cover(_ images: [UIImage]) async -> [UIImage]? {
        var result: [UIImage] = []
        for image in images {
            let found = await faces(in: image)
            let line = await OutlineVision.outline(from: image)
            let covered = areas(faces: found, outline: line)
            guard !covered.isEmpty else { return nil }
            result.append(Redaction.apply(covered, to: image))
        }
        return result
    }

    /// Flächen in Anteilen des Bildes, Ursprung oben links: jedes erkannte Gesicht mit Rand, dazu der Kopf der Körperlinie.
    /// Von der Seite und von hinten erkennt Vision oft kein Gesicht; dann deckt allein die Linie den Kopf ab.
    static func areas(faces: [CGRect], outline: BodyOutline?) -> [CGRect] {
        var wanted = faces.map { $0.insetBy(dx: -$0.width * 0.35, dy: -$0.height * 0.45) }
        if let outline, let top = head(of: outline) { wanted.append(top) }
        let picture = CGRect(x: 0, y: 0, width: 1, height: 1)
        return wanted.map { $0.intersection(picture) }.filter { !$0.isNull && $0.width > 0 && $0.height > 0 }
    }

    /// Vom Scheitel bis unter das Kinn: das obere Achtel des Körpers, so breit, wie die Linie dort ist, plus Rand.
    static func head(of outline: BodyOutline) -> CGRect? {
        let height = outline.bodyHeight
        guard height > 0.05, outline.aspect > 0 else { return nil }
        let bottom = outline.top + height * share
        let points = outline.points.filter { Double($0.y) <= bottom }
        guard let left = points.map(\.x).min(), let right = points.map(\.x).max(), right > left else { return nil }
        // Die Punkte zählen in Bildhöhen, die Fläche in Anteilen von Breite und Höhe.
        let aspect = CGFloat(outline.aspect), margin = CGFloat(height * 0.02)
        let top = CGFloat(outline.top) - margin
        return CGRect(x: (left - margin) / aspect, y: top, width: (right - left + 2 * margin) / aspect, height: CGFloat(bottom) - top)
    }

    /// Kinn bei etwa 13 % der Körperhöhe; der Hals bleibt fast ganz sichtbar.
    static let share = 0.135

    private static func faces(in image: UIImage) async -> [CGRect] {
        let prepared = ImagePrep.resized(image, maxSide: 1536)
        return await Task.detached(priority: .userInitiated) { () -> [CGRect] in
            guard let source = prepared.cgImage else { return [] }
            let request = VNDetectFaceRectanglesRequest()
            guard (try? VNImageRequestHandler(cgImage: source, orientation: .up, options: [:]).perform([request])) != nil else { return [] }
            // Vision zählt von unten links, hier oben links.
            return (request.results ?? []).map { face in
                let box = face.boundingBox
                return CGRect(x: box.minX, y: 1 - box.maxY, width: box.width, height: box.height)
            }
        }.value
    }
}
