import Foundation
import Observation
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

    /// Was die Ergebnis-Ansicht zeigen soll. Neue Aufnahme: die Auswertung der KI. Antwort auf eine Rückfrage zur
    /// selben Aufnahme: die bisherige Arbeitskopie mit der neuen Antwort. Ändert nichts (darf beim Zeichnen laufen).
    func shownAnalysis(for output: CorrectionAnalysis, question: String?, captureID: UUID) -> CorrectionAnalysis {
        guard question != nil, captureID == self.captureID, let analysis else { return output }
        return analysis.merging(reply: output)
    }

    /// Die Ergebnis-Ansicht erscheint. Bei einer neuen Aufnahme ist die gespeicherte Arbeit eine andere.
    func begin(captureID: UUID, analysis: CorrectionAnalysis) {
        if captureID != self.captureID {
            self.captureID = captureID
            saved = nil
        }
        self.analysis = analysis
    }

    /// Änderung an der Arbeitskopie merken.
    func update(_ analysis: CorrectionAnalysis) {
        self.analysis = analysis
    }

    /// Gespeicherte Arbeit, solange es sie noch gibt (sie kann in der Nachbereitung gelöscht worden sein).
    var savedCorrection: Correction? {
        guard let saved, !saved.isDeleted, saved.modelContext != nil else { return nil }
        return saved
    }

    /// Speichern: beim ersten Mal neu anlegen, danach immer dieselbe Arbeit aktualisieren (nie doppelt).
    /// `isNew` sagt, ob gerade eine Arbeit angelegt wurde (dann Abzeichen und Erinnerung).
    @discardableResult
    func save(_ analysis: CorrectionAnalysis, pages: [Data], thumbnail: Data?, learner: Learner,
              asksUsed: Int, question: String?, in context: ModelContext) -> (correction: Correction, isNew: Bool) {
        self.analysis = analysis
        if let existing = savedCorrection {
            existing.update(analysis)
            existing.asksUsed = max(existing.asksUsed, asksUsed)
            if let question, !question.isEmpty { existing.lastQuestion = question }
            try? context.save()
            return (existing, false)
        }
        let item = Correction(analysis: analysis, photo: thumbnail, learner: learner, pages: pages)
        item.asksUsed = asksUsed
        if let question { item.lastQuestion = question }
        context.insert(item)
        try? context.save()
        saved = item
        return (item, true)
    }

    /// Ablauf geschlossen: nichts mehr merken.
    func reset() {
        captureID = nil
        analysis = nil
        saved = nil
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
    static let perWork = 3

    /// Angaben für die Rückfrage: Rolle und Schulstufe aus dem Fragebogen und die Frage.
    static func context(question: String, answers: OnboardingAnswers) -> [String: String] {
        var context = AppRecipe.context(answers: answers)
        context["user_question"] = String(question.trimmingCharacters(in: .whitespacesAndNewlines).prefix(280))
        return context
    }
}
