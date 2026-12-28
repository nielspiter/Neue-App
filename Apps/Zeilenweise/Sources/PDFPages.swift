import UIKit
import PDFKit
import PhotoCore

/// Seiten einer PDF aus „Dateien“ als Bilder, gerechnet auf dem iPhone. Danach gehen sie denselben Weg wie Fotos: Zustimmung, Foto-Prüfung,
/// Zählung. Die PDF selbst wird weder kopiert noch verschickt.
enum PDFPages {
    /// So viele Seiten fasst eine Lesung, wie bei Fotos.
    static let limit = 4

    struct Picked {
        let images: [UIImage]
        /// Seiten der ganzen PDF.
        let total: Int
        var isCut: Bool { total > images.count }
    }

    /// `nil`, wenn sich die Datei nicht öffnen lässt (kaputt, mit Passwort, leer).
    static func read(_ url: URL) -> Picked? {
        let isScoped = url.startAccessingSecurityScopedResource()
        defer { if isScoped { url.stopAccessingSecurityScopedResource() } }
        return PDFDocument(url: url).flatMap(read)
    }

    static func read(_ document: PDFDocument) -> Picked? {
        guard !document.isLocked else { return nil }
        let count = min(document.pageCount, limit)
        let images = (0..<count).compactMap { index in autoreleasepool { document.page(at: index).flatMap(image) } }
        // Fehlt eine Seite, lieber nichts lesen als stillschweigend eine auslassen.
        guard count > 0, images.count == count else { return nil }
        return Picked(images: images, total: document.pageCount)
    }

    /// Lange Seite 2048 Punkte, so scharf, wie Fotos höchstens gesendet werden.
    private static func image(of page: PDFPage) -> UIImage? {
        let box = page.bounds(for: .cropBox).size
        guard box.width > 0, box.height > 0 else { return nil }
        let isTurned = page.rotation % 180 != 0
        let size = isTurned ? CGSize(width: box.height, height: box.width) : box
        let scale = 2048 / max(size.width, size.height)
        let picture = page.thumbnail(of: CGSize(width: size.width * scale, height: size.height * scale), for: .cropBox)
        return ImagePrep.uploadJPEG(picture, fine: true).flatMap(UIImage.init(data:))
    }
}
