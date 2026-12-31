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
    /// Lücken bis hierher. (Freiwillig, damit Zwischenstände älterer Fassungen lesbar bleiben.)
    var gaps: [Gap]?
    /// Ordentlich beendet: `elapsed` ist dann die genaue Länge. (Freiwillig wie `gaps`.)
    var isFinished: Bool?
    /// Von außen übernommen: wann, und wie die Datei hieß. (Freiwillig wie `gaps`.)
    var importedAt: Date?
    var importName: String?

    var fileName: String { id.uuidString + ".m4a" }
    /// Dieser Zeitpunkt zählt für die Gratis-Woche.
    var countedAt: Date { importedAt ?? startedAt }
}

/// Absturzschutz: je Aufnahme ein Ordner mit Zwischenstand und Ton-Teilstücken. Er verschwindet erst, wenn das
/// Gespräch gespeichert **und** seine Tondatei nachweislich lesbar ist. Liegt beim Start der App noch einer da, wird das
/// Gespräch daraus gerettet.
struct RescueStore: Sendable {
    let base: URL
    /// Ordner der fertigen Tondateien.
    let recordings: URL
    /// Setzt Teilstücke zusammen und liefert die Lücken; `nil` = nicht gelungen. In Tests ersetzt.
    var join: @Sendable (_ parts: [URL], _ target: URL) -> [Gap]? = { RescueStore.joinParts($0, into: $1) }

    enum Restored: Equatable, Sendable {
        /// Die Tondatei ist lesbar und vollständig.
        case ready(length: Double, gaps: [Gap])
        /// Es gibt keinen lesbaren Ton.
        case nothing
        /// Der Ton ist in Teilstücken da, ließ sich aber noch nicht zusammensetzen (meist: Speicher voll).
        case blocked
    }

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
            var draft = draft
            draft.segments = draft.segments.map(\.storable)
            guard FileManager.default.fileExists(atPath: target.path), let data = try? JSONEncoder().encode(draft) else { return }
            try? data.write(to: target.appendingPathComponent("draft.json"),
                            options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        }
    }

    func clear(_ id: UUID) {
        let target = folder(id)
        Self.queue.sync { try? FileManager.default.removeItem(at: target) }
    }

    /// Alles löschen, auch noch nicht gerettete Aufnahmen.
    func clearAll() {
        Self.queue.sync { try? FileManager.default.removeItem(at: base) }
    }

    /// Liegt zu dieser Aufnahme noch gesicherter Ton bereit?
    func hasParts(_ id: UUID) -> Bool { !parts(id).isEmpty }

    private func parts(_ id: UUID) -> [URL] {
        ((try? FileManager.default.contentsOfDirectory(at: folder(id), includingPropertiesForKeys: nil)) ?? [])
            .filter { $0.lastPathComponent.hasPrefix("part-") }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
    }

    func draft(_ id: UUID) -> RecordingDraft? {
        (try? Data(contentsOf: folder(id).appendingPathComponent("draft.json")))
            .flatMap { try? JSONDecoder().decode(RecordingDraft.self, from: $0) }
    }

    /// Aufnahmen, die nicht zu Ende gespeichert wurden.
    func pending() -> [RecordingDraft] {
        Self.queue.sync {
            let folders = (try? FileManager.default.contentsOfDirectory(at: base, includingPropertiesForKeys: [.creationDateKey])) ?? []
            return folders.compactMap { folder in
                guard let id = UUID(uuidString: folder.lastPathComponent) else { return nil }
                if let draft = draft(id) { return draft }
                let created = (try? folder.resourceValues(forKeys: [.creationDateKey]))?.creationDate
                return RecordingDraft(id: id, startedAt: created ?? .now, languageCode: Recorder.preferredLanguage)
            }
            .sorted { $0.startedAt < $1.startedAt }
        }
    }

    /// Stellt die Tondatei her. Ist die eigentliche Datei lesbar und vollständig, bleibt sie; sonst werden die Teilstücke
    /// daneben zusammengesetzt, geprüft und erst dann eingesetzt. Die Teilstücke selbst werden hier nie gelöscht.
    func restoreAudio(_ draft: RecordingDraft) -> Restored {
        let target = audioURL(draft)
        // Nach einem ordentlichen Stopp zählt die mitgezählte Zeit. Die Summe der Teilstücke wäre bei langen Gesprächen zu
        // ungenau: Jedes liest sich ein paar Millisekunden länger, als es geschrieben wurde.
        if draft.isFinished == true, draft.elapsed > 0, let whole = Self.readableLength(of: target), whole >= draft.elapsed - 1 {
            return .ready(length: whole, gaps: [])
        }
        let parts = parts(draft.id)
        let partsLength = parts.reduce(0) { $0 + (Self.length(of: $1) ?? 0) }
        if let whole = Self.readableLength(of: target), whole >= partsLength - 1 { return .ready(length: whole, gaps: []) }
        guard partsLength > 0 else { return .nothing }
        let joined = folder(draft.id).appendingPathComponent("joined.tmp.m4a")
        try? FileManager.default.removeItem(at: joined)
        guard let gaps = join(parts, joined), let length = Self.readableLength(of: joined), length >= partsLength - 1 else {
            try? FileManager.default.removeItem(at: joined)
            return .blocked
        }
        do {
            if FileManager.default.fileExists(atPath: target.path) {
                _ = try FileManager.default.replaceItemAt(target, withItemAt: joined)
            } else {
                try FileManager.default.moveItem(at: joined, to: target)
            }
        } catch { return .blocked }
        guard let final = Self.readableLength(of: target), final >= partsLength - 1 else { return .blocked }
        return .ready(length: final, gaps: gaps)
    }

    static func length(of url: URL) -> Double? {
        guard let file = try? AVAudioFile(forReading: url), file.fileFormat.sampleRate > 0 else { return nil }
        return Double(file.length) / file.fileFormat.sampleRate
    }

    /// Länge nur, wenn sich Anfang und Ende wirklich lesen lassen. Ein Dateikopf allein beweist noch nichts.
    static func readableLength(of url: URL) -> Double? {
        guard let file = try? AVAudioFile(forReading: url), file.length > 0, file.processingFormat.sampleRate > 0 else { return nil }
        let block: AVAudioFrameCount = 2_048
        for position in [0, max(0, file.length - AVAudioFramePosition(block))] {
            file.framePosition = position
            guard let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: block),
                  (try? file.read(into: buffer)) != nil, buffer.frameLength > 0 else { return nil }
        }
        return Double(file.length) / file.processingFormat.sampleRate
    }

    /// Ein unlesbares Teilstück in der Mitte wird durch Stille gleicher Länge ersetzt, damit alle Zeiten danach stimmen, und
    /// als Lücke gemeldet. Das letzte, beim Absturz offene Teilstück ist nie lesbar und wird ausgelassen.
    static func joinParts(_ parts: [URL], into target: URL) -> [Gap]? {
        guard let output = try? AVAudioFile(forWriting: target, settings: AudioTap.fileSettings, commonFormat: .pcmFormatFloat32, interleaved: false) else { return nil }
        var gaps: [Gap] = []
        var frames: AVAudioFramePosition = 0
        for (index, url) in parts.enumerated() {
            if let input = try? AVAudioFile(forReading: url), input.length > 0,
               let buffer = AVAudioPCMBuffer(pcmFormat: input.processingFormat, frameCapacity: 44_100) {
                while input.framePosition < input.length {
                    guard (try? input.read(into: buffer)) != nil, buffer.frameLength > 0 else { break }
                    guard (try? output.write(from: buffer)) != nil else { return nil }
                    frames += AVAudioFramePosition(buffer.frameLength)
                }
            } else if index < parts.count - 1 {
                let seconds = 10
                guard let silence = AVAudioPCMBuffer(pcmFormat: AudioTap.format, frameCapacity: AVAudioFrameCount(AudioTap.sampleRate)) else { return nil }
                silence.frameLength = silence.frameCapacity
                if let data = silence.floatChannelData { memset(data[0], 0, Int(silence.frameLength) * MemoryLayout<Float>.size) }
                for _ in 0..<seconds { guard (try? output.write(from: silence)) != nil else { return nil } }
                let start = Double(frames) / AudioTap.sampleRate
                Gap.add(Gap(kind: .damaged, start: start, end: start + Double(seconds)), to: &gaps)
                frames += AVAudioFramePosition(seconds) * AVAudioFramePosition(AudioTap.sampleRate)
            }
        }
        return frames > 0 ? gaps : nil
    }
}

/// Bringt Gespräche nach einem Absturz zurück und räumt den Absturzschutz erst auf, wenn der Ton nachweislich lesbar ist.
@MainActor
enum Rescue {
    struct Report: Equatable {
        /// Neu angelegte Gespräche.
        var rescued = 0
        /// Der Ton liegt sicher in Teilstücken, konnte aber noch nicht zusammengesetzt oder gespeichert werden.
        var waiting = 0
        /// Nach wenigen Sekunden abgebrochen, nichts war lesbar.
        var lost = 0
    }

    /// Aufnahmen, an denen gerade gearbeitet wird; nie zwei Mal gleichzeitig dieselbe zusammensetzen.
    private static var busy: Set<UUID> = []

    /// Speichern; in Tests ersetzt, um einen vollen Speicher nachzustellen.
    typealias Save = @MainActor (ModelContext) throws -> Void

    /// Prüft die Tondatei eines Gesprächs und räumt nur auf, wenn sie lesbar und vollständig **und** das Gespräch gespeichert ist.
    static func settle(_ draft: RecordingDraft, conversation: Conversation, store: RescueStore, context: ModelContext,
                       save: Save = { try $0.save() }) async -> Bool {
        guard busy.insert(draft.id).inserted else { return true }
        defer { busy.remove(draft.id) }
        let mark = Removal.log.count
        let restored = await Task.detached { store.restoreAudio(draft) }.value
        // Das Gespräch kann inzwischen gelöscht worden sein: Dann auch die eben eingesetzte Tondatei wieder entfernen.
        if Removal.wasDeleted(draft.id, since: mark) { discard(draft, store: store); return true }
        // Verschwunden, aber nicht gelöscht (Speichern war gescheitert): Die Sicherung bleibt für den nächsten Start.
        guard !conversation.isDeleted, conversation.modelContext != nil else { return false }
        if case .blocked = restored { return false }
        if case .ready(let length, let gaps) = restored {
            if abs(conversation.duration - length) > 1 { conversation.duration = length }
            let shown = Self.gaps(conversation.gaps, length: length, found: gaps, hasText: !conversation.segments.isEmpty)
            if shown != conversation.gaps { conversation.gaps = shown }
        }
        // Immer speichern, auch ohne Änderung: Das Gespräch kann bisher nur im Arbeitsspeicher liegen.
        guard (try? save(context)) != nil else { return false }
        // Bei `.nothing` gibt es weder Datei noch Teilstücke: Der Text bleibt, es gibt nichts aufzubewahren.
        store.clear(draft.id)
        return true
    }

    static func run(store: RescueStore, context: ModelContext, save: Save = { try $0.save() }) async -> Report {
        var report = Report()
        let mark = Removal.log.count
        for draft in store.pending() {
            // Während eine andere Aufnahme zusammengesetzt wurde, kann alles gelöscht worden sein.
            if Removal.wasDeleted(draft.id, since: mark) { discard(draft, store: store); continue }
            if let known = find(draft, in: context) {
                if await !settle(draft, conversation: known, store: store, context: context, save: save) { report.waiting += 1 }
                continue
            }
            guard busy.insert(draft.id).inserted else { continue }
            defer { busy.remove(draft.id) }
            let restored = await Task.detached { store.restoreAudio(draft) }.value
            if Removal.wasDeleted(draft.id, since: mark) { discard(draft, store: store); continue }
            let conversation: Conversation
            switch restored {
            case .ready(let length, let gaps):
                guard length >= 1 || !draft.segments.isEmpty else { discard(draft, store: store); continue }
                conversation = Conversation.make(from: draft, duration: length)
                conversation.gaps = Self.gaps(of: draft, length: length, found: gaps)
            case .blocked:
                // Text und Gespräch sofort zeigen; der Ton bleibt in den Teilstücken und wird später zusammengesetzt.
                conversation = Conversation.make(from: draft, duration: draft.elapsed)
                conversation.gaps = Self.gaps(of: draft, length: draft.elapsed, found: [])
            case .nothing:
                guard !draft.segments.isEmpty else {
                    if draft.elapsed >= 1 || store.hasParts(draft.id) { report.lost += 1 }
                    discard(draft, store: store)
                    continue
                }
                conversation = Conversation.make(from: draft, duration: draft.elapsed, hasAudio: false)
                conversation.gaps = draft.gaps ?? []
            }
            context.insert(conversation)
            guard (try? save(context)) != nil else {
                context.delete(conversation)
                report.waiting += 1
                continue
            }
            Allowance.note(draft.countedAt)
            if restored == .blocked {
                report.waiting += 1
            } else {
                store.clear(draft.id)
                report.rescued += 1
            }
        }
        return report
    }

    /// Noch einmal versuchen, den Ton eines Gesprächs zusammenzusetzen (Knopf in der Abschrift). `nil`: Das Gespräch wurde inzwischen
    /// gelöscht und darf nicht mehr angefasst werden.
    static func retry(_ conversation: Conversation, store: RescueStore = .standard, context: ModelContext) async -> Bool? {
        guard let id = conversation.recordingID else { return false }
        // Beim Start der App wird genau diese Aufnahme schon zusammengesetzt: Sie ist noch nicht fertig.
        guard !busy.contains(id) else { return false }
        let mark = Removal.log.count
        let draft = store.draft(id) ?? RecordingDraft(id: id, startedAt: conversation.createdAt, languageCode: conversation.languageCode)
        let done = await settle(draft, conversation: conversation, store: store, context: context)
        return Removal.wasDeleted(id, since: mark) ? nil : done
    }

    private static func find(_ draft: RecordingDraft, in context: ModelContext) -> Conversation? {
        let name = draft.fileName
        return try? context.fetch(FetchDescriptor<Conversation>(predicate: #Predicate { $0.audioFile == name })).first
    }

    private static func discard(_ draft: RecordingDraft, store: RescueStore) {
        try? FileManager.default.removeItem(at: store.audioURL(draft))
        store.clear(draft.id)
    }

    /// Lücken einer geretteten Aufnahme: die bekannten, Ton ohne Text nach dem letzten Zwischenstand und das offene Ende.
    static func gaps(of draft: RecordingDraft, length: Double, found: [Gap]) -> [Gap] {
        var gaps = (draft.gaps ?? []) + found
        if !draft.segments.isEmpty, length - draft.elapsed > 2 {
            Gap.add(Gap(kind: .text, start: draft.elapsed, end: length), to: &gaps)
        }
        // Ordentlich beendet, nur nicht mehr gespeichert: Am Ende fehlt nichts.
        if draft.isFinished != true { gaps.append(Gap(kind: .crash, start: length, missing: 10)) }
        return gaps.sorted { $0.start < $1.start }
    }

    /// Dieselben Lücken, wenn der Ton erst später zusammengesetzt wurde. Bis dahin galt der letzte Zwischenstand als Ende; der Ton reicht
    /// meist einige Sekunden weiter. Der Hinweis auf den Abbruch rückt ans wirkliche Ende, und was dazwischen nur zu hören ist, lässt sich
    /// nachholen.
    static func gaps(_ known: [Gap], length: Double, found: [Gap], hasText: Bool) -> [Gap] {
        var gaps = known + found
        if let index = gaps.lastIndex(where: { $0.kind == .crash }) {
            let before = gaps[index].start
            gaps[index].start = length
            gaps[index].end = length
            if hasText, length - before > 2 { Gap.add(Gap(kind: .text, start: before, end: length), to: &gaps) }
        }
        return gaps.sorted { $0.start < $1.start }
    }
}

extension Conversation {
    /// Gespräch aus einer fertigen oder geretteten Aufnahme.
    static func make(from draft: RecordingDraft, duration: Double, hasAudio: Bool = true) -> Conversation {
        let stamp = draft.startedAt.text(Date.FormatStyle(date: .abbreviated, time: .shortened))
        let segments = Marks.apply(draft.marks, to: draft.segments)
        // Eine übernommene Datei bringt einen Namen mit; er ist besser als „Gespräch vom …“.
        let name = draft.importName ?? ""
        let fallback = name.isEmpty ? T("conversation.untitled", stamp) : name
        let conversation = Conversation(
            title: TitleSuggestion.make(from: segments, languageCode: draft.languageCode, fallback: fallback),
            createdAt: draft.startedAt, duration: duration, audioFile: hasAudio ? draft.fileName : "",
            segments: segments, languageCode: draft.languageCode
        )
        conversation.markTimes = draft.marks
        conversation.gaps = draft.gaps ?? []
        conversation.importedAt = draft.importedAt
        return conversation
    }
}

/// Löschen in einer Reihenfolge, bei der nichts halb verschwindet: erst die Einträge, und nur wenn das gelingt, die Dateien.
@MainActor
enum Removal {
    /// Vor dem Löschen: Offene Ansichten schließen (SwiftData stürzt ab, wenn eine Ansicht ein gelöschtes Objekt liest).
    static let willDelete = Notification.Name("wortlaut.willDelete")
    /// Ein Gespräch ließ sich nicht löschen; seine Ansicht ist da schon geschlossen.
    static let didFail = Notification.Name("wortlaut.deleteFailed")

    /// Was seit dem Start der App gelöscht wurde (`nil` = alles). Eine Rettung, die gerade im Hintergrund Ton zusammensetzt,
    /// vergleicht damit und legt nichts wieder an.
    private(set) static var log: [UUID?] = []

    static func wasDeleted(_ id: UUID, since mark: Int) -> Bool { log.dropFirst(mark).contains { $0 == nil || $0 == id } }

    static func delete(_ items: [Conversation], store: RescueStore = .standard, context: ModelContext, shared: URL = Exporter.shareFolder) -> Bool {
        let ids = items.map(\.id)
        let copies = items.map { Exporter.folder(for: $0.id, in: shared) }
        let recordings = items.filter { !$0.audioFile.isEmpty }.map { (file: store.recordings.appendingPathComponent($0.audioFile), id: $0.recordingID) }
        items.forEach { BandCache.forget($0.id); context.delete($0) }
        guard (try? context.save()) != nil else { context.rollback(); return false }
        log += recordings.compactMap(\.id)
        ids.forEach { TranscriptWork.shared.forget($0); SummaryWork.shared.forget($0) }
        copies.forEach { try? FileManager.default.removeItem(at: $0) }
        for recording in recordings {
            try? FileManager.default.removeItem(at: recording.file)
            if let id = recording.id { store.clear(id) }
        }
        return true
    }

    /// Alle Gespräche, Ordner, Tondateien, Rettungsordner, Suchbegriffe, Zwischendateien und geteilte Dateien im Eingang. `false`: Es ist noch etwas da.
    static func deleteEverything(store: RescueStore = .standard, context: ModelContext, defaults: UserDefaults = .standard,
                                 temporary: URL = FileManager.default.temporaryDirectory, inbox: URL = ImportInbox.folder) -> Bool {
        // Einzeln löschen: Das Sammel-Löschen erreicht schon geladene Objekte nicht zuverlässig.
        do {
            for item in try context.fetch(FetchDescriptor<Conversation>()) { context.delete(item) }
            for item in try context.fetch(FetchDescriptor<Folder>()) { context.delete(item) }
            try context.save()
        } catch {
            context.rollback()
            return false
        }
        BandCache.forgetAll()
        log.append(nil)
        TranscriptWork.shared.forget(nil)
        SummaryWork.shared.forget(nil)
        store.clearAll()
        ImportInbox.shared.forgetAll()
        for folder in [store.recordings, temporary, inbox] {
            for url in contents(of: folder) { try? FileManager.default.removeItem(at: url) }
        }
        for key in [RecentSearches.storageKey, "wortlaut.use", "core.onboarding.answers", ImportInbox.key, LookVariant.storageKey] { defaults.removeObject(forKey: key) }
        let left = ((try? context.fetchCount(FetchDescriptor<Conversation>())) ?? 1) + ((try? context.fetchCount(FetchDescriptor<Folder>())) ?? 1)
        return left == 0 && contents(of: store.recordings).isEmpty && !FileManager.default.fileExists(atPath: store.base.path)
    }

    private static func contents(of folder: URL) -> [URL] {
        (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
    }
}
