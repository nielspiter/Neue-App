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

/// Stellt Fragen an das Rezept `askhelper` über den Kern (`AnalysisClient`) und legt jede Antwort ab. Vorher laufen auf dem iPhone
/// Notfall, Krise und das feste Betrugs-Netz: unabhängig von Zustimmung, Verbindung und Tagesgrenze.
@MainActor
@Observable
final class Asker {
    private struct Pending {
        let request: AskRequest
        let style: AnswerStyle
        let replacing: UUID?
        let onSuccess: (() -> Void)?
        /// Ergebnis des festen Betrugs-Netzes, sobald auch die Fotos gelesen sind.
        var finding: ScamFinding? = nil
        /// Trotz Notruf oder Krisentelefon auf dem Bildschirm ausdrücklich gewünscht.
        var isWished = false
    }

    /// Geöffnete Seiten über dem Menü.
    var path: [Route] = []
    /// Läuft gerade eine Frage? Verhindert doppeltes Abschicken.
    private(set) var isWorking = false
    /// Verständlicher Fehlertext der letzten Frage.
    var errorMessage: String? = nil
    /// Es kam keine Antwort: zu welcher Art Frage. Dann steht unter der Meldung „In Not? 112“, dazu der feste Rat.
    private(set) var unanswered: AskMode? = nil
    /// Die Bezahlseite hat sich nach dieser Art Frage geöffnet (nicht aus dem Profil).
    private(set) var paywallAfter: AskMode? = nil
    /// Zustimmungs-Seite zeigen (vor der ersten Frage).
    var showsConsent = false
    /// Die Frage klang nach einer seelischen Krise: Krisentelefon zeigen.
    private(set) var showsCrisisHelp = false
    /// Die Frage klang nach Lebensgefahr: Notruf zeigen.
    private(set) var showsEmergencyHelp = false
    /// Notruf oder Krisentelefon stehen da und die Zustimmung fehlt noch: Gefragt wird erst auf Wunsch („Trotzdem Klarilo fragen“).
    private(set) var waitsForWish = false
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
    func ask(_ request: AskRequest, isWished: Bool = false, core: CoreServices, store: NoteStore, onSuccess: (() -> Void)? = nil) {
        run(Pending(request: request, style: .normal, replacing: nil, onSuccess: onSuccess, isWished: isWished), core: core, store: store)
    }

    /// Denselben Zettel einfacher oder ausführlicher neu schreiben lassen.
    func rewrite(_ zettel: Zettel, style: AnswerStyle, core: CoreServices, store: NoteStore) {
        let original = originals.first { $0.id == zettel.id }?.request ?? Self.requestFromNote(zettel)
        run(Pending(request: original, style: style, replacing: zettel.id, onSuccess: nil, isWished: true), core: core, store: store)
    }

    /// Nach der Zustimmung die zurückgestellte Frage abschicken.
    func consentGiven(core: CoreServices, store: NoteStore) {
        core.giveAIConsent()
        showsConsent = false
        guard let waiting = pending else { return }
        pending = nil
        run(waiting, core: core, store: store)
    }

    func consentDeclined(core: CoreServices, store: NoteStore) {
        showsConsent = false
        let waiting = pending
        pending = nil
        if let waiting, answerLocally(waiting, core: core, store: store) { return }
        fail(T("consent.declined"), waiting?.request.mode ?? .question)
    }

    /// „Abbrechen“ beim Warten: Text und Fotos bleiben stehen, gezählt wird nichts.
    func cancel() {
        running?.cancel()
        running = nil
        isWorking = false
    }

    /// Gratis-Fragen, die heute noch übrig sind (`nil` mit Abo).
    func freeLeftToday(core: CoreServices) -> Int? {
        _ = dayMark
        return core.purchases.hasAccess ? nil : allowance.left(premium: false)
    }

    /// Mit Abo: wie viele Fragen heute noch gehen (`nil` ohne Abo).
    func premiumLeftToday(core: CoreServices) -> Int? {
        _ = dayMark
        return core.purchases.hasAccess ? allowance.left(premium: true) : nil
    }

    /// Hinweise gehören zu der Seite, auf der sie entstanden sind.
    func clearNotices() {
        errorMessage = nil
        unanswered = nil
        showsCrisisHelp = false
        showsEmergencyHelp = false
        waitsForWish = false
    }

    /// Klingt der Text nach Lebensgefahr oder Krise? Läuft schon beim Schreiben, ohne Netz, Zustimmung und Abo. Eine verdächtige
    /// Nachricht („Oma, Hilfe, Unfall!“) ist im Betrugs-Check kein eigener Notfall.
    nonisolated static func alerts(in text: String, mode: AskMode) -> (emergency: Bool, crisis: Bool) {
        let emergency = EmergencyCheck.matches(text) && (mode == .question || ScamNet.check(text).level == .none)
        return (emergency, CrisisCheck.matches(text))
    }

    func dayChanged() { dayMark += 1 }

    func paywallClosed() { paywallAfter = nil }

    /// Die Notruf-Zeile unter einer Meldung; steht der Notruf schon groß da, entfällt sie.
    var showsNeedLine: Bool { unanswered != nil && !showsEmergencyHelp && !showsCrisisHelp }

    /// Keine Antwort: Meldung zeigen. Eine neue Fassung einer vorhandenen Antwort zählt ebenso.
    private func fail(_ message: String, _ mode: AskMode) {
        errorMessage = message
        unanswered = mode
    }

    /// „Alle Antworten löschen“: laufende Frage abbrechen, sonst käme ihre Antwort danach noch an, und die letzten Fragen vergessen.
    func forgetAnswers() {
        cancel()
        pending = nil
        originals.removeAll()
        unreadNote = nil
    }

    /// „Alle Daten löschen“.
    func forgetSession() {
        forgetAnswers()
        askPhotos = []
        scamPhotos = []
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
        (showsEmergencyHelp, showsCrisisHelp) = Self.alerts(in: request.text, mode: request.mode)
        guard !request.isTooLong else {
            fail(T("error.tooLong", AskRequest.maxLength), request.mode)
            return
        }
        guard job.finding == nil, !request.images.isEmpty else {
            var ready = job
            ready.finding = job.finding ?? ScamNet.check(request.text)
            send(ready, core: core, store: store)
            return
        }
        // Bildschirmfotos zuerst auf dem iPhone lesen, damit das Netz sie auch ohne KI prüft.
        isWorking = true
        running = Task {
            let seen = await PhotoText.read(request.images)
            guard !Task.isCancelled else { return }
            var ready = job
            ready.finding = ScamNet.check(request.text + "\n" + seen)
            isWorking = false
            send(ready, core: core, store: store)
        }
    }

    /// Gehört die Frage in den Betrugs-Check? (Bereich „Fragen“: gleiche Regeln wie unter „Betrug?“)
    private func routed(_ job: Pending) -> Pending {
        guard job.request.mode == .question, job.replacing == nil else { return job }
        let asked = ScamNet.check(job.request.text)
        // Klingt es zugleich nach Notfall oder Krise, zählt nur ein klarer Verdacht.
        let isFraud = showsCrisisHelp || showsEmergencyHelp
            ? asked.level == .caution
            : ScamNet.isFraudQuestion(asked) || job.finding.map(ScamNet.isFraudPhoto) == true
        guard isFraud else { return job }
        var request = job.request
        request.mode = .scam
        request.source = request.images.isEmpty ? .text : .photo
        return Pending(request: request, style: job.style, replacing: nil, onSuccess: job.onSuccess, finding: job.finding, isWished: job.isWished)
    }

    private func send(_ unrouted: Pending, core: CoreServices, store: NoteStore) {
        let job = routed(unrouted)
        let needsPeople = showsCrisisHelp || showsEmergencyHelp
        guard core.analysis.proxy.isConfigured else {
            if !answerLocally(job, core: core, store: store) { fail(T("core.error.notConfigured"), job.request.mode) }
            return
        }
        guard core.hasAIConsent else {
            askForConsent(job, needsPeople: needsPeople)
            return
        }
        let premium = core.purchases.hasAccess
        guard needsPeople || allowance.canAsk(premium: premium) else {
            if answerLocally(job, core: core, store: store) { return }
            if premium {
                fail(T("limit.premium", DailyAllowance.premiumPerDay), job.request.mode)
            } else {
                fail(T("limit.free", DailyAllowance.freePerDay), job.request.mode)
                paywallAfter = job.request.mode
                core.isPaywallPresented = true
            }
            return
        }
        isWorking = true
        running = Task {
            do {
                let answer = try await fetch(job.request, style: job.style, core: core)
                try Task.checkCancellation()
                receive(answer.note, fromCache: answer.fromCache, needsPeople: needsPeople, job: job, core: core, store: store)
            } catch {
                // Abgebrochen: Dort ist schon aufgeräumt.
                guard !Task.isCancelled else { return }
                isWorking = false
                if (error as? AnalysisError) == .consentMissing {
                    askForConsent(job, needsPeople: needsPeople)
                } else if !answerLocally(job, core: core, store: store) {
                    fail((error as? LocalizedError)?.errorDescription ?? T("error.generic"), job.request.mode)
                }
            }
            if !Task.isCancelled { isWorking = false }
        }
    }

    /// Über Notruf und Krisentelefon legt sich nichts von selbst.
    private func askForConsent(_ job: Pending, needsPeople: Bool) {
        if needsPeople, !job.isWished {
            waitsForWish = true
        } else {
            pending = job
            showsConsent = true
        }
    }

    /// Ohne KI (keine Verbindung, keine Zustimmung, Gratis-Fragen verbraucht): Bei Verdacht kommt die feste Prüfung vom iPhone.
    /// Ohne Verdacht `false`: Dann sagt die App ehrlich, dass es keine Antwort gibt, nie „nichts gefunden“.
    private func answerLocally(_ job: Pending, core: CoreServices, store: NoteStore) -> Bool {
        guard job.replacing == nil, job.request.mode == .scam, let finding = job.finding, finding.level != .none else { return false }
        open(HelperNote.local(finding), job: job, store: store)
        return true
    }

    private func receive(_ raw: HelperNote, fromCache: Bool, needsPeople asked: Bool, job: Pending, core: CoreServices, store: NoteStore) {
        guard raw.isUsable else {
            // Eine leere Antwort soll nirgends liegen bleiben.
            AnswerCopies.clear()
            if !answerLocally(job, core: core, store: store) { fail(T("error.empty"), job.request.mode) }
            return
        }
        var note = raw
        note.isLocal = nil
        let needsPeople = asked || note.isEmergency || note.topic == .crisis
        if let id = job.replacing {
            guard let old = store.note(id: id) else { return }
            var new = old
            new.note = note
            new = new.guarded(by: old.mode == .scam ? job.finding : nil)
            // Die neue Fassung darf nie milder sein: Dann bleibt die alte stehen und es kostet keine Frage.
            guard old.mode != .scam || new.note.verdict.strictness >= store.shown(old).note.verdict.strictness else {
                errorMessage = T("note.kept")
                return
            }
            if !fromCache, !needsPeople { allowance.record() }
            store.replaceNote(id: id, with: new.note)
            unreadNote = id
            job.onSuccess?()
            return
        }
        if !fromCache, !needsPeople { allowance.record() }
        open(note, job: job, store: store)
        if !needsPeople { core.notePositiveMoment() }
    }

    /// Antwort ablegen und zeigen.
    private func open(_ note: HelperNote, job: Pending, store: NoteStore) {
        // Hat die KI in einer gewöhnlichen Frage Betrug erkannt oder vermutet, wird daraus eine Prüfung.
        let isScam = job.request.mode == .scam || (note.askMode == .scam && [ScamVerdict.caution, .unclear].map(\.rawValue).contains(note.scam.verdict))
        var request = job.request
        request.mode = isScam ? .scam : .question
        if isScam, request.source == nil { request.source = request.images.isEmpty ? .text : .photo }
        let zettel = Zettel(
            mode: request.mode, question: SecretFilter.redacted(request.trimmedText), photoCount: request.images.count, note: note, source: request.source
        ).guarded(by: job.finding)
        originals.append((zettel.id, request))
        if originals.count > Self.keptOriginals { originals.removeFirst() }
        store.add(zettel)
        unreadNote = zettel.id
        path = [.note(zettel.id)]
        job.onSuccess?()
    }

    private func fetch(_ request: AskRequest, style: AnswerStyle, core: CoreServices) async throws -> (note: HelperNote, fromCache: Bool) {
        var context = Self.context(for: request, style: style, now: .now)
        if request.images.isEmpty { context["description"] = SecretFilter.redacted(request.trimmedText) }
        let answer = try await core.analysis.analyzeDetailed(HelperNote.self, imagesJPEG: Array(request.images.prefix(4)), context: context)
        return (answer.output, answer.fromCache)
    }

    /// Kontext für das Rezept `askhelper`: mode, description, simpler, longer, today, country, emergency, previous_result.
    nonisolated static func context(for request: AskRequest, style: AnswerStyle, now: Date, region: String? = Locale.current.region?.identifier) -> [String: String] {
        var context: [String: String] = [
            "mode": request.mode.rawValue, "today": now.isoDay
        ]
        if let number = EmergencyNumber.number(region: region) { context["emergency"] = number }
        if let region { context["country"] = region }
        // PIN, TAN, Passwort, IBAN und Ausweisnummer verlassen das iPhone nicht.
        if !request.images.isEmpty, !request.trimmedText.isEmpty { context["description"] = SecretFilter.redacted(request.trimmedText) }
        if let previous = request.previousAnswer { context["previous_result"] = SecretFilter.redacted(previous) }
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

/// Beispiel-Antworten in der Sprache der App, nur für Bildschirmfotos und Tests. Als Antwort auf eine echte Frage erscheinen sie nie.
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

    static func data(for mode: AskMode) -> Data? { try? JSONEncoder().encode(note(for: mode)) }
}
