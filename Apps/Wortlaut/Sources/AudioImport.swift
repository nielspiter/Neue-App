import AVFoundation
import Observation
import SwiftUI

/// Tondateien, die in die App sollen: über „Teilen“ aus Sprachmemos, Mail oder Dateien, oder über „Datei wählen“.
/// Der Auftrag überlebt das Ende der App: Geteiltes liegt als Kopie im Eingang, für Gewähltes ist ein Verweis gemerkt. Beides verschwindet erst,
/// wenn die Übernahme zu Ende ist; was beim nächsten Start noch da ist, bietet die App wieder an.
@MainActor
@Observable
final class ImportInbox {
    static let shared = ImportInbox()

    /// Verweise auf gewählte Dateien, deren Übernahme noch nicht zu Ende ist (Pfad → Verweis von iOS).
    nonisolated static let key = "wortlaut.imports"

    private(set) var files: [URL] = []
    /// Beim letzten Mal nicht fertig geworden: Die App fragt, ob es weitergehen soll. Von selbst beginnt sie nicht, sonst könnte eine Datei,
    /// an der die App abstürzt, jeden Start abstürzen lassen.
    private(set) var interrupted: [URL] = []
    @ObservationIgnored private let inbox: URL
    @ObservationIgnored private let defaults: UserDefaults

    init(inbox: URL = ImportInbox.folder, defaults: UserDefaults = .standard) {
        self.inbox = inbox
        self.defaults = defaults
    }

    func add(_ url: URL) {
        interrupted.removeAll { Self.path($0) == Self.path(url) }
        guard !files.contains(where: { Self.path($0) == Self.path(url) }) else { return }
        files.append(url)
        remember(url)
    }

    func takeFirst() -> URL? { files.isEmpty ? nil : files.removeFirst() }

    /// Doch nicht übernehmen: die Kopien löschen, die iOS für die App angelegt hat.
    func clear() {
        files.forEach { finish($0) }
        files = []
    }

    /// Übernommen, abgebrochen oder nicht lesbar: Dieser Auftrag ist zu Ende.
    func finish(_ url: URL) {
        Self.discard(url, inbox: inbox)
        chosen[Self.path(url)] = nil
    }

    /// Beim Start: Was liegt vom letzten Mal noch da? `importing` = wird gerade übernommen.
    func findInterrupted(importing: URL? = nil) {
        func date(_ url: URL) -> Date { (try? url.resourceValues(forKeys: [.creationDateKey]))?.creationDate ?? .distantPast }
        let copies = (try? FileManager.default.contentsOfDirectory(at: inbox, includingPropertiesForKeys: [.creationDateKey],
                                                                   options: .skipsHiddenFiles)) ?? []
        var found = copies.sorted { date($0) < date($1) }
        for (path, mark) in chosen {
            var isStale = false
            chosen[path] = nil
            // Die Datei gibt es nicht mehr: Dann ist auch nichts mehr zu übernehmen.
            guard let url = try? URL(resolvingBookmarkData: mark, bookmarkDataIsStale: &isStale) else { continue }
            chosen[Self.path(url)] = mark
            found.append(url)
        }
        var busy = files
        if let importing { busy.append(importing) }
        let taken = Set(busy.map { Self.path($0) })
        interrupted = found.filter { !taken.contains(Self.path($0)) }
    }

    func resumeInterrupted() {
        let again = interrupted
        interrupted = []
        again.forEach { add($0) }
    }

    func dropInterrupted() {
        interrupted.forEach { finish($0) }
        interrupted = []
    }

    /// „Alles löschen“: Die Dateien selbst räumt `Removal`.
    func forgetAll() {
        files = []
        interrupted = []
    }

    private var chosen: [String: Data] {
        get { defaults.dictionary(forKey: Self.key) as? [String: Data] ?? [:] }
        set { if newValue.isEmpty { defaults.removeObject(forKey: Self.key) } else { defaults.set(newValue, forKey: Self.key) } }
    }

    /// Eine Kopie im Eingang findet sich von selbst wieder; für eine Datei von außerhalb braucht es einen Verweis.
    private func remember(_ url: URL) {
        guard Self.path(url.deletingLastPathComponent()) != Self.path(inbox) else { return }
        let isScoped = url.startAccessingSecurityScopedResource()
        defer { if isScoped { url.stopAccessingSecurityScopedResource() } }
        if let mark = try? url.bookmarkData() { chosen[Self.path(url)] = mark }
    }

    nonisolated private static func path(_ url: URL) -> String { url.resolvingSymlinksInPath().standardizedFileURL.path }

    /// Hier legt iOS Dateien ab, die über „Teilen“ kommen.
    nonisolated static var folder: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("Inbox", isDirectory: true)
    }

    /// Löscht nur die Kopie im eigenen Eingang, nie die Datei, die jemand in „Dateien“ gewählt hat.
    nonisolated static func discard(_ url: URL, inbox: URL = ImportInbox.folder) {
        guard path(url.deletingLastPathComponent()) == path(inbox) else { return }
        try? FileManager.default.removeItem(at: url)
    }

    /// Halbfertiges, falls die App beim Übernehmen beendet wurde. Der Eingang bleibt: Darüber entscheidet die Rückfrage (`findInterrupted`).
    nonisolated static func clearLeftovers(working: URL = AudioImport.folder) { try? FileManager.default.removeItem(at: working) }
}

/// Macht aus einer fremden Tondatei eine wie aus der eigenen Aufnahme (m4a, mono). Dabei fallen fremde Angaben in der Datei
/// (zum Beispiel ein Ort) weg. Das Original bleibt unberührt, wo es ist.
enum AudioImport {
    enum Failure: Error, Equatable { case unreadable, short, space }

    struct Prepared: Sendable {
        var file: URL
        var length: Double
        /// Wann aufgenommen wurde, wenn die Datei es sagt.
        var recordedAt: Date?
        var name: String
    }

    /// Zwischenablage; je Übernahme ein eigener Ordner darin.
    static var folder: URL { FileManager.default.temporaryDirectory.appendingPathComponent("import", isDirectory: true) }

    static func prepare(_ source: URL, in folder: URL, freeBytes: Int64?, now: Date = .now,
                        progress: @escaping @Sendable (Double) -> Void) async throws -> Prepared {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let copy = folder.appendingPathComponent("original").appendingPathExtension(source.pathExtension)
        try fetch(source, to: copy)
        try Task.checkCancellation()
        let target = folder.appendingPathComponent("sound.m4a")
        try convert(copy, to: target, freeBytes: freeBytes, progress: progress)
        // Erst nach dem Umrechnen gilt die Länge: Manche mp3-Dateien schätzen ihre nur.
        guard let length = RescueStore.readableLength(of: target) else { throw Failure.unreadable }
        guard length >= 1 else { throw Failure.short }
        return Prepared(file: target, length: length, recordedAt: await recordedAt(copy, now: now), name: name(of: source))
    }

    /// Kopiert die Datei; liegt sie nur in iCloud, lädt iOS sie dabei.
    private static func fetch(_ source: URL, to copy: URL) throws {
        let isScoped = source.startAccessingSecurityScopedResource()
        defer { if isScoped { source.stopAccessingSecurityScopedResource() } }
        var problem: NSError?
        var copyProblem: Error?
        NSFileCoordinator().coordinate(readingItemAt: source, options: [], error: &problem) { url in
            do { try FileManager.default.copyItem(at: url, to: copy) } catch { copyProblem = error }
        }
        if (copyProblem as? CocoaError)?.code == .fileWriteOutOfSpace { throw Failure.space }
        if problem != nil || copyProblem != nil { throw Failure.unreadable }
    }

    private static func convert(_ source: URL, to target: URL, freeBytes: Int64?, progress: (Double) -> Void) throws {
        guard let input = try? AVAudioFile(forReading: source), input.length > 0 else { throw Failure.unreadable }
        let rate = input.processingFormat.sampleRate
        guard rate > 0 else { throw Failure.unreadable }
        let seconds = Double(input.length) / rate
        // Etwa 8 kB je Sekunde, dazu dieselbe Reserve wie vor einer Aufnahme.
        if let freeBytes, freeBytes > 0, freeBytes < Int64(seconds * 9_000) + 50_000_000 { throw Failure.space }
        guard let output = try? AVAudioFile(forWriting: target, settings: AudioTap.fileSettings, commonFormat: .pcmFormatFloat32, interleaved: false),
              let buffer = AVAudioPCMBuffer(pcmFormat: input.processingFormat, frameCapacity: 65_536) else { throw Failure.unreadable }
        let converter = BufferConverter(target: AudioTap.format)
        while input.framePosition < input.length {
            try Task.checkCancellation()
            try autoreleasepool {
                do { try input.read(into: buffer) } catch {
                    // Mitten in der Datei kaputt: Ein still gekürztes Gespräch wäre schlimmer als keins.
                    guard Double(input.length - input.framePosition) / rate < 1 else { throw Failure.unreadable }
                    input.framePosition = input.length
                    return
                }
                guard buffer.frameLength > 0 else { input.framePosition = input.length; return }
                guard let mono = converter.convert(buffer) else { return }
                do { try output.write(from: mono) } catch { throw Failure.space }
            }
            progress(min(1, Double(input.framePosition) / Double(input.length)))
        }
    }

    private static func recordedAt(_ file: URL, now: Date) async -> Date? {
        guard let item = try? await AVURLAsset(url: file).load(.creationDate), let date = try? await item.load(.dateValue) else { return nil }
        return plausible(date, now: now)
    }

    /// Manche Geräte schreiben 1904 oder ein Datum in der Zukunft hinein.
    static func plausible(_ date: Date, now: Date) -> Date? {
        date > Date(timeIntervalSince1970: 946_684_800) && date <= now ? date : nil
    }

    static func name(of url: URL) -> String {
        String(url.deletingPathExtension().lastPathComponent.trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
    }
}

/// Eine Übernahme: umrechnen, abschreiben, und erst wenn beides fertig ist, in einem Zug ablegen. Bis dahin liegt alles nur in der
/// Zwischenablage; ein Abbruch lässt nichts zurück.
@MainActor
@Observable
final class ImportJob {
    enum Phase: Equatable {
        case reading(Double), writing(Double)
        case failed(AudioImport.Failure)
    }

    /// Das fertige Gespräch und, falls der Text fehlt, der Grund dafür.
    struct Done {
        var result: RecordingResult
        var note: String?
    }

    private(set) var phase = Phase.reading(0)
    @ObservationIgnored private let store: RescueStore
    @ObservationIgnored private let transcribe: TranscriptWork.Run
    @ObservationIgnored private let working: URL
    @ObservationIgnored private let inbox: ImportInbox
    @ObservationIgnored private let freeBytes: () -> Int64?

    init(store: RescueStore = .standard, transcribe: TranscriptWork.Run? = nil, working: URL = AudioImport.folder,
         inbox: ImportInbox? = nil, freeBytes: @escaping () -> Int64? = { Storage.freeBytes() }) {
        self.store = store
        self.transcribe = transcribe ?? TranscriptWork.onDevice
        self.working = working
        self.inbox = inbox ?? .shared
        self.freeBytes = freeBytes
    }

    /// Nur für Bildschirmfotos (`-shotImport YES`).
    static func demo() -> ImportJob {
        let job = ImportJob()
        job.phase = .writing(0.34)
        return job
    }

    /// `nil`: abgebrochen oder gescheitert (dann steht der Grund in `phase`).
    func run(_ source: URL, languageCode: String, now: Date = .now) async -> Done? {
        let folder = working.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer {
            try? FileManager.default.removeItem(at: folder)
            inbox.finish(source)
        }
        do {
            let ready = try await AudioImport.prepare(source, in: folder, freeBytes: freeBytes(), now: now) { [weak self] share in
                onMain { self?.reading(share) }
            }
            phase = .writing(0)
            let text = try await write(ready, languageCode: languageCode)
            try Task.checkCancellation()
            // Ab hier ohne Unterbrechung: Der Zwischenstand liegt im Absturzschutz, bevor die Datei an ihren Platz kommt.
            let draft = RecordingDraft(id: UUID(), startedAt: ready.recordedAt ?? now, languageCode: languageCode, elapsed: ready.length,
                                       segments: text.segments, marks: [], gaps: text.gaps, isFinished: true,
                                       importedAt: now, importName: ready.name)
            do {
                try store.open(draft)
                try FileManager.default.moveItem(at: ready.file, to: store.audioURL(draft))
            } catch {
                store.clear(draft.id)
                throw AudioImport.Failure.space
            }
            try? FileManager.default.setAttributes([.protectionKey: FileProtectionType.completeUnlessOpen], ofItemAtPath: store.audioURL(draft).path)
            return Done(result: RecordingResult(draft: draft, duration: ready.length), note: text.note)
        } catch is CancellationError {
            return nil
        } catch {
            if !Task.isCancelled { phase = .failed(error as? AudioImport.Failure ?? .unreadable) }
            return nil
        }
    }

    private func reading(_ share: Double) {
        if case .reading = phase { phase = .reading(share) }
    }

    /// Klappt die Abschrift nicht, bleibt wie bei einer Aufnahme der Ton, und die Stelle ohne Text steht sichtbar da.
    private func write(_ ready: AudioImport.Prepared, languageCode: String) async throws -> (segments: [Segment], gaps: [Gap], note: String?) {
        do {
            let rewrite = try await transcribe(ready.file, languageCode, nil) { [weak self] share in self?.phase = .writing(share) }
            let merged = rewrite.merge(into: [], gaps: [])
            return (merged.segments, merged.gaps, nil)
        } catch {
            if error is CancellationError || Task.isCancelled { throw CancellationError() }
            return ([], [Gap(kind: .text, start: 0, end: ready.length)], Self.note(for: error))
        }
    }

    static func note(for error: Error) -> String {
        switch error as? FileTranscriber.Failure {
        case .notAllowed: return T("import.notAllowed")
        case .unsupported: return T("transcript.redo.unsupported")
        default: return T("import.noText")
        }
    }
}
