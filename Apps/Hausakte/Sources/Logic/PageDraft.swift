import UIKit
import PDFKit

/// Die Seiten eines abgelegten Papiers beim Bearbeiten. Alles geschieht an einer Kopie: Das Papier in der Akte ändert erst
/// `DocStore.setPages`. Seiten werden als PDF-Seiten übernommen, nicht neu fotografiert: Schärfe und Textebene bleiben.
struct PageDraft {
    var pages: [PageOrderView.Page] = []
    private var sources: [Int: PDFPage] = [:]
    /// Kleine Bilder ohne Drehung.
    private var thumbs: [Int: UIImage] = [:]
    /// PDFKit-Seiten brauchen ihr Dokument.
    private var documents: [PDFDocument] = []
    /// So viele Seiten hatte das Papier; Kennungen darunter sind die alten Seitennummern (ab 0).
    private let count: Int
    private var nextID = 0

    enum DraftError: Error { case unreadable }

    init(_ pdf: PDFDocument) {
        count = pdf.pageCount
        append(pdf)
    }

    mutating func append(_ pdf: PDFDocument) {
        documents.append(pdf)
        for i in 0..<pdf.pageCount {
            guard let page = pdf.page(at: i) else { continue }
            let small = PDFMaker.image(of: page, width: 240)
            // Eine unlesbare Seite verschiebt keine Nummer.
            let id = documents.count == 1 ? i : nextID
            sources[id] = page
            thumbs[id] = small
            pages.append(PageOrderView.Page(id: id, image: small))
            nextID = id + 1
        }
        nextID = max(nextID, count)
    }

    /// Eine Vierteldrehung nach rechts.
    mutating func turn(_ id: Int) {
        guard let i = pages.firstIndex(where: { $0.id == id }), let small = thumbs[id] else { return }
        let turns = (pages[i].turns + 1) % 4
        var page = PageOrderView.Page(id: id, image: Self.turned(small, turns), line: pages[i].line)
        page.turns = turns
        pages[i] = page
    }

    /// Die letzte Seite bleibt.
    mutating func remove(_ id: Int) {
        guard pages.count > 1 else { return }
        pages.removeAll { $0.id == id }
    }

    var isChanged: Bool { pages.map(\.id) != Array(0..<count) || hasTurned }
    private var hasTurned: Bool { pages.contains { $0.turns != 0 } }

    /// Je Seite ihre alte Nummer, `nil` bei hinzugefügten.
    var origins: [Int?] { pages.map { $0.id < count ? $0.id : nil } }

    /// Neue und gedrehte Seiten müssen gelesen werden.
    var needsReading: Bool { hasTurned || pages.contains { $0.id >= count } }

    /// Die neue PDF.
    func data() throws -> Data {
        let out = PDFDocument()
        for (i, page) in pages.enumerated() {
            guard let copy = sources[page.id]?.copy() as? PDFPage else { throw DraftError.unreadable }
            copy.rotation = (copy.rotation + page.turns * 90) % 360
            out.insert(copy, at: i)
        }
        guard out.pageCount == pages.count, let data = out.dataRepresentation(), PDFMaker.pageCount(data) == pages.count else { throw DraftError.unreadable }
        return data
    }

    static func turned(_ image: UIImage, _ turns: Int) -> UIImage {
        let sides: [UIImage.Orientation] = [.up, .right, .down, .left]
        guard turns != 0, let cg = image.cgImage else { return image }
        return UIImage(cgImage: cg, scale: 1, orientation: sides[turns % 4])
    }
}

/// Vorder- und Rückseite einer Karte (Personalausweis, Führerschein) in Originalgröße auf einem A4-Blatt.
enum CardSheet {
    static let point: CGFloat = 72 / 25.4
    /// Lange Seite einer Karte im Scheckkartenformat (ISO 7810 ID-1).
    static let longSide: CGFloat = 85.6 * point
    private static let gap: CGFloat = 15 * point

    /// `nil`, wenn nicht auf beiden Seiten eine Karte zu erkennen ist: Dann ließe sich die Größe nur raten.
    static func pdf(from document: PDFDocument) -> Data? {
        guard document.pageCount == 2 else { return nil }
        let cards = (0..<2).compactMap { i in document.page(at: i).flatMap { card(on: PDFMaker.image(of: $0, width: 1700)) } }
        guard cards.count == 2 else { return nil }
        let places = frames(cards.map(\.size))
        return UIGraphicsPDFRenderer(bounds: PDFMaker.a4).pdfData { ctx in
            ctx.beginPage()
            for (card, place) in zip(cards, places) { card.draw(in: place) }
        }
    }

    /// Untereinander, in der Breite mittig, zusammen in der Mitte des Blatts.
    static func frames(_ sizes: [CGSize]) -> [CGRect] {
        let fitted = sizes.map { size -> CGSize in
            let scale = longSide / max(size.width, size.height, 1)
            return CGSize(width: size.width * scale, height: size.height * scale)
        }
        let height = fitted.map(\.height).reduce(0, +) + gap * CGFloat(max(0, fitted.count - 1))
        var y = (PDFMaker.a4.height - height) / 2
        return fitted.map { size in
            defer { y += size.height + gap }
            return CGRect(x: (PDFMaker.a4.width - size.width) / 2, y: y, width: size.width, height: size.height)
        }
    }

    /// Die Karte ohne das Weiß, das `PDFMaker.pdf` um jeden Scan legt. Seitenverhältnis und Füllung müssen zu einer Karte passen.
    static func card(on page: UIImage) -> UIImage? {
        guard let cg = page.cgImage, let gray = PaperHead.measured(cg),
              let box = PaperHead.box(gray.values, cols: gray.cols, rows: 0..<gray.rows, darkerThan: 252) else { return nil }
        let ratio = max(box.width, box.height) / max(1, min(box.width, box.height))
        guard (1.42...1.76).contains(ratio) else { return nil }
        var filled = 0
        for y in Int(box.minY)..<Int(box.maxY) {
            for x in Int(box.minX)..<Int(box.maxX) where gray.values[y * gray.cols + x] < 252 { filled += 1 }
        }
        guard CGFloat(filled) > box.width * box.height * 0.6 else { return nil }
        let unit = CGFloat(cg.width) / CGFloat(gray.cols)
        let pixels = CGRect(x: box.minX * unit, y: box.minY * unit, width: box.width * unit, height: box.height * unit)
            .integral.intersection(CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
        return cg.cropping(to: pixels).map { UIImage(cgImage: $0) }
    }
}
