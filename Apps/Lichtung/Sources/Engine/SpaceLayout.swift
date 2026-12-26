import CoreGraphics
import Foundation

/// Rechnung zum Feld: Fläche ist Speicherplatz. Nur Rechtecke aus Bytes, ohne Ansicht, damit sie sich prüfen lässt.
enum SpaceLayout {
    static let gap: CGFloat = 3
    /// Kleinste Breite einer Fläche in der oberen Reihe und im Streifen (Platz für ihre Beschriftung), kleinste Höhe des Streifens.
    /// Sehr kleine Bereiche sind darum größer gezeichnet, als sie sind; ihr Betrag steht immer daneben.
    static let minTop: CGFloat = 132
    static let minStrip: CGFloat = 112
    static let minStripHeight: CGFloat = 64

    /// Teilt eine Länge nach Werten auf. Was zu klein würde, bekommt `minimum`; dafür geben die anderen anteilig ab.
    static func split(_ values: [Double], length: CGFloat, minimum: CGFloat) -> [CGFloat] {
        guard !values.isEmpty else { return [] }
        let count = CGFloat(values.count)
        guard minimum * count < length else { return values.map { _ in length / count } }
        var small = Set<Int>()
        while true {
            let free = values.indices.filter { !small.contains($0) }
            let sum = free.reduce(0.0) { $0 + max(0, values[$1]) }
            let room = length - minimum * CGFloat(small.count)
            func share(_ i: Int) -> CGFloat { sum > 0 ? room * CGFloat(max(0, values[i]) / sum) : room / CGFloat(max(1, free.count)) }
            let tooSmall = free.filter { share($0) < minimum }
            if tooSmall.isEmpty || tooSmall.count == free.count {
                return values.indices.map { small.contains($0) ? minimum : share($0) }
            }
            small.formUnion(tooSmall)
        }
    }

    /// Flächen der Bereiche, größter zuerst: die zwei größten nebeneinander, die übrigen als Streifen darunter.
    static func areas(_ bytes: [Int64], in size: CGSize, gap: CGFloat = SpaceLayout.gap) -> [CGRect] {
        guard !bytes.isEmpty, size.width > 0, size.height > 0 else { return [] }
        let values = bytes.map { Double(max(0, $0)) }
        // Mit einer Lücke mehr rechnen und sie von jeder Fläche abziehen: So sind alle Lücken gleich, und rechts und unten bleibt keine.
        let width = size.width + gap, height = size.height + gap
        let top = Array(values.prefix(2)), rest = Array(values.dropFirst(2))
        let rows = rest.isEmpty ? [height]
            : split([top.reduce(0, +), rest.reduce(0, +)], length: height, minimum: min(minStripHeight, height / 3))
        var result: [CGRect] = []
        func add(_ part: [Double], y: CGFloat, height: CGFloat, minimum: CGFloat) {
            var x: CGFloat = 0
            for w in split(part, length: width, minimum: min(minimum, width / CGFloat(max(1, part.count)) * 0.8)) {
                result.append(CGRect(x: x, y: y, width: w - gap, height: height - gap))
                x += w
            }
        }
        add(top, y: 0, height: rows[0], minimum: minTop)
        if rows.count > 1 { add(rest, y: rows[0], height: rows[1], minimum: minStrip) }
        return result
    }

    /// Bilder in einer Fläche: das größte oben, die übrigen darunter. Flache Flächen zeigen gleich breite Bilder nebeneinander.
    /// Diese Teilung ist Auswahl, kein Maß.
    static func tiles(_ count: Int, in area: CGRect) -> [CGRect] {
        guard count > 0, area.width > 0, area.height > 0 else { return [] }
        let w = area.width + gap, h = area.height + gap
        func rect(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat) -> CGRect {
            CGRect(x: area.minX + x, y: area.minY + y, width: max(1, width - gap), height: max(1, height - gap))
        }
        if count == 1 { return [rect(0, 0, w, h)] }
        if h < 90 {
            let each = w / CGFloat(count)
            return (0..<count).map { rect(CGFloat($0) * each, 0, each, h) }
        }
        let high = h * (count == 2 ? 0.58 : 0.52), low = h - high
        switch count {
        case 2: return [rect(0, 0, w, high), rect(0, high, w, low)]
        case 3: return [rect(0, 0, w, high), rect(0, high, w / 2, low), rect(w / 2, high, w / 2, low)]
        default:
            return [rect(0, 0, w, high), rect(0, high, w * 0.6, low / 2), rect(0, high + low / 2, w * 0.6, low / 2),
                    rect(w * 0.6, high, w * 0.4, low)]
        }
    }

    /// Wie viele Bilder in eine Fläche passen: lieber wenige, auf denen man etwas erkennt.
    static func tileCount(in area: CGRect) -> Int {
        if area.height < 87 { return max(1, min(4, Int((area.width / 72).rounded(.down)))) }
        return area.width > 220 ? 3 : 2
    }

    // MARK: Große Videos

    /// „Squarified treemap“: Jede Fläche entspricht ihrem Wert und ist möglichst quadratisch. `values` absteigend.
    static func squarify(_ values: [Double], in size: CGSize) -> [CGRect] {
        let total = values.reduce(0, +)
        guard total > 0, size.width > 0, size.height > 0 else { return [] }
        var x: CGFloat = 0, y: CGFloat = 0
        var w = size.width + gap, h = size.height + gap
        let scale = Double(w * h) / total
        var result: [CGRect] = []
        var i = 0
        while i < values.count {
            let side = Double(min(w, h))
            func worst(_ row: [Double]) -> Double {
                let sum = row.reduce(0, +)
                return row.map { max(side * side * $0 / (sum * sum), sum * sum / (side * side * $0)) }.max() ?? 0
            }
            var row = [values[i] * scale]
            var best = worst(row)
            var j = i + 1
            while j < values.count {
                let next = row + [values[j] * scale]
                let quality = worst(next)
                if quality > best { break }
                row = next
                best = quality
                j += 1
            }
            let thickness = CGFloat(row.reduce(0, +) / side)
            var offset: CGFloat = 0
            let upright = w >= h
            for value in row {
                let length = CGFloat(value) / thickness
                let rect = upright ? CGRect(x: x, y: y + offset, width: thickness, height: length)
                    : CGRect(x: x + offset, y: y, width: length, height: thickness)
                result.append(CGRect(x: rect.minX, y: rect.minY, width: max(1, rect.width - gap), height: max(1, rect.height - gap)))
                offset += length
            }
            if upright { x += thickness; w -= thickness } else { y += thickness; h -= thickness }
            i = j
        }
        return result
    }

    /// Feld für höchstens neun Videos. Wird eine Kachel zu klein für ihr Schild, wächst das Feld, und die Seite rollt.
    static func videos(_ bytes: [Int64], width: CGFloat, height: CGFloat = 516) -> (tiles: [CGRect], height: CGFloat) {
        let top = Double(max(1, bytes.max() ?? 1))
        // Neben einem Riesen bliebe ein kleines Video unsichtbar: mindestens ein Zwölftel des größten.
        let values = bytes.map { max(Double($0), top / 12) }
        var high = bytes.count < 4 ? height * 0.6 : height
        while true {
            let tiles = squarify(values, in: CGSize(width: width, height: high))
            if high >= height * 2 || tiles.allSatisfy({ $0.width >= 96 && $0.height >= 62 }) { return (tiles, high) }
            high += 20
        }
    }

    /// Mehr als zwölf Videos: Blöcke zu je neun.
    static func chunks<Item>(_ items: [Item]) -> [[Item]] {
        guard items.count > 12 else { return items.isEmpty ? [] : [items] }
        return stride(from: 0, to: items.count, by: 9).map { Array(items[$0..<min(items.count, $0 + 9)]) }
    }

    /// In Reihen zu je `count`, die letzte darf kürzer sein.
    static func lines<Item>(_ items: [Item], of count: Int) -> [[Item]] {
        guard count > 0 else { return [] }
        return stride(from: 0, to: items.count, by: count).map { Array(items[$0..<min(items.count, $0 + count)]) }
    }

    // MARK: Gelöschtes je Monat

    /// Länge je Monat im selben Maßstab, der größte füllt die Breite. Auch sehr kleine Beträge bleiben als Strich sichtbar.
    static func lengths(_ values: [Int64], width: CGFloat) -> [CGFloat] {
        guard let top = values.max(), top > 0, width > 0 else { return values.map { _ in 0 } }
        return values.map { $0 > 0 ? max(3, width * CGFloat(Double($0) / Double(top))) : 0 }
    }

    // MARK: Strichleiste der großen Zahl

    /// Höchstens so viele Striche zeigt die Strichleiste. So bleibt sie auf jedem iPhone lesbar und schnell gezeichnet.
    static let mostStrokes = 500

    /// Für wie viele Bilder ein Strich steht: fast immer eines, bei sehr vielen Bildern überall gleich viele.
    static func photosPerStroke(_ count: Int) -> Int { max(1, up(count, mostStrokes)) }

    /// Striche eines Bereichs und wie viele davon voll gezeichnet sind. Ist nur ein Teil voll, bleibt von beidem etwas zu sehen.
    static func strokes(_ count: Int, lit: Int, each: Int) -> (all: Int, lit: Int) {
        guard count > 0, each > 0 else { return (0, 0) }
        let all = up(count, each)
        if lit <= 0 { return (all, 0) }
        if lit >= count { return (all, all) }
        let rounded = Int((Double(lit) / Double(each)).rounded())
        return (all, max(1, min(all - 1, rounded)))
    }

    /// Lage der Striche je Bereich: erst nach unten, dann nach rechts, überall derselbe Abstand. So wenige Reihen wie möglich, höchstens vier.
    /// Viele Striche füllen die ganze Breite, wenige stehen links beisammen.
    static func tally(_ counts: [Int], in size: CGSize) -> [[CGRect]] {
        let filled = counts.filter { $0 > 0 }
        guard !filled.isEmpty, size.width > 0, size.height > 0 else { return counts.map { _ in [] } }
        let between: CGFloat = 5, rowGap: CGFloat = 2.5, thickness: CGFloat = 0.62
        let room = max(1, size.width - between * CGFloat(filled.count - 1))
        var rows = 1
        var pitch: CGFloat = 0
        for r in 1...4 {
            rows = r
            let columns = filled.reduce(0) { $0 + up($1, r) }
            // Hinter dem letzten Strich steht keine Lücke mehr.
            pitch = room / (CGFloat(columns) - 1 + thickness)
            if pitch >= 3 { break }
        }
        pitch = min(pitch, 6.4)
        let width = pitch * thickness
        let height = max(1, (size.height - rowGap * CGFloat(rows - 1)) / CGFloat(rows))
        var x: CGFloat = 0
        return counts.map { count in
            guard count > 0 else { return [] }
            let start = x
            x += CGFloat(up(count, rows)) * pitch + between
            return (0..<count).map { n in
                let left = start + CGFloat(n / rows) * pitch
                let top = CGFloat(n % rows) * (height + rowGap)
                return CGRect(x: left, y: top, width: width, height: height)
            }
        }
    }

    /// Aufgerundet geteilt.
    private static func up(_ a: Int, _ b: Int) -> Int { (a + b - 1) / b }

    // MARK: Strichband

    struct Stroke: Equatable {
        let rect: CGRect
        let mark: PassMark
    }

    /// Ein Strich je Bild, nach Bereichen geteilt. Passen nicht alle in eine Reihe, gibt es bis zu `rows` Reihen; reicht auch das nicht,
    /// steht überall gleich ein Strich für mehrere Bilder. `slots` = Fläche je Bereich, nie schmaler als 44.
    static func band(_ sections: [[PassMark]], in size: CGSize, rows: Int = 1, maxPitch: CGFloat = 9) -> (strokes: [Stroke], slots: [CGRect]) {
        let counts = sections.map(\.count)
        guard let most = counts.max(), most > 0, size.width > 0, size.height > 0 else { return ([], []) }
        let between: CGFloat = 10, minPitch: CGFloat = 2.3, rowGap: CGFloat = 3
        var x: CGFloat = 0
        var slots: [CGRect] = []
        for w in split(counts.map(Double.init), length: size.width + between, minimum: counts.count > 1 ? 44 + between : 0) {
            slots.append(CGRect(x: x, y: 0, width: max(1, w - between), height: size.height))
            x += w
        }
        // So wenige Bilder je Strich und so wenige Reihen wie möglich.
        var each = 1, lines = 1
        var pitch: CGFloat = 0
        while true {
            for r in 1...max(1, rows) {
                lines = r
                pitch = zip(slots, counts).map { $0.width / CGFloat(max(1, up(up($1, each), r))) }.min() ?? 0
                if pitch >= minPitch { break }
            }
            if pitch >= minPitch || each >= most { break }
            each += 1
        }
        let isDense = pitch < maxPitch
        // Jeder Abschnitt füllt seine Fläche, der Abstand der Striche bleibt dabei fast gleich.
        let widest = min(maxPitch, pitch * 1.35)
        pitch = min(pitch, maxPitch)
        let width = min(4, max(1, pitch * 0.62))
        let height = (size.height - rowGap * CGFloat(lines - 1)) / CGFloat(lines)
        var strokes: [Stroke] = []
        for (i, section) in sections.enumerated() {
            let marks = PassMark.strokes(section, limit: up(section.count, each))
            let columns = up(marks.count, lines)
            let step = min(widest, slots[i].width / CGFloat(max(1, columns)))
            // Der letzte Bereich schließt rechts bündig ab.
            let isLast = i > 0 && i == sections.count - 1 && isDense
            let start = isLast ? slots[i].maxX - CGFloat(max(0, columns - 1)) * step - width : slots[i].minX
            for (n, mark) in marks.enumerated() {
                strokes.append(Stroke(rect: CGRect(x: start + CGFloat(n / lines) * step, y: CGFloat(n % lines) * (height + rowGap),
                                                   width: width, height: height), mark: mark))
            }
        }
        return (strokes, slots)
    }
}

/// Ausschnitt eines Bildes: Es füllt den Rahmen, und das Motiv bleibt darin.
enum PhotoCrop {
    static let center = CGPoint(x: 0.5, y: 0.5)
    /// Screenshots: Das Wichtige steht oben, aber unter der Statusleiste.
    static let screenshot = CGPoint(x: 0.5, y: 0.25)
    /// Breite zu Höhe einer Vorschau, die ein Ticket ganz zeigt.
    static let ticket: CGFloat = 100.0 / 130.0

    /// Lage des ganzen Bildes im Rahmen. `focus` = Mitte des Motivs, von oben links, 0 bis 1.
    static func place(_ image: CGSize, in frame: CGSize, focus: CGPoint) -> CGRect {
        guard image.width > 0, image.height > 0, frame.width > 0, frame.height > 0 else { return CGRect(origin: .zero, size: frame) }
        let scale = max(frame.width / image.width, frame.height / image.height)
        let size = CGSize(width: image.width * scale, height: image.height * scale)
        func start(_ frame: CGFloat, _ length: CGFloat, _ focus: CGFloat) -> CGFloat { min(0, max(frame - length, frame / 2 - focus * length)) }
        return CGRect(x: start(frame.width, size.width, focus.x), y: start(frame.height, size.height, focus.y), width: size.width, height: size.height)
    }

    /// Fällt so viel weg, dass sich die Suche nach dem Motiv lohnt?
    static func cutsMuch(_ image: CGSize, in frame: CGSize) -> Bool {
        let placed = place(image, in: frame, focus: center)
        return placed.width > frame.width * 1.15 || placed.height > frame.height * 1.15
    }
}

/// Ein Strich im Strichband ist immer ein Bild: `stays` schwarz, bleibt; `goes` rot, kann weg oder ist vorgemerkt; `open` kurz und grau,
/// noch nicht entschieden.
enum PassMark: Equatable {
    case stays, goes, open

    /// Bei vielen Bildern steht ein Strich für mehrere: offen, solange eines davon offen ist, sonst rot, wenn eines geht.
    static func strokes(_ marks: [PassMark], limit: Int) -> [PassMark] {
        guard limit > 0, marks.count > limit else { return marks }
        return (0..<limit).map { i in
            let part = marks[(i * marks.count / limit)..<((i + 1) * marks.count / limit)]
            if part.contains(.open) { return .open }
            return part.contains(.goes) ? .goes : .stays
        }
    }
}
