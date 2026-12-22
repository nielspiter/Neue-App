import PDFKit
import UIKit

/// Öffnet einen Brief als PDF (z. B. aus einem Behörden-Postfach) und macht Bilder daraus. Läuft nur auf dem iPhone.
enum PDFPages {
    /// So viele Seiten nimmt eine Auswertung.
    static let limit = 4

    struct Result {
        var images: [UIImage]
        var pageCount: Int
        var leftOut: Int { max(pageCount - images.count, 0) }
    }

    static func load(_ url: URL) -> Result? {
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        guard let data = try? Data(contentsOf: url) else { return nil }
        return render(data)
    }

    static func render(_ data: Data) -> Result? {
        guard let document = PDFDocument(data: data), !document.isLocked, document.pageCount > 0 else { return nil }
        let images = (0..<min(document.pageCount, limit)).compactMap { index -> UIImage? in
            guard let page = document.page(at: index) else { return nil }
            let bounds = page.bounds(for: .cropBox)
            guard bounds.width > 1, bounds.height > 1 else { return nil }
            let turned = page.rotation % 180 != 0
            let size = turned ? CGSize(width: bounds.height, height: bounds.width) : bounds.size
            let scale = 2048 / max(size.width, size.height)
            return page.thumbnail(of: CGSize(width: size.width * scale, height: size.height * scale), for: .cropBox)
        }
        return images.isEmpty ? nil : Result(images: images, pageCount: document.pageCount)
    }
}
