import Foundation
import CoreGraphics

/// Rechnet Orte in Bildschirmpunkte um (für Abstände und Namen, nicht zum Zeichnen). Ursprung beliebig, y zeigt nach unten.
struct MapProjection {
    var origin: Coord
    var metersPerPoint: Double
    /// Himmelsrichtung, die auf dem Bildschirm oben liegt.
    var heading: Double = 0

    func point(_ c: Coord) -> CGPoint {
        let east = (c.lon - origin.lon) * 111_320 * cos(origin.lat * .pi / 180) / metersPerPoint
        let north = (c.lat - origin.lat) * 111_320 / metersPerPoint
        let h = heading * .pi / 180
        return CGPoint(x: east * cos(h) - north * sin(h), y: -(east * sin(h) + north * cos(h)))
    }
}

/// Ordnet Zeichen und Namen auf der Karte, damit keines ein anderes verdeckt.
enum MapLayout {
    enum Spot: CaseIterable { case below, above, right, left }

    struct Pin: Equatable {
        var id: UUID
        var center: CGPoint
        var radius: CGFloat
        /// Breite des Namens in Punkten.
        var nameWidth: CGFloat
    }

    static let nameHeight: CGFloat = 18
    static let nameGap: CGFloat = 3

    static func nameRect(_ pin: Pin, _ spot: Spot) -> CGRect {
        let w = pin.nameWidth, h = nameHeight, d = pin.radius + nameGap
        switch spot {
        case .below: return CGRect(x: pin.center.x - w / 2, y: pin.center.y + d, width: w, height: h)
        case .above: return CGRect(x: pin.center.x - w / 2, y: pin.center.y - d - h, width: w, height: h)
        case .right: return CGRect(x: pin.center.x + d, y: pin.center.y - h / 2, width: w, height: h)
        case .left: return CGRect(x: pin.center.x - d - w, y: pin.center.y - h / 2, width: w, height: h)
        }
    }

    /// Zeichen in Reihenfolge ihrer Wichtigkeit: Ein weniger wichtiges, das ein anderes verdecken würde, erscheint erst beim Heranzoomen.
    static func visible(_ pins: [Pin]) -> [Pin] {
        var kept: [Pin] = []
        for p in pins where !kept.contains(where: { hypot($0.center.x - p.center.x, $0.center.y - p.center.y) < $0.radius + p.radius }) {
            kept.append(p)
        }
        return kept
    }

    /// Platz je Name: unter, über, rechts oder links vom Zeichen, ohne Zeichen, anderen Namen oder die Reviergrenze zu schneiden.
    /// Ist nirgends Platz, fehlt der Name.
    static func names(_ pins: [Pin], borders: [[CGPoint]]) -> [UUID: Spot] {
        var taken: [CGRect] = []
        var result: [UUID: Spot] = [:]
        for p in pins {
            let free = Spot.allCases.first { spot in
                let r = nameRect(p, spot)
                return !taken.contains { $0.intersects(r) }
                    && !pins.contains { $0.id != p.id && circle($0.center, $0.radius, hits: r) }
                    && !borders.contains { crosses($0, r) }
            }
            if let free {
                result[p.id] = free
                taken.append(nameRect(p, free))
            }
        }
        return result
    }

    struct Dots: Equatable {
        /// Punkt-Nummer → wie viele Einträge er vertritt.
        var shown: [Int: Int] = [:]
        /// Sitz → Einträge, die unter seinem Zeichen liegen (Zahl am Zeichen).
        var onPin: [UUID: Int] = [:]
    }

    /// Abschüsse und Sichtungen: liegen sie an einem Zeichen, zählen sie dort; liegen sie aufeinander, vertritt sie ein Punkt.
    static func dots(_ points: [CGPoint], radius: CGFloat, pins: [Pin]) -> Dots {
        var out = Dots()
        for (i, p) in points.enumerated() {
            if let pin = pins.first(where: { hypot($0.center.x - p.x, $0.center.y - p.y) < $0.radius + radius }) {
                out.onPin[pin.id, default: 0] += 1
            } else if let j = out.shown.keys.sorted().first(where: { hypot(points[$0].x - p.x, points[$0].y - p.y) < 2 * radius }) {
                out.shown[j, default: 0] += 1
            } else {
                out.shown[i] = 1
            }
        }
        return out
    }

    private static func circle(_ c: CGPoint, _ r: CGFloat, hits rect: CGRect) -> Bool {
        let dx = c.x - min(max(c.x, rect.minX), rect.maxX), dy = c.y - min(max(c.y, rect.minY), rect.maxY)
        return hypot(dx, dy) < r
    }

    /// Schneidet der geschlossene Linienzug das Rechteck?
    static func crosses(_ line: [CGPoint], _ rect: CGRect) -> Bool {
        guard line.count >= 2 else { return false }
        return line.indices.contains { segment(line[$0], line[($0 + 1) % line.count], hits: rect) }
    }

    /// Strecke gegen Rechteck (Liang-Barsky).
    private static func segment(_ a: CGPoint, _ b: CGPoint, hits r: CGRect) -> Bool {
        let dx = b.x - a.x, dy = b.y - a.y
        var t0: CGFloat = 0, t1: CGFloat = 1
        for (p, q) in [(-dx, a.x - r.minX), (dx, r.maxX - a.x), (-dy, a.y - r.minY), (dy, r.maxY - a.y)] {
            if p == 0 {
                if q < 0 { return false }
            } else if p < 0 {
                t0 = max(t0, q / p)
            } else {
                t1 = min(t1, q / p)
            }
            if t0 > t1 { return false }
        }
        return true
    }
}
