import Foundation
import Observation
import PhotoCore

/// Was der Nutzer fragt: Text (getippt oder gesprochen) und bis zu vier Fotos (JPEG, nur im Speicher).
struct AskRequest: Equatable {
    var mode: AskMode
    var text: String
    var images: [Data]

    var trimmedText: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }
    var isEmpty: Bool { trimmedText.isEmpty && images.isEmpty }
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
    /// Geöffnete Seiten über dem Menü.
    var path: [Route] = []
    /// Läuft gerade eine Frage? Verhindert doppeltes Abschicken.
    private(set) var isWorking = false
    /// Verständlicher Fehlertext der letzten Frage.
    var errorMessage: String? = nil
    /// Zustimmungs-Seite zeigen (vor der ersten Frage).
    var showsConsent = false
    /// Wunsch, im Menü unten einen Bereich zu öffnen (z. B. „Neue Nachricht“ auf dem Betrugs-Ergebnis). RootView setzt ihn zurück.
    var openTab: MainTab? = nil

    @ObservationIgnored private var pending: (request: AskRequest, style: AnswerStyle, replacing: UUID?)? = nil
    /// Fotos und Text der Fragen dieser Sitzung, damit „Nochmal einfacher“ dasselbe noch einmal fragen kann.
    @ObservationIgnored private var originals: [UUID: AskRequest] = [:]
    let allowance = DailyAllowance()

    // MARK: Fragen

    /// Neue Frage stellen. Danach öffnet sich der Zettel.
    func ask(_ request: AskRequest, core: CoreServices, store: NoteStore, onSuccess: (() -> Void)? = nil) {
        run(request, style: .normal, replacing: nil, core: core, store: store, onSuccess: onSuccess)
    }

    /// Denselben Zettel einfacher oder ausführlicher neu schreiben lassen.
    func rewrite(_ zettel: Zettel, style: AnswerStyle, core: CoreServices, store: NoteStore) {
        let original = originals[zettel.id] ?? AskRequest(mode: zettel.mode, text: Self.fallbackText(for: zettel), images: [])
        run(original, style: style, replacing: zettel.id, core: core, store: store, onSuccess: nil)
    }

    /// Nach der Zustimmung die zurückgestellte Frage abschicken.
    func consentGiven(core: CoreServices, store: NoteStore) {
        core.giveAIConsent()
        showsConsent = false
        guard let pending else { return }
        self.pending = nil
        run(pending.request, style: pending.style, replacing: pending.replacing, core: core, store: store, onSuccess: nil)
    }

    func consentDeclined() {
        showsConsent = false
        pending = nil
        errorMessage = T("consent.declined")
    }

    /// Gratis-Fragen, die heute noch übrig sind (`nil` mit Abo).
    func freeLeftToday(core: CoreServices) -> Int? {
        core.purchases.hasAccess ? nil : allowance.left(premium: false)
    }

    func forgetSession() {
        originals.removeAll()
        path.removeAll()
    }

    private func run(_ request: AskRequest, style: AnswerStyle, replacing: UUID?, core: CoreServices, store: NoteStore, onSuccess: (() -> Void)?) {
        guard !isWorking, !request.isEmpty else { return }
        errorMessage = nil
        let isDemo = core.analysis.isDemo
        if !isDemo && !core.hasAIConsent {
            pending = (request, style, replacing)
            showsConsent = true
            return
        }
        let premium = core.purchases.hasAccess
        guard isDemo || allowance.canAsk(premium: premium) else {
            if premium {
                errorMessage = T("limit.premium", DailyAllowance.premiumPerDay)
            } else {
                errorMessage = T("limit.free", DailyAllowance.freePerDay)
                core.isPaywallPresented = true
            }
            return
        }
        isWorking = true
        Task {
            defer { isWorking = false }
            do {
                let note = try await fetch(request, style: style, core: core)
                guard note.isUsable else {
                    errorMessage = T("error.empty")
                    return
                }
                if !isDemo { allowance.record() }
                if let replacing {
                    store.replaceNote(id: replacing, with: note)
                } else {
                    let zettel = Zettel(mode: request.mode, question: request.trimmedText, photoCount: request.images.count, note: note)
                    originals[zettel.id] = request
                    store.add(zettel)
                    path = [.note(zettel.id)]
                    core.notePositiveMoment()
                }
                onSuccess?()
            } catch AnalysisError.consentMissing {
                pending = (request, style, replacing)
                showsConsent = true
            } catch is CancellationError {
                // Nichts zu tun.
            } catch {
                errorMessage = (error as? LocalizedError)?.errorDescription ?? T("error.generic")
            }
        }
    }

    private func fetch(_ request: AskRequest, style: AnswerStyle, core: CoreServices) async throws -> HelperNote {
        if core.analysis.isDemo { return try await DemoNotes.note(for: request.mode) }
        let context = Self.context(for: request, style: style, now: .now)
        if request.images.isEmpty {
            return try await core.analysis.analyze(HelperNote.self, text: request.trimmedText, context: context)
        }
        return try await core.analysis.analyze(HelperNote.self, imagesJPEG: Array(request.images.prefix(4)), context: context)
    }

    /// Kontext für das Rezept `askhelper`: mode, description, simpler, longer, today, country.
    nonisolated static func context(for request: AskRequest, style: AnswerStyle, now: Date, region: String? = Locale.current.region?.identifier) -> [String: String] {
        var context: [String: String] = ["mode": request.mode.rawValue, "today": now.isoDay]
        if let region { context["country"] = region }
        if !request.images.isEmpty, !request.trimmedText.isEmpty { context["description"] = request.trimmedText }
        switch style {
        case .normal: break
        case .simpler: context["simpler"] = "true"
        case .longer: context["longer"] = "true"
        }
        return context
    }

    /// Für Zettel aus früheren Sitzungen (Fotos sind nicht gespeichert): die Frage, sonst die bisherige Antwort.
    nonisolated static func fallbackText(for zettel: Zettel) -> String {
        if !zettel.question.isEmpty { return zettel.question }
        return [zettel.note.title, zettel.note.shortAnswer].filter { !$0.isEmpty }.joined(separator: ". ")
    }
}

/// Beispiel-Zettel, solange der Vermittlungs-Dienst nicht eingerichtet ist (Demo-Modus, Bildschirmfotos).
enum DemoNotes {
    static func data(for mode: AskMode) -> Data? {
        let name = mode == .scam ? "DemoScam" : "DemoNote"
        guard let url = Bundle.main.url(forResource: name, withExtension: "json") else { return nil }
        return try? Data(contentsOf: url)
    }

    static func decoded(for mode: AskMode) -> HelperNote? {
        data(for: mode).flatMap { try? JSONDecoder().decode(HelperNote.self, from: $0) }
    }

    static func note(for mode: AskMode) async throws -> HelperNote {
        let isShot = UserDefaults.standard.bool(forKey: "shotScan")
        try await Task.sleep(nanoseconds: isShot ? 200_000_000 : 1_800_000_000)
        guard let note = decoded(for: mode) else { throw AnalysisError.notConfigured }
        return note
    }
}
