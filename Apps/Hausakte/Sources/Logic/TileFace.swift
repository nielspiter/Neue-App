import UIKit

/// Vorschau einer Mappe in der neuen Gestaltung von „Akte“: der obere Ausschnitt der echten ersten Seite, mit Briefkopf und den ersten
/// Zeilen. Auf einem Bogen die linken zwei Drittel ab dem Kopf, überall im selben Maßstab: So sind Titel und Absender zu lesen. Liegt auf dem Bogen eine
/// Karte, ist sie in ganzer Breite zu sehen, und es beginnt der Ausschnitt an ihrer Ecke, ohne den leeren Bogen darum. Gemessen wird nur am Bild, auf dem Gerät.
enum TileFace {
    /// Bildpunkte, rund drei je Punkt.
    static let size = CGSize(width: 560, height: 236)
    static let ratio: CGFloat = 236.0 / 560.0

    /// So viel der sichtbaren Breite (`PaperHead.share`) zeigt ein Bogen. Mehr, und der Titel wäre auf der Kachel zu klein.
    static let zoom: CGFloat = 0.7

    static func cut(_ page: UIImage) -> UIImage? {
        guard let cg = page.cgImage, let gray = PaperHead.measured(cg) else { return nil }
        let area = crop(gray.values, cols: gray.cols, rows: gray.rows)
        guard area.width > 0, area.height > 0 else { return nil }
        let end = bottom(gray.values, cols: gray.cols, area: area)
        let unit = SheetGeometry.width / CGFloat(gray.cols)
        let scale = size.width / area.width
        let filled = min((end - area.minY) * scale, size.height)
        let x = area.minX * unit, wide = area.width * unit
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: size, format: format).image { ctx in
            ctx.cgContext.interpolationQuality = .high
            UIColor.white.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
            let target = CGRect(x: 0, y: 0, width: size.width, height: filled)
            PaperHead.draw(cg, x: x, width: wide, from: area.minY * unit, to: end * unit, in: target)
            if end >= area.maxY, let field = blank(gray.values, cols: gray.cols, rows: gray.rows, area: area) {
                // Neben dem Passfoto endet die Schrift mit einer ganzen Angabe, darunter läuft der Grund der Karte weiter.
                let target = CGRect(x: (field.minX - area.minX) * scale, y: (field.minY - area.minY) * scale,
                                   width: field.width * scale, height: field.height * scale)
                PaperHead.draw(cg, x: field.minX * unit, width: field.width * unit, from: max(0, field.minY * unit - 1), to: field.minY * unit, in: target)
            }
            guard filled < size.height - 0.5 else { return }
            // Darunter läuft das Papier leer weiter.
            let rest = CGRect(x: 0, y: filled, width: size.width, height: size.height - filled)
            PaperHead.draw(cg, x: x, width: wide, from: max(0, end * unit - 1), to: end * unit, in: rest)
        }
    }

    /// Ausschnitt in Bildpunkten von `gray`, immer im Verhältnis `ratio` und ganz auf der Seite.
    static func crop(_ gray: [UInt8], cols: Int, rows: Int) -> CGRect {
        guard cols > 0, rows > 0, gray.count >= cols * rows else { return .zero }
        if let card = PaperHead.card(gray, cols: cols, rows: rows) {
            // Schatten und schiefe Kante bleiben draußen.
            let inner = card.insetBy(dx: card.width * 0.012, dy: card.width * 0.012)
            let wide = min(inner.width, CGFloat(cols) * PaperHead.share)
            let high = min(wide * ratio, CGFloat(rows) - inner.minY)
            return CGRect(x: inner.minX, y: inner.minY, width: wide, height: high)
        }
        var area = PaperHead.crop(gray, cols: cols, rows: rows)
        area.size.width *= zoom
        area.size.height = area.width * ratio
        return area
    }

    /// Unteres Ende des Ausschnitts: bei Text die letzte Lücke zwischen zwei Zeilen, damit keine Zeile durchgeschnitten ist. Ohne Lücke kurz
    /// über dem Rand (Passfoto) der Rand selbst.
    static func bottom(_ gray: [UInt8], cols: Int, area: CGRect) -> CGFloat {
        let columns = max(0, Int(area.minX))..<min(cols, Int(area.maxX))
        let last = Int(area.maxY), first = max(Int(area.minY) + 1, last - 30)
        guard first < last else { return area.maxY }
        for row in stride(from: last - 1, through: first, by: -1) where isCalmRow(gray, cols: cols, row: row, columns) { return CGFloat(row) }
        return area.maxY
    }

    /// Karte mit Passfoto: das Feld rechts vom Foto unter der letzten ganzen Angabe, in Bildpunkten von `gray`. `nil`, wenn dort keine Zeile
    /// angeschnitten ist. Gesucht ist die höchste Lücke im unteren Fünftel: Die zwischen „Gültig bis“ und seinem Datum ist viel kleiner als die
    /// zwischen zwei Angaben, so bleibt auch kein Wort ohne seinen Wert stehen.
    static func blank(_ gray: [UInt8], cols: Int, rows: Int, area: CGRect) -> CGRect? {
        guard let card = PaperHead.card(gray, cols: cols, rows: rows),
              let photo = PaperFeature.photo(gray, cols: cols, card: card), photo.maxY > area.maxY - 30 else { return nil }
        let from = Int(photo.maxX) + 5, to = min(cols, Int(area.maxX))
        let last = Int(area.maxY), first = Int(area.maxY - area.height * 0.2)
        guard to - from > 60, first > 0, first < last else { return nil }
        var best = 0..<0
        var start: Int?
        for row in first...min(rows, last + 24) {
            // Ein feines Muster im Grund zählt nicht als Schrift.
            let isCalm: Bool = row < rows && isCalmRow(gray, cols: cols, row: row, from..<to, limit: 48)
            if isCalm, start == nil { start = row }
            guard let begin = start, !isCalm || row == min(rows, last + 24) else { continue }
            if begin < last, row - begin >= best.count { best = begin..<row }
            start = nil
        }
        guard best.count >= 4 else { return nil }
        let cut = (best.lowerBound + best.upperBound) / 2
        guard cut < last else { return nil }
        return CGRect(x: CGFloat(from), y: CGFloat(cut), width: area.maxX - CGFloat(from), height: area.maxY - CGFloat(cut))
    }

    private static func isCalmRow(_ gray: [UInt8], cols: Int, row: Int, _ columns: Range<Int>, limit: UInt8 = 16) -> Bool {
        guard row >= 0, !columns.isEmpty, (row + 1) * cols <= gray.count else { return false }
        let line = gray[(row * cols + columns.lowerBound)..<(row * cols + columns.upperBound)]
        guard let low = line.min(), let high = line.max() else { return false }
        return high - low < limit
    }
}
