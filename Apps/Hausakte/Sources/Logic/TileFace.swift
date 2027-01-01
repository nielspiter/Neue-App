import UIKit

/// Ruhiges, flaches Bild einer Mappe in der neuen Gestaltung von „Akte“: nur der Kopf des Papiers, groß genug zum Lesen. Ausweis: kleines
/// Passfoto neben der Aufschrift. Brief: farbiges Firmenzeichen oder Titel mit höchstens einer Zeile darunter. Kleintext bleibt weg. Gemessen
/// wird nur am Bild, auf dem Gerät.
enum TileFace {
    /// Bildpunkte, rund drei je Punkt.
    static let size = CGSize(width: 560, height: 236)
    static let ratio: CGFloat = 236.0 / 560.0
    /// Höhe des Passfotos im Bild.
    static let photoHeight: CGFloat = 148
    private static let side: CGFloat = 40

    static func cut(_ page: UIImage) -> UIImage? {
        guard let cg = page.cgImage, let gray = PaperHead.measured(cg) else { return nil }
        if let card = PaperHead.card(gray.values, cols: gray.cols, rows: gray.rows) {
            if let photo = PaperFeature.photo(gray.values, cols: gray.cols, card: card),
               let heading = PaperFeature.heading(gray.values, cols: gray.cols, card: card, photo: photo),
               let image = pass(cg, cols: gray.cols, photo: photo, heading: heading) { return image }
            return strip(cg, cols: gray.cols, area: cardArea(gray.values, cols: gray.cols, rows: gray.rows, card: card))
        }
        if let title = PaperFeature.title(gray.values, cols: gray.cols, rows: gray.rows) {
            if let image = sign(cg, cols: gray.cols, title: title) { return image }
            return strip(cg, cols: gray.cols, area: titleArea(gray.values, cols: gray.cols, rows: gray.rows, title: title))
        }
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

    /// Der Titel und, wenn sie dicht folgt, die nächste Zeile; in Bildpunkten von `gray`.
    static func titleArea(_ gray: [UInt8], cols: Int, rows: Int, title: CGRect) -> CGRect {
        guard cols > 0, rows > 0, gray.count >= cols * rows, title.width > 0, title.height > 0 else { return .zero }
        let byWidth: CGFloat = (size.width - 2 * side) / title.width
        let byHeight: CGFloat = 64 / title.height
        let scale = max(min(byWidth, byHeight), size.width / CGFloat(cols))
        let width = size.width / scale
        let x = min(max(0, title.minX - side / scale), CGFloat(cols) - width)
        let columns = Int(x)..<min(cols, Int(x + width))
        func isBlank(_ row: Int) -> Bool { isCalmRow(gray, cols: cols, row: row, columns, tolerance: 0) }

        let first = Int(title.minY), last = min(rows, Int(title.maxY))
        // Zwei leere Zeilen: Die äußere wird beim Zeichnen nach oben und unten fortgesetzt und darf keine Schrift enthalten.
        let over = stride(from: first - 1, through: max(1, first - 10), by: -1).first { isBlank($0) && isBlank($0 - 1) }
        let top = over.map { $0 - 1 } ?? max(0, first - 3)
        let under = (last..<min(rows, last + 10)).first { isBlank($0) && isBlank($0 + 1) }
        var bottom = under.map { $0 + 2 } ?? min(rows, last + 3)
        let reach = min(rows, bottom + Int(title.height * 1.2))
        if bottom < reach, let start = (bottom..<reach).first(where: { !isBlank($0) }) {
            let limit = min(rows, start + Int(title.height * 1.1))
            if let end = (start..<limit).first(where: { isBlank($0) && isBlank($0 + 1) }) { bottom = end + 2 }
        }
        let tallest = size.height / scale
        return CGRect(x: x, y: CGFloat(top), width: width, height: min(CGFloat(max(bottom - top, 1)), tallest))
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

    /// Farbiges Firmenzeichen auf der Farbe seines Papiers; `nil` bei einem schwarzen Titel.
    private static func sign(_ page: CGImage, cols: Int, title: CGRect) -> UIImage? {
        let area = title.insetBy(dx: -4, dy: -4)
        let edge = CGRect(x: area.minX, y: area.minY, width: area.width, height: 3)
        guard let ground = tone(page, cols: cols, area: edge), let mark = piece(page, cols: cols, area: area),
              PaperFeature.isColored(mark) else { return nil }
        let unit = SheetGeometry.width / CGFloat(cols)
        let scale = min((size.width - 2 * side) / area.width, 84 / area.height)
        let high = area.height * scale
        let target = CGRect(x: side, y: (size.height - high) / 2, width: area.width * scale, height: high)
        return picture(ground) {
            PaperHead.draw(page, x: area.minX * unit, width: area.width * unit, from: area.minY * unit, to: area.maxY * unit, in: target)
        }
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
