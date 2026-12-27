import SwiftData
import SwiftUI

/// Zusammenfassen im Hintergrund: läuft weiter, wenn man die Abschrift verlässt, wie das Abschreiben (`TranscriptWork`). Es gibt immer nur
/// einen Auftrag zur gleichen Zeit.
@MainActor
@Observable
final class SummaryWork {
    static let shared = SummaryWork()

    struct Job: Equatable {
        /// Kennung des Gesprächs.
        let id: UUID
        /// Fortschritt 0…1.
        var share: Double = 0
    }

    private(set) var job: Job?
    /// Was die Abschrift beim nächsten Zeigen sagen soll, je Gespräch.
    private(set) var messages: [UUID: String] = [:]
    @ObservationIgnored private var task: Task<Void, Never>?
    @ObservationIgnored private let ask: OnDeviceSummary.Ask

    /// `ask` wird nur in Tests ersetzt.
    init(ask: @escaping OnDeviceSummary.Ask = OnDeviceSummary.askModel) { self.ask = ask }

    func takeMessage(for id: UUID) -> String? { messages.removeValue(forKey: id) }

    /// Wartet, bis der laufende Auftrag zu Ende ist (für Tests).
    func finished() async { await task?.value }

    /// Das Gespräch wurde gelöscht (`nil` = alle): nicht weiterrechnen.
    func forget(_ id: UUID?) {
        if let id { messages[id] = nil } else { messages = [:] }
        if let job, id == nil || job.id == id { task?.cancel() }
    }

    /// `false`: Es läuft schon etwas.
    @discardableResult
    func start(_ conversation: Conversation, context: ModelContext) -> Bool {
        guard job == nil else { return false }
        let id = conversation.id
        let recording = conversation.recordingID ?? id
        let mark = Removal.log.count
        let segments = conversation.segments
        let source = segments.map(\.text)
        let paragraphs = segments.map { ($0.speaker.map { Speaker.display($0) + ": " } ?? "") + $0.text }
        let language = conversation.languageCode
        let hasGaps = conversation.gaps.contains(where: \.isLoss)
        messages[id] = nil
        job = Job(id: id)
        task = Task { @MainActor in
            defer {
                job = nil
                task = nil
            }
            do {
                let text = try await OnDeviceSummary.summarize(paragraphs, languageCode: language, hasGaps: hasGaps, ask: ask) { [weak self] step, steps in
                    self?.job?.share = Double(step - 1) / Double(max(steps, 1))
                }
                // Das Gespräch kann inzwischen gelöscht worden sein; ein gelöschtes Objekt darf nicht mehr angefasst werden.
                guard !Task.isCancelled, !Removal.wasDeleted(recording, since: mark) else { return }
                // Eine schon abgehakte Aufgabe bleibt abgehakt, wenn sie wieder genauso dasteht.
                let done = conversation.doneTasks
                conversation.summary = text
                conversation.doneTasks = SummaryLine.parse(text).filter { $0.isTask && done.contains($0.text) }.map(\.text)
                // Wurde der Text währenddessen geändert, stimmt sie schon jetzt nicht mehr ganz.
                conversation.isSummaryOutdated = conversation.segments.map(\.text) != source
                if (try? context.save()) == nil {
                    context.rollback()
                    messages[id] = T("save.failed")
                }
            } catch is CancellationError {
            } catch {
                guard !Task.isCancelled else { return }
                messages[id] = OnDeviceSummary.message(for: error)
            }
        }
        return true
    }
}
