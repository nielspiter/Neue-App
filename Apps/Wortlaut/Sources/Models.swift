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

    /// Zeiten, die sich nicht speichern lassen (unendlich, keine Zahl), würden sonst die ganze Abschrift unspeicherbar machen.
    var storable: Segment {
        var copy = self
        copy.start = start.isFinite ? max(0, start) : 0
        copy.end = end.isFinite ? max(copy.start, end) : copy.start
        return copy
    }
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
    /// Zeitpunkte der Markierungen bei der Aufnahme (JSON `[Double]`); bleiben erhalten, wenn die Abschrift neu entsteht.
    var marksData: Data?
    /// Stellen, an denen Ton oder Text fehlt (JSON `[Gap]`).
    var gapsData: Data?
    /// Die Abschrift vor dem letzten Neuschreiben (JSON `TranscriptVersion`), damit nichts verloren geht.
    var previousData: Data?
    var folder: Folder?

    init(title: String, createdAt: Date = .now, duration: Double = 0, audioFile: String = "",
         segments: [Segment] = [], languageCode: String = "de-DE", folder: Folder? = nil) {
        self.id = UUID()
        self.title = title
        self.createdAt = createdAt
        self.duration = duration
        self.audioFile = audioFile
        self.segmentsData = (try? JSONEncoder().encode(segments.map(\.storable))) ?? Data()
        self.languageCode = languageCode
        self.folder = folder
    }

    var segments: [Segment] {
        get { (try? JSONDecoder().decode([Segment].self, from: segmentsData)) ?? [] }
        // Lässt sich der neue Text nicht verpacken, bleibt der alte.
        set { if let data = try? JSONEncoder().encode(newValue.map(\.storable)) { segmentsData = data } }
    }

    var gaps: [Gap] {
        get { gapsData.flatMap { try? JSONDecoder().decode([Gap].self, from: $0) } ?? [] }
        set { gapsData = newValue.isEmpty ? nil : (try? JSONEncoder().encode(newValue)) ?? gapsData }
    }

    var previous: TranscriptVersion? {
        get { previousData.flatMap { try? JSONDecoder().decode(TranscriptVersion.self, from: $0) } }
        set { previousData = newValue.flatMap { try? JSONEncoder().encode($0) } }
    }

    /// Der jetzige Stand der Abschrift.
    var version: TranscriptVersion { TranscriptVersion(segments: segments, gaps: gaps, languageCode: languageCode) }

    /// Setzt eine neue Fassung ein und hebt die bisherige auf.
    func replaceTranscript(with new: TranscriptVersion) {
        let old = version
        segments = new.segments
        gaps = new.gaps
        languageCode = new.languageCode
        previous = old.segments.isEmpty ? nil : old
    }

    /// Kennung der Aufnahme; so heißt auch ihr Ordner im Absturzschutz.
    var recordingID: UUID? { UUID(uuidString: (audioFile as NSString).deletingPathExtension) }

    var markTimes: [Double] {
        get { marksData.flatMap { try? JSONDecoder().decode([Double].self, from: $0) } ?? [] }
        set { marksData = newValue.isEmpty ? nil : try? JSONEncoder().encode(newValue) }
    }

    var fullText: String { segments.map(\.text).joined(separator: " ") }

    var audioURL: URL? { audioFile.isEmpty ? nil : Storage.recordingsFolder.appendingPathComponent(audioFile) }
    var markedCount: Int { segments.filter(\.marked).count }
}

/// Eine Fassung der Abschrift mit ihren Lücken.
struct TranscriptVersion: Codable, Equatable, Sendable {
    var segments: [Segment]
    var gaps: [Gap]
    var languageCode: String
}

/// Eigener Ordner. (`colorIndex` stammt aus der ersten Fassung; die Ordner zeigen heute ihr Gesprächsband.)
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

    /// Freier Speicher in Bytes (`nil`, wenn das System nichts sagt).
    static func freeBytes() -> Int64? {
        (try? recordingsFolder.resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey]))?.volumeAvailableCapacityForImportantUsage
    }

    /// Belegter Speicher aller Aufnahmen in Bytes.
    static func usedBytes() -> Int64 {
        let files = (try? FileManager.default.contentsOfDirectory(at: recordingsFolder, includingPropertiesForKeys: [.fileSizeKey])) ?? []
        return files.reduce(0) { sum, url in
            sum + Int64((try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0)
        }
    }
}
