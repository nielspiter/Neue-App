import CoreGraphics
import Foundation

/// Graustufen-Maske eines Fotos: 0 = Hintergrund, 255 = Körper. Kommt auf dem iPhone aus Vision (`OutlineVision`),
/// in Tests aus gezeichneten Formen.
struct BodyMask {
    let width: Int
    let height: Int
    var pixels: [UInt8]
    /// Breite durch Höhe des Fotos. Die Maske kann ein anderes Seitenverhältnis haben als das Foto.
    let aspect: Double

    init(width: Int, height: Int, pixels: [UInt8], aspect: Double? = nil) {
        self.width = width
        self.height = height
        self.pixels = pixels
        self.aspect = aspect ?? (height > 0 ? Double(width) / Double(height) : 1)
    }

    static let threshold: UInt8 = 128

    /// Nur die größte zusammenhängende Fläche bleibt übrig: Der Mensch im Hintergrund oder ein Fleck zählt nicht mit.
    /// `nil`, wenn nichts Nennenswertes da ist (unter 2 % des Bildes).
    func largestBody() -> BodyMask? {
        guard width > 2, height > 2, pixels.count == width * height else { return nil }
        var label = [Int32](repeating: 0, count: pixels.count)
        var best: Int32 = 0
        var bestCount = 0
        var next: Int32 = 0
        var stack: [Int] = []
        for start in 0..<pixels.count where pixels[start] >= Self.threshold && label[start] == 0 {
            next += 1
            var count = 0
            label[start] = next
            stack.append(start)
            while let index = stack.popLast() {
                count += 1
                let x = index % width
                if x > 0 { visit(index - 1, next, &label, &stack) }
                if x < width - 1 { visit(index + 1, next, &label, &stack) }
                if index >= width { visit(index - width, next, &label, &stack) }
                if index < pixels.count - width { visit(index + width, next, &label, &stack) }
            }
            if count > bestCount {
                bestCount = count
                best = next
            }
        }
        guard bestCount * 50 >= pixels.count else { return nil }
        var cleaned = self
        for index in 0..<pixels.count where pixels[index] >= Self.threshold && label[index] != best {
            cleaned.pixels[index] = 0
        }
        return cleaned
    }

    private func visit(_ index: Int, _ value: Int32, _ label: inout [Int32], _ stack: inout [Int]) {
        guard pixels[index] >= Self.threshold, label[index] == 0 else { return }
        label[index] = value
        stack.append(index)
    }

    func isBody(_ x: Int, _ y: Int) -> Bool {
        x >= 0 && y >= 0 && x < width && y < height && pixels[y * width + x] >= Self.threshold
    }

    private func value(_ x: Int, _ y: Int) -> Double {
        x >= 0 && x < width ? Double(pixels[y * width + x]) : 0
    }

    /// Körper-Stücke einer Zeile, links nach rechts, mit Kanten feiner als ein Bildpunkt (weiche Maskenränder).
    func runs(row y: Int) -> [ClosedRange<Double>] {
        guard y >= 0, y < height else { return [] }
        let limit = Double(Self.threshold)
        var result: [ClosedRange<Double>] = []
        var start: Double?
        for x in 0..<width {
            let inside = isBody(x, y)
            if inside, start == nil {
                let outer = value(x - 1, y), inner = value(x, y)
                start = Double(x) - 0.5 + (limit - outer) / max(inner - outer, 1)
            }
            if inside, !isBody(x + 1, y), let from = start {
                let inner = value(x, y), outer = value(x + 1, y)
                let end = Double(x) + 0.5 + (inner - limit) / max(inner - outer, 1)
                result.append(from...max(from, end))
                start = nil
            }
        }
        return result
    }

    /// Rand der Fläche als geschlossene Folge von Bildpunkten (Moore-Verfolgung im Uhrzeigersinn).
    func boundary() -> [CGPoint] {
        guard let first = pixels.firstIndex(where: { $0 >= Self.threshold }) else { return [] }
        let steps: [(Int, Int)] = [(1, 0), (1, 1), (0, 1), (-1, 1), (-1, 0), (-1, -1), (0, -1), (1, -1)]
        let startX = first % width, startY = first / width
        var x = startX, y = startY
        // Der erste Punkt liegt ganz oben links: Links davon ist sicher Hintergrund.
        var search = 5
        var firstMove = -1
        var points: [CGPoint] = []
        for _ in 0..<(pixels.count * 2) {
            var move = -1
            for offset in 0..<8 {
                let direction = (search + offset) % 8
                if isBody(x + steps[direction].0, y + steps[direction].1) {
                    move = direction
                    break
                }
            }
            guard move >= 0 else { return [] }
            if x == startX, y == startY {
                if firstMove < 0 { firstMove = move } else if move == firstMove { break }
            }
            points.append(CGPoint(x: Double(x) + 0.5, y: Double(y) + 0.5))
            x += steps[move].0
            y += steps[move].1
            search = (move + 5) % 8
        }
        return points
    }
}

/// Außenlinie eines Körpers aus einem Check-in-Foto. Alle Längen in Bildhöhen (0 bis 1), damit sie zum Foto passen.
struct BodyOutline: Codable, Equatable {
    /// Waagerechte Strecke am Körper (Schultern oder Taille).
    struct Span: Codable, Equatable {
        var left: Double
        var right: Double
        var y: Double
        var width: Double { right - left }
    }

    var points: [CGPoint]
    /// Breite durch Höhe des Fotos.
    var aspect: Double
    var top: Double
    var bottom: Double
    /// Mitte des Rumpfs.
    var axis: Double
    /// Neigung vom Kopf zur Hüfte in Grad (0 = gerade).
    var tilt: Double
    /// Gesamte Breite einschließlich Arme.
    var span: Double
    var shoulders: Span?
    var waist: Span?
    /// Kopf oder Füße sind abgeschnitten, oder die Haltung lässt oben keinen Kopf erkennen.
    var isCutOff: Bool
    /// Zwischen Armen und Rumpf ist Luft: Nur dann ist die Taille messbar.
    var armsAreFree: Bool

    var bodyHeight: Double { bottom - top }

    static let pointCount = 420

    /// Linie und Maße aus einer Maske. `nil`, wenn kein Körper zu sehen ist.
    static func trace(_ mask: BodyMask) -> BodyOutline? {
        guard let body = mask.largestBody() else { return nil }
        let raw = body.boundary()
        guard raw.count > 40 else { return nil }
        let height = Double(body.height)
        // Bildpunkte in Bildhöhen umrechnen; waagerecht über das Seitenverhältnis des Fotos.
        let toX = body.aspect / Double(body.width)
        let toY = 1 / height

        let rows = (0..<body.height).filter { y in body.pixels[(y * body.width)..<((y + 1) * body.width)].contains { $0 >= BodyMask.threshold } }
        guard let topRow = rows.first, let bottomRow = rows.last, bottomRow - topRow > 30 else { return nil }
        let size = Double(bottomRow - topRow + 1)
        func row(_ share: Double) -> Int { topRow + Int((share * size).rounded()) }

        // Rumpf vom Kopf abwärts verfolgen: je Zeile das Stück, in dem die Mitte der Zeile darüber liegt.
        var center = middle(of: body.runs(row: row(0.04)).max { $0.length < $1.length } ?? 0...0)
        var torso: [Int: ClosedRange<Double>] = [:]
        var freeRows = 0
        var waistRows = 0
        for y in row(0.04)...row(0.50) {
            let runs = body.runs(row: y)
            guard let own = runs.first(where: { $0.contains(center) }) ?? runs.min(by: { abs(middle(of: $0) - center) < abs(middle(of: $1) - center) }) else { continue }
            center = middle(of: own)
            torso[y] = own
            if y >= row(0.34), y <= row(0.44) {
                waistRows += 1
                let left = runs.contains { $0.upperBound < own.lowerBound }
                let right = runs.contains { $0.lowerBound > own.upperBound }
                if left && right { freeRows += 1 }
            }
        }
        func average(_ from: Double, _ to: Double) -> Span? {
            let found = (row(from)...row(to)).compactMap { torso[$0] }
            guard !found.isEmpty else { return nil }
            let count = Double(found.count)
            return Span(left: found.map(\.lowerBound).reduce(0, +) / count * toX,
                        right: found.map(\.upperBound).reduce(0, +) / count * toX,
                        y: (Double(topRow) + (from + to) / 2 * size) * toY)
        }

        let head = average(0.03, 0.09)
        let hip = average(0.44, 0.48)
        let trunk = average(0.28, 0.46)
        // Schmalste Stelle zwischen Rippen und Hüfte, jeweils über ein Hundertstel der Körperhöhe gemittelt.
        var narrowest: Span?
        var share = 0.34
        while share <= 0.435 {
            if let here = average(share, share + 0.01), here.width < (narrowest?.width ?? .infinity) { narrowest = here }
            share += 0.005
        }

        let bodyHeight = size * toY
        let headWidth = (head?.width ?? 0) / bodyHeight
        let headIsClear = headWidth > 0.05 && headWidth < 0.17 && body.runs(row: row(0.05)).count == 1
        let touchesEdge = topRow <= 1 || bottomRow >= body.height - 2
        let xs = raw.map { Double($0.x) }
        let lean = slope(from: head, to: hip)
        let free = waistRows > 0 && Double(freeRows) >= Double(waistRows) * 0.8

        let line = resampled(smoothed(raw, radius: max(1, Int(size / 260))), count: pointCount)
            .map { CGPoint(x: rounded(Double($0.x) * toX), y: rounded(Double($0.y) * toY)) }
        return BodyOutline(
            points: line, aspect: body.aspect,
            top: Double(topRow) * toY, bottom: Double(bottomRow + 1) * toY,
            axis: trunk.map { ($0.left + $0.right) / 2 } ?? middle(of: (xs.min() ?? 0)...(xs.max() ?? 0)) * toX,
            tilt: lean, span: ((xs.max() ?? 0) - (xs.min() ?? 0) + 1) * toX,
            shoulders: average(0.19, 0.21), waist: free ? narrowest : nil,
            isCutOff: touchesEdge || !headIsClear, armsAreFree: free
        )
    }

    /// Winkel zur Senkrechten in Grad.
    private static func slope(from head: Span?, to hip: Span?) -> Double {
        guard let head, let hip, hip.y > head.y else { return 0 }
        let sideways: Double = (hip.left + hip.right - head.left - head.right) / 2
        let down: Double = hip.y - head.y
        return atan2(sideways, down) * 180 / Double.pi
    }

    private static func rounded(_ value: Double) -> Double { (value * 10_000).rounded() / 10_000 }

    private static func middle(of range: ClosedRange<Double>) -> Double { (range.lowerBound + range.upperBound) / 2 }

    /// Gleitender Mittelwert gegen Treppenstufen der Maske.
    static func smoothed(_ points: [CGPoint], radius: Int) -> [CGPoint] {
        let count = points.count
        guard radius > 0, count > radius * 2 + 1 else { return points }
        let share = CGFloat(radius * 2 + 1)
        return points.indices.map { index in
            var x: CGFloat = 0, y: CGFloat = 0
            for offset in -radius...radius {
                let point = points[(index + offset + count) % count]
                x += point.x
                y += point.y
            }
            return CGPoint(x: x / share, y: y / share)
        }
    }

    /// Gleichmäßig verteilte Punkte entlang der geschlossenen Linie.
    static func resampled(_ points: [CGPoint], count: Int) -> [CGPoint] {
        guard points.count > 2, count > 2 else { return points }
        var lengths: [CGFloat] = [0]
        for index in points.indices {
            let a = points[index], b = points[(index + 1) % points.count]
            lengths.append(lengths[index] + hypot(b.x - a.x, b.y - a.y))
        }
        guard let total = lengths.last, total > 0 else { return points }
        var result: [CGPoint] = []
        var segment = 0
        for step in 0..<count {
            let target = total * CGFloat(step) / CGFloat(count)
            while segment < points.count - 1, lengths[segment + 1] < target { segment += 1 }
            let a = points[segment], b = points[(segment + 1) % points.count]
            let length = lengths[segment + 1] - lengths[segment]
            let part = length > 0 ? (target - lengths[segment]) / length : 0
            result.append(CGPoint(x: a.x + (b.x - a.x) * part, y: a.y + (b.y - a.y) * part))
        }
        return result
    }

    /// Punkt in Körper-Maßen: 0 = Scheitel bzw. Körpermitte, 1 = Fußsohle. So liegen alle Linien übereinander,
    /// auch wenn das iPhone mal näher und mal weiter weg stand.
    func inBody(_ point: CGPoint) -> CGPoint {
        guard bodyHeight > 0 else { return .zero }
        let x: Double = (Double(point.x) - axis) / bodyHeight
        let y: Double = (Double(point.y) - top) / bodyHeight
        return CGPoint(x: x, y: y)
    }
}

private extension ClosedRange where Bound == Double {
    var length: Double { upperBound - lowerBound }
}

/// Warum sich zwei Linien nicht sauber messen lassen.
enum AlignmentIssue: String, CaseIterable {
    case missing, cutOff, arms, tilt, distance, turned

    var hint: String {
        switch self {
        case .missing: return T("align.missing")
        case .cutOff: return T("align.cutOff")
        case .arms: return T("align.arms")
        case .tilt: return T("align.tilt")
        case .distance: return T("align.distance")
        case .turned: return T("align.turned")
        }
    }
}

/// Vergleich zweier Körperlinien. Eine Differenz gibt es nur, wenn beide Fotos gleich aufgenommen sind;
/// sonst nennt `issues` den Grund und es wird nichts behauptet.
struct OutlineComparison: Equatable {
    /// Veränderung in Prozent der Breite, bezogen auf die Körperhöhe. Unter 2 % gilt als gleich (Genauigkeit der Maske).
    struct Change: Equatable {
        let percent: Int
        var isSame: Bool { percent == 0 }
        var text: String {
            if isSame { return T("measure.same") }
            return (percent > 0 ? "+" : "−") + "\(abs(percent)) %"
        }
    }

    static let tolerance = 2.0

    let issues: [AlignmentIssue]
    let shoulders: Change?
    let waist: Change?

    var isComparable: Bool { issues.isEmpty }

    init(before: BodyOutline?, after: BodyOutline?) {
        guard let before, let after, before.bodyHeight > 0, after.bodyHeight > 0 else {
            issues = [.missing]
            shoulders = nil
            waist = nil
            return
        }
        func relative(_ value: Double, _ outline: BodyOutline) -> Double { value / outline.bodyHeight }
        var found: [AlignmentIssue] = []
        if before.isCutOff || after.isCutOff { found.append(.cutOff) }
        let spread = abs(relative(before.span, before) - relative(after.span, after))
        if !before.armsAreFree || !after.armsAreFree || spread > 0.06 { found.append(.arms) }
        if abs(before.tilt - after.tilt) > 2.5 || max(abs(before.tilt), abs(after.tilt)) > 6 { found.append(.tilt) }
        let size = after.bodyHeight / before.bodyHeight
        if size < 0.85 || size > 1.18 { found.append(.distance) }
        let shoulderShift = Self.percent(before.shoulders, before, after.shoulders, after)
        // Schultern werden in Wochen nicht 8 % breiter: Dann steht der Körper gedreht zur Kamera.
        if found.isEmpty, let shoulderShift, abs(shoulderShift) > 7 { found.append(.turned) }
        issues = found
        if found.isEmpty {
            shoulders = shoulderShift.map(Self.change)
            waist = Self.percent(before.waist, before, after.waist, after).map(Self.change)
        } else {
            shoulders = nil
            waist = nil
        }
    }

    private static func percent(_ old: BodyOutline.Span?, _ a: BodyOutline, _ new: BodyOutline.Span?, _ b: BodyOutline) -> Double? {
        guard let old, let new, old.width > 0 else { return nil }
        return ((new.width / b.bodyHeight) / (old.width / a.bodyHeight) - 1) * 100
    }

    private static func change(_ value: Double) -> Change {
        Change(percent: abs(value) < tolerance ? 0 : Int(value.rounded()))
    }
}
