import Foundation
import SwiftData

/// Ein Absatz der Abschrift mit Zeitmarken (Sekunden ab Beginn der Aufnahme).
struct Segment: Codable, Hashable, Identifiable, Sendable {
    var id = UUID()
    var start: Double
    var end: Double
    var text: String
    /// Von Hand vergebener Name (Wortlaut erkennt Stimmen nicht selbst).
    var speaker: String?
    /// Vom Nutzer markiert („wichtig“).
    var marked = false
}

/// Ein aufgenommenes Gespräch. Ton und Text liegen nur auf diesem iPhone.
@Model
final class Conversation {
    var id: UUID
    var title: String
    var createdAt: Date
    /// Länge der Aufnahme in Sekunden.
    var duration: Double
    /// Dateiname der Tondatei im Ordner `Recordings` (leer = Beispiel ohne Ton).
    var audioFile: String
    /// Absätze als JSON (`[Segment]`).
    var segmentsData: Data
    /// Zusammenfassung, nur wenn das iPhone sie selbst erstellen konnte.
    var summary: String?
    /// Sprache der Erkennung, z. B. "de-DE".
    var languageCode: String
    var folder: Folder?

    init(title: String, createdAt: Date = .now, duration: Double = 0, audioFile: String = "",
         segments: [Segment] = [], languageCode: String = "de-DE", folder: Folder? = nil) {
        self.id = UUID()
        self.title = title
        self.createdAt = createdAt
        self.duration = duration
        self.audioFile = audioFile
        self.segmentsData = (try? JSONEncoder().encode(segments)) ?? Data()
        self.languageCode = languageCode
        self.folder = folder
    }

    var segments: [Segment] {
        get { (try? JSONDecoder().decode([Segment].self, from: segmentsData)) ?? [] }
        set { segmentsData = (try? JSONEncoder().encode(newValue)) ?? Data() }
    }

    var fullText: String { segments.map(\.text).joined(separator: " ") }

    /// Anfang des Textes für Listen.
    var preview: String {
        let text = fullText.trimmingCharacters(in: .whitespacesAndNewlines)
        return text.isEmpty ? "" : "„" + String(text.prefix(90)) + (text.count > 90 ? " …" : "“")
    }

    var audioURL: URL? { audioFile.isEmpty ? nil : Storage.recordingsFolder.appendingPathComponent(audioFile) }
    var markedCount: Int { segments.filter(\.marked).count }
}

/// Eigener Ordner mit Farbe (Index in `FolderPalette`).
@Model
final class Folder {
    var id: UUID
    var name: String
    var colorIndex: Int
    var createdAt: Date
    @Relationship(deleteRule: .nullify, inverse: \Conversation.folder)
    var conversations: [Conversation] = []

    init(name: String, colorIndex: Int, createdAt: Date = .now) {
        self.id = UUID()
        self.name = name
        self.colorIndex = colorIndex
        self.createdAt = createdAt
    }

    var totalDuration: Double { conversations.reduce(0) { $0 + $1.duration } }
}

/// Ablage der Tondateien. Schutz „bis zum ersten Entsperren geschlossen“, damit eine laufende Aufnahme bei
/// gesperrtem Bildschirm weiterschreiben kann (`completeUnlessOpen`).
enum Storage {
    static var recordingsFolder: URL {
        let base = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let folder = base.appendingPathComponent("Recordings", isDirectory: true)
        if !FileManager.default.fileExists(atPath: folder.path) {
            try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true,
                                                     attributes: [.protectionKey: FileProtectionType.completeUnlessOpen])
        }
        return folder
    }

    static func newRecordingURL() -> URL {
        recordingsFolder.appendingPathComponent(UUID().uuidString + ".m4a")
    }

    /// Belegter Speicher aller Aufnahmen in Bytes.
    static func usedBytes() -> Int64 {
        let files = (try? FileManager.default.contentsOfDirectory(at: recordingsFolder, includingPropertiesForKeys: [.fileSizeKey])) ?? []
        return files.reduce(0) { sum, url in
            sum + Int64((try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0)
        }
    }

    static func deleteAll() {
        let files = (try? FileManager.default.contentsOfDirectory(at: recordingsFolder, includingPropertiesForKeys: nil)) ?? []
        for url in files { try? FileManager.default.removeItem(at: url) }
    }
}

/// Feste Ordner-Farben (eigene Palette).
enum FolderPalette {
    static let hex: [UInt32] = [0x4B3BCB, 0x0E7C66, 0xD9822B, 0xC2416B, 0x2F6FB0, 0x7A6A2F]
}
