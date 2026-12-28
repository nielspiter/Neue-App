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
    /// Von Hand korrigiert. (Freiwillig: Ältere Stände der App kennen es nicht.)
    var isCorrected: Bool?

    /// Zeiten, die sich nicht speichern lassen (unendlich, keine Zahl), würden sonst die ganze Abschrift unspeicherbar machen.
    var storable: Segment {
        var copy = self
        copy.start = start.isFinite ? max(0, start) : 0
        copy.end = end.isFinite ? max(copy.start, end) : copy.start
        return copy
    }
}

/// Sprecher-Namen. „Ich“ wird sprachunabhängig gespeichert und erst beim Anzeigen, Suchen und Teilen übersetzt, sonst wäre
/// man nach einem Sprachwechsel im eigenen Gespräch ein Fremder.
enum Speaker {
    static let me = "#me"
    /// So hieß „Ich“ in den 8 App-Sprachen, als noch das übersetzte Wort gespeichert wurde.
    private static let words: Set<String> = ["Ich", "Me", "Moi", "Yo", "Io", "Eu", "Ik", "Ja"]

    static func normalized(_ name: String?) -> String? {
        guard let name, words.contains(name) else { return name }
        return me
    }

    static func isMe(_ name: String?) -> Bool { normalized(name) == me }
    static func display(_ name: String) -> String { isMe(name) ? T("speaker.me") : name }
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
    /// Frühere Fassungen der Abschrift, neueste zuerst (JSON `[TranscriptVersion]`), damit nichts verloren geht.
    var previousData: Data?
    /// Der jetzige Text wurde von Hand korrigiert.
    var isHandEdited: Bool?
    /// Der Text wurde nach dem Zusammenfassen geändert.
    var isSummaryOutdated: Bool?
    /// Abgehakte Punkte aus „Zu erledigen“ (JSON `[String]`).
    var doneTasksData: Data?
    /// Wann die Tondatei von außen übernommen wurde (`nil` = selbst aufgenommen). `createdAt` ist dann der Tag der Aufnahme.
    var importedAt: Date?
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
        get { ((try? JSONDecoder().decode([Segment].self, from: segmentsData)) ?? []).withNormalizedSpeakers }
        // Lässt sich der neue Text nicht verpacken, bleibt der alte.
        set {
            guard let data = try? JSONEncoder().encode(newValue.map(\.storable)) else { return }
            if summary != nil, segments.map(\.text) != newValue.map(\.text) { isSummaryOutdated = true }
            segmentsData = data
        }
    }

    var gaps: [Gap] {
        get { gapsData.flatMap { try? JSONDecoder().decode([Gap].self, from: $0) } ?? [] }
        set { gapsData = newValue.isEmpty ? nil : (try? JSONEncoder().encode(newValue)) ?? gapsData }
    }

    /// Frühere Fassungen, neueste zuerst. (Ältere Stände der App haben nur eine einzelne gespeichert.)
    var previousVersions: [TranscriptVersion] {
        get {
            guard let previousData else { return [] }
            if let list = try? JSONDecoder().decode([TranscriptVersion].self, from: previousData) { return list }
            return (try? JSONDecoder().decode(TranscriptVersion.self, from: previousData)).map { [$0] } ?? []
        }
        set { previousData = newValue.isEmpty ? nil : (try? JSONEncoder().encode(newValue)) ?? previousData }
    }

    /// Der jetzige Stand der Abschrift.
    var version: TranscriptVersion {
        TranscriptVersion(segments: segments, gaps: gaps, languageCode: languageCode, savedAt: .now, isHandEdited: isHandEdited)
    }

    /// Setzt eine neue Fassung ein und hebt die bisherige auf.
    func replaceTranscript(with new: TranscriptVersion) {
        let old = version
        var kept = previousVersions.filter { !$0.hasSameText(as: new) }
        // Ein selbst vergebener Titel bleibt; ein vorgeschlagener folgt dem neuen Text.
        if title == TitleSuggestion.make(from: old.segments, languageCode: old.languageCode, fallback: "") {
            title = TitleSuggestion.make(from: new.segments, languageCode: new.languageCode, fallback: title)
        }
        segments = new.segments
        gaps = new.gaps
        languageCode = new.languageCode
        isHandEdited = new.isHandEdited
        if !old.segments.isEmpty, !old.hasSameText(as: new) { kept.insert(old, at: 0) }
        previousVersions = TranscriptVersion.trimmed(kept)
    }

    /// Zählt für die Gratis-Woche an diesem Tag: Eine alte, heute übernommene Aufnahme zählt heute.
    var countedAt: Date { importedAt ?? createdAt }

    /// Kennung der Aufnahme; so heißt auch ihr Ordner im Absturzschutz.
    var recordingID: UUID? { UUID(uuidString: (audioFile as NSString).deletingPathExtension) }

    var markTimes: [Double] {
        get { marksData.flatMap { try? JSONDecoder().decode([Double].self, from: $0) } ?? [] }
        set { marksData = newValue.isEmpty ? nil : try? JSONEncoder().encode(newValue) }
    }

    /// Wortlaut der abgehakten Punkte aus „Zu erledigen“.
    var doneTasks: [String] {
        get { doneTasksData.flatMap { try? JSONDecoder().decode([String].self, from: $0) } ?? [] }
        set { doneTasksData = newValue.isEmpty ? nil : try? JSONEncoder().encode(newValue) }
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
    /// Wann diese Fassung abgelöst wurde. (Freiwillig wie die nächste Angabe: Ältere Stände der App kennen beides nicht.)
    var savedAt: Date?
    var isHandEdited: Bool?

    /// So viele frühere Fassungen bleiben je Gespräch.
    static let limit = 3

    func hasSameText(as other: TranscriptVersion) -> Bool {
        languageCode == other.languageCode && segments.map(\.text) == other.segments.map(\.text) && segments.map(\.speaker) == other.segments.map(\.speaker)
    }

    /// Kürzt auf `limit`. Fassungen mit Korrekturen von Hand gehen zuletzt: Nur sie lassen sich nicht neu erzeugen.
    static func trimmed(_ versions: [TranscriptVersion]) -> [TranscriptVersion] {
        var result = versions
        while result.count > limit {
            // Die gerade abgelöste Fassung (an erster Stelle) bleibt immer.
            let expendable = result.indices.dropFirst().last { result[$0].isHandEdited != true }
            result.remove(at: expendable ?? result.count - 1)
        }
        return result
    }
}

extension Array where Element == Segment {
    var withNormalizedSpeakers: [Segment] {
        map { segment in
            var segment = segment
            segment.speaker = Speaker.normalized(segment.speaker)
            return segment
        }
    }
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
