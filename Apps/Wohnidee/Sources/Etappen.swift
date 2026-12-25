import CoreGraphics
import Foundation

/// Stelle eines Schritts im Raumfoto, in Prozent der Breite und Höhe (0 bis 100). Die KI schätzt sie, der Nutzer kann sie verschieben.
/// Außerhalb von 0 bis 100 heißt: im Foto nicht zu sehen.
struct PhotoSpot: Codable, Equatable, Hashable, Sendable {
    var x: Int
    var y: Int
    var isVisible: Bool { (0...100).contains(x) && (0...100).contains(y) }
}

/// Rechnet zwischen der Stelle im Foto und dem Punkt auf dem Bildschirm um (Foto füllt den Rahmen, Überstand ist abgeschnitten).
enum SpotMap {
    private static func fill(_ image: CGSize, _ frame: CGSize) -> CGRect {
        let scale = max(frame.width / max(image.width, 1), frame.height / max(image.height, 1))
        let size = CGSize(width: image.width * scale, height: image.height * scale)
        return CGRect(x: (frame.width - size.width) / 2, y: (frame.height - size.height) / 2, width: size.width, height: size.height)
    }

    static func position(_ spot: PhotoSpot, image: CGSize, frame: CGSize) -> CGPoint {
        let area = fill(image, frame)
        return CGPoint(x: area.minX + area.width * CGFloat(spot.x) / 100, y: area.minY + area.height * CGFloat(spot.y) / 100)
    }

    static func spot(at point: CGPoint, image: CGSize, frame: CGSize) -> PhotoSpot {
        let area = fill(image, frame)
        func percent(_ value: CGFloat, _ length: CGFloat) -> Int { min(max(Int((value / max(length, 1) * 100).rounded()), 0), 100) }
        return PhotoSpot(x: percent(point.x - area.minX, area.width), y: percent(point.y - area.minY, area.height))
    }

    /// Quadratischer Ausschnitt um die Stelle, ganz im Bild. `share`: Seitenlänge als Anteil der kurzen Bildseite.
    static func crop(around spot: PhotoSpot, image: CGSize, share: CGFloat = 0.5) -> CGRect {
        let side = min(image.width, image.height) * min(max(share, 0.05), 1)
        let x = image.width * CGFloat(spot.x) / 100 - side / 2
        let y = image.height * CGFloat(spot.y) / 100 - side / 2
        return CGRect(x: min(max(x, 0), image.width - side), y: min(max(y, 0), image.height - side), width: side, height: side)
    }

    /// Schiebt Marken auseinander, die zu dicht liegen, und hält alle mit Abstand zum Rand im Rahmen.
    static func spread(_ points: [CGPoint], distance: CGFloat, frame: CGSize, inset: CGFloat) -> [CGPoint] {
        func inside(_ point: CGPoint) -> CGPoint {
            CGPoint(x: min(max(point.x, inset), max(frame.width - inset, inset)), y: min(max(point.y, inset), max(frame.height - inset, inset)))
        }
        var result = points.map(inside)
        guard result.count > 1 else { return result }
        for _ in 0..<24 {
            var moved = false
            for first in 0..<(result.count - 1) {
                for second in (first + 1)..<result.count {
                    var dx = result[second].x - result[first].x
                    var dy = result[second].y - result[first].y
                    var gap = (dx * dx + dy * dy).squareRoot()
                    guard gap < distance - 0.5 else { continue }
                    if gap < 0.5 {
                        // Genau aufeinander: nebeneinander legen.
                        dx = 1
                        dy = 0
                        gap = 1
                    }
                    let push = (distance - gap) / 2 + 0.5
                    result[first] = inside(CGPoint(x: result[first].x - dx / gap * push, y: result[first].y - dy / gap * push))
                    result[second] = inside(CGPoint(x: result[second].x + dx / gap * push, y: result[second].y + dy / gap * push))
                    moved = true
                }
            }
            if !moved { break }
        }
        return result
    }
}

/// Breiten der Felder im Etappenband: je teurer ein Schritt, desto breiter; das letzte Feld ist das Nachher-Foto.
enum BandLayout {
    static func widths(_ changes: [InteriorProposal.Change], total: CGFloat, gap: CGFloat = 3, minimum: CGFloat = 26) -> [CGFloat] {
        let count = changes.count + 1
        let free = max(total - gap * CGFloat(count - 1), 0)
        let least = min(minimum, free / CGFloat(count))
        let rest = free - least * CGFloat(count)
        let costs = changes.map { CGFloat($0.low + $0.high) / 2 }
        let sum = costs.reduce(0, +)
        guard sum > 0 else { return Array(repeating: free / CGFloat(count), count: count) }
        return costs.map { least + rest * $0 / sum } + [least]
    }
}
