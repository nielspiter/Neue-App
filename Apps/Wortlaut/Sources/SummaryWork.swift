import SwiftData
import SwiftUI

/// Zusammenfassen im Hintergrund: läuft weiter, wenn man die Abschrift verlässt, wie das Abschreiben (`TranscriptWork`). Es gibt immer nur
/// einen Auftrag zur gleichen Zeit. Beginnt eine Aufnahme, macht er ihr Platz und fängt danach von vorn an.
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
    /// So lange darf eine einzelne Antwort dauern; dann gilt sie als gescheitert, sonst wäre bis zum Neustart alles blockiert.
    @ObservationIgnored private let limit: Double
    /// Jeder Auftrag hat eine Nummer; die Antwort eines überholten zählt nicht mehr.
    @ObservationIgnored private var run = 0
    @ObservationIgnored private var watchdog: Task<Void, Never>?
    @ObservationIgnored private var isRecording = false
    /// Durch eine Aufnahme angehalten.
    @ObservationIgnored private var waiting: (conversation: Conversation, id: UUID, context: ModelContext)?
    @ObservationIgnored private var current: (conversation: Conversation, id: UUID, context: ModelContext)?

    /// `ask` und `limit` werden nur in Tests ersetzt.
    init(ask: @escaping OnDeviceSummary.Ask = OnDeviceSummary.askModel, limit: Double = 180) {
        self.ask = ask
        self.limit = limit
    }

    /// Die Mitschrift braucht das iPhone für sich.
    func recorder(isOpen: Bool) {
        isRecording = isOpen
        if isOpen {
            guard let current else { return }
            waiting = current
            release()
        } else if let next = waiting {
            waiting = nil
            start(next.conversation, context: next.context)
        }
    }

    /// Beendet den Auftrag sofort, auch wenn das Modell den Abbruch nicht beachtet.
    private func release() {
        run += 1
        task?.cancel()
        watchdog?.cancel()
        job = nil
        current = nil
    }

    /// Eine neue Frage an das Modell: Die Zeit läuft von vorn.
    private func watch(_ mine: Int) {
        guard mine == run, let id = job?.id else { return }
        watchdog?.cancel()
        watchdog = Task { @MainActor [weak self, limit] in
            try? await Task.sleep(for: .seconds(limit))
            guard !Task.isCancelled, let self, self.run == mine else { return }
            self.release()
            self.messages[id] = OnDeviceSummary.message(for: OnDeviceSummary.Failure.failed)
        }
    }

    func takeMessage(for id: UUID) -> String? { messages.removeValue(forKey: id) }

    /// Wartet, bis der laufende Auftrag zu Ende ist (für Tests).
    func finished() async { await task?.value }

    /// Das Gespräch wurde gelöscht (`nil` = alle): nicht weiterrechnen.
    func forget(_ id: UUID?) {
        if let id { messages[id] = nil } else { messages = [:] }
        if let waiting, id == nil || waiting.id == id { self.waiting = nil }
        if let job, id == nil || job.id == id { release() }
    }

    /// `false`: Es läuft schon etwas.
    @discardableResult
    func start(_ conversation: Conversation, context: ModelContext) -> Bool {
        guard job == nil, !isRecording else { return false }
        let id = conversation.id
        let recording = conversation.recordingID ?? id
        let mark = Removal.log.count
        let segments = conversation.segments
        let source = segments.map(\.text)
        let paragraphs = segments.map { ($0.speaker.map { Speaker.display($0) + ": " } ?? "") + $0.text }
        let language = conversation.languageCode
        let hasGaps = conversation.gaps.contains(where: \.isLoss)
        messages[id] = nil
        run += 1
        let mine = run
        job = Job(id: id)
        current = (conversation, id, context)
        let timed: OnDeviceSummary.Ask = { [weak self, ask] instructions, text in
            await self?.watch(mine)
            return try await ask(instructions, text)
        }
        task = Task { @MainActor in
            defer {
                if run == mine { release() }
            }
            do {
                let text = try await OnDeviceSummary.summarize(paragraphs, languageCode: language, hasGaps: hasGaps, ask: timed) { [weak self] step, steps in
                    guard let self, self.run == mine else { return }
                    self.job?.share = Double(step - 1) / Double(max(steps, 1))
                }
                // Das Gespräch kann inzwischen gelöscht worden sein; ein gelöschtes Objekt darf nicht mehr angefasst werden.
                guard run == mine, !Task.isCancelled, !Removal.wasDeleted(recording, since: mark) else { return }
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
                guard run == mine, !Task.isCancelled else { return }
                messages[id] = OnDeviceSummary.message(for: error)
            }
        }
        return true
    }
}
