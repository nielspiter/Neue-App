import Foundation
import Observation
import UIKit
import PhotoCore

/// Was der Nutzer fragt: Text (getippt oder gesprochen) und bis zu vier Fotos (JPEG, nur im Speicher).
struct AskRequest: Equatable {
    /// So viel Text liest das Rezept `askhelper` (`maxDescription`). Mehr würde unterwegs abgeschnitten.
    static let maxLength = 3000

    var mode: AskMode
    var text: String
    var images: [Data]
    /// Bisherige Antwort, wenn das Foto zur Frage nicht mehr da ist (Zettel aus einer früheren Sitzung).
    var previousAnswer: String? = nil
    /// Betrugs-Check: geschriebene Nachricht, Foto oder erzählter Anruf.
    var source: MessageSource? = nil

    var trimmedText: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }
    var isEmpty: Bool { trimmedText.isEmpty && images.isEmpty }
    /// Der Dienst zählt in UTF-16, wie JavaScript.
    var isTooLong: Bool { trimmedText.utf16.count > Self.maxLength }
}

/// Wie die Antwort ausfallen soll.
enum AnswerStyle: Equatable {
    case normal, simpler, longer
}

/// Seiten, die über dem Menü geöffnet werden.
enum Route: Hashable {
    case note(UUID)
    case profile
}

/// Stellt Fragen an das Rezept `askhelper` über den Kern (`AnalysisClient`), prüft Zustimmung und Tagesgrenze
/// und legt jede Antwort als Zettel ab.
@MainActor
@Observable
final class Asker {
    private struct Pending {
        let request: AskRequest
        let style: AnswerStyle
        let replacing: UUID?
        let onSuccess: (() -> Void)?
    }

    /// Geöffnete Seiten über dem Menü.
    var path: [Route] = []
    /// Läuft gerade eine Frage? Verhindert doppeltes Abschicken.
    private(set) var isWorking = false
    /// Verständlicher Fehlertext der letzten Frage.
    var errorMessage: String? = nil
    /// Zustimmungs-Seite zeigen (vor der ersten Frage).
    var showsConsent = false
    /// Die Frage klang nach einer seelischen Krise: Krisentelefon zeigen.
    private(set) var showsCrisisHelp = false
    /// Wunsch, im Menü unten einen Bereich zu öffnen (z. B. „Neue Nachricht“ auf dem Betrugs-Ergebnis). RootView setzt ihn zurück.
    var openTab: MainTab? = nil
    /// Menü unten ausblenden, solange zugehört oder getippt wird.
    var hidesMenu = false
    /// Gerade geschriebener Zettel, der noch nicht vorgelesen wurde.
    var unreadNote: UUID? = nil
    /// Fotos zur noch nicht gestellten Frage; bleiben beim Wechsel zwischen den Bereichen erhalten, nie auf der Platte.
    var askPhotos: [UIImage] = []
    var scamPhotos: [UIImage] = []
    /// Ändert sich um Mitternacht, damit „Heute“ und die Gratis-Fragen stimmen.
    private(set) var dayMark = 0

    @ObservationIgnored private var pending: Pending? = nil
    @ObservationIgnored private var running: Task<Void, Never>? = nil
    /// Fotos und Text der letzten Fragen dieser Sitzung, damit „Nochmal einfacher“ dasselbe noch einmal fragen kann.
    @ObservationIgnored private var originals: [(id: UUID, request: AskRequest)] = []
    private static let keptOriginals = 5
    let allowance: DailyAllowance

    init(allowance: DailyAllowance = DailyAllowance()) {
        self.allowance = allowance
    }

    // MARK: Fragen

    /// Neue Frage stellen. Danach öffnet sich der Zettel.
    func ask(_ request: AskRequest, core: CoreServices, store: NoteStore, onSuccess: (() -> Void)? = nil) {
        run(Pending(request: request, style: .normal, replacing: nil, onSuccess: onSuccess), core: core, store: store)
    }

    /// Denselben Zettel einfacher oder ausführlicher neu schreiben lassen.
    func rewrite(_ zettel: Zettel, style: AnswerStyle, core: CoreServices, store: NoteStore) {
        let original = originals.first { $0.id == zettel.id }?.request ?? Self.requestFromNote(zettel)
        run(Pending(request: original, style: style, replacing: zettel.id, onSuccess: nil), core: core, store: store)
    }

    /// Nach der Zustimmung die zurückgestellte Frage abschicken.
    func consentGiven(core: CoreServices, store: NoteStore) {
        core.giveAIConsent()
        showsConsent = false
        guard let waiting = pending else { return }
        pending = nil
        run(waiting, core: core, store: store)
    }

    func consentDeclined() {
        showsConsent = false
        pending = nil
        errorMessage = T("consent.declined")
    }

    /// Gratis-Fragen, die heute noch übrig sind (`nil` mit Abo).
    func freeLeftToday(core: CoreServices) -> Int? {
        _ = dayMark
        return core.purchases.hasAccess ? nil : allowance.left(premium: false)
    }

    /// Hinweise gehören zu der Seite, auf der sie entstanden sind.
    func clearNotices() {
        errorMessage = nil
        showsCrisisHelp = false
    }

    func dayChanged() { dayMark += 1 }

    /// „Alle Daten löschen“: laufende Frage abbrechen, sonst käme ihr Zettel danach noch an.
    func forgetSession() {
        running?.cancel()
        running = nil
        isWorking = false
        pending = nil
        originals.removeAll()
        askPhotos = []
        scamPhotos = []
        unreadNote = nil
        clearNotices()
        path.removeAll()
    }

    /// Zettel gelöscht: auch die Fotos der Frage vergessen.
    func forget(_ id: UUID) {
        originals.removeAll { $0.id == id }
    }

    private func run(_ job: Pending, core: CoreServices, store: NoteStore) {
        let request = job.request
        guard !isWorking, !request.isEmpty else { return }
        clearNotices()
        guard !request.isTooLong else {
            errorMessage = T("error.tooLong", AskRequest.maxLength)
            return
        }
        let isCrisis = request.mode == .question && CrisisCheck.matches(request.text)
        showsCrisisHelp = isCrisis
        let isDemo = core.analysis.isDemo
        if !isDemo && !core.hasAIConsent {
            // In einer Krise steht das Krisentelefon da und nichts legt sich darüber.
            guard !isCrisis else { return }
            pending = job
            showsConsent = true
            return
        }
        let premium = core.purchases.hasAccess
        guard isDemo || isCrisis || allowance.canAsk(premium: premium) else {
            if premium {
                errorMessage = T("limit.premium", DailyAllowance.premiumPerDay)
            } else {
                errorMessage = T("limit.free", DailyAllowance.freePerDay)
                core.isPaywallPresented = true
            }
            return
        }
        isWorking = true
        running = Task {
            do {
                let answer = try await fetch(request, style: job.style, core: core)
                try Task.checkCancellation()
                receive(answer.note, fromCache: answer.fromCache, isCrisis: isCrisis, job: job, core: core, store: store)
            } catch is CancellationError {
                // Abgebrochen durch „Alle Daten löschen“: Dort ist schon aufgeräumt.
                return
            } catch AnalysisError.consentMissing {
                pending = job
                showsConsent = true
            } catch {
                if !Task.isCancelled { errorMessage = (error as? LocalizedError)?.errorDescription ?? T("error.generic") }
            }
            if !Task.isCancelled { isWorking = false }
        }
    }

    private func receive(_ note: HelperNote, fromCache: Bool, isCrisis: Bool, job: Pending, core: CoreServices, store: NoteStore) {
        guard note.isUsable else {
            // Sonst käme beim nächsten Versuch dieselbe leere Antwort aus dem Zwischenspeicher.
            AnswerCopies.clear()
            errorMessage = T("error.empty")
            return
        }
        let needsPeople = isCrisis || note.isEmergency || note.topic == .crisis
        if !core.analysis.isDemo, !fromCache, !needsPeople { allowance.record() }
        if let id = job.replacing {
            guard let old = store.note(id: id) else { return }
            let checked = old.mode == .scam ? note.keepingStricterVerdict(than: old.note) : note
            store.replaceNote(id: id, with: checked)
            unreadNote = id
        } else {
            let zettel = Zettel(
                mode: job.request.mode, question: job.request.trimmedText, photoCount: job.request.images.count, note: note, source: job.request.source
            )
            originals.append((zettel.id, job.request))
            if originals.count > Self.keptOriginals { originals.removeFirst() }
            store.add(zettel)
            unreadNote = zettel.id
            showsCrisisHelp = false
            path = [.note(zettel.id)]
            if !needsPeople { core.notePositiveMoment() }
        }
        job.onSuccess?()
    }

    private func fetch(_ request: AskRequest, style: AnswerStyle, core: CoreServices) async throws -> (note: HelperNote, fromCache: Bool) {
        if core.analysis.isDemo { return (try await DemoNotes.answer(for: request.mode), false) }
        var context = Self.context(for: request, style: style, now: .now)
        if request.images.isEmpty { context["description"] = request.trimmedText }
        let answer = try await core.analysis.analyzeDetailed(HelperNote.self, imagesJPEG: Array(request.images.prefix(4)), context: context)
        return (answer.output, answer.fromCache)
    }

    /// Kontext für das Rezept `askhelper`: mode, description, simpler, longer, today, country, emergency, previous_result.
    nonisolated static func context(for request: AskRequest, style: AnswerStyle, now: Date, region: String? = Locale.current.region?.identifier) -> [String: String] {
        var context: [String: String] = [
            "mode": request.mode.rawValue, "today": now.isoDay, "emergency": EmergencyNumber.number(region: region)
        ]
        if let region { context["country"] = region }
        if !request.images.isEmpty, !request.trimmedText.isEmpty { context["description"] = request.trimmedText }
        if let previous = request.previousAnswer { context["previous_result"] = previous }
        switch style {
        case .normal: break
        case .simpler: context["simpler"] = "true"
        case .longer: context["longer"] = "true"
        }
        return context
    }

    /// Frage zu einem Zettel aus einer früheren Sitzung. Gehörte ein Foto dazu, geht die bisherige Antwort mit,
    /// sonst wüsste die KI nicht, worum es geht („Was ist das?“).
    nonisolated static func requestFromNote(_ zettel: Zettel) -> AskRequest {
        AskRequest(
            mode: zettel.mode, text: fallbackText(for: zettel), images: [],
            previousAnswer: zettel.photoCount > 0 ? zettel.note.summary(mode: zettel.mode) : nil
        )
    }

    /// Die Frage, sonst die bisherige Antwort.
    nonisolated static func fallbackText(for zettel: Zettel) -> String {
        if !zettel.question.isEmpty { return zettel.question }
        return [zettel.note.title, zettel.note.shortAnswer].filter { !$0.isEmpty }.joined(separator: ". ")
    }
}

/// Beispiel-Zettel in der Sprache der App, solange der Vermittlungs-Dienst nicht eingerichtet ist (Demo-Modus, Bildschirmfotos).
enum DemoNotes {
    static func note(for mode: AskMode) -> HelperNote {
        switch mode {
        case .question:
            return HelperNote(
                title: T("demo.q.title"), shortAnswer: T("demo.q.answer"),
                steps: [T("demo.q.step1"), T("demo.q.step2"), T("demo.q.step3"), T("demo.q.step4")],
                more: T("demo.q.more"), unsure: T("demo.q.unsure")
            )
        case .scam:
            return HelperNote(
                mode: "scam", title: T("demo.scam.title"), shortAnswer: T("demo.scam.answer"), more: T("demo.scam.more"),
                scam: HelperNote.ScamPart(
                    verdict: "caution",
                    reasons: [T("demo.scam.reason1"), T("demo.scam.reason2"), T("demo.scam.reason3")],
                    whatToDo: [T("demo.scam.todo1"), T("demo.scam.todo2"), T("demo.scam.todo3")]
                )
            )
        }
    }

    /// Für den Kern: Er zeigt Beispiele nur, wenn es eines gibt.
    static func data(for mode: AskMode) -> Data? { try? JSONEncoder().encode(note(for: mode)) }

    static func answer(for mode: AskMode) async throws -> HelperNote {
        try await Task.sleep(nanoseconds: 1_500_000_000)
        return note(for: mode)
    }
}
