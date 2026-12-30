import Foundation
import Observation
import UIKit
import SwiftData
import PhotoCore

/// Das gerade gezeigte Ergebnis über eine Rückfrage hinweg (Rotstift-P2).
/// Eine Rückfrage wertet dieselben Fotos neu aus, und der Kern baut die Ergebnis-Ansicht danach neu auf. Ohne diesen
/// Merker gingen dabei Entscheidungen über Lesungen und geänderte Punkte verloren, und „Speichern“ legte eine zweite
/// Arbeit an. Er lebt in `RootView` und gilt für eine Aufnahme (`ScanResult.captureID`).
@Observable
final class ResultDraft {
    private(set) var captureID: UUID?
    /// Letzte Arbeitskopie mit allen Änderungen der erwachsenen Person.
    private(set) var analysis: CorrectionAnalysis?
    /// Schon gespeicherte Arbeit dieser Aufnahme.
    private(set) var saved: Correction?
    /// Kennung der gespeicherten Arbeit, getrennt gemerkt: Nach dem Löschen in der Mappe darf die Arbeit selbst nicht mehr
    /// gelesen werden (SwiftData stürzt sonst ab); gesucht wird deshalb nur über diese Kennung.
    private(set) var savedID: UUID?
    /// Gewähltes Lernprofil dieser Aufnahme (bleibt über eine Rückfrage hinweg gewählt).
    var learner: Learner?

    /// Was die Ergebnis-Ansicht zeigen soll. Neue Aufnahme: die Auswertung der KI, auf dem iPhone nachgeprüft. Antwort auf eine Rückfrage zur
    /// selben Aufnahme: die bisherige Arbeitskopie mit der neuen Antwort. Ändert nichts (darf beim Zeichnen laufen).
    /// `images`: die gesendeten, geschwärzten Fotos; leer im Beispiel, dort gehören die Stellen nicht zum Foto.
    func shownAnalysis(for output: CorrectionAnalysis, question: String?, captureID: UUID, images: [UIImage] = []) -> CorrectionAnalysis {
        guard question != nil, captureID == self.captureID, let analysis else {
            return output.rechecked(bars: bars(of: captureID, images))
        }
        return analysis.merging(reply: output)
    }

    /// Einmal je Aufnahme gesucht, weil die Ansicht oft neu gezeichnet wird.
    @ObservationIgnored private var found: (id: UUID, bars: [[CGRect]])?

    private func bars(of id: UUID, _ images: [UIImage]) -> [[CGRect]] {
        guard !images.isEmpty else { return [] }
        if let found, found.id == id { return found.bars }
        let bars = CoveredTasks.bars(in: images)
        found = (id, bars)
        return bars
    }

    /// Die Ergebnis-Ansicht erscheint. Bei einer neuen Aufnahme ist die gespeicherte Arbeit eine andere.
    func begin(captureID: UUID, analysis: CorrectionAnalysis) {
        if captureID != self.captureID {
            self.captureID = captureID
            saved = nil
            savedID = nil
            learner = nil
        }
        self.analysis = analysis
    }

    /// Änderung an der Arbeitskopie merken.
    func update(_ analysis: CorrectionAnalysis) {
        self.analysis = analysis
    }

    /// Gespeicherte Arbeit, solange es sie noch gibt (sie kann in der Nachbereitung gelöscht worden sein).
    /// Liest nie Felder der gemerkten Arbeit, sondern sucht sie über die Kennung neu im Speicher.
    var savedCorrection: Correction? {
        guard let saved, !saved.isDeleted, let context = saved.modelContext else { return nil }
        return stored(in: context)
    }

    /// Die gespeicherte Arbeit dieser Aufnahme in `context`, gesucht über die Kennung; `nil`, wenn sie gelöscht ist.
    func stored(in context: ModelContext) -> Correction? {
        guard let id = savedID else { return nil }
        var descriptor = FetchDescriptor<Correction>(predicate: #Predicate<Correction> { $0.id == id })
        descriptor.fetchLimit = 1
        guard let found = (try? context.fetch(descriptor))?.first, !found.isDeleted else { return nil }
        return found
    }

    /// Speichern: beim ersten Mal neu anlegen, danach immer dieselbe Arbeit aktualisieren (nie doppelt).
    /// `isNew` sagt, ob gerade eine Arbeit angelegt wurde (dann Abzeichen und Erinnerung).
    @discardableResult
    func save(_ analysis: CorrectionAnalysis, pages: [Data], thumbnail: Data?, learner: Learner,
              asksUsed: Int, question: String?, in context: ModelContext) -> (correction: Correction, isNew: Bool, isStored: Bool) {
        self.analysis = analysis
        if let existing = stored(in: context) {
            existing.update(analysis)
            existing.asksUsed = max(existing.asksUsed, asksUsed)
            if let question, !question.isEmpty { existing.lastQuestion = question }
            return (existing, false, ResultDraft.persist(context))
        }
        let item = Correction(analysis: analysis, photo: thumbnail, learner: learner, pages: pages)
        item.asksUsed = asksUsed
        if let question { item.lastQuestion = question }
        context.insert(item)
        guard ResultDraft.persist(context) else {
            // Nicht halb gespeichert liegen lassen: Der nächste Versuch legt die Arbeit wieder ganz neu an.
            context.delete(item)
            return (item, false, false)
        }
        saved = item
        savedID = item.id
        return (item, true, true)
    }

    /// `false`, wenn das iPhone nicht speichern konnte (z. B. Speicher voll).
    static func persist(_ context: ModelContext) -> Bool { persist { try context.save() } }

    static func persist(_ write: () throws -> Void) -> Bool {
        do { try write(); return true } catch { return false }
    }

    /// Ablauf geschlossen: nichts mehr merken.
    func reset() {
        captureID = nil
        analysis = nil
        saved = nil
        savedID = nil
        learner = nil
    }
}

/// „Frag nach“ aus der Mappe (Rotstift-P3): wie im Ergebnis werden die gespeicherten, geschwärzten Seiten mit der Frage
/// noch einmal gesendet. Es gehen dieselben Felder wie bei der Rückfrage im Ergebnis hinaus (Datenblatt in APP.md),
/// kein neues Feld. Die Antwort ersetzt nichts, sie kommt nur dazu (`merging(reply:)`).
enum FolderAsk {
    /// Aus, bis der Inhaber entscheidet (Prüfung 22.12., P3b): Das Datenblatt (APP.md) verspricht,
    /// dass Fotos aus dem Verlauf nicht gesendet werden; „Frag nach“ in der Mappe müsste sie erneut senden.
    static let enabled = false
    /// Rückfragen je Arbeit, insgesamt (gleich wie `ScanLimits.reanalyses` im Kern).
    /// Bewusst doppelt: `ScanLimits` ist im Kern `internal` (Packages/PhotoCore/…/Capture/ScanFlow.swift) und von der App
    /// aus nicht sichtbar; der Kern wird für eine App nicht geändert. Ändert der Kern den Wert, hier mitziehen
    /// (die Texte `ask.none` nennen ebenfalls 3). Im Ergebnis gilt ohnehin der Zähler des Kerns (`ScanResult.reanalysesLeft`).
    static let perWork = 3

    /// Angaben für die Rückfrage: Rolle und Schulstufe aus dem Fragebogen und die Frage.
    static func context(question: String, answers: OnboardingAnswers) -> [String: String] {
        var context = AppRecipe.context(answers: answers)
        context["user_question"] = String(question.trimmingCharacters(in: .whitespacesAndNewlines).prefix(280))
        return context
    }
}
