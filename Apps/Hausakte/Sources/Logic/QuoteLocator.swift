import UIKit
import PDFKit

/// Woher ein Papier kommt: abgelegt (Datei) oder noch auf der Ablegen-Seite.
enum PaperSource {
    case file(URL)
    case draft(Data)

    var key: String {
        switch self {
        case .file(let url): return url.lastPathComponent
        case .draft(let data): return "draft\(data.count)"
        }
    }

    var document: PDFDocument? {
        switch self {
        case .file(let url): return PDFDocument(url: url)
        case .draft(let data): return PDFDocument(data: data)
        }
    }
}

/// Eine Seite, gemessen in Papierpunkten (Breite immer 595): wo die Fundstelle liegt und welche Zeilen leer sind. Nur Zahlen,
/// damit sich die Schnitte prüfen lassen.
struct SheetGeometry: Equatable, Sendable {
    static let width: CGFloat = 595
    var height: CGFloat
    /// Fundstelle.
    var line: CGRect
    /// Je Papierpunkt von oben: Steht dort nichts?
    var blank: [Bool]
    /// Hier endet der obere Teil des Papiers, hier beginnt der untere. Dazwischen öffnet sich der Platz für die Klammer.
    var cutTop: CGFloat
    var cutBottom: CGFloat

    init(height: CGFloat, line: CGRect, blank: [Bool]) {
        self.height = height
        self.line = line
        self.blank = blank
        // Läuft daneben ein Firmenzeichen durch, rückt der Schnitt bis zu dessen Rand (höchstens 24 Punkte).
        let reach = 0...24
        let above = Int(line.minY.rounded(.down)) - 1, below = Int(line.maxY.rounded(.up))
        let top = reach.map { above - $0 }.first { blank.indices.contains($0) && blank[$0] }
        let bottom = reach.map { below + $0 }.first { blank.indices.contains($0) && blank[$0] }
        cutTop = top.map { CGFloat($0) } ?? max(0, line.minY - 2)
        cutBottom = bottom.map { CGFloat($0) } ?? min(height, line.maxY + 1)
    }

    /// Nächste leere Zeile in der Nähe, damit kein Ausschnitt mitten durch Schrift geht.
    func snapped(_ y: CGFloat, within reach: Int = 16) -> CGFloat {
        guard y > 0 else { return 0 }
        guard y < height else { return height }
        let start = Int(y)
        for step in 0...reach {
            for row in [start + step, start - step] where blank.indices.contains(row) && blank[row] { return CGFloat(row) }
        }
        return y
    }

    /// Wie `snapped`, aber möglichst mitten in der Lücke: Oben und unten am Ausschnitt klebt dann keine Zeile an der Kante.
    func airy(_ y: CGFloat, within reach: Int = 16) -> CGFloat {
        guard y > 0 else { return 0 }
        guard y < height else { return height }
        let start = Int(y)
        for air in [8, 5, 3] {
            for step in 0...reach {
                for row in [start + step, start - step] where blank.indices.contains(row) {
                    if ((row - air)...(row + air)).allSatisfy({ !blank.indices.contains($0) || blank[$0] }) { return CGFloat(row) }
                }
            }
        }
        return snapped(y, within: reach)
    }
}

/// Findet die Textstelle einer Frist auf der echten Seite, damit Datum und Beleg zusammen zu sehen sind. Alles auf dem Gerät;
/// Ergebnisse liegen nur im Arbeitsspeicher.
enum QuoteLocator {
    final class Found: @unchecked Sendable {
        /// Ganze Seite.
        let page: UIImage
        /// Nur die Fundstelle, scharf.
        let line: UIImage
        let rows: Int
        let sheet: SheetGeometry

        init(page: UIImage, line: UIImage, rows: Int, sheet: SheetGeometry) {
            self.page = page
            self.line = line
            self.rows = rows
            self.sheet = sheet
        }
    }

    private static let cache: NSCache<NSString, Found> = {
        let cache = NSCache<NSString, Found>()
        cache.countLimit = 8
        return cache
    }()
    private static let boxes = NSCache<NSString, NSValue>()

    static func clear() {
        cache.removeAllObjects()
        boxes.removeAllObjects()
    }

    static func find(_ source: PaperSource, quote: String, page: Int) async -> Found? {
        let key = "\(source.key)|\(page)|\(quote)" as NSString
        if let hit = cache.object(forKey: key) { return hit }
        let made = await Task.detached(priority: .userInitiated) { () -> Found? in
            guard let p = source.document?.page(at: max(0, page - 1)) else { return nil }
            return await cut(p, quote: quote)
        }.value
        // Noch nicht Abgelegtes bleibt nicht im Zwischenspeicher.
        if let made, case .file = source { cache.setObject(made, forKey: key) }
        return made
    }

    /// Lage der Fundstelle auf der ersten Seite (0…1) für die kleinen Seiten in „Fristen“.
    static func mark(_ url: URL, quote: String) async -> CGRect? {
        let key = "\(url.lastPathComponent)|\(quote)" as NSString
        if let hit = boxes.object(forKey: key) { return hit.cgRectValue }
        let made = await Task.detached(priority: .utility) { () -> CGRect? in
            guard let p = PDFDocument(url: url)?.page(at: 0) else { return nil }
            if let box = box(of: quote, in: textLayer(p)) { return box }
            return box(of: quote, in: await TextRecognizer.lines(in: PDFMaker.image(of: p, width: 1700)))
        }.value
        if let made { boxes.setObject(NSValue(cgRect: made), forKey: key) }
        return made
    }

    private static func cut(_ page: PDFPage, quote: String) async -> Found? {
        let full = PDFMaker.image(of: page, width: 2000)
        guard full.size.width > 0, let cg = full.cgImage else { return nil }
        var rows = lines(of: quote, in: textLayer(page))
        if rows.isEmpty { rows = lines(of: quote, in: await TextRecognizer.lines(in: full)) }
        let shown = shownRows(rows)
        guard let first = shown.first else { return nil }
        var box = shown.dropFirst().reduce(first.box) { $0.union($1.box) }
        if shown.count == 1 { box = fitted(box, in: full) }
        let unit = full.size.width / SheetGeometry.width
        let height = full.size.height / unit
        let line = CGRect(x: box.minX * SheetGeometry.width, y: box.minY * height,
                          width: box.width * SheetGeometry.width, height: box.height * height)
            .intersection(CGRect(x: 0, y: 0, width: SheetGeometry.width, height: height))
        guard line.width > 4, line.height > 2 else { return nil }
        let wide = line.insetBy(dx: -4, dy: -2)
        let pixels = CGRect(x: wide.minX * unit, y: wide.minY * unit, width: wide.width * unit, height: wide.height * unit)
            .intersection(CGRect(origin: .zero, size: full.size)).integral
        guard let part = cg.cropping(to: pixels) else { return nil }
        let sheet = SheetGeometry(height: height, line: line, blank: blankRows(full))
        // Neu zeichnen, damit nicht die ganze große Seite im Speicher bleibt.
        return Found(page: scaled(full, width: 1060), line: scaled(UIImage(cgImage: part), width: CGFloat(part.width)),
                     rows: shown.count, sheet: sheet)
    }

    /// Ober- und Unterkante am Bild nachgemessen: Der Kasten der Erkennung schneidet sonst Unterlängen ab („g“) oder nimmt die Zeile
    /// darunter mit.
    private static func fitted(_ box: CGRect, in page: UIImage) -> CGRect {
        let area = box.insetBy(dx: 0, dy: -box.height * 0.35).intersection(CGRect(x: 0, y: 0, width: 1, height: 1))
        guard !area.isNull, area.height > 0,
              let hit = LineInk(page, area: area)?.line(through: (box.midY - area.minY) / area.height) else { return box }
        let top = area.minY + hit.lowerBound * area.height, bottom = area.minY + hit.upperBound * area.height
        guard bottom - top > box.height * 0.3 else { return box }
        return CGRect(x: box.minX, y: top, width: box.width, height: bottom - top)
    }

    /// Höchstens drei Zeilen passen in die Klammer; sonst nur die Zeile mit Datum oder Dauer.
    static func shownRows(_ rows: [TextLine]) -> [TextLine] {
        guard rows.count > 3 else { return rows }
        let i = rows.firstIndex { $0.text.contains(where: \.isNumber) } ?? 0
        return [rows[i]]
    }

    private static func scaled(_ image: UIImage, width: CGFloat) -> UIImage {
        let size = CGSize(width: width, height: (width * image.size.height / image.size.width).rounded())
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
    }

    /// Je Papierpunkt: Ist die Zeile einfarbig, also ohne Schrift?
    static func blankRows(_ page: UIImage) -> [Bool] {
        guard let cg = page.cgImage, page.size.width > 0 else { return [] }
        let cols = 298, rows = max(1, Int((SheetGeometry.width * page.size.height / page.size.width).rounded()))
        var gray = [UInt8](repeating: 255, count: cols * rows)
        let drawn: Bool = gray.withUnsafeMutableBytes { buffer in
            guard let ctx = CGContext(data: buffer.baseAddress, width: cols, height: rows, bitsPerComponent: 8, bytesPerRow: cols,
                                      space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return false }
            ctx.interpolationQuality = .medium
            ctx.draw(cg, in: CGRect(x: 0, y: 0, width: cols, height: rows))
            return true
        }
        guard drawn else { return [] }
        return (0..<rows).map { row in
            var low: UInt8 = 255, high: UInt8 = 0
            for value in gray[(row * cols)..<((row + 1) * cols)] {
                low = min(low, value)
                high = max(high, value)
            }
            return high - low < 16
        }
    }

    /// Zeilen der Textebene einer Seite (eingelesene PDFs); leer bei reinen Scans und gedrehten Seiten.
    static func textLayer(_ page: PDFPage) -> [TextLine] {
        let b = page.bounds(for: .mediaBox)
        guard page.rotation == 0, b.width > 0, b.height > 0,
              let all = page.selection(for: NSRange(location: 0, length: page.numberOfCharacters)) else { return [] }
        let found: [TextLine] = all.selectionsByLine().compactMap { line in
            guard let text = line.string, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
            let r = line.bounds(for: page)
            return TextLine(text: text, box: CGRect(x: (r.minX - b.minX) / b.width, y: 1 - (r.maxY - b.minY) / b.height,
                                                    width: r.width / b.width, height: r.height / b.height))
        }
        return TextLine.mergeRows(found)
    }

    static func box(of quote: String, in lines: [TextLine]) -> CGRect? {
        let rows = self.lines(of: quote, in: lines)
        guard let first = rows.first else { return nil }
        return rows.dropFirst().reduce(first.box) { $0.union($1.box) }
    }

    /// Zeilen, die zum Zitat gehören (auch über mehrere Zeilen umgebrochen), zusammenhängend.
    static func lines(of quote: String, in lines: [TextLine]) -> [TextLine] {
        let q = squeeze(quote)
        guard q.count >= 4 else { return [] }
        var groups: [(box: CGRect, chars: Int, rows: [TextLine])] = []
        for line in lines {
            let l = squeeze(line.text)
            guard l.count >= 4, q.contains(l) || l.contains(q) else { continue }
            if let last = groups.last, line.box.minY - last.box.maxY < line.box.height * 1.6, line.box.minY >= last.box.minY {
                groups[groups.count - 1] = (last.box.union(line.box), last.chars + min(l.count, q.count), last.rows + [line])
            } else {
                groups.append((line.box, min(l.count, q.count), [line]))
            }
        }
        // Nur ein deutlicher Teil des Zitats zählt; sonst lieber kein Ausschnitt als ein falscher.
        guard let best = groups.max(by: { $0.chars < $1.chars }), Double(best.chars) >= Double(q.count) * 0.6 else { return [] }
        return best.rows
    }

    private static func squeeze(_ s: String) -> String {
        // „rn“ und „m“ gelten hier als gleich: Zwei Lesedurchgänge derselben Zeile unterscheiden sich oft genau darin.
        String(TextFold.fold(s).filter { $0.isLetter || $0.isNumber }).replacingOccurrences(of: "rn", with: "m")
    }
}

/// Kleine Bilder der ersten Seite einer abgelegten PDF (nur auf dem Gerät erzeugt, im Speicher zwischengelagert).
enum PageThumbs {
    private static let cache = NSCache<NSString, UIImage>()

    static func clear() { cache.removeAllObjects() }

    static func page(for source: PaperSource, pixels: CGFloat) async -> UIImage? {
        let key = "\(source.key)|\(Int(pixels))" as NSString
        if let hit = cache.object(forKey: key) { return hit }
        let made = await Task.detached(priority: .utility) { () -> UIImage? in
            guard let page = source.document?.page(at: 0) else { return nil }
            return PDFMaker.image(of: page, width: pixels)
        }.value
        // Noch nicht Abgelegtes bleibt nicht im Zwischenspeicher.
        if let made, case .file = source { cache.setObject(made, forKey: key) }
        return made
    }
}
