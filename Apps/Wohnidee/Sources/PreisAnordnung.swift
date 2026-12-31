import CoreGraphics
import Foundation

/// Stellt die Schilder der Schritte so ins Foto, dass keins ein anderes, eine Stelle, einen Strich, die Uhr oder den Namen des Raums
/// verdeckt. Reine Rechnung, ohne Oberfläche.
enum PreisAnordnung {
    /// Ein Schritt, dessen Stelle im Ausschnitt liegt.
    struct Wunsch: Equatable {
        let index: Int
        let point: CGPoint
        /// Mögliche Größen, die liebste zuerst; die letzte ist die bloße Nummer.
        let sizes: [CGSize]
        /// Wo Möbel stehen: Das Schild weicht ihnen aus, wenn irgendwo Platz ist.
        var avoid: [CGRect] = []
    }

    struct Platz: Equatable {
        let index: Int
        let point: CGPoint
        let rect: CGRect
        /// Welche der Größen gewählt ist.
        let variant: Int

        /// Ende des Strichs: ein Stück unter dem Schild.
        var end: CGPoint { PreisAnordnung.nearest(rect.insetBy(dx: min(12, rect.width / 2), dy: min(12, rect.height / 2)), to: point) }
    }

    static let edge: CGFloat = 8
    /// Abstand der Schilder voneinander.
    static let spacing: CGFloat = 8

    /// Plätze in der Reihenfolge der Wünsche (der wichtigste zuerst). `nil`, wenn ein Schritt nicht einmal als Nummer frei steht.
    static func places(_ wishes: [Wunsch], frame: CGSize, blocked: [CGRect]) -> [Platz]? {
        var result: [Platz] = []
        for wish in wishes {
            let others: [CGPoint] = wishes.filter { $0.index != wish.index }.map(\.point)
            var found: Platz?
            var least: CGFloat = .infinity
            for variant in wish.sizes.indices {
                guard let place = best(wish, variant: variant, others: others, placed: result, frame: frame, blocked: blocked) else { continue }
                let share: CGFloat = covered(place.rect, wish.avoid)
                if share < least - 0.01 {
                    least = share
                    found = place
                }
                // Ein großes Schild nur, wo es frei steht; das kleinste mit Preis darf ein Möbel streifen, bevor nur die Nummer bleibt.
                if share <= (variant >= wish.sizes.count - 2 ? 0.3 : 0.04) {
                    found = place
                    break
                }
            }
            guard let found else { return nil }
            result.append(found)
        }
        return result
    }

    private static func best(_ wish: Wunsch, variant: Int, others: [CGPoint], placed: [Platz], frame: CGSize, blocked: [CGRect]) -> Platz? {
        var best: Platz?
        var least: CGFloat = .infinity
        for rect in candidates(wish.point, size: wish.sizes[variant]) {
            let place = Platz(index: wish.index, point: wish.point, rect: rect, variant: variant)
            guard isFree(place, others: others, placed: placed, frame: frame, blocked: blocked) else { continue }
            let price: CGFloat = cost(place, placed: placed, frame: frame) + covered(rect, wish.avoid) * 400
            if price < least {
                least = price
                best = place
            }
        }
        return best
    }

    /// Unter und über der Stelle sowie links und rechts daneben, erst nah, dann weiter weg.
    static func candidates(_ point: CGPoint, size: CGSize) -> [CGRect] {
        var rects: [CGRect] = []
        for gap in [CGFloat(20), 34, 42, 50, 64] {
            for shift in [CGFloat(0.4), -0.4, 0, 0.6, -0.6] {
                let x: CGFloat = point.x + shift * size.width - size.width / 2
                rects.append(CGRect(x: x, y: point.y + gap, width: size.width, height: size.height))
                rects.append(CGRect(x: x, y: point.y - gap - size.height, width: size.width, height: size.height))
            }
            for shift in [CGFloat(0), 0.5, -0.5, 0.8, -0.8] {
                let y: CGFloat = point.y + shift * size.height - size.height / 2
                rects.append(CGRect(x: point.x + gap, y: y, width: size.width, height: size.height))
                rects.append(CGRect(x: point.x - gap - size.width, y: y, width: size.width, height: size.height))
            }
        }
        return rects
    }

    /// Größter Anteil des Schilds, der auf einem Möbel liegt.
    static func covered(_ rect: CGRect, _ avoid: [CGRect]) -> CGFloat {
        let shares: [CGFloat] = avoid.map { (area: CGRect) -> CGFloat in
            let part: CGRect = rect.intersection(area)
            guard !part.isNull else { return 0 }
            return part.width * part.height / max(rect.width * rect.height, 1)
        }
        return shares.max() ?? 0
    }

    /// Auf einem eigenen Foto kennt die App nur die Stelle, nicht das Möbel. Meist steht es um die Stelle herum und reicht nach unten, und
    /// Möbel füllen den Streifen unter der Bildmitte. `area`: Lage des ganzen Fotos im Rahmen.
    static func likelyFurniture(_ area: CGRect, around point: CGPoint?) -> [CGRect] {
        let band = CGRect(x: area.minX, y: area.minY + area.height * 0.5, width: area.width, height: area.height * 0.27)
        guard let point else { return [band] }
        let own = CGRect(x: point.x - area.width * 0.12, y: point.y - area.height * 0.08, width: area.width * 0.24, height: area.height * 0.22)
        return [band, own]
    }

    static func isFree(_ place: Platz, others: [CGPoint], placed: [Platz], frame: CGSize, blocked: [CGRect]) -> Bool {
        let field = CGRect(origin: .zero, size: frame).insetBy(dx: edge, dy: edge)
        guard field.contains(place.rect) else { return false }
        if blocked.contains(where: { $0.intersects(place.rect) }) { return false }
        let wide: CGRect = place.rect.insetBy(dx: -spacing, dy: -spacing)
        if others.contains(where: { wide.contains($0) }) { return false }
        for other in placed {
            if other.rect.intersects(wide) { return false }
            if hits(other.rect, from: place.point, to: place.end) { return false }
            if hits(place.rect, from: other.point, to: other.end) { return false }
        }
        return true
    }

    /// Kurze Striche zuerst; Schilder sollen sich verteilen und eher zur Mitte des Fotos stehen als am Rand.
    private static func cost(_ place: Platz, placed: [Platz], frame: CGSize) -> CGFloat {
        let end: CGPoint = nearest(place.rect, to: place.point)
        var sum: CGFloat = distance(end, place.point)
        for other in placed {
            let gap: CGFloat = self.gap(place.rect, other.rect)
            sum += max(0, 50 - gap) * 0.8
        }
        let aside: CGFloat = abs(place.rect.midX - frame.width / 2) / max(frame.width, 1)
        return sum + aside * 24
    }

    /// Ausschnitt, in dem möglichst alle Stellen zu sehen sind. Passen sie nicht zusammen hinein, zählt der gewählte Schritt.
    static func anchor(spots: [PhotoSpot], selected: PhotoSpot?, image: CGSize, frame: CGSize, inset: CGFloat = 14) -> CGPoint {
        let shown: [PhotoSpot] = spots.filter(\.isVisible)
        let single: CGPoint = SpotMap.anchor(showing: selected, image: image, frame: frame, inset: 44)
        let area: CGRect = SpotMap.fill(image, frame, SpotMap.center)
        let x: CGFloat? = share(shown.map(\.x), length: area.width, room: frame.width, inset: inset)
        let y: CGFloat? = share(shown.map(\.y), length: area.height, room: frame.height, inset: inset)
        return CGPoint(x: x ?? single.x, y: y ?? single.y)
    }

    private static func share(_ percents: [Int], length: CGFloat, room: CGFloat, inset: CGFloat) -> CGFloat? {
        let over: CGFloat = length - room
        guard over > 0.5 else { return 0.5 }
        guard let low = percents.min(), let high = percents.max() else { return nil }
        let first: CGFloat = length * CGFloat(low) / 100
        let last: CGFloat = length * CGFloat(high) / 100
        guard last - first + inset * 2 <= room else { return nil }
        let wanted: CGFloat = (first + last) / 2 - room / 2
        return min(max(wanted / over, 0), 1)
    }

    // MARK: Geometrie

    static func nearest(_ rect: CGRect, to point: CGPoint) -> CGPoint {
        CGPoint(x: min(max(point.x, rect.minX), rect.maxX), y: min(max(point.y, rect.minY), rect.maxY))
    }

    private static func distance(_ first: CGPoint, _ second: CGPoint) -> CGFloat { hypot(first.x - second.x, first.y - second.y) }

    private static func gap(_ first: CGRect, _ second: CGRect) -> CGFloat {
        let dx: CGFloat = max(0, first.minX - second.maxX, second.minX - first.maxX)
        let dy: CGFloat = max(0, first.minY - second.maxY, second.minY - first.maxY)
        return hypot(dx, dy)
    }

    /// Läuft der Strich durch das Schild? In kleinen Schritten geprüft, das genügt für diese kurzen Strecken.
    static func hits(_ rect: CGRect, from: CGPoint, to: CGPoint) -> Bool {
        let wide: CGRect = rect.insetBy(dx: -3, dy: -3)
        let steps: Int = max(2, Int(distance(from, to) / 4))
        return (0...steps).contains { step in
            let part: CGFloat = CGFloat(step) / CGFloat(steps)
            return wide.contains(CGPoint(x: from.x + (to.x - from.x) * part, y: from.y + (to.y - from.y) * part))
        }
    }
}
