import UIKit
import PDFKit

/// Beleg aus einer Datei: PDF-Rechnung oder Bild. Entsteht auf dem iPhone, nichts wird verschickt.
enum ReceiptFile {
    static let maxPages = 5
    /// Groß genug, dass kleine Schrift einer A4-Rechnung lesbar bleibt.
    static let maxSide: CGFloat = 1_800

    struct Loaded: Equatable {
        var pages: [Data]
        var isDocument: Bool
        /// Seiten in der Datei; mehr als `maxPages` werden nicht übernommen.
        var pageCount: Int
        var isCut: Bool { pageCount > pages.count }
    }

    enum Failure: Error { case locked, unreadable }

    static func load(_ data: Data) throws -> Loaded {
        if let document = PDFDocument(data: data) {
            guard !document.isLocked else { throw Failure.locked }
            let pages = (0..<min(document.pageCount, maxPages)).compactMap { document.page(at: $0).flatMap(picture) }
            guard !pages.isEmpty else { throw Failure.unreadable }
            return Loaded(pages: pages, isDocument: true, pageCount: document.pageCount)
        }
        guard let image = UIImage(data: data), let small = Photo.small(image, maxSide: 1_400) else { throw Failure.unreadable }
        return Loaded(pages: [small], isDocument: false, pageCount: 1)
    }

    private static func picture(_ page: PDFPage) -> Data? {
        let box = page.bounds(for: .cropBox)
        guard box.width > 0, box.height > 0 else { return nil }
        // Gedrehte Seiten liefert das System schon aufrecht.
        let turned = page.rotation % 180 != 0
        let size = turned ? CGSize(width: box.height, height: box.width) : box.size
        let scale = maxSide / max(size.width, size.height)
        let image = page.thumbnail(of: CGSize(width: size.width * scale, height: size.height * scale), for: .cropBox)
        return Photo.small(image, maxSide: maxSide)
    }
}
