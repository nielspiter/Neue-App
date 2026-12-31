import SwiftData
import SwiftUI

/// Abschreiben aus der Tondatei: ein ganzes Gespräch neu oder eine einzelne Lücke. Läuft weiter, wenn man die Abschrift
/// verlässt, und hält an, sobald eine Aufnahme beginnt. Es gibt immer nur einen Auftrag zur gleichen Zeit.
@MainActor
@Observable
final class TranscriptWork {
    static let shared = TranscriptWork()

    struct Job: Equatable {
        /// Kennung des Gesprächs.
        let id: UUID
        /// Lücke, die gerade nachgeholt wird; `nil` = das ganze Gespräch.
        let gap: UUID?
        /// Fortschritt 0…1.
        var share: Double = 0
    }

    typealias Run = @MainActor (_ url: URL, _ languageCode: String, _ range: ClosedRange<Double>?, _ progress: @escaping (Double) -> Void) async throws -> Rewrite
    static let onDevice: Run = { try await FileTranscriber.run(url: $0, languageCode: $1, range: $2, progress: $3) }

    private(set) var job: Job?
    /// Was die Abschrift beim nächsten Zeigen sagen soll, je Gespräch.
    private(set) var messages: [UUID: String] = [:]
    @ObservationIgnored private var task: Task<Void, Never>?
    @ObservationIgnored private let transcribe: Run

    /// `transcribe` wird nur in Tests ersetzt.
    init(transcribe: Run? = nil) { self.transcribe = transcribe ?? Self.onDevice }

    func isRewriting(_ id: UUID) -> Bool { job.map { $0.id == id && $0.gap == nil } ?? false }
    func isFilling(_ gap: UUID) -> Bool { job.map { $0.gap == gap } ?? false }

    func takeMessage(for id: UUID) -> String? { messages.removeValue(forKey: id) }

    func cancel() { task?.cancel() }

    /// Die Aufnahme liegt über allem: Sie braucht die Spracherkennung für sich, und Meldungen warten bis danach.
    private(set) var isRecording = false

    /// Dasselbe gilt, solange eine Tondatei übernommen wird; `reason` sagt dann etwas anderes.
    func recorder(isOpen: Bool, reason: String = T("transcript.redo.stopped")) {
        isRecording = isOpen
        guard isOpen, let job else { return }
        messages[job.id] = reason
        cancel()
    }

    /// Was die Abschrift eines eben übernommenen Gesprächs beim ersten Zeigen sagen soll.
    func tell(_ message: String, for id: UUID) { messages[id] = message }

    /// Das Gespräch wurde gelöscht (`nil` = alle): nicht weiterrechnen.
    func forget(_ id: UUID?) {
        if let id { messages[id] = nil } else { messages = [:] }
        if let job, id == nil || job.id == id { cancel() }
    }

    /// Wartet, bis der laufende Auftrag zu Ende ist (für Tests).
    func finished() async { await task?.value }

    /// Schreibt den Text neu, nur auf dem iPhone. Namen und Markierungen bleiben. Ersetzt wird nur, was wirklich neu erkannt
    /// wurde; die bisherige Fassung lässt sich zurückholen. `false`: Es läuft schon etwas oder es gibt keinen Ton.
    @discardableResult
    func rewrite(_ conversation: Conversation, languageCode: String, context: ModelContext) -> Bool {
        guard let url = conversation.audioURL else { return false }
        let before = conversation.segments.map(\.text)
        return start(conversation, gap: nil, url: url, languageCode: languageCode, range: nil) { result in
            guard result.hasText else { return T("transcript.redo.nothing") }
            var merged = result.merge(into: conversation.segments, gaps: conversation.gaps)
            merged.segments = Marks.apply(conversation.markTimes, to: merged.segments)
            // Bleibt ein von Hand korrigierter Absatz stehen, behält auch die neue Fassung den Vermerk und damit ihren Schutz. Sonst nicht:
            // Zu viele geschützte Fassungen würden die mit der echten Korrektur verdrängen.
            let keepsCorrection = merged.segments.contains { $0.isCorrected == true }
            // Während des Abschreibens korrigiert: Die Korrektur steckt in der früheren Fassung, und das wird gesagt.
            let wasEdited = conversation.segments.map(\.text) != before
            conversation.replaceTranscript(with: TranscriptVersion(segments: merged.segments, gaps: merged.gaps, languageCode: languageCode,
                                                                   isHandEdited: keepsCorrection ? true : nil))
            guard Self.save(context) else { return T("save.failed") }
            let notes = [result.isComplete ? nil : T("transcript.redo.partly"), wasEdited ? T("transcript.redo.edited") : nil].compactMap { $0 }
            return notes.isEmpty ? nil : notes.joined(separator: "\n\n")
        }
    }

    /// Holt den Text einer einzelnen Lücke nach; der übrige Text bleibt unberührt.
    @discardableResult
    func fill(_ gap: Gap, in conversation: Conversation, context: ModelContext) -> Bool {
        guard let url = conversation.audioURL else { return false }
        let range = gap.start...max(gap.end, gap.start + 0.5)
        return start(conversation, gap: gap.id, url: url, languageCode: conversation.languageCode, range: range) { result in
            guard result.isComplete else { return T("gap.failed") }
            let fresh = Marks.apply(conversation.markTimes.filter { range.contains($0) }, to: result.segments)
            conversation.segments = (conversation.segments + fresh).sorted { $0.start < $1.start }
            conversation.gaps = conversation.gaps.filter { $0.id != gap.id }
            guard Self.save(context) else { return T("save.failed") }
            return fresh.isEmpty ? T("gap.silent") : nil
        }
    }

    private static func save(_ context: ModelContext) -> Bool {
        if (try? context.save()) != nil { return true }
        context.rollback()
        return false
    }

    private func start(_ conversation: Conversation, gap: UUID?, url: URL, languageCode: String, range: ClosedRange<Double>?,
                       finish: @escaping @MainActor (Rewrite) -> String?) -> Bool {
        guard job == nil, !isRecording else { return false }
        let id = conversation.id
        let mark = Removal.log.count
        let recording = conversation.recordingID
        messages[id] = nil
        job = Job(id: id, gap: gap)
        UIApplication.shared.isIdleTimerDisabled = true
        task = Task { @MainActor in
            defer {
                job = nil
                task = nil
                // Während einer Aufnahme hält deren Seite das Display wach.
                if !isRecording { UIApplication.shared.isIdleTimerDisabled = false }
            }
            do {
                let result = try await transcribe(url, languageCode, range) { [weak self] share in self?.job?.share = share }
                try Task.checkCancellation()
                // Das Gespräch kann inzwischen gelöscht worden sein; ein gelöschtes Objekt darf nicht mehr angefasst werden.
                guard !Removal.wasDeleted(recording ?? id, since: mark) else { return }
                messages[id] = finish(result)
            } catch is CancellationError {
            } catch {
                messages[id] = Self.message(for: error)
            }
        }
        return true
    }

    static func message(for error: Error) -> String {
        switch error as? FileTranscriber.Failure {
        case .notAllowed: return T("transcript.redo.notAllowed")
        case .unsupported: return T("transcript.redo.unsupported")
        default: return T("transcript.redo.failed")
        }
    }
}
