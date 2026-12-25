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

    // MARK: Gelöschtes je Monat

    /// `values` = frühere Monate (ältester zuerst, höchstens fünf), `current` = laufender Monat. Er liegt unten in der letzten Fläche.
    static func months(_ values: [Int64], current: Int64, in size: CGSize) -> (past: [CGRect], current: CGRect?) {
        guard !values.isEmpty else {
            return ([], current > 0 ? CGRect(origin: .zero, size: size) : nil)
        }
        var numbers = values.map { Double(max(0, $0)) }
        numbers[numbers.count - 1] += Double(max(0, current))
        let width = size.width + gap, height = size.height + gap
        // Nie mehr als drei nebeneinander, sonst passt der Betrag nicht hinein.
        let first = numbers.count > 3 ? (numbers.count + 1) / 2 : numbers.count
        let rows = [Array(numbers.prefix(first)), Array(numbers.dropFirst(first))].filter { !$0.isEmpty }
        let heights = split(rows.map { $0.reduce(0, +) }, length: height, minimum: height * 0.42)
        var result: [CGRect] = []
        var y: CGFloat = 0
        for (row, h) in zip(rows, heights) {
            var x: CGFloat = 0
            for w in split(row, length: width, minimum: min(88, width / CGFloat(row.count) * 0.9)) {
                result.append(CGRect(x: x, y: y, width: w - gap, height: h - gap))
                x += w
            }
            y += h
        }
        guard current > 0, let last = result.last, let whole = numbers.last, whole > 0 else { return (result, nil) }
        // Über dem laufenden Monat bleiben 50 Punkt für Name und Betrag des vorigen.
        let room = last.height - gap
        let h = min(max(10, room * CGFloat(Double(current) / whole)), max(10, room - 50))
        result[result.count - 1].size.height = room - h
        return (result, CGRect(x: last.minX, y: last.maxY - h, width: last.width, height: h))
    }
}

/// Ausschnitt eines Bildes: Es füllt den Rahmen, und das Motiv bleibt darin.
enum PhotoCrop {
    static let center = CGPoint(x: 0.5, y: 0.5)
    /// Screenshots: Das Wichtige steht oben, aber unter der Statusleiste.
    static let screenshot = CGPoint(x: 0.5, y: 0.25)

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

/// Ein Strich je Bild des Monats, in der Reihenfolge des Durchgangs.
enum PassMark: Equatable {
    case stays, goes, open

    /// Anteil als Striche, höchstens hundert: `part` in Blau, der Rest offen. Ganz leer oder voll nur, wenn es so ist.
    static func share(_ part: Int, of whole: Int) -> [PassMark] {
        guard whole > 0 else { return [] }
        let count = min(whole, 100), value = min(max(0, part), whole)
        var on = Int((Double(value) * Double(count) / Double(whole)).rounded())
        if value > 0 { on = max(1, on) }
        if value < whole { on = min(count - 1, on) }
        return (0..<count).map { $0 < on ? .goes : .open }
    }

    /// Bei vielen Bildern steht ein Strich für mehrere: offen, solange eines davon offen ist, sonst blau, wenn eines geht.
    static func strokes(_ marks: [PassMark], limit: Int) -> [PassMark] {
        guard limit > 0, marks.count > limit else { return marks }
        return (0..<limit).map { i in
            let part = marks[(i * marks.count / limit)..<((i + 1) * marks.count / limit)]
            if part.contains(.open) { return .open }
            return part.contains(.goes) ? .goes : .stays
        }
    }
}
