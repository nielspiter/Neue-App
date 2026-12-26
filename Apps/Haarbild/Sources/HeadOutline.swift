import SwiftUI
import UIKit

/// Kamera-Vorlage für den ersten Check: ein feiner weißer Kopfumriss je Aufnahme. Ab dem zweiten Check
/// steht dort die linke Hälfte des eigenen Fotos (`SeamTemplate`).
enum HeadOutline {
    static func image(_ zone: HairZone) -> UIImage {
        let size = CGSize(width: 393, height: 852)
        let format = UIGraphicsImageRendererFormat()
        format.opaque = false
        format.scale = 2
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            let cg = context.cgContext
            // Der Kern zeigt die Vorlagen von Haarbild voll deckend; der Umriss bringt seine Durchsicht selbst mit.
            cg.setStrokeColor(UIColor.white.withAlphaComponent(0.6).cgColor)
            cg.setLineWidth(3)
            cg.setLineCap(.round)
            cg.setLineJoin(.round)
            for path in paths(zone) {
                cg.addPath(path.cgPath)
                cg.strokePath()
            }
        }
    }

    /// Alle Linien einer Aufnahme in den Maßen der Vorlage, für die leeren Plätze (`ZoneOutline`).
    static func path(_ zone: HairZone) -> Path {
        var all = Path()
        for line in paths(zone) { all.addPath(Path(line.cgPath)) }
        return all
    }

    private static func paths(_ zone: HairZone) -> [UIBezierPath] {
        switch zone {
        case .hairline: return front
        case .top: return above
        case .crown: return behind
        }
    }

    /// Kopf von vorn: Schädel bis Kinn, Ohren und die Linie des Haaransatzes.
    private static var front: [UIBezierPath] {
        let head = UIBezierPath()
        head.move(to: CGPoint(x: 196, y: 190))
        head.addCurve(to: CGPoint(x: 304, y: 340), controlPoint1: CGPoint(x: 270, y: 190), controlPoint2: CGPoint(x: 304, y: 250))
        head.addCurve(to: CGPoint(x: 196, y: 560), controlPoint1: CGPoint(x: 304, y: 455), controlPoint2: CGPoint(x: 250, y: 560))
        head.addCurve(to: CGPoint(x: 89, y: 340), controlPoint1: CGPoint(x: 142, y: 560), controlPoint2: CGPoint(x: 89, y: 455))
        head.addCurve(to: CGPoint(x: 196, y: 190), controlPoint1: CGPoint(x: 89, y: 250), controlPoint2: CGPoint(x: 122, y: 190))
        let hairline = UIBezierPath()
        hairline.move(to: CGPoint(x: 106, y: 330))
        hairline.addCurve(to: CGPoint(x: 196, y: 262), controlPoint1: CGPoint(x: 112, y: 285), controlPoint2: CGPoint(x: 150, y: 262))
        hairline.addCurve(to: CGPoint(x: 287, y: 330), controlPoint1: CGPoint(x: 242, y: 262), controlPoint2: CGPoint(x: 281, y: 285))
        return [head, hairline, ear(x: 89, side: -1), ear(x: 304, side: 1)]
    }

    /// Kopf von oben: Oval, Nase vorn, Scheitel.
    private static var above: [UIBezierPath] {
        let head = UIBezierPath(ovalIn: CGRect(x: 86, y: 220, width: 221, height: 300))
        let nose = UIBezierPath()
        nose.move(to: CGPoint(x: 182, y: 519))
        nose.addQuadCurve(to: CGPoint(x: 211, y: 519), controlPoint: CGPoint(x: 196, y: 546))
        let part = UIBezierPath()
        part.move(to: CGPoint(x: 196, y: 330))
        part.addLine(to: CGPoint(x: 196, y: 480))
        return [head, nose, part]
    }

    /// Kopf von hinten oben: Hinterkopf, Ohren und der Kreis für den Wirbel.
    private static var behind: [UIBezierPath] {
        let head = UIBezierPath()
        head.move(to: CGPoint(x: 128, y: 540))
        head.addCurve(to: CGPoint(x: 196, y: 210), controlPoint1: CGPoint(x: 60, y: 420), controlPoint2: CGPoint(x: 90, y: 210))
        head.addCurve(to: CGPoint(x: 265, y: 540), controlPoint1: CGPoint(x: 303, y: 210), controlPoint2: CGPoint(x: 333, y: 420))
        let whorl = UIBezierPath(ovalIn: CGRect(x: 156, y: 300, width: 80, height: 80))
        return [head, whorl, ear(x: 89, side: -1), ear(x: 304, side: 1)]
    }

    private static func ear(x: CGFloat, side: CGFloat) -> UIBezierPath {
        let ear = UIBezierPath()
        ear.move(to: CGPoint(x: x, y: 350))
        ear.addCurve(to: CGPoint(x: x + side * -6, y: 420),
                     controlPoint1: CGPoint(x: x + side * 26, y: 338), controlPoint2: CGPoint(x: x + side * 20, y: 410))
        return ear
    }
}

/// Kamera-Vorlage ab dem zweiten Check: links das Foto vom letzten Mal, rechts durchsichtig, dazwischen die Naht.
/// Bringt man das Kamerabild daran, ist die Aufnahme vergleichbar.
enum SeamTemplate {
    static func image(from photo: UIImage, date: Date) -> UIImage {
        let size = CGSize(width: photo.size.width * photo.scale, height: photo.size.height * photo.scale)
        let format = UIGraphicsImageRendererFormat()
        format.opaque = false
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            photo.draw(in: CGRect(origin: .zero, size: size))
            let middle = size.width / 2
            context.cgContext.clear(CGRect(x: middle, y: 0, width: size.width - middle, height: size.height))
            // Maße wie auf einem 852 pt hohen Bildschirm, den die Vorlage der Höhe nach füllt.
            let point = size.height / 852
            UIColor(red: 0, green: 0.639, blue: 0.878, alpha: 1).setFill()
            context.fill(CGRect(x: middle - 1.5 * point, y: 0, width: 3 * point, height: size.height))
            label(date.dayMonth, point: point, y: 0.3 * size.height) { middle - 14 * point - $0 }
        }
    }

    private static func label(_ text: String, point: CGFloat, y: CGFloat, x: (CGFloat) -> CGFloat) {
        let words = NSAttributedString(string: text, attributes: [
            .font: UIFont.systemFont(ofSize: 17 * point, weight: .semibold), .foregroundColor: UIColor.white
        ])
        let box = words.size()
        let width = box.width + 20 * point, height = box.height + 10 * point
        let frame = CGRect(x: x(width), y: y, width: width, height: height)
        UIColor(white: 0.08, alpha: 0.72).setFill()
        UIBezierPath(roundedRect: frame, cornerRadius: height / 2).fill()
        words.draw(at: CGPoint(x: frame.minX + 10 * point, y: frame.minY + 5 * point))
    }
}
