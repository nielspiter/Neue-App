import UIKit

/// Obere Kante eines Papiers im Stapel der neuen Startseite (`FolderStack`): Dort ist nur ein flacher Streifen zu sehen. Darin steht das
/// Merkmal groß: das Gesicht auf dem Ausweis mit dem Namen daneben, das Firmenzeichen oder der Titel. Darunter läuft das Papier in seiner
/// eigenen Farbe weiter, damit der violette Streifen sichtbar auf ihm liegt.
enum PaperBand {
    /// Bildpunkte, drei je Punkt bei 220 Punkt Breite.
    static let size = CGSize(width: 660, height: 420)
    static let ratio: CGFloat = 420.0 / 660.0
    /// So viel davon steht im Stapel immer frei.
    static let seen: CGFloat = 180
    private static let left: CGFloat = 45
    /// So viel vom Passfoto ist zu sehen: bis unter das Kinn. Den Rest lässt der Ausschnitt weg, statt das Gesicht zu verdecken.
    static let face: CGFloat = 0.84

    static func cut(_ page: UIImage) -> UIImage? {
        guard let cg = page.cgImage, let gray = PaperHead.measured(cg) else { return nil }
        if let card = PaperHead.card(gray.values, cols: gray.cols, rows: gray.rows) {
            if let photo = PaperFeature.photo(gray.values, cols: gray.cols, card: card) {
                return portrait(cg, cols: gray.cols, photo: photo, card: card)
            }
            return plain(cg, gray, area: card.insetBy(dx: card.width * 0.012, dy: card.width * 0.012))
        }
        guard let title = PaperFeature.title(gray.values, cols: gray.cols, rows: gray.rows) else {
            return plain(cg, gray, area: PaperHead.crop(gray.values, cols: gray.cols, rows: gray.rows))
        }
        return sign(cg, cols: gray.cols, title: title) ?? titled(cg, gray, title: title)
    }

    // MARK: Messen

    /// Ausschnitt um den größten Titel, in Bildpunkten von `gray`: ganz auf der Seite, oben und unten zwischen zwei Zeilen.
    static func window(_ gray: [UInt8], cols: Int, rows: Int, title: CGRect) -> CGRect {
        guard cols > 0, rows > 0, gray.count >= cols * rows, title.width > 0, title.height > 0 else { return .zero }
        let byWidth = (size.width - 2 * left) / title.width, byHeight = 52 / title.height
        let scale = max(min(byWidth, byHeight), size.width / CGFloat(cols))
        let width = size.width / scale
        let x = min(max(0, title.minX - left / scale), CGFloat(cols) - width)
        let columns = Int(x)..<min(cols, Int(x + width))

        let wished = Int(title.minY - 36 / scale)
        var top = 0
        if wished > 0 {
            let above = stride(from: wished, through: max(0, wished - 24), by: -1)
            let below = stride(from: wished, to: max(wished, Int(title.minY)), by: 1)
            top = above.first { isBlank(gray, cols: cols, row: $0, columns) } ?? below.first { isBlank(gray, cols: cols, row: $0, columns) } ?? wished
        }
        let lowest = min(rows, top + Int(seen / scale))
        let highest = min(lowest, Int(title.maxY) + 2)
        let gaps = stride(from: lowest - 1, through: highest, by: -1)
        let bottom = gaps.first { isBlank(gray, cols: cols, row: $0, columns) } ?? lowest
        return CGRect(x: x, y: CGFloat(top), width: width, height: CGFloat(max(bottom - top, 1)))
    }

    private static func isBlank(_ gray: [UInt8], cols: Int, row: Int, _ columns: Range<Int>) -> Bool {
        guard row >= 0, !columns.isEmpty, (row + 1) * cols <= gray.count else { return false }
        let line = gray[(row * cols + columns.lowerBound)..<(row * cols + columns.upperBound)]
        guard let low = line.min(), let high = line.max() else { return false }
        return high - low < 16
    }

    // MARK: Zeichnen

    private static func titled(_ page: CGImage, _ gray: PaperHead.Gray, title: CGRect) -> UIImage? {
        let area = window(gray.values, cols: gray.cols, rows: gray.rows, title: title)
        guard area.width > 0 else { return nil }
        let unit = SheetGeometry.width / CGFloat(gray.cols), scale = size.width / area.width
        let filled = min(area.height * scale, size.height)
        return picture(.white) {
            let x = area.minX * unit, wide = area.width * unit, end = area.maxY * unit
            PaperHead.draw(page, x: x, width: wide, from: area.minY * unit, to: end, in: CGRect(x: 0, y: 0, width: size.width, height: filled))
            // Darunter läuft das Papier leer weiter.
            let rest = CGRect(x: 0, y: filled, width: size.width, height: size.height - filled)
            PaperHead.draw(page, x: x, width: wide, from: max(0, end - 1), to: end, in: rest)
        }
    }

    /// Karte ohne Foto oder Blatt ohne Titel: die obere Kante, wie sie ist.
    private static func plain(_ page: CGImage, _ gray: PaperHead.Gray, area: CGRect) -> UIImage? {
        guard area.width > 0, area.height > 0 else { return nil }
        let unit = SheetGeometry.width / CGFloat(gray.cols), scale = size.width / area.width
        let high = min(size.height / scale, CGFloat(gray.rows) - area.minY)
        let target = CGRect(x: 0, y: 0, width: size.width, height: high * scale)
        return picture(.white) {
            PaperHead.draw(page, x: area.minX * unit, width: area.width * unit, from: area.minY * unit, to: (area.minY + high) * unit, in: target)
        }
    }

    /// Links das Gesicht ganz, rechts daneben Name und Vorname in lesbarer Größe.
    private static func portrait(_ page: CGImage, cols: Int, photo: CGRect, card: CGRect) -> UIImage? {
        let unit = SheetGeometry.width / CGFloat(cols), top: CGFloat = 15, high = seen - top
        let shown = photo.height * face
        let wide = photo.width * high / shown
        let from = photo.maxX + 6, begin = left + wide + 12
        let part = photo.height * 0.42
        let scale = high / part
        let span = min((size.width - begin) / scale, card.maxX - 8 - from)
        guard span > 0 else { return nil }
        let above = CGRect(x: from, y: max(card.minY + 8, photo.minY - 12), width: span, height: 6)
        return picture(tone(page, cols: cols, area: above) ?? .white) {
            let words = CGRect(x: begin, y: top, width: span * scale, height: high)
            PaperHead.draw(page, x: from * unit, width: span * unit, from: photo.minY * unit, to: (photo.minY + part) * unit, in: words)
            let picture = CGRect(x: left, y: top, width: wide, height: high)
            PaperHead.draw(page, x: photo.minX * unit, width: photo.width * unit, from: photo.minY * unit, to: (photo.minY + shown) * unit, in: picture)
        }
    }

    /// Farbiges Firmenzeichen auf der Farbe seines Papiers; `nil` bei einem schwarzen Titel.
    private static func sign(_ page: CGImage, cols: Int, title: CGRect) -> UIImage? {
        let area = title.insetBy(dx: -4, dy: -4)
        let edge = CGRect(x: area.minX, y: area.minY, width: area.width, height: 3)
        guard let ground = tone(page, cols: cols, area: edge) else { return nil }
        guard let mark = piece(page, cols: cols, area: area), PaperFeature.isColored(mark) else { return nil }
        let unit = SheetGeometry.width / CGFloat(cols)
        let scale = min((size.width - 2 * left) / area.width, 102 / area.height)
        let high = area.height * scale
        let target = CGRect(x: left, y: (seen - high) / 2, width: area.width * scale, height: high)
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
