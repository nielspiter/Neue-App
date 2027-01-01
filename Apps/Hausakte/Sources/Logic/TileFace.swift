import UIKit

/// Ruhiges, flaches Bild einer Mappe in der neuen Gestaltung von „Akte“: nur der Kopf des Papiers, groß genug zum Lesen. Ausweis: kleines
/// Passfoto neben der Aufschrift. Karte ohne Foto: ihre Aufschrift ohne Rahmen. Brief: Firmenzeichen oder Titel allein. Kleintext bleibt
/// weg, angeschnitten ist nichts. Gemessen wird nur am Bild, auf dem Gerät.
enum TileFace {
    /// Bildpunkte, rund drei je Punkt.
    static let size = CGSize(width: 560, height: 236)
    static let ratio: CGFloat = 236.0 / 560.0
    /// Höhe des Passfotos im Bild.
    static let photoHeight: CGFloat = 148
    private static let side: CGFloat = 40
    /// Schmaler Rand für Aufschriften: So bleiben auch lange Namen lesbar.
    private static let margin: CGFloat = 32

    static func cut(_ page: UIImage) -> UIImage? {
        guard let cg = page.cgImage, let gray = PaperHead.measured(cg) else { return nil }
        if let card = PaperHead.card(gray.values, cols: gray.cols, rows: gray.rows) {
            if let photo = PaperFeature.photo(gray.values, cols: gray.cols, card: card),
               let heading = PaperFeature.heading(gray.values, cols: gray.cols, card: card, photo: photo),
               let image = pass(cg, cols: gray.cols, photo: photo, heading: heading) { return image }
            let corner = cardArea(gray.values, cols: gray.cols, rows: gray.rows, card: card)
            if let heading = cardHeading(gray.values, cols: gray.cols, area: corner),
               let image = sign(cg, gray: gray, title: heading) { return image }
            return strip(cg, cols: gray.cols, area: corner)
        }
        if let title = PaperFeature.title(gray.values, cols: gray.cols, rows: gray.rows),
           let image = sign(cg, gray: gray, title: title) { return image }
        // Blatt ohne deutlichen Titel: sein oberer Rand, unten zwischen zwei Zeilen abgeschnitten.
        var area = PaperHead.crop(gray.values, cols: gray.cols, rows: gray.rows)
        let top = Int(area.minY), high = Int(area.width * ratio)
        let columns = max(0, Int(area.minX))..<min(gray.cols, Int(area.maxX))
        let end = gap(from: min(gray.rows, top + high), to: top + high / 3) { row in
            isCalmRow(gray.values, cols: gray.cols, row: row, columns, tolerance: 0)
        }
        area.size.height = CGFloat((end ?? top + high) - top)
        return strip(cg, cols: gray.cols, area: area)
    }

    // MARK: Messen

    /// Aufschrift einer Karte ohne Foto: die ersten dicht stehenden Zeilen in `area`, links. Rahmenlinien und Angaben rechts daneben zählen
    /// nicht. Alles in Bildpunkten von `gray`.
    static func cardHeading(_ gray: [UInt8], cols: Int, area: CGRect) -> CGRect? {
        let columns = Int(area.minX)..<Int(area.maxX), rows = Int(area.minY)..<Int(area.maxY)
        guard cols > 0, columns.count > 40, rows.count > 20, columns.lowerBound >= 0, columns.upperBound <= cols, rows.lowerBound >= 0,
              rows.upperBound * cols <= gray.count else { return nil }
        let wide = columns.count, high = rows.count
        var values: [Int] = []
        values.reserveCapacity(wide * high)
        for row in rows { for column in columns { values.append(Int(gray[row * cols + column])) } }
        let ground = values.sorted()[values.count / 2]
        var ink: [Bool] = values.map { abs($0 - ground) > 40 }

        // Rahmen: lange durchgehende Linien samt ihrem weichen Rand, auch blasse. Die Karte liegt leicht schief, darum zwei Bildpunkte mehr.
        let faint: [Bool] = values.map { abs($0 - ground) > 18 }
        func longest(from start: Int, step: Int, count: Int) -> Int {
            var best = 0, run = 0
            for place in 0..<count {
                run = faint[start + place * step] ? run + 1 : 0
                best = max(best, run)
            }
            return best
        }
        let ruledColumns = (0..<wide).filter { longest(from: $0, step: wide, count: high) * 100 > high * 35 }
        let ruledRows = (0..<high).filter { longest(from: $0 * wide, step: 1, count: wide) * 100 > wide * 25 }
        for index in ink.indices where ink[index] {
            let x = index % wide, y = index / wide
            if ruledColumns.contains(where: { abs($0 - x) <= 2 }) || ruledRows.contains(where: { abs($0 - y) <= 2 }) { ink[index] = false }
        }

        // Zeilen von oben; die Aufschrift endet an der ersten Lücke, die höher ist als eine Zeile.
        let filled: [Bool] = (0..<high).map { y in ink[(y * wide)..<((y + 1) * wide)].contains(true) }
        var lines: [Range<Int>] = []
        var start: Int?
        for y in 0...high {
            if y < high, filled[y] {
                if start == nil { start = y }
            } else if let from = start {
                if y - from >= 6 { lines.append(from..<y) }
                start = nil
            }
        }
        guard let first = lines.first else { return nil }
        var bottom = first.upperBound
        for line in lines.dropFirst() {
            guard line.lowerBound - bottom <= first.count else { break }
            bottom = line.upperBound
        }

        // Von links bis zur ersten breiten Lücke.
        let used: [Bool] = (0..<wide).map { x in (first.lowerBound..<bottom).contains { y in ink[y * wide + x] } }
        guard let left = used.firstIndex(of: true) else { return nil }
        let limit = max(8, first.count * 3 / 2)
        var right = left
        for x in left..<wide where used[x] {
            if x - right > limit { break }
            right = x
        }
        let found = CGRect(x: columns.lowerBound + left, y: rows.lowerBound + first.lowerBound, width: right - left + 1, height: bottom - first.lowerBound)
        return found.width >= 40 && found.height <= 80 && found.width > found.height ? found : nil
    }

    /// Karte ohne Foto: ihre obere linke Ecke, rechts und unten zwischen zwei Angaben abgeschnitten.
    static func cardArea(_ gray: [UInt8], cols: Int, rows: Int, card: CGRect) -> CGRect {
        let inner = card.insetBy(dx: card.width * 0.012, dy: card.width * 0.012)
        guard cols > 0, gray.count >= cols * rows, inner.width > 40, inner.height > 20 else { return .zero }
        let left = Int(inner.minX), top = Int(inner.minY)
        let widest = min(cols, left + Int(inner.width * 0.45)), narrowest = left + Int(inner.width * 0.3)
        let depth = min(rows, top + Int(CGFloat(widest - left) * ratio))
        let right = gap(from: widest, to: narrowest) { column in
            var values: [UInt8] = []
            for row in top..<depth { values.append(gray[row * cols + column]) }
            return isCalm(values, tolerance: 3)
        } ?? widest
        let high = Int(CGFloat(right - left) * ratio)
        let lowest = min(rows, top + high)
        let bottom = gap(from: lowest, to: top + high / 3) { row in
            isCalmRow(gray, cols: cols, row: row, left..<right, tolerance: 8)
        } ?? lowest
        return CGRect(x: left, y: top, width: right - left, height: max(bottom - top, 1))
    }

    /// Ende der letzten fünf leeren Zeilen oder Spalten hintereinander.
    private static func gap(from end: Int, to start: Int, isBlank: (Int) -> Bool) -> Int? {
        var count = 0
        for index in stride(from: end - 1, through: start, by: -1) {
            count = isBlank(index) ? count + 1 : 0
            if count == 5 { return index + 5 }
        }
        return nil
    }

    private static func isCalmRow(_ gray: [UInt8], cols: Int, row: Int, _ columns: Range<Int>, tolerance: Int) -> Bool {
        guard row >= 0, !columns.isEmpty, (row + 1) * cols <= gray.count else { return false }
        return isCalm(Array(gray[(row * cols + columns.lowerBound)..<(row * cols + columns.upperBound)]), tolerance: tolerance)
    }

    /// Eine Farbe; `tolerance` Bildpunkte dürfen abweichen (Linien quer dazu).
    private static func isCalm(_ values: [UInt8], tolerance: Int) -> Bool {
        guard !values.isEmpty else { return false }
        let ground = Int(values.sorted()[values.count / 2])
        return values.filter { abs(Int($0) - ground) > 24 }.count <= tolerance
    }

    // MARK: Zeichnen

    /// Dieser Ausschnitt in voller Breite und mittig; darüber und darunter läuft das Papier leer weiter.
    private static func strip(_ page: CGImage, cols: Int, area: CGRect) -> UIImage? {
        guard area.width > 0, area.height > 0 else { return nil }
        let unit = SheetGeometry.width / CGFloat(cols), scale = size.width / area.width
        let high = min(area.height * scale, size.height), begin = ((size.height - high) / 2).rounded()
        let x = area.minX * unit, wide = area.width * unit
        let from = area.minY * unit, to = area.maxY * unit
        return picture(.white) {
            let above = CGRect(x: 0, y: 0, width: size.width, height: begin + 1)
            PaperHead.draw(page, x: x, width: wide, from: from, to: from + 1, in: above)
            let below = CGRect(x: 0, y: begin + high - 1, width: size.width, height: size.height - begin - high + 1)
            PaperHead.draw(page, x: x, width: wide, from: max(0, to - 1), to: to, in: below)
            PaperHead.draw(page, x: x, width: wide, from: from, to: to, in: CGRect(x: 0, y: begin, width: size.width, height: high))
        }
    }

    /// Links das Passfoto klein, daneben die Aufschrift der Karte.
    private static func pass(_ page: CGImage, cols: Int, photo: CGRect, heading: CGRect) -> UIImage? {
        // Platz für Zeichen über den Buchstaben („É“).
        let lift = max(4, heading.height * 0.35)
        let area = CGRect(x: heading.minX - 4, y: heading.minY - lift, width: heading.width + 8, height: heading.height + 2 * lift)
        guard let ground = tone(page, cols: cols, area: CGRect(x: area.minX, y: area.minY, width: area.width, height: 3)) else { return nil }
        let unit = SheetGeometry.width / CGFloat(cols)
        let wide = photo.width * photoHeight / photo.height
        let begin = side + wide + 26
        let room = size.width - begin - 30
        guard room > 0 else { return nil }
        let scale = min(room / area.width, 64 / area.height)
        let high = area.height * scale
        return picture(ground) {
            let face = CGRect(x: side, y: (size.height - photoHeight) / 2, width: wide, height: photoHeight)
            PaperHead.draw(page, x: photo.minX * unit, width: photo.width * unit, from: photo.minY * unit, to: photo.maxY * unit, in: face)
            let words = CGRect(x: begin, y: (size.height - high) / 2, width: area.width * scale, height: high)
            PaperHead.draw(page, x: area.minX * unit, width: area.width * unit, from: area.minY * unit, to: area.maxY * unit, in: words)
        }
    }

    /// Firmenzeichen oder Aufschrift allein auf der Farbe ihres Papiers.
    private static func sign(_ page: CGImage, gray: PaperHead.Gray, title: CGRect) -> UIImage? {
        let cols = gray.cols
        let area = clear(gray.values, cols: cols, rows: gray.rows, around: title)
        let edge = CGRect(x: area.minX, y: area.minY, width: area.width, height: 3)
        guard area.width > 0, area.height > 0, let ground = tone(page, cols: cols, area: edge) else { return nil }
        let unit = SheetGeometry.width / CGFloat(cols)
        let scale = min((size.width - 2 * margin) / area.width, 92 / area.height)
        let high = area.height * scale
        let target = CGRect(x: margin, y: (size.height - high) / 2, width: area.width * scale, height: high)
        return picture(ground) {
            PaperHead.draw(page, x: area.minX * unit, width: area.width * unit, from: area.minY * unit, to: area.maxY * unit, in: target)
        }
    }

    /// Bis zu vier Bildpunkte Luft um die Schrift, oben und unten nur, solange dort nichts steht: Keine Nachbarzeile ragt herein.
    static func clear(_ gray: [UInt8], cols: Int, rows: Int, around title: CGRect) -> CGRect {
        let page = CGRect(x: 0, y: 0, width: cols, height: rows)
        let wide = title.insetBy(dx: -4, dy: 0).intersection(page)
        guard !wide.isNull, wide.width >= 1, wide.height >= 1 else { return .zero }
        let columns = Int(wide.minX)..<Int(wide.maxX)
        var top = Int(wide.minY), bottom = Int(wide.maxY)
        for _ in 0..<4 {
            if isCalmRow(gray, cols: cols, row: top - 1, columns, tolerance: 0) { top -= 1 }
            if isCalmRow(gray, cols: cols, row: bottom, columns, tolerance: 0) { bottom += 1 }
        }
        return CGRect(x: wide.minX, y: CGFloat(top), width: wide.width, height: CGFloat(bottom - top))
    }

    private static func piece(_ page: CGImage, cols: Int, area: CGRect) -> CGImage? {
        let pixel = CGFloat(page.width) / CGFloat(cols)
        let place = CGRect(x: area.minX * pixel, y: area.minY * pixel, width: area.width * pixel, height: area.height * pixel).integral
        let inside = place.intersection(CGRect(x: 0, y: 0, width: page.width, height: page.height))
        return inside.isEmpty ? nil : page.cropping(to: inside)
    }

    /// Farbe des Papiers an dieser Stelle.
    private static func tone(_ page: CGImage, cols: Int, area: CGRect) -> UIColor? {
        guard let cut = piece(page, cols: cols, area: area) else { return nil }
        guard let found = QuoteLocator.ground(of: UIImage(cgImage: cut)), found.count == 3 else { return nil }
        return UIColor(red: found[0], green: found[1], blue: found[2], alpha: 1)
    }

    private static func picture(_ ground: UIColor, _ content: () -> Void) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: size, format: format).image { ctx in
            ground.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
            content()
        }
    }
}
