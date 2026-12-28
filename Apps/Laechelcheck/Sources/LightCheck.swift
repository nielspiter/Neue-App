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
/// Gemessen wird nur eine Fläche auf Mundhöhe, die gleichmäßig hell und deutlich farbloser als die Haut ist. Ein Fenster im
/// Hintergrund ist oft das Hellste im Bild, liegt aber nicht an der Wange. Findet sich kein Blatt, gibt es keine Aussage
/// (`nil`): Das heißt „nicht gemessen“, nie „neutral“.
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
        guard mouth.width > 0.05, let paper = paper(in: grid, mouth: mouth) else { return nil }
        let warmth = median(paper.map(\.warmth))
        let cast = cast(of: warmth)
        let burnt = Double(paper.filter { $0.green >= clipLevel }.count) / Double(paper.count)
        if cast == .neutral, burnt >= 0.3 { return Result(warmth: warmth, cast: .clipped) }
        return Result(warmth: warmth, cast: cast)
    }

    /// Von der Wange nach außen, auf beiden Seiten: die nächstgelegene Fläche, die wie Papier aussieht.
    private static func paper(in grid: ColorGrid, mouth: CGRect) -> [ColorGrid.Cell]? {
        let width = Double(mouth.width), middleY = Double(mouth.midY)
        let boxWidth = max(width * 0.3, 2.5 / Double(grid.side))
        /// Ein Maß in Mundbreiten, auf die Bildhöhe umgerechnet.
        let tall = width * grid.aspect
        guard let skin = skinChroma(in: grid, mouth: mouth, tall: tall) else { return nil }
        for step in 0...6 {
            let gap = width * (0.15 + 0.2 * Double(step))
            var found: [[ColorGrid.Cell]] = []
            for lift in [0, -0.3, 0.3] {
                let top = middleY + tall * (lift - 0.15), bottom = top + tall * 0.3
                guard bottom > top else { continue }
                let left = Double(mouth.minX) - gap, right = Double(mouth.maxX) + gap
                let sides = [grid.area(x: min(left - boxWidth, left)...left, y: top...bottom),
                             grid.area(x: right...(right + boxWidth), y: top...bottom)]
                found += sides.filter { isPaper($0, skin: skin) }
                if !found.isEmpty { break }
            }
            // Beide Seiten gleich nah: die hellere, denn weißes Papier ist heller als eine Wand.
            if let best = found.max(by: { mean($0.map(\.luma)) < mean($1.map(\.luma)) }) { return best }
        }
        return nil
    }

    /// Nase und Haut über der Oberlippe: dort liegt nie das Blatt.
    private static func skinChroma(in grid: ColorGrid, mouth: CGRect, tall: Double) -> Double? {
        let bottom = Double(mouth.minY) - tall * 0.2
        let top = max(Double(mouth.minY) - tall * 0.6, 0)
        guard bottom - top > 1.5 / Double(grid.side) else { return nil }
        let half = Double(mouth.width) * 0.15, middle = Double(mouth.midX)
        let cells = grid.area(x: max(middle - half, 0)...min(middle + half, 1), y: top...bottom)
        return cells.isEmpty ? nil : median(cells.map(\.chroma))
    }

    private static func isPaper(_ cells: [ColorGrid.Cell], skin: Double) -> Bool {
        guard cells.count >= 4 else { return false }
        let luma = cells.map(\.luma), middle = mean(luma)
        let spread = mean(luma.map { ($0 - middle) * ($0 - middle) }).squareRoot()
        return middle > minimumLuma && spread < 0.05 && median(cells.map(\.chroma)) < skin - 0.1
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
