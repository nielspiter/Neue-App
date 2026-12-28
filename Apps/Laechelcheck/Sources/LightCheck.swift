import UIKit

/// Verkleinertes Foto als Farbfelder (0 bis 1), damit sich die Messung ohne Bild testen lässt.
struct ColorGrid: Equatable, Sendable {
    struct Cell: Equatable, Sendable {
        var red: Double
        var green: Double
        var blue: Double

        var luma: Double { 0.299 * red + 0.587 * green + 0.114 * blue }
        /// Rot minus Blau: über null gelblich, unter null bläulich.
        var warmth: Double { red - blue }
        /// Farbstich im Verhältnis zur Helligkeit: Haut hat immer mehr davon als weißes Papier im selben Licht.
        var chroma: Double { max(red, blue) > 0.02 ? warmth / max(red, blue) : 0 }
    }

    let side: Int
    /// Breite des Fotos geteilt durch seine Höhe.
    let aspect: Double
    let cells: [Cell]

    init(side: Int, aspect: Double, cells: [Cell]) {
        self.side = side
        self.aspect = aspect
        self.cells = cells
    }

    init?(_ image: UIImage, side: Int = 96) {
        guard let cg = image.cgImage, cg.height > 0 else { return nil }
        var pixels = [UInt8](repeating: 0, count: side * side * 4)
        let isDrawn: Bool = pixels.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(data: buffer.baseAddress, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side * 4,
                                          space: CGColorSpaceCreateDeviceRGB(),
                                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            context.interpolationQuality = .medium
            context.draw(cg, in: CGRect(x: 0, y: 0, width: side, height: side))
            return true
        }
        guard isDrawn else { return nil }
        self.init(side: side, aspect: Double(cg.width) / Double(cg.height), cells: (0..<side * side).map { index in
            Cell(red: Double(pixels[index * 4]) / 255, green: Double(pixels[index * 4 + 1]) / 255, blue: Double(pixels[index * 4 + 2]) / 255)
        })
    }

    /// Felder einer Fläche (0 bis 1, Ursprung oben links). Leer, wenn sie nicht ganz im Bild liegt.
    func area(x: ClosedRange<Double>, y: ClosedRange<Double>) -> [Cell] {
        guard x.lowerBound >= 0, x.upperBound <= 1, y.lowerBound >= 0, y.upperBound <= 1, cells.count == side * side else { return [] }
        func index(_ value: Double) -> Int { min(max(Int(value * Double(side)), 0), side - 1) }
        var picked: [Cell] = []
        for row in index(y.lowerBound)...index(y.upperBound) {
            for column in index(x.lowerBound)...index(x.upperBound) { picked.append(cells[row * side + column]) }
        }
        return picked
    }
}

/// Misst auf dem iPhone die Lichtfarbe am weißen Blatt neben dem Mund. Weißes Papier sollte neutral sein; ist es gelblich oder
/// bläulich, hatte das Licht einen Farbstich, und das Foto zählt nicht mit. Nur Rechnung, keine KI.
///
/// Gesucht wird auf Mundhöhe, auf beiden Seiten bis zum Bildrand, nach gleichmäßig hellen Flächen, die deutlich farbloser als
/// die Haut sind. Das Blatt ist die hellste und farbloseste davon, nicht die nächste: Daneben ist oft eine cremefarbene Wand zu
/// sehen. Widersprechen sich die Flächen oder sieht das vermeintliche Blatt wie die Wand aus, gibt es keine Aussage (`nil`):
/// Das heißt „nicht gemessen“, nie „neutral“ und nie „gelb statt weiß“.
enum LightCheck {
    enum Cast: String, Sendable, CaseIterable {
        case neutral, warm, cool
        /// Überbelichtet: Das Blatt ist reinweiß ausgebrannt, ein Farbstich wäre nicht mehr zu sehen.
        case clipped
    }

    struct Result: Equatable, Sendable {
        /// Rot minus Blau am Blatt, -1 bis 1. Über 0,08 gelblich, unter -0,08 bläulich.
        var warmth: Double
        var cast: Cast
    }

    static let threshold = 0.08
    /// Ab diesem Grünwert gilt ein Feld als ausgebrannt; Grün ist der mittlere Kanal, also sind dann mindestens zwei am Anschlag.
    static let clipLevel = 0.985
    /// Darunter ist das Blatt zu dunkel für eine Aussage.
    static let minimumLuma = 0.55

    static func cast(of warmth: Double) -> Cast {
        if warmth > threshold { return .warm }
        if warmth < -threshold { return .cool }
        return .neutral
    }

    /// `mouth` in der Richtung des übergebenen Bildes (0 bis 1, Ursprung oben links).
    static func measure(_ image: UIImage, mouth: CGRect?) -> Result? {
        guard let mouth, let grid = ColorGrid(image) else { return nil }
        return measure(grid, mouth: mouth)
    }

    /// Reine Rechnung, getrennt testbar.
    static func measure(_ grid: ColorGrid, mouth: CGRect) -> Result? {
        guard mouth.width > 0.05 else { return nil }
        // Ist schon die Haut ausgebrannt, ist das ganze Foto zu hell; ein Blatt hebt sich davon nicht mehr ab.
        if let skin = skin(in: grid, mouth: mouth), look(skin).burntShare >= 0.5 { return Result(warmth: 0, cast: .clipped) }
        let found = patches(in: grid, mouth: mouth)
        guard let best = found.max(by: { $0.score < $1.score }) else { return nil }
        if let closest = found.filter(\.isBurnt).min(by: { $0.gap < $1.gap }) { return overexposed(closest, among: found, in: grid, mouth: mouth) }
        if best.cast == .neutral { return neutral(best, among: found) }
        // Gelblich oder bläulich nur, wenn nichts dagegen spricht: jede Fläche sagt dasselbe, nirgends ist etwas ebenso Helles
        // farblos, und die Fläche ist nicht die Wand.
        guard found.allSatisfy({ $0.cast == best.cast }), !hasNeutralArea(in: grid, mouth: mouth, asBrightAs: best),
              !isWall(best, among: found, in: grid, mouth: mouth) else { return nil }
        return Result(warmth: best.warmth, cast: best.cast)
    }

    /// Eine Fläche neben dem Mund, die Papier sein könnte.
    private struct Patch {
        let luma: Double
        let warmth: Double
        let chroma: Double
        let burntShare: Double
        let isLeft: Bool
        /// Abstand vom Mundwinkel und linker Rand im Bild.
        let gap: Double
        let x: Double

        var cast: Cast { LightCheck.cast(of: warmth) }
        var isBurnt: Bool { burntShare >= 0.3 }
        /// Hell und farblos: beides hat weißes Papier mehr als jede Wand im selben Licht.
        var score: Double { luma - abs(warmth) }

        func looksLike(_ other: Patch) -> Bool { abs(luma - other.luma) < 0.05 && abs(chroma - other.chroma) < 0.05 }
    }

    /// Etwas neben dem Gesicht ist ausgebrannt. Liegt ein normal belichtetes, farbloses Blatt näher am Mund, ist es ein Fenster dahinter.
    /// Sonst ist das Blatt selbst überbelichtet: Dann wirken auch die Zähne heller, und das Foto zählt nicht. Eine graue Wand zwischen
    /// Wange und Blatt ist kein Blatt.
    private static func overexposed(_ burnt: Patch, among found: [Patch], in grid: ColorGrid, mouth: CGRect) -> Result {
        let closer = found.filter { !$0.isBurnt && $0.cast == .neutral && $0.gap < burnt.gap }
        let isWindow = reachesUp(burnt, in: grid, mouth: mouth)
        let sheet = closer.first { isWindow || !isWall($0, among: found, in: grid, mouth: mouth) }
        return Result(warmth: (sheet ?? burnt).warmth, cast: sheet == nil ? .clipped : .neutral)
    }

    /// Ein Blatt endet auf Augenhöhe, ein Fenster geht weiter nach oben.
    private static func reachesUp(_ patch: Patch, in grid: ColorGrid, mouth: CGRect) -> Bool {
        above(patch.x, in: grid, mouth: mouth).contains(where: \.isBurnt)
    }

    private static func neutral(_ best: Patch, among found: [Patch]) -> Result? {
        // Etwas deutlich Helleres mit Farbstich: Dann ist unklar, welche Fläche das Blatt ist.
        let isUnclear = found.contains { $0.cast != .neutral && $0.luma > best.luma + 0.05 }
        return isUnclear ? nil : Result(warmth: best.warmth, cast: .neutral)
    }

    /// Von beiden Mundwinkeln bis zum Bildrand, in fünf Höhen.
    private static func patches(in grid: ColorGrid, mouth: CGRect) -> [Patch] {
        let width = Double(mouth.width), middleY = Double(mouth.midY)
        let boxWidth = boxWidth(in: grid, mouth: mouth)
        /// Ein Maß in Mundbreiten, auf die Bildhöhe umgerechnet.
        let tall = width * grid.aspect
        guard tall > 0, let skin = skin(in: grid, mouth: mouth).map({ median($0.map(\.chroma)) }) else { return [] }
        var found: [Patch] = []
        var gap = width * 0.15
        while gap < 1 {
            for lift in [0, -0.3, 0.3, -0.6, 0.6] {
                let top = middleY + tall * (lift - 0.15), bottom = top + tall * 0.3
                let left = Double(mouth.minX) - gap - boxWidth, right = Double(mouth.maxX) + gap
                for (x, isLeft) in [(left, true), (right, false)] {
                    if let patch = patch(grid.area(x: x...(x + boxWidth), y: top...bottom), skin: skin, isLeft: isLeft, gap: gap, x: x) {
                        found.append(patch)
                    }
                }
            }
            gap += width * 0.1
        }
        return found
    }

    private static func patch(_ cells: [ColorGrid.Cell], skin: Double, isLeft: Bool, gap: Double, x: Double) -> Patch? {
        guard isPaper(cells, skin: skin) else { return nil }
        return look(cells, isLeft: isLeft, gap: gap, x: x)
    }

    private static func look(_ cells: [ColorGrid.Cell], isLeft: Bool = true, gap: Double = 0, x: Double = 0) -> Patch {
        let burnt = Double(cells.filter { $0.green >= clipLevel }.count) / Double(max(cells.count, 1))
        return Patch(luma: mean(cells.map(\.luma)), warmth: median(cells.map(\.warmth)), chroma: median(cells.map(\.chroma)),
                     burntShare: burnt, isLeft: isLeft, gap: gap, x: x)
    }

    /// Ein Blatt hält man an eine Wange. Dieselbe Farbe auf der anderen Seite oder weit über dem Kopf heißt: Das ist die Wand.
    private static func isWall(_ best: Patch, among found: [Patch], in grid: ColorGrid, mouth: CGRect) -> Bool {
        if found.contains(where: { $0.isLeft != best.isLeft && $0.looksLike(best) }) { return true }
        let boxWidth = boxWidth(in: grid, mouth: mouth)
        return [best.x, 0.01, 0.99 - boxWidth].contains { above($0, in: grid, mouth: mouth).contains { $0.looksLike(best) } }
    }

    /// Weit über dem Mund in derselben Spalte: Da ist kein Blatt mehr.
    private static func above(_ x: Double, in grid: ColorGrid, mouth: CGRect) -> [Patch] {
        let tall = Double(mouth.width) * grid.aspect
        return [3.2, 3.7, 4.2].compactMap { lift in
            let top = Double(mouth.midY) - tall * lift
            let cells = grid.area(x: x...(x + boxWidth(in: grid, mouth: mouth)), y: top...(top + tall * 0.3))
            return cells.isEmpty ? nil : look(cells)
        }
    }

    private static func boxWidth(in grid: ColorGrid, mouth: CGRect) -> Double { max(Double(mouth.width) * 0.3, 2.5 / Double(grid.side)) }

    /// Irgendwo im Bild, außer am Mund, liegt eine ebenso helle, nicht ausgebrannte Fläche ohne Farbstich.
    private static func hasNeutralArea(in grid: ColorGrid, mouth: CGRect, asBrightAs best: Patch) -> Bool {
        let size = 3.0 / Double(grid.side)
        let near = mouth.insetBy(dx: -size, dy: -size)
        var y = 0.0
        while y + size <= 1 {
            var x = 0.0
            while x + size <= 1 {
                if !near.contains(CGPoint(x: x, y: y)) {
                    let cells = grid.area(x: x...(x + size), y: y...(y + size)), luma = cells.map(\.luma), middle = mean(luma)
                    if middle > max(best.luma - 0.05, minimumLuma), spread(luma) < 0.03 {
                        let area = look(cells)
                        if area.cast == .neutral, !area.isBurnt { return true }
                    }
                }
                x += size
            }
            y += size
        }
        return false
    }

    /// Nase und Haut über der Oberlippe: dort liegt nie das Blatt.
    private static func skin(in grid: ColorGrid, mouth: CGRect) -> [ColorGrid.Cell]? {
        let tall = Double(mouth.width) * grid.aspect
        let bottom = Double(mouth.minY) - tall * 0.2
        let top = max(Double(mouth.minY) - tall * 0.6, 0)
        guard bottom - top > 1.5 / Double(grid.side) else { return nil }
        let half = Double(mouth.width) * 0.15, middle = Double(mouth.midX)
        let cells = grid.area(x: max(middle - half, 0)...min(middle + half, 1), y: top...bottom)
        return cells.isEmpty ? nil : cells
    }

    private static func isPaper(_ cells: [ColorGrid.Cell], skin: Double) -> Bool {
        guard cells.count >= 4 else { return false }
        let luma = cells.map(\.luma)
        return mean(luma) > minimumLuma && spread(luma) < 0.05 && median(cells.map(\.chroma)) < skin - 0.1
    }

    private static func spread(_ values: [Double]) -> Double {
        let middle = mean(values)
        return mean(values.map { ($0 - middle) * ($0 - middle) }).squareRoot()
    }

    private static func mean(_ values: [Double]) -> Double { values.reduce(0, +) / Double(max(values.count, 1)) }

    private static func median(_ values: [Double]) -> Double {
        guard !values.isEmpty else { return 0 }
        return values.sorted()[values.count / 2]
    }
}

extension SmilePicture {
    /// Lichtfarbe am Blatt dieses Fotos. `fallback` nur für die Beispielbilder: reine Mund-Ausschnitte, in denen das iPhone kein Gesicht findet.
    func light(fallback: CGRect? = nil) -> LightCheck.Result? {
        let shown = look.mouth
        // Das Bild liegt ungespiegelt vor, der gefundene Mund in der gezeigten Richtung.
        let mouth = look.isMirrored ? shown.map { CGRect(x: 1 - $0.maxX, y: $0.minY, width: $0.width, height: $0.height) } : shown
        return LightCheck.measure(image, mouth: mouth ?? fallback)
    }
}

extension LipLine {
    /// Kasten um den Lippenrand.
    var box: CGRect {
        let xs = points.map(\.x), ys = points.map(\.y)
        let x = xs.min() ?? 0, y = ys.min() ?? 0
        return CGRect(x: x, y: y, width: (xs.max() ?? 0) - x, height: (ys.max() ?? 0) - y)
    }
}
