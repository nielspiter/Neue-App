import CoreGraphics
import Foundation

/// Was in die Stellprobe gestellt werden kann. Größen sind übliche Startwerte in cm und lassen sich ändern.
enum PlanKind: String, Codable, CaseIterable, Identifiable, Sendable {
    case sofa, armchair, coffee, table, chair, bed, wardrobe, dresser, shelf, desk, rug, plant, other, door, window
    var id: String { rawValue }
    var title: String { T("plan2d.\(rawValue)") }

    /// Breite und Tiefe in cm.
    var size: (width: Int, depth: Int) {
        switch self {
        case .sofa: return (220, 90)
        case .armchair: return (80, 80)
        case .coffee: return (110, 60)
        case .table: return (160, 90)
        case .chair: return (45, 50)
        case .bed: return (160, 200)
        case .wardrobe: return (200, 60)
        case .dresser: return (80, 45)
        case .shelf: return (80, 35)
        case .desk: return (140, 70)
        case .rug: return (200, 300)
        case .plant: return (40, 40)
        case .other: return (100, 50)
        case .door: return (90, 10)
        case .window: return (120, 10)
        }
    }

    /// Sitzt fest in einer Wand.
    var isOpening: Bool { self == .door || self == .window }
    /// Steht anderen im Weg. Auf einem Teppich darf etwas stehen, unter einem Fenster auch.
    var blocks: Bool { self != .rug && self != .window }
}

struct PlanItem: Codable, Equatable, Identifiable, Sendable {
    var id = UUID()
    var kind: PlanKind
    /// Mitte in cm, gemessen von der linken oberen Ecke des Raums.
    var x: Int
    var y: Int
    var width: Int
    var depth: Int
    /// Um 90 Grad gedreht.
    var turned = false

    init(kind: PlanKind, x: Int, y: Int, turned: Bool = false) {
        self.kind = kind
        self.x = x
        self.y = y
        self.width = kind.size.width
        self.depth = kind.size.depth
        self.turned = turned
    }

    /// Platz im Raum in cm.
    var rect: CGRect {
        let w = CGFloat(turned ? depth : width)
        let h = CGFloat(turned ? width : depth)
        return CGRect(x: CGFloat(x) - w / 2, y: CGFloat(y) - h / 2, width: w, height: h)
    }
}

/// Grundriss eines rechteckigen Raums mit Möbeln im richtigen Maßstab.
struct RoomPlan: Codable, Equatable, Sendable {
    static let sideRange = 100...1200
    static let heightRange = 200...400
    static let itemRange = 10...600

    var width = 400
    var length = 450
    var height = 250
    var items: [PlanItem] = []

    /// Abstände eines Möbels nach vier Seiten bis zum nächsten Möbel oder zur Wand, in cm.
    struct Gaps: Equatable { var left: Int, right: Int, top: Int, bottom: Int }

    private var bounds: CGRect { CGRect(x: 0, y: 0, width: width, height: length) }

    /// Neues Möbel in die Raummitte (Fenster und Tür an die obere bzw. untere Wand).
    @discardableResult
    mutating func add(_ kind: PlanKind) -> UUID {
        let y = kind == .window ? 0 : (kind == .door ? length : length / 2)
        let item = PlanItem(kind: kind, x: width / 2, y: y)
        items.append(item)
        settle(item.id)
        return item.id
    }

    /// Nimmt ein Stück heraus und sagt, wo es stand, damit es sich zurückholen lässt.
    mutating func remove(_ id: UUID) -> (item: PlanItem, index: Int)? {
        guard let index = items.firstIndex(where: { $0.id == id }) else { return nil }
        return (items.remove(at: index), index)
    }

    mutating func restore(_ item: PlanItem, at index: Int) {
        items.insert(item, at: min(max(index, 0), items.count))
        settle(item.id)
    }

    mutating func move(_ id: UUID, x: Int, y: Int) {
        guard let index = items.firstIndex(where: { $0.id == id }) else { return }
        items[index].x = x
        items[index].y = y
        settle(id)
    }

    /// Hält ein Möbel im Raum; Fenster und Türen rutschen an die nächste Wand.
    mutating func settle(_ id: UUID) {
        guard let index = items.firstIndex(where: { $0.id == id }) else { return }
        var item = items[index]
        if item.kind.isOpening {
            let distances = [item.y, length - item.y, item.x, width - item.x]
            let nearest = distances.indices.min { distances[$0] < distances[$1] } ?? 0
            let half = item.width / 2
            item.turned = nearest >= 2
            switch nearest {
            case 0: item.y = 0
            case 1: item.y = length
            case 2: item.x = 0
            default: item.x = width
            }
            if item.turned { item.y = Self.clamp(item.y, half, length - half) } else { item.x = Self.clamp(item.x, half, width - half) }
        } else {
            let w = Int(item.rect.width) / 2
            let h = Int(item.rect.height) / 2
            item.x = Self.clamp(item.x, w, width - w)
            item.y = Self.clamp(item.y, h, length - h)
        }
        items[index] = item
    }

    /// Nach geänderten Raummaßen alles wieder in den Raum holen. Was an der rechten oder unteren Wand saß, bleibt dort.
    mutating func resize(width newWidth: Int, length newLength: Int) {
        let oldWidth = width
        let oldLength = length
        width = newWidth
        length = newLength
        for index in items.indices where items[index].kind.isOpening {
            if items[index].turned, items[index].x == oldWidth { items[index].x = newWidth }
            if !items[index].turned, items[index].y == oldLength { items[index].y = newLength }
        }
        for id in items.map(\.id) { settle(id) }
    }

    /// Fläche, die eine Tür beim Öffnen braucht (Quadrat in Türbreite nach innen).
    func swing(of item: PlanItem) -> CGRect {
        let w = CGFloat(item.width)
        let x = CGFloat(item.x)
        let y = CGFloat(item.y)
        if item.turned {
            return CGRect(x: item.x == 0 ? 0 : CGFloat(width) - w, y: y - w / 2, width: w, height: w)
        }
        return CGRect(x: x - w / 2, y: item.y == 0 ? 0 : CGFloat(length) - w, width: w, height: w)
    }

    private func occupied(_ item: PlanItem) -> CGRect { item.kind == .door ? swing(of: item) : item.rect }

    /// Möbel, die sich überschneiden, eine Tür blockieren oder nicht in den Raum passen.
    var conflicts: Set<UUID> {
        var result = Set<UUID>()
        let solid = items.filter { $0.kind.blocks }
        for (position, first) in solid.enumerated() {
            let a = occupied(first)
            if !first.kind.isOpening, !bounds.insetBy(dx: -0.5, dy: -0.5).contains(a) { result.insert(first.id) }
            for second in solid.dropFirst(position + 1) where !(first.kind == .door && second.kind == .door) {
                let overlap = a.intersection(occupied(second))
                // Berühren ist erlaubt, erst ab einem Zentimeter gilt es als Überschneidung.
                if !overlap.isNull, overlap.width >= 1, overlap.height >= 1 {
                    result.insert(first.id)
                    result.insert(second.id)
                }
            }
        }
        for rug in items where rug.kind == .rug && !bounds.insetBy(dx: -0.5, dy: -0.5).contains(rug.rect) { result.insert(rug.id) }
        return result
    }

    func gaps(of id: UUID) -> Gaps? {
        guard let item = items.first(where: { $0.id == id }), !item.kind.isOpening else { return nil }
        let a = item.rect
        var left = a.minX, right = CGFloat(width) - a.maxX, top = a.minY, bottom = CGFloat(length) - a.maxY
        for other in items where other.id != id && other.kind.blocks && !other.kind.isOpening {
            let b = other.rect
            if b.maxY > a.minY, b.minY < a.maxY {
                if b.maxX <= a.minX { left = min(left, a.minX - b.maxX) }
                if b.minX >= a.maxX { right = min(right, b.minX - a.maxX) }
            }
            if b.maxX > a.minX, b.minX < a.maxX {
                if b.maxY <= a.minY { top = min(top, a.minY - b.maxY) }
                if b.minY >= a.maxY { bottom = min(bottom, b.minY - a.maxY) }
            }
        }
        return Gaps(left: max(0, Int(left)), right: max(0, Int(right)), top: max(0, Int(top)), bottom: max(0, Int(bottom)))
    }

    /// Bodenfläche in Quadratmetern.
    var floorArea: Double { Double(width * length) / 10_000 }

    /// Begrenzen, auch wenn die Grenzen vertauscht sind (Möbel größer als der Raum: dann in die Mitte).
    static func clamp(_ value: Int, _ low: Int, _ high: Int) -> Int {
        low > high ? (low + high) / 2 : min(max(value, low), high)
    }
}
