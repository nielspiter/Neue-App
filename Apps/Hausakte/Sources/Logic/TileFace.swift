import UIKit

/// Vorschau einer Mappe in der neuen Gestaltung von „Akte“: der obere Ausschnitt der echten ersten Seite, mit Briefkopf und den ersten
/// Zeilen. Eine Regel für jedes Papier: fast die ganze Seitenbreite, also überall derselbe Maßstab, oben ab dem Kopf. Liegt auf dem Bogen eine
/// Karte, beginnt der Ausschnitt an ihrer Ecke, ohne den leeren Bogen darum. Gemessen wird nur am Bild, auf dem Gerät.
enum TileFace {
    /// Bildpunkte, rund drei je Punkt.
    static let size = CGSize(width: 560, height: 236)
    static let ratio: CGFloat = 236.0 / 560.0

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

    private static func isCalmRow(_ gray: [UInt8], cols: Int, row: Int, _ columns: Range<Int>) -> Bool {
        guard row >= 0, !columns.isEmpty, (row + 1) * cols <= gray.count else { return false }
        let line = gray[(row * cols + columns.lowerBound)..<(row * cols + columns.upperBound)]
        guard let low = line.min(), let high = line.max() else { return false }
        return high - low < 16
    }
}
