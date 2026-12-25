import CoreGraphics

/// Breite und Lage der Streifen einer Leiste (getestet).
struct RailLayout: Equatable {
    /// Linke Kante und Breite je Streifen.
    let frames: [ClosedRange<CGFloat>]

    init(count: Int, width: CGFloat, wide: Int? = nil, wideWidth: CGFloat = 0) {
        guard count > 0, width > 0 else {
            frames = []
            return
        }
        var normal = width / CGFloat(count)
        if wide != nil, count > 1 { normal = max(0, (width - wideWidth) / CGFloat(count - 1)) }
        var result: [ClosedRange<CGFloat>] = []
        var x: CGFloat = 0
        for index in 0..<count {
            let own = index == wide ? max(wideWidth, 0) : normal
            result.append(x...(x + own))
            x += own
        }
        frames = result
    }
}

/// Streifen mit waagrechten Namen: je drei (bei sehr großer Schrift sechs) hängen übereinander in einer Bahn. Jede hintere Lage schaut links bis oben hervor
/// und reicht weiter nach unten; auf ihrem sichtbaren Ende steht der Name (getestet).
struct LayerLayout: Equatable {
    struct Piece: Equatable {
        let x: CGFloat
        let width: CGFloat
        let length: CGFloat
        /// 0 = ganz vorn.
        let depth: Int
    }

    /// Lage je Streifen, in der Reihenfolge der Farben.
    let pieces: [Piece]

    /// So viel schaut von der Lage dahinter links hervor.
    static let inset: CGFloat = 6
    /// Ende je Lage als Anteil der Höhe, von Bahn zu Bahn versetzt.
    private static let ends: [[CGFloat]] = [[0.27, 0.63, 1], [0.38, 0.70, 1], [0.31, 0.65, 1], [0.42, 0.73, 1]]

    /// `drops`: verlängerte Streifen mit ganzer Länge; sie hängen in ihrer Bahn ganz hinten und verdecken so keinen Namen.
    /// `stagger`: erste Bahn, wenn mehrere Leisten nebeneinander hängen.
    init(count: Int, width: CGFloat, height: CGFloat, drops: [Int: CGFloat] = [:], stagger: Int = 0, perColumn: Int = 3) {
        guard count > 0, width > 0, perColumn > 0 else {
            pieces = []
            return
        }
        let columns = (count + perColumn - 1) / perColumn
        let columnWidth = width / CGFloat(columns)
        var result = [Piece](repeating: Piece(x: 0, width: 0, length: 0, depth: 0), count: count)
        for column in 0..<columns {
            let first = column * perColumn
            let members = Array(first..<min(first + perColumn, count))
            let order = members.filter { drops[$0] == nil } + members.filter { drops[$0] != nil }
            let shares = perColumn == 3 ? Self.ends[(column + stagger) % Self.ends.count]
                : (1...perColumn).map { CGFloat($0) / CGFloat(perColumn) }
            for (depth, index) in order.enumerated() {
                // Die hinterste Lage reicht immer bis zur vollen Höhe.
                let behind = order.count - 1 - depth
                let share = shares[perColumn - 1 - behind]
                let shift = CGFloat(behind) * Self.inset
                result[index] = Piece(x: CGFloat(column) * columnWidth + shift, width: columnWidth - shift,
                                      length: max(height * share, drops[index] ?? 0), depth: depth)
            }
        }
        pieces = result
    }
}

/// Vier Hauptfarben hängen als breite Bahnen, die übrigen als schmale, kurze Streifen davor (getestet).
struct MainLayout: Equatable {
    /// Lage je Streifen, in der Reihenfolge der Farben. Vorn (0) die schmalen, dahinter (1) die Hauptfarben.
    let pieces: [LayerLayout.Piece]

    /// Leicht versetzte Enden, damit die Streifen hängen und keine Tabelle bilden.
    private static let ends: [CGFloat] = [0.94, 1, 0.9, 0.97]
    private static let short: [CGFloat] = [0.21, 0.25]

    /// `main`: Lage der Hauptfarben, aufsteigend. `drops`: verlängerte Hauptfarben mit ganzer Länge.
    init(count: Int, width: CGFloat, height: CGFloat, main: [Int], drops: [Int: CGFloat] = [:]) {
        guard count > main.count, !main.isEmpty, width > 0 else {
            pieces = []
            return
        }
        let wide = width / CGFloat(main.count)
        let narrow = width / CGFloat(count - main.count)
        var column = 0
        var place = 0
        var result: [LayerLayout.Piece] = []
        for index in 0..<count {
            if main.contains(index) {
                let length = max(height * Self.ends[column % Self.ends.count], drops[index] ?? 0)
                result.append(LayerLayout.Piece(x: CGFloat(column) * wide, width: wide, length: length, depth: 1))
                column += 1
            } else {
                let length = height * Self.short[place % Self.short.count]
                result.append(LayerLayout.Piece(x: CGFloat(place) * narrow, width: narrow, length: length, depth: 0))
                place += 1
            }
        }
        pieces = result
    }
}

/// Wo die Fotos neben den Farbbändern liegen: möglichst mittig an ihrem Band, nie übereinander (getestet).
enum PinLayout {
    /// Oberkanten der Fotos. `rows` ist aufsteigend sortiert, je Band höchstens ein Foto.
    static func tops(rows: [Int], rowHeight: CGFloat, photo: CGFloat, gap: CGFloat, total: CGFloat) -> [CGFloat] {
        let pitch = photo + gap
        // Wunschlage ohne den nötigen Abstand; danach muss die Folge nur noch steigen.
        let wishes = rows.enumerated().map { index, row in
            (CGFloat(row) + 0.5) * rowHeight - photo / 2 - CGFloat(index) * pitch
        }
        var blocks: [(sum: CGFloat, count: Int)] = []
        for wish in wishes {
            blocks.append((sum: wish, count: 1))
            while blocks.count > 1 {
                let last = blocks[blocks.count - 1]
                let before = blocks[blocks.count - 2]
                guard before.sum / CGFloat(before.count) > last.sum / CGFloat(last.count) else { break }
                blocks.removeLast(2)
                blocks.append((sum: before.sum + last.sum, count: before.count + last.count))
            }
        }
        let highest = max(0, total - photo - CGFloat(max(rows.count - 1, 0)) * pitch)
        var result: [CGFloat] = []
        for block in blocks {
            let place = min(max(0, block.sum / CGFloat(block.count)), highest)
            for _ in 0..<block.count { result.append(place + CGFloat(result.count) * pitch) }
        }
        return result
    }

    /// Welche Bänder ein Foto bekommen: `candidates` in der Reihenfolge ihrer Wichtigkeit. Ein Band fällt weg, wenn sein Foto
    /// oder ein schon gewähltes dadurch zu weit von seinem Band wegrutschen würde.
    static func fitting(_ candidates: [Int], rowHeight: CGFloat, photo: CGFloat, gap: CGFloat, total: CGFloat) -> [Int] {
        var chosen: [Int] = []
        for row in candidates where !chosen.contains(row) {
            let next = (chosen + [row]).sorted()
            // Alle Fotos zusammen müssen in den Streifen passen, sonst ragte das letzte unten hinaus.
            guard CGFloat(next.count) * (photo + gap) - gap <= total else { continue }
            let places = tops(rows: next, rowHeight: rowHeight, photo: photo, gap: gap, total: total)
            let isClose = zip(next, places).allSatisfy { row, top in
                abs(top + photo / 2 - (CGFloat(row) + 0.5) * rowHeight) <= photo / 2 + 1
            }
            if isClose { chosen = next }
        }
        return chosen
    }
}

/// Lage des Prüffotos: füllt die Fläche und rückt zur Seite, wenn die gemessene Stelle sonst unter dem Streifen läge (getestet).
struct CheckLayout: Equatable {
    let imageFrame: CGRect
    /// Gemessene Stelle in der Fläche.
    let spot: CGPoint

    /// Halber Messkreis plus etwas Luft bis zum Streifen.
    static let clearance: CGFloat = 26
    /// Unter der Leiste liegende Oberkante, die für den Kreis frei bleiben soll.
    static let topRoom: CGFloat = 60

    init(image: CGSize, view: CGSize, spot place: CGPoint, strip: ClosedRange<CGFloat>?) {
        guard image.width > 0, image.height > 0, view.width > 0, view.height > 0 else {
            imageFrame = CGRect(origin: .zero, size: view)
            spot = CGPoint(x: view.width / 2, y: view.height / 2)
            return
        }
        let px = min(max(place.x, 0.001), 0.999)
        let py = min(max(place.y, 0.001), 0.999)
        var scale = max(view.width / image.width, view.height / image.height)
        let most = scale * 1.6
        var x = (view.width - image.width * scale) / 2
        let natural = x + px * image.width * scale
        if let strip, natural > strip.lowerBound - Self.clearance, natural < strip.upperBound + Self.clearance {
            let sides = [strip.lowerBound - Self.clearance - 4, strip.upperBound + Self.clearance + 4]
                .filter { $0 >= Self.clearance && $0 <= view.width - Self.clearance }
            /// Nötige Vergrößerung, damit das Foto die Fläche auch verschoben noch füllt.
            func need(_ target: CGFloat) -> CGFloat {
                max(scale, target / (px * image.width), (view.width - target) / ((1 - px) * image.width))
            }
            let best = sides.min { first, second in
                let a = need(first), b = need(second)
                return a == b ? abs(first - natural) < abs(second - natural) : a < b
            }
            if let best {
                scale = min(need(best), most)
                x = best - px * image.width * scale
            }
        }
        let size = CGSize(width: image.width * scale, height: image.height * scale)
        x = min(0, max(view.width - size.width, x))
        var y = (view.height - size.height) / 2
        let height = y + py * size.height
        let wanted = min(max(height, Self.topRoom), view.height - Self.clearance)
        y = min(0, max(view.height - size.height, y + wanted - height))
        imageFrame = CGRect(x: x, y: y, width: size.width, height: size.height)
        spot = CGPoint(x: x + px * size.width, y: y + py * size.height)
    }

    /// Angetippte Stelle als Anteil des Fotos (0 bis 1).
    func place(at point: CGPoint) -> CGPoint {
        CGPoint(x: min(max((point.x - imageFrame.minX) / max(imageFrame.width, 1), 0), 1),
                y: min(max((point.y - imageFrame.minY) / max(imageFrame.height, 1), 0), 1))
    }
}
