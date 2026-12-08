import Foundation
import CoreGraphics
import UIKit

/// Paket DA-Z2-0013 (Lücke L10): Foto eines Teils zuschneiden. Reine Rechnung ohne Oberfläche, damit sie testbar ist.
/// Der Ausschnitt ist ein Rechteck in Bruchteilen des Bildes (0 bis 1, Ursprung oben links). Das Original bleibt immer
/// gespeichert (W-A9): Die zugeschnittene Fassung kommt nur dazu und lässt sich jederzeit zurücksetzen.
enum PhotoCrop {
    /// Feste Formate der Zuschnitt-Ansicht.
    enum Format: CaseIterable, Equatable {
        case free, square, fourThree

        /// Breite : Höhe in Bildpunkten; `nil` = frei.
        var ratio: CGFloat? {
            switch self {
            case .free: return nil
            case .square: return 1
            case .fourThree: return 4.0 / 3.0
            }
        }

        var titleKey: String {
            switch self {
            case .free: return "crop.format.free"
            case .square: return "crop.format.square"
            case .fourThree: return "crop.format.fourThree"
            }
        }
    }

    enum Corner: CaseIterable, Equatable {
        case topLeft, topRight, bottomLeft, bottomRight
    }

    /// Kleinste Seite des Ausschnitts als Bruchteil des Bildes (damit nichts Unsichtbares entsteht).
    static let minSide: CGFloat = 0.15
    static let full = CGRect(x: 0, y: 0, width: 1, height: 1)

    /// Rechteck in die Bildgrenzen zwingen: Seiten zwischen `minSide` und 1, Ursprung so, dass alles im Bild liegt.
    static func clamped(_ r: CGRect) -> CGRect {
        guard r.origin.x.isFinite, r.origin.y.isFinite, r.width.isFinite, r.height.isFinite else { return full }
        let w = min(max(r.width, minSide), 1)
        let h = min(max(r.height, minSide), 1)
        let x = min(max(r.origin.x, 0), 1 - w)
        let y = min(max(r.origin.y, 0), 1 - h)
        return CGRect(x: x, y: y, width: w, height: h)
    }

    /// Seitenverhältnis (Breite : Höhe) des Ausschnitts in Bildpunkten.
    static func pixelRatio(_ r: CGRect, imageSize: CGSize) -> CGFloat {
        guard r.height > 0, imageSize.height > 0 else { return 1 }
        return (r.width * imageSize.width) / (r.height * imageSize.height)
    }

    // MARK: WW-0109: Bedienung ohne Ziehen (VoiceOver)

    /// Schrittweite beim Verschieben (Anteil des Bildes).
    static let nudgeStep: CGFloat = 0.05
    /// Faktor je Schritt beim Vergrößern und Verkleinern.
    static let scaleStep: CGFloat = 1.1

    enum Direction: CaseIterable, Equatable {
        case up, down, left, right

        var titleKey: String {
            switch self {
            case .up: return "crop.move.up"
            case .down: return "crop.move.down"
            case .left: return "crop.move.left"
            case .right: return "crop.move.right"
            }
        }
    }

    /// Um einen Schritt verschieben; der Bildrand hält auf.
    static func nudged(_ r: CGRect, _ direction: Direction) -> CGRect {
        switch direction {
        case .up: return moved(r, by: CGSize(width: 0, height: -nudgeStep))
        case .down: return moved(r, by: CGSize(width: 0, height: nudgeStep))
        case .left: return moved(r, by: CGSize(width: -nudgeStep, height: 0))
        case .right: return moved(r, by: CGSize(width: nudgeStep, height: 0))
        }
    }

    /// Um einen Schritt größer oder kleiner, Mitte und Seitenverhältnis bleiben (das gewählte Format gilt weiter).
    static func scaled(_ r: CGRect, grow: Bool) -> CGRect {
        guard r.width > 0, r.height > 0 else { return full }
        let wanted = grow ? scaleStep : 1 / scaleStep
        let lower = max(minSide / r.width, minSide / r.height)
        let upper = min(1 / r.width, 1 / r.height)
        let factor = min(max(wanted, lower), upper)
        let w = r.width * factor, h = r.height * factor
        return clamped(CGRect(x: r.midX - w / 2, y: r.midY - h / 2, width: w, height: h))
    }

    /// Ausschnitt als Prozent von Breite und Höhe (Wert für VoiceOver).
    static func percentText(_ r: CGRect) -> String {
        T("crop.area.value", Int((r.width * 100).rounded()), Int((r.height * 100).rounded()))
    }

    /// Name der Ecke für VoiceOver.
    static func cornerKey(_ corner: Corner) -> String {
        switch corner {
        case .topLeft: return "crop.corner.topLeft"
        case .topRight: return "crop.corner.topRight"
        case .bottomLeft: return "crop.corner.bottomLeft"
        case .bottomRight: return "crop.corner.bottomRight"
        }
    }

    /// Ausschnitt verschieben; Größe bleibt, der Rand des Bildes hält ihn auf.
    static func moved(_ r: CGRect, by delta: CGSize) -> CGRect {
        clamped(CGRect(x: r.origin.x + delta.width, y: r.origin.y + delta.height, width: r.width, height: r.height))
    }

    /// Format wechseln: Mitte bleibt, der größte passende Ausschnitt bis zur bisherigen Breite. `.free` ändert nichts.
    static func fitted(_ r: CGRect, to format: Format, imageSize: CGSize) -> CGRect {
        let r = clamped(r)
        guard let ratio = format.ratio, imageSize.width > 0, imageSize.height > 0 else { return r }
        var pw = r.width * imageSize.width
        var ph = pw / ratio
        let scale = min(1, imageSize.width / pw, imageSize.height / ph)
        pw *= scale
        ph *= scale
        var w = pw / imageSize.width
        var h = ph / imageSize.height
        // Zu klein geraten (sehr schmales Bild): auf die kleinste Seite anheben, soweit das Bild es hergibt.
        let grow = max(1, minSide / max(w, 0.0001), minSide / max(h, 0.0001))
        let limit = min(1 / w, 1 / h)
        let factor = min(grow, limit)
        w *= factor
        h *= factor
        return clamped(CGRect(x: r.midX - w / 2, y: r.midY - h / 2, width: w, height: h))
    }

    /// Ecke ziehen: Die gegenüberliegende Ecke bleibt stehen, `point` ist die neue Lage der gezogenen Ecke (Bruchteile).
    static func resized(_ r: CGRect, corner: Corner, to point: CGPoint, format: Format, imageSize: CGSize) -> CGRect {
        let r = clamped(r)
        let anchor: CGPoint
        switch corner {
        case .topLeft: anchor = CGPoint(x: r.maxX, y: r.maxY)
        case .topRight: anchor = CGPoint(x: r.minX, y: r.maxY)
        case .bottomLeft: anchor = CGPoint(x: r.maxX, y: r.minY)
        case .bottomRight: anchor = CGPoint(x: r.minX, y: r.minY)
        }
        let p = CGPoint(x: min(max(point.x, 0), 1), y: min(max(point.y, 0), 1))
        let right = p.x >= anchor.x
        let down = p.y >= anchor.y
        var w = abs(p.x - anchor.x)
        var h = abs(p.y - anchor.y)
        let availW = right ? 1 - anchor.x : anchor.x
        let availH = down ? 1 - anchor.y : anchor.y
        if let ratio = format.ratio, imageSize.width > 0, imageSize.height > 0 {
            var pw = max(w * imageSize.width, h * imageSize.height * ratio)
            var ph = pw / ratio
            let scale = min(1, availW * imageSize.width / max(pw, 0.0001), availH * imageSize.height / max(ph, 0.0001))
            pw *= scale
            ph *= scale
            w = pw / imageSize.width
            h = ph / imageSize.height
            // Kleinste Seite, ohne das Verhältnis zu brechen (soweit der Platz bis zum Rand reicht).
            let grow = max(1, minSide / max(w, 0.0001), minSide / max(h, 0.0001))
            let limit = min(availW / max(w, 0.0001), availH / max(h, 0.0001))
            let factor = max(1, min(grow, limit))
            w *= factor
            h *= factor
        } else {
            w = min(max(w, minSide), availW)
            h = min(max(h, minSide), availH)
        }
        return clamped(CGRect(x: right ? anchor.x : anchor.x - w, y: down ? anchor.y : anchor.y - h, width: w, height: h))
    }

    /// Ist (fast) das ganze Bild gewählt? Dann gibt es nichts zuzuschneiden.
    static func isFull(_ r: CGRect) -> Bool {
        let r = clamped(r)
        return r.width > 0.995 && r.height > 0.995
    }

    /// Ausschnitt in ganzen Bildpunkten, nie größer als das Bild und mindestens 1 × 1.
    static func pixelRect(_ r: CGRect, imageSize: CGSize) -> CGRect {
        let r = clamped(r)
        let x = (r.origin.x * imageSize.width).rounded(.down)
        let y = (r.origin.y * imageSize.height).rounded(.down)
        let maxX = min((r.maxX * imageSize.width).rounded(.up), imageSize.width)
        let maxY = min((r.maxY * imageSize.height).rounded(.up), imageSize.height)
        return CGRect(x: x, y: y, width: max(1, maxX - x), height: max(1, maxY - y))
    }

    /// Bild zuschneiden (Drehung wird dabei eingerechnet). Das Ausgangsbild bleibt unverändert; `nil`, wenn es nicht geht.
    static func cropped(_ image: UIImage, to r: CGRect) -> UIImage? {
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = image.scale
        format.opaque = false
        let upright = UIGraphicsImageRenderer(size: image.size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: image.size))
        }
        guard let cg = upright.cgImage else { return nil }
        let pixelSize = CGSize(width: cg.width, height: cg.height)
        guard let part = cg.cropping(to: pixelRect(r, imageSize: pixelSize)) else { return nil }
        return UIImage(cgImage: part, scale: image.scale, orientation: .up)
    }
}
