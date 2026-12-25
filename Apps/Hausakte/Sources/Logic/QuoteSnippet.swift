import UIKit
import PDFKit

/// Findet die Textstelle einer Frist auf der echten Seite und schneidet sie aus, damit Datum und Beleg zusammen
/// zu sehen sind. Alles auf dem Gerät; Ergebnisse liegen nur im Arbeitsspeicher.
enum QuoteLocator {
    final class Snippet: @unchecked Sendable {
        let image: UIImage
        /// Lage der Fundstelle im Ausschnitt (0…1, Ursprung oben links).
        let box: CGRect
        init(image: UIImage, box: CGRect) { self.image = image; self.box = box }
    }

    private static let cache = NSCache<NSString, Snippet>()

    static func clear() { cache.removeAllObjects() }

    static func snippet(url: URL, quote: String, page: Int, size: CGSize) async -> Snippet? {
        let key = "\(url.lastPathComponent)|\(page)|\(quote)|\(Int(size.width))" as NSString
        if let hit = cache.object(forKey: key) { return hit }
        guard size.width > 40, size.height > 20 else { return nil }
        let made = await Task.detached(priority: .userInitiated) { () -> Snippet? in
            guard let pdf = PDFDocument(url: url) else { return nil }
            return await cut(pdf, quote: quote, page: page, size: size)
        }.value
        if let made { cache.setObject(made, forKey: key) }
        return made
    }

    /// Dasselbe für ein Papier, das noch nicht abgelegt ist.
    static func snippet(data: Data, quote: String, page: Int, size: CGSize) async -> Snippet? {
        guard size.width > 40, size.height > 20 else { return nil }
        return await Task.detached(priority: .userInitiated) { () -> Snippet? in
            guard let pdf = PDFDocument(data: data) else { return nil }
            return await cut(pdf, quote: quote, page: page, size: size)
        }.value
    }

    private static func cut(_ pdf: PDFDocument, quote: String, page: Int, size: CGSize) async -> Snippet? {
        guard let p = pdf.page(at: max(0, page - 1)) else { return nil }
        var lines = textLayer(p)
        let full = PDFMaker.image(of: p, width: 2000)
        if box(of: quote, in: lines) == nil { lines = await TextRecognizer.lines(in: full) }
        guard let found = box(of: quote, in: lines), let cg = full.cgImage else { return nil }
        let area = crop(around: found, page: full.size, view: size)
        guard area.width > 1, area.height > 1, let cut = cg.cropping(to: area.integral) else { return nil }
        // Neu zeichnen, damit nicht die ganze Seite im Speicher bleibt.
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        let out = CGSize(width: CGFloat(cut.width), height: CGFloat(cut.height))
        let image = UIGraphicsImageRenderer(size: out, format: format).image { _ in
            UIImage(cgImage: cut).draw(in: CGRect(origin: .zero, size: out))
        }
        let r = area.integral
        let inside = CGRect(x: (found.minX * full.size.width - r.minX) / r.width,
                            y: (found.minY * full.size.height - r.minY) / r.height,
                            width: found.width * full.size.width / r.width,
                            height: found.height * full.size.height / r.height)
        return Snippet(image: image, box: inside.intersection(CGRect(x: 0, y: 0, width: 1, height: 1)))
    }

    /// Zeilen der Textebene einer Seite (eingelesene PDFs); leer bei reinen Scans und gedrehten Seiten.
    static func textLayer(_ page: PDFPage) -> [TextLine] {
        let b = page.bounds(for: .mediaBox)
        guard page.rotation == 0, b.width > 0, b.height > 0,
              let all = page.selection(for: NSRange(location: 0, length: page.numberOfCharacters)) else { return [] }
        return all.selectionsByLine().compactMap { line in
            guard let text = line.string, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
            let r = line.bounds(for: page)
            return TextLine(text: text, box: CGRect(x: (r.minX - b.minX) / b.width, y: 1 - (r.maxY - b.minY) / b.height,
                                                    width: r.width / b.width, height: r.height / b.height))
        }
    }

    /// Fläche der Fundstelle: Zeilen, die zum Zitat gehören (auch über mehrere Zeilen umgebrochen), zusammenhängend.
    static func box(of quote: String, in lines: [TextLine]) -> CGRect? {
        let q = squeeze(quote)
        guard q.count >= 4 else { return nil }
        var groups: [(box: CGRect, chars: Int)] = []
        for line in lines {
            let l = squeeze(line.text)
            guard l.count >= 4, q.contains(l) || l.contains(q) else { continue }
            if let last = groups.last, line.box.minY - last.box.maxY < line.box.height * 1.6, line.box.minY >= last.box.minY {
                groups[groups.count - 1] = (last.box.union(line.box), last.chars + min(l.count, q.count))
            } else {
                groups.append((line.box, min(l.count, q.count)))
            }
        }
        // Nur ein deutlicher Teil des Zitats zählt; sonst lieber kein Ausschnitt als ein falscher.
        guard let best = groups.max(by: { $0.chars < $1.chars }), Double(best.chars) >= Double(q.count) * 0.6 else { return nil }
        return best.box
    }

    private static func squeeze(_ s: String) -> String {
        String(TextFold.fold(s).filter { $0.isLetter || $0.isNumber })
    }

    /// Ausschnitt der Seite (Pixel) im Seitenverhältnis der Ansicht, Fundstelle mittig und groß genug zum Lesen.
    static func crop(around box: CGRect, page: CGSize, view: CGSize) -> CGRect {
        let b = CGRect(x: box.minX * page.width, y: box.minY * page.height, width: box.width * page.width, height: box.height * page.height)
        let aspect = view.width / view.height
        var w = max(b.width * 1.22, page.width * 0.42)
        w = min(max(w, b.height * 1.9 * aspect), page.width)
        let h = min(w / aspect, page.height)
        let x = min(max(b.midX - w / 2, 0), page.width - w)
        let y = min(max(b.midY - h / 2, 0), page.height - h)
        return CGRect(x: x, y: y, width: w, height: h)
    }
}
