import UIKit

/// Kamera-Vorlage für den ersten Check: ein feiner weißer Kopfumriss je Aufnahme. Ab dem zweiten Check liegt dort das eigene Foto.
enum HeadOutline {
    static func image(_ zone: HairZone) -> UIImage {
        let size = CGSize(width: 393, height: 852)
        let format = UIGraphicsImageRendererFormat()
        format.opaque = false
        format.scale = 2
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            let cg = context.cgContext
            // Der Kern zeigt Vorlagen mit 35 % Deckkraft; mit 3 pt bleibt die Linie auf hellem Grund sichtbar.
            cg.setStrokeColor(UIColor.white.cgColor)
            cg.setLineWidth(3)
            cg.setLineCap(.round)
            cg.setLineJoin(.round)
            for path in paths(zone) {
                cg.addPath(path.cgPath)
                cg.strokePath()
            }
        }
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
