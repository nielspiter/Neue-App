import CoreGraphics
import Foundation
import PhotoCore

/// Schilder am Gegenstand: wo sie auf dem Foto stehen. Reine Rechnung, ohne Bild und ohne Schrift.
/// Die Regel: Ein Schild liegt ganz im Foto, überdeckt kein anderes, steht an seiner Sache und verdeckt nicht die Stelle einer anderen.
/// Was so keinen Platz findet, fehlt im Ergebnis und kommt als Zeile unter das Foto.
enum SignMath {
    /// Abstand zum Rand des Fotos und zwischen zwei Schildern.
    static let inset: CGFloat = 8
    static let gap: CGFloat = 6
    /// So weit darf der Rand des Schilds höchstens von der Stelle der Sache weg sein.
    static let reach: CGFloat = 26
    /// Höchstens dieser Teil des Fotos liegt unter Schildern, sonst erkennt man den Raum nicht mehr.
    static let mostCovered: CGFloat = 0.42

    struct Sign: Equatable {
        let id: Int
        /// Stelle der Sache auf der Fläche.
        let point: CGPoint
        let size: CGSize
    }

    private struct Shift {
        let dx: CGFloat
        let dy: CGFloat
        let length: CGFloat
    }

    /// Mögliche Verschiebungen, die kleinste zuerst.
    private static let shifts: [Shift] = {
        var out: [Shift] = []
        for row in -12...12 {
            for column in -10...10 {
                let dx: CGFloat = CGFloat(column) * 12
                let dy: CGFloat = CGFloat(row) * 6
                out.append(Shift(dx: dx, dy: dy, length: (dx * dx + dy * dy).squareRoot()))
            }
        }
        // Gleich weit: immer dieselbe Reihenfolge, damit die Schilder nicht springen.
        return out.sorted { a, b in
            if a.length != b.length { return a.length < b.length }
            if a.dy != b.dy { return a.dy < b.dy }
            return a.dx < b.dx
        }
    }()

    /// Mehrere Reihenfolgen, es gilt die mit den meisten Schildern und dann die, bei der sie am nächsten an ihren Sachen stehen.
    static func place(_ signs: [Sign], in area: CGSize) -> [Int: CGRect] {
        let byEdge: [Sign] = signs.sorted { a, b in
            min(a.point.x, area.width - a.point.x) < min(b.point.x, area.width - b.point.x)
        }
        let byHeight: [Sign] = signs.sorted { $0.point.y < $1.point.y }
        let byWidth: [Sign] = signs.sorted { $0.size.width > $1.size.width }
        var best: [Int: CGRect] = [:]
        var bestWay: CGFloat = 0
        for order in [signs, byEdge, byHeight, byWidth] {
            let (placed, way) = attempt(order, in: area)
            if placed.count > best.count || (placed.count == best.count && way < bestWay) {
                best = placed
                bestWay = way
            }
        }
        return best
    }

    private static func attempt(_ signs: [Sign], in area: CGSize) -> (placed: [Int: CGRect], way: CGFloat) {
        var placed: [Int: CGRect] = [:]
        var way: CGFloat = 0
        var free: CGFloat = area.width * area.height * mostCovered
        for sign in signs {
            let covered: CGFloat = sign.size.width * sign.size.height
            guard covered <= free, let rect = spot(for: sign, among: signs, taken: Array(placed.values), in: area) else { continue }
            placed[sign.id] = rect
            free -= covered
            let dx: CGFloat = rect.midX - sign.point.x
            let dy: CGFloat = rect.midY - sign.point.y
            way += (dx * dx + dy * dy).squareRoot()
        }
        return (placed, way)
    }

    private static func spot(for sign: Sign, among all: [Sign], taken: [CGRect], in area: CGSize) -> CGRect? {
        let mostX: CGFloat = area.width - inset - sign.size.width
        let mostY: CGFloat = area.height - inset - sign.size.height
        guard mostX >= inset, mostY >= inset, sign.size.width > 0, sign.size.height > 0 else { return nil }
        let others: [CGPoint] = all.filter { $0.id != sign.id }.map(\.point)
        /// Zweite Wahl: Es liegt auf der Stelle einer anderen Sache, aber auch auf der eigenen (zwei Sachen dicht beieinander).
        var second: CGRect?
        for shift in shifts {
            let x: CGFloat = min(max(sign.point.x + shift.dx - sign.size.width / 2, inset), mostX)
            let y: CGFloat = min(max(sign.point.y + shift.dy - sign.size.height / 2, inset), mostY)
            let rect = CGRect(x: x, y: y, width: sign.size.width, height: sign.size.height)
            guard distance(sign.point, rect) <= reach else { continue }
            let wide: CGRect = rect.insetBy(dx: -gap, dy: -gap)
            if taken.contains(where: { $0.intersects(wide) }) { continue }
            if !others.contains(where: { rect.contains($0) }) { return rect }
            if second == nil, rect.contains(sign.point) { second = rect }
        }
        return second
    }

    /// Abstand eines Punkts zum Rechteck, 0 = darin.
    static func distance(_ point: CGPoint, _ rect: CGRect) -> CGFloat {
        let dx: CGFloat = max(rect.minX - point.x, 0, point.x - rect.maxX)
        let dy: CGFloat = max(rect.minY - point.y, 0, point.y - rect.maxY)
        return (dx * dx + dy * dy).squareRoot()
    }

    // MARK: Ausschnitt des Fotos

    /// Ein Foto und die Stellen darauf, beide von 0 bis 1.
    struct Shape: Equatable {
        let image: CGSize
        let spots: [CGPoint]

        var isEmpty: Bool { image.width <= 0 || image.height <= 0 }
        var xs: [CGFloat] { spots.map(\.x) }
        var ys: [CGFloat] { spots.map(\.y) }
    }

    /// Höhe der Fotofläche über die ganze Breite: füllt den Platz, schneidet aber keine Sache weg.
    static func height(_ shapes: [Shape], width: CGFloat, room: CGFloat) -> CGFloat {
        let heights: [CGFloat] = shapes.filter { !$0.isEmpty }.map { height($0, width: width, room: room) }
        guard let lowest = heights.min(), let highest = heights.max() else { return max(room, width * 0.6) }
        // Hoch und quer gemischt: lieber flacher; was dann nicht zu sehen ist, steht als Zeile darunter.
        let allUpright: Bool = shapes.allSatisfy { $0.image.height > $0.image.width }
        return allUpright ? highest : lowest
    }

    private static func height(_ shape: Shape, width: CGFloat, room: CGFloat) -> CGFloat {
        let whole: CGFloat = width * shape.image.height / shape.image.width
        let space: CGFloat = max(room, width * 0.6)
        if whole <= space {
            // Höher als das Foto heißt: Die Seiten fallen weg.
            let most: CGFloat = min(whole * 1.35, whole / (span(shape.xs) + 0.1))
            return max(whole, min(space, most))
        }
        // Flacher als das Foto heißt: Oben und unten fällt etwas weg.
        let needed: CGFloat = whole * min(1, span(shape.ys) + 0.1)
        return max(space, min(needed, space * 1.3))
    }

    /// Lage des ganzen Fotos, wenn es die Fläche füllt und die Sachen in der Mitte liegen.
    static func drawn(_ shape: Shape, in area: CGSize) -> CGRect {
        guard !shape.isEmpty, area.width > 0, area.height > 0 else { return .zero }
        let scale: CGFloat = max(area.width / shape.image.width, area.height / shape.image.height)
        let size = CGSize(width: shape.image.width * scale, height: shape.image.height * scale)
        let x: CGFloat = area.width / 2 - centre(shape.xs, seen: area.width / size.width) * size.width
        let y: CGFloat = area.height / 2 - centre(shape.ys, seen: area.height / size.height) * size.height
        return CGRect(origin: CGPoint(x: x, y: y), size: size)
    }

    private static func span(_ values: [CGFloat]) -> CGFloat {
        guard let low = values.min(), let high = values.max() else { return 0 }
        return high - low
    }

    private static func centre(_ values: [CGFloat], seen: CGFloat) -> CGFloat {
        let half: CGFloat = min(seen, 1) / 2
        guard let low = values.min(), let high = values.max() else { return 0.5 }
        return min(max((low + high) / 2, half), 1 - half)
    }
}

/// Text eines Schilds, umbrochen nur zwischen Wörtern, und seine Größe.
struct SignLabel: Equatable {
    /// 6 % Luft: Die Anzeige setzt manche Buchstaben etwas breiter als gemessen.
    static let air: CGFloat = 1.06
    static let side: CGFloat = 7
    static let end: CGFloat = 9

    let lines: [String]
    let value: String
    let points: CGFloat
    let size: CGSize
    var circle: CGFloat { Self.circle(points) }

    static func circle(_ points: CGFloat) -> CGFloat { (points * 1.4).rounded() }

    /// nil, wenn der Name auch in zwei Zeilen nicht passt: Dann steht die Sache als Zeile unter dem Foto, statt abgeschnitten zu werden.
    static func make(title: String, value: String, points: CGFloat, lineHeight: CGFloat, maxText: CGFloat,
                     bold: (String) -> CGFloat, plain: (String) -> CGFloat) -> SignLabel? {
        var lines: [String] = []
        for word in title.split(separator: " ").map(String.init) {
            let longer: String = (lines.last.map { $0 + " " } ?? "") + word
            if !lines.isEmpty, bold(longer) * air <= maxText { lines[lines.count - 1] = longer } else { lines.append(word) }
        }
        guard (1...2).contains(lines.count) else { return nil }
        let widest: CGFloat = max(lines.map(bold).max() ?? 0, plain(value)) * air
        guard widest <= maxText else { return nil }
        let width: CGFloat = side * 2 + circle(points) + widest + end
        let height: CGFloat = max(44, CGFloat(lines.count + 1) * lineHeight + 10)
        return SignLabel(lines: lines, value: value, points: points, size: CGSize(width: width.rounded(.up), height: height.rounded(.up)))
    }
}

/// Die Zahl über dem Foto: Neuwert der gefundenen Sachen als Spanne, wie überall in der App aus den gezeigten Einzelwerten addiert.
struct FoundSum: Equatable {
    let count: Int
    let range: ValueRange
    /// Mögliche Doppelte fehlen in Anzahl und Summe, bis sie beantwortet sind.
    let leavesOut: Bool

    init(_ items: [DetectedItem], free: Set<Int>) {
        var sum = ValueRange.zero
        for index in items.indices where free.contains(index) { sum = sum + items[index].range.rounded }
        count = free.count
        range = sum
        leavesOut = free.count < items.count
    }

    /// nil ohne Wert: Dann steht dort nur, wie viele Sachen es sind.
    var number: String? { range.isZero ? nil : range.nearestTen.headline(approximate: false) }
    var above: String { leavesOut ? T("result.found.some", count) : T("result.found", count) }
}
