import Foundation
import ImageIO
import Observation
import PDFKit
import UniformTypeIdentifiers

/// Ein Beleg in der Sicherungsdatei.
struct ReceiptRecord: Codable, Equatable {
    var name: String
    var data: Data
}

/// Ein Beleg, fertig zum Ablegen: PDF unverändert, Foto verkleinert und ohne Ort, Gerät und Aufnahmezeit.
struct ReceiptFile: Equatable, Sendable {
    /// Größer wird keine Datei: Viele Postfächer nehmen größere Anhänge nicht an.
    static let maxBytes = 5_000_000
    static let maxPixels = 2400

    enum Problem: String, Error { case full, large, unreadable, failed }

    let data: Data
    let ext: String

    init(_ raw: Data) throws {
        if raw.starts(with: Data("%PDF".utf8)) {
            guard raw.count <= Self.maxBytes else { throw Problem.large }
            guard PDFDocument(data: raw) != nil else { throw Problem.unreadable }
            data = raw
            ext = "pdf"
        } else {
            guard let photo = Self.cleanPhoto(raw) else { throw Problem.unreadable }
            guard photo.count <= Self.maxBytes else { throw Problem.large }
            data = photo
            ext = "jpg"
        }
    }

    /// Neu als JPEG geschrieben: Die Angaben im Original (auch der Aufnahmeort) kommen nicht mit.
    static func cleanPhoto(_ raw: Data) -> Data? {
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixels
        ]
        guard let source = CGImageSourceCreateWithData(raw as CFData, nil),
              let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else { return nil }
        let out = NSMutableData()
        guard let target = CGImageDestinationCreateWithData(out, UTType.jpeg.identifier as CFString, 1, nil) else { return nil }
        CGImageDestinationAddImage(target, image, [kCGImageDestinationLossyCompressionQuality: 0.8] as CFDictionary)
        return CGImageDestinationFinalize(target) ? out as Data : nil
    }

    /// Einfacher Dateiname ohne Endung: keine Pfade, keine versteckten Dateien, nicht endlos lang.
    static func cleanName(_ name: String, fallback: String) -> String {
        let base = (name as NSString).deletingPathExtension
        let bad = CharacterSet(charactersIn: "/\\:").union(.controlCharacters)
        let text = base.components(separatedBy: bad).joined(separator: " ").trimmingCharacters(in: CharacterSet(charactersIn: ". "))
        return text.isEmpty ? fallback : String(text.prefix(60))
    }
}

/// Belege je Akte: Dateien im Ordner der App, `Belege/<Kennung der Akte>/`, geschützt, solange das iPhone gesperrt ist.
/// Hinaus gehen sie nur, wenn man sie mit dem Brief teilt oder die Akten sichert.
@MainActor
@Observable
final class ReceiptStore {
    static let shared = ReceiptStore()
    static let maxPerCase = 10

    @ObservationIgnored let folder: URL
    /// Zählt Änderungen, damit die Ansichten die Dateien neu lesen.
    private var revision = 0

    init(folder: URL? = nil) {
        self.folder = folder ?? (FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory).appendingPathComponent("Belege", isDirectory: true)
    }

    private func home(_ id: UUID) -> URL { folder.appendingPathComponent(id.uuidString, isDirectory: true) }

    func list(_ id: UUID) -> [URL] {
        _ = revision
        let files = (try? FileManager.default.contentsOfDirectory(at: home(id), includingPropertiesForKeys: nil, options: .skipsHiddenFiles)) ?? []
        return files.sorted { $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending }
    }

    /// Legt den Beleg ab; ein schon vergebener Name bekommt eine Nummer.
    func add(_ file: ReceiptFile, name: String, to id: UUID) throws {
        let taken = Set(list(id).map { $0.lastPathComponent.lowercased() })
        guard taken.count < Self.maxPerCase else { throw ReceiptFile.Problem.full }
        let base = ReceiptFile.cleanName(name, fallback: T("receipts.name"))
        var full = "\(base).\(file.ext)", n = 2
        while taken.contains(full.lowercased()) { full = "\(base) \(n).\(file.ext)"; n += 1 }
        do {
            try FileManager.default.createDirectory(at: home(id), withIntermediateDirectories: true)
            try file.data.write(to: home(id).appendingPathComponent(full), options: [.atomic, .completeFileProtection])
        } catch {
            throw ReceiptFile.Problem.failed
        }
        revision += 1
    }

    func remove(_ url: URL) {
        try? FileManager.default.removeItem(at: url)
        revision += 1
    }

    /// Mit der Akte gehen ihre Belege.
    func removeAll(of id: UUID) {
        try? FileManager.default.removeItem(at: home(id))
        revision += 1
    }

    func removeAll() {
        try? FileManager.default.removeItem(at: folder)
        revision += 1
    }

    /// Belege ohne Akte (z. B. nach einem Abbruch beim Löschen) entfernen.
    func sweep(keep ids: Set<UUID>) {
        let names = Set(ids.map(\.uuidString))
        let homes = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
        for home in homes where !names.contains(home.lastPathComponent) { try? FileManager.default.removeItem(at: home) }
        revision += 1
    }

    // MARK: Sicherung

    func records(_ id: UUID) -> [ReceiptRecord] {
        list(id).compactMap { url in (try? Data(contentsOf: url)).map { ReceiptRecord(name: url.lastPathComponent, data: $0) } }
    }

    /// Aus einer Sicherung, mit denselben Prüfungen wie beim Anhängen. Gibt zurück, wie viele sich nicht ablegen ließen.
    func restore(_ records: [ReceiptRecord], to id: UUID) -> Int {
        records.filter { record in
            guard let file = try? ReceiptFile(record.data) else { return true }
            return (try? add(file, name: record.name, to: id)) == nil
        }.count
    }
}
