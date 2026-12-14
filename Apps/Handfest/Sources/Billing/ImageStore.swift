import UIKit

/// Bilder der App (Firmenlogo, Fotos zur Leistung, Unterschrift) als Dateien nur auf diesem Gerät
/// (Application Support/Handfest/Bilder). Im Datenmodell steht nur der Dateiname.
enum ImageStore {
    static var directory: URL? {
        guard let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else { return nil }
        return base.appendingPathComponent("Handfest/Bilder", isDirectory: true)
    }

    /// Speichert ein Bild verkleinert (längste Seite höchstens `maxSide` Punkte) und gibt den Dateinamen zurück.
    @discardableResult
    static func save(_ image: UIImage, prefix: String, maxSide: CGFloat = 1600, png: Bool = false) -> String? {
        guard let directory else { return nil }
        let scaled = image.scaledDown(maxSide: maxSide)
        guard let data = png ? scaled.pngData() : scaled.jpegData(compressionQuality: 0.8) else { return nil }
        let name = prefix + "-" + UUID().uuidString + (png ? ".png" : ".jpg")
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            try data.write(to: directory.appendingPathComponent(name), options: [.atomic, .completeFileProtection])
            return name
        } catch {
            return nil
        }
    }

    static func load(_ name: String) -> UIImage? {
        guard !name.isEmpty, let url = directory?.appendingPathComponent(name) else { return nil }
        return UIImage(contentsOfFile: url.path)
    }

    static func delete(_ name: String) {
        guard !name.isEmpty, let url = directory?.appendingPathComponent(name) else { return }
        try? FileManager.default.removeItem(at: url)
    }

    static func deleteAll() {
        guard let directory else { return }
        try? FileManager.default.removeItem(at: directory)
    }

    /// Dateiname der Unterschrift eines Dokuments.
    static func signatureName(for id: UUID) -> String { "unterschrift-" + id.uuidString + ".png" }

    static func saveSignature(_ image: UIImage, for id: UUID) -> Bool {
        guard let directory, let data = image.pngData() else { return false }
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            try data.write(to: directory.appendingPathComponent(signatureName(for: id)), options: [.atomic, .completeFileProtection])
            return true
        } catch {
            return false
        }
    }
}

extension UIImage {
    func scaledDown(maxSide: CGFloat) -> UIImage {
        let longest = max(size.width, size.height)
        guard longest > maxSide, longest > 0 else { return self }
        let factor = maxSide / longest
        let target = CGSize(width: (size.width * factor).rounded(), height: (size.height * factor).rounded())
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        return UIGraphicsImageRenderer(size: target, format: format).image { _ in draw(in: CGRect(origin: .zero, size: target)) }
    }
}
