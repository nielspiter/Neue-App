import UIKit

/// Bon-Fotos zu den Buchungen, nur auf diesem iPhone und mit Dateischutz.
struct ReceiptPhotos {
    let folder: URL

    /// Speichert das Foto verkleinert (lange Seite 1600 Punkte) und gibt den Dateinamen zurück.
    func save(_ image: UIImage) -> String? {
        let longest = max(image.size.width, image.size.height)
        guard longest > 0 else { return nil }
        let factor = min(1, 1600 / longest)
        let size = CGSize(width: image.size.width * factor, height: image.size.height * factor)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let small = UIGraphicsImageRenderer(size: size, format: format).image { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
        guard let raw = small.jpegData(compressionQuality: 0.7) else { return nil }
        let name = UUID().uuidString + ".jpg"
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try raw.write(to: folder.appendingPathComponent(name), options: [.atomic, .completeFileProtection])
            return name
        } catch {
            return nil
        }
    }

    func image(_ name: String?) -> UIImage? {
        guard let name, !name.contains("/") else { return nil }
        return UIImage(contentsOfFile: folder.appendingPathComponent(name).path)
    }

    /// Dateinamen aller gespeicherten Fotos.
    var names: [String] { (try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? [] }

    func keepOnly(_ names: Set<String>) {
        for file in self.names where !names.contains(file) {
            try? FileManager.default.removeItem(at: folder.appendingPathComponent(file))
        }
    }

    func removeAll() { try? FileManager.default.removeItem(at: folder) }
}
