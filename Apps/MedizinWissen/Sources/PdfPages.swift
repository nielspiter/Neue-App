import Foundation
import PDFKit
import UIKit

/// Ein PDF aus „Dateien“, geöffnet nur auf dem iPhone. Gewählte Seiten werden zu Bildern und gehen danach denselben Weg wie Fotos:
/// Zustimmung, Schwärzen, Auswertung. Das PDF selbst (Text, Ebenen, Name, Angaben zum Verfasser) wird weder verschickt noch gespeichert.
/// Als `actor`, weil PDFKit ein Dokument nicht aus mehreren Aufgaben zugleich zeichnen darf.
actor PdfPages {
    enum Failure: Error, Equatable { case unreadable, locked }

    nonisolated let count: Int
    private let document: PDFDocument

    init(data: Data) throws {
        guard let opened = PDFDocument(data: data) else { throw Failure.unreadable }
        guard !opened.isLocked else { throw Failure.locked }
        guard opened.pageCount > 0 else { throw Failure.unreadable }
        document = opened
        count = opened.pageCount
    }

    /// Liest die Datei im Hintergrund; `NSFileCoordinator` holt sie bei Bedarf erst aus iCloud Drive.
    static func open(_ url: URL) async throws -> PdfPages {
        try await Task.detached(priority: .userInitiated) { () throws -> PdfPages in
            let scoped = url.startAccessingSecurityScopedResource()
            defer { if scoped { url.stopAccessingSecurityScopedResource() } }
            var content: Data?
            var problem: NSError?
            NSFileCoordinator().coordinate(readingItemAt: url, options: .withoutChanges, error: &problem) { content = try? Data(contentsOf: $0) }
            guard let content else { throw Failure.unreadable }
            return try PdfPages(data: content)
        }.value
    }

    /// Kleine Vorschau für die Auswahl.
    func preview(_ index: Int) -> UIImage? { image(index, maxSide: 480) }

    /// Seite als Bild, scharf genug für kleine Schrift (2048 px, wie der Upload der Fotos).
    func image(_ index: Int, maxSide: CGFloat = 2048) -> UIImage? {
        guard index >= 0, index < count, let page = document.page(at: index) else { return nil }
        return autoreleasepool { Self.render(page, maxSide: maxSide) }
    }

    /// Alle gewählten Seiten in dieser Reihenfolge. Bricht zwischen den Seiten ab, sobald die Aufgabe abgebrochen ist; lässt nie still
    /// eine Seite weg.
    func images(_ wanted: [Int]) async throws -> [UIImage] {
        var result: [UIImage] = []
        for index in wanted {
            try Task.checkCancellation()
            guard let page = image(index) else { throw Failure.unreadable }
            result.append(page)
            await Task.yield()
        }
        try Task.checkCancellation()
        return result
    }

    /// Mit Drehung, Zuschnitt und allen Anmerkungen: Was jemand im PDF mit einem Balken überdeckt hat, bleibt überdeckt.
    private static func render(_ page: PDFPage, maxSide: CGFloat) -> UIImage? {
        // `thumbnail` rechnet je nach Gerät in Punkten oder Pixeln: an einem kleinen Bild messen, damit das große die gewünschte Pixelzahl hat.
        let trial: CGFloat = 100
        guard let small = page.thumbnail(of: CGSize(width: trial, height: trial), for: .cropBox).cgImage else { return nil }
        let factor = max(CGFloat(max(small.width, small.height)) / trial, 0.1)
        let side = (maxSide / factor).rounded(.up)
        guard let large = page.thumbnail(of: CGSize(width: side, height: side), for: .cropBox).cgImage else { return nil }
        let scale = min(1, maxSide / CGFloat(max(large.width, large.height, 1)))
        let size = CGSize(width: (CGFloat(large.width) * scale).rounded(), height: (CGFloat(large.height) * scale).rounded())
        guard size.width >= 1, size.height >= 1 else { return nil }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            UIColor.white.setFill()
            context.fill(CGRect(origin: .zero, size: size))
            UIImage(cgImage: large).draw(in: CGRect(origin: .zero, size: size))
        }
    }
}

/// Gewählte Seiten (ab 0), immer in der Reihenfolge des PDFs; so viele wie Fotos je Durchgang.
struct PdfSelection: Equatable {
    static let limit = 4
    private(set) var pages: [Int] = []

    var isFull: Bool { pages.count >= Self.limit }

    func contains(_ page: Int) -> Bool { pages.contains(page) }

    mutating func toggle(_ page: Int) {
        if let index = pages.firstIndex(of: page) {
            pages.remove(at: index)
        } else if !isFull {
            pages.append(page)
            pages.sort()
        }
    }
}
