import AVFoundation
import SwiftData

/// Zwischenstand einer laufenden Aufnahme. Wird alle paar Sekunden neben den Ton-Teilstücken gesichert.
struct RecordingDraft: Codable, Equatable, Sendable {
    var id: UUID
    var startedAt: Date
    var languageCode: String
    var elapsed: Double = 0
    var segments: [Segment] = []
    var marks: [Double] = []

    var fileName: String { id.uuidString + ".m4a" }
}

/// Absturzschutz: je Aufnahme ein Ordner mit Zwischenstand und Ton-Teilstücken. Er verschwindet erst, wenn das
/// Gespräch sicher gespeichert ist. Liegt beim Start der App noch einer da, wird das Gespräch daraus gerettet.
struct RescueStore: Sendable {
    let base: URL
    /// Ordner der fertigen Tondateien.
    let recordings: URL

    static var standard: RescueStore {
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return RescueStore(base: support.appendingPathComponent("Rescue", isDirectory: true), recordings: Storage.recordingsFolder)
    }

    /// Schreiben immer der Reihe nach, damit nach dem Aufräumen kein alter Zwischenstand mehr ankommt.
    private static let queue = DispatchQueue(label: "wortlaut.rescue")

    static func partName(_ index: Int) -> String { String(format: "part-%05d.m4a", index) }

    func folder(_ id: UUID) -> URL { base.appendingPathComponent(id.uuidString, isDirectory: true) }
    func audioURL(_ draft: RecordingDraft) -> URL { recordings.appendingPathComponent(draft.fileName) }

    /// Neue Teilstücke müssen auch bei gesperrtem iPhone angelegt werden können, daher Schutz „bis zum ersten Entsperren“.
    func open(_ draft: RecordingDraft) throws {
        try FileManager.default.createDirectory(at: folder(draft.id), withIntermediateDirectories: true,
                                                attributes: [.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication])
        save(draft)
    }

    func save(_ draft: RecordingDraft) {
        let target = folder(draft.id)
        Self.queue.async {
            guard FileManager.default.fileExists(atPath: target.path), let data = try? JSONEncoder().encode(draft) else { return }
            try? data.write(to: target.appendingPathComponent("draft.json"),
                            options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        }
    }

    func clear(_ id: UUID) {
        let target = folder(id)
        Self.queue.sync { try? FileManager.default.removeItem(at: target) }
    }

    /// Aufnahmen, die nicht zu Ende gespeichert wurden.
    func pending() -> [RecordingDraft] {
        Self.queue.sync {
            let folders = (try? FileManager.default.contentsOfDirectory(at: base, includingPropertiesForKeys: [.creationDateKey])) ?? []
            return folders.compactMap { folder in
                guard let id = UUID(uuidString: folder.lastPathComponent) else { return nil }
                if let data = try? Data(contentsOf: folder.appendingPathComponent("draft.json")),
                   let draft = try? JSONDecoder().decode(RecordingDraft.self, from: data) { return draft }
                let created = (try? folder.resourceValues(forKeys: [.creationDateKey]))?.creationDate
                return RecordingDraft(id: id, startedAt: created ?? .now, languageCode: Recorder.preferredLanguage)
            }
            .sorted { $0.startedAt < $1.startedAt }
        }
    }

    /// Stellt die Tondatei her und liefert ihre Länge. Ist die eigentliche Datei lesbar, bleibt sie; sonst werden die
    /// Teilstücke zusammengesetzt. `nil`: Es gibt keinen lesbaren Ton.
    func restoreAudio(_ draft: RecordingDraft) -> Double? {
        let target = audioURL(draft)
        let parts = ((try? FileManager.default.contentsOfDirectory(at: folder(draft.id), includingPropertiesForKeys: nil)) ?? [])
            .filter { $0.pathExtension == "m4a" }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
        let partsLength = parts.reduce(0) { $0 + (Self.length(of: $1) ?? 0) }
        if let whole = Self.length(of: target), whole > 0, whole >= partsLength - 1 { return whole }
        guard partsLength > 0 else { return nil }
        let joined = folder(draft.id).appendingPathComponent("joined.tmp.m4a")
        try? FileManager.default.removeItem(at: joined)
        guard Self.join(parts, into: joined) else { return nil }
        try? FileManager.default.removeItem(at: target)
        guard (try? FileManager.default.moveItem(at: joined, to: target)) != nil else { return nil }
        return Self.length(of: target)
    }

    static func length(of url: URL) -> Double? {
        guard let file = try? AVAudioFile(forReading: url), file.fileFormat.sampleRate > 0 else { return nil }
        return Double(file.length) / file.fileFormat.sampleRate
    }

    private static func join(_ parts: [URL], into target: URL) -> Bool {
        guard let output = try? AVAudioFile(forWriting: target, settings: AudioTap.fileSettings, commonFormat: .pcmFormatFloat32, interleaved: false) else { return false }
        var written = false
        for url in parts {
            // Das letzte, beim Absturz offene Teilstück ist nicht lesbar und wird ausgelassen.
            guard let input = try? AVAudioFile(forReading: url),
                  let buffer = AVAudioPCMBuffer(pcmFormat: input.processingFormat, frameCapacity: 44_100) else { continue }
            while input.framePosition < input.length {
                guard (try? input.read(into: buffer)) != nil, buffer.frameLength > 0 else { break }
                guard (try? output.write(from: buffer)) != nil else { return false }
                written = true
            }
        }
        return written
    }
}

/// Rettet beim Start der App Gespräche, die durch Absturz oder leeren Akku nicht gespeichert wurden.
@MainActor
enum Rescue {
    /// Legt gerettete Gespräche an und gibt ihre Anzahl zurück.
    static func run(store: RescueStore, context: ModelContext) async -> Int {
        var count = 0
        for draft in store.pending() {
            let name = draft.fileName
            let known = (try? context.fetchCount(FetchDescriptor<Conversation>(predicate: #Predicate { $0.audioFile == name }))) ?? 0
            if known > 0 { store.clear(draft.id); continue }
            let length = await Task.detached { store.restoreAudio(draft) }.value
            guard length ?? 0 >= 1 || !draft.segments.isEmpty else { store.clear(draft.id); continue }
            let conversation = Conversation.make(from: draft, duration: length ?? draft.elapsed, hasAudio: length != nil)
            context.insert(conversation)
            guard (try? context.save()) != nil else { context.delete(conversation); continue }
            store.clear(draft.id)
            count += 1
        }
        return count
    }
}

extension Conversation {
    /// Gespräch aus einer fertigen oder geretteten Aufnahme.
    static func make(from draft: RecordingDraft, duration: Double, hasAudio: Bool = true) -> Conversation {
        let stamp = draft.startedAt.formatted(Date.FormatStyle(date: .abbreviated, time: .shortened, locale: AppLanguageChoice.locale))
        let conversation = Conversation(
            title: TitleSuggestion.make(from: draft.segments, date: draft.startedAt, fallback: T("conversation.untitled", stamp)),
            createdAt: draft.startedAt, duration: duration, audioFile: hasAudio ? draft.fileName : "",
            segments: Marks.apply(draft.marks, to: draft.segments), languageCode: draft.languageCode
        )
        conversation.markTimes = draft.marks
        return conversation
    }
}
