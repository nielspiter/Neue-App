import UIKit

/// Notenfotos eines Stücks: als JPEG im Unterordner „Pages“ des App-Ordners, nur auf diesem iPhone.
/// Gebraucht, um die Abschnitte auf dem eigenen Foto zu zeigen (Auswertung, Üben).
extension PieceStore {
    var pagesFolder: URL { folder.appendingPathComponent("Pages", isDirectory: true) }

    /// Speichert die Fotos (verkleinert) und trägt die Dateinamen ins Stück ein.
    func attachPhotos(_ images: [UIImage], to piece: inout Piece) {
        guard !images.isEmpty else { return }
        try? FileManager.default.createDirectory(at: pagesFolder, withIntermediateDirectories: true)
        var names: [String] = []
        for (index, image) in images.prefix(4).enumerated() {
            let name = "\(piece.id.uuidString)-\(index + 1).jpg"
            guard let data = Self.scaled(image, maxSide: 2000).jpegData(compressionQuality: 0.8) else { continue }
            do {
                try data.write(to: pagesFolder.appendingPathComponent(name),
                               options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
                names.append(name)
            } catch {
                // Kein Platz: Stück ohne Foto, die Abschnitte erscheinen dann als Notenlinien-Leiste.
            }
        }
        piece.photoFiles = names.isEmpty ? nil : names
    }

    /// Eigene Notenfotos zu einem Stück ohne Auswertung hinzufügen: nur zum Ansehen beim Üben, nichts wird gesendet.
    func addPages(_ images: [UIImage], to pieceID: UUID) {
        guard var piece = self.piece(pieceID) else { return }
        let old = (0..<(piece.photoFiles?.count ?? 0)).compactMap { photo(of: piece, page: $0) }
        attachPhotos(old + images, to: &piece)
        update(piece)
    }

    /// Foto einer Seite (Index ab 0), nil wenn keins gespeichert ist.
    func photo(of piece: Piece, page: Int) -> UIImage? {
        guard let files = piece.photoFiles, files.indices.contains(page) else { return nil }
        return UIImage(contentsOfFile: pagesFolder.appendingPathComponent(files[page]).path)
    }

    func removePhotos(of piece: Piece) {
        for name in piece.photoFiles ?? [] {
            try? FileManager.default.removeItem(at: pagesFolder.appendingPathComponent(name))
        }
    }

    /// Verkleinert und dreht aufrecht (danach passt `cgImage` zur Anzeige, wichtig für den Ausschnitt beim Üben).
    static func scaled(_ image: UIImage, maxSide: CGFloat) -> UIImage {
        let side = max(image.size.width, image.size.height)
        guard side > 0 else { return image }
        let factor = min(1, maxSide / side)
        let size = CGSize(width: image.size.width * factor, height: image.size.height * factor)
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
    }
}
