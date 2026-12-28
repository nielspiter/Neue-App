import Foundation
import PhotoCore

/// Eine Gesundheits-Angabe für die ganze App (N7, 28.12.2026). Sie liegt an zwei Orten: unter `LoseHealthCheck.storageKey` (daran hängen
/// die Ansichten) und in den Antworten des Fragebogens (die legt der Kern ab und wählt sie bei „Begrüßung noch einmal“ vor).
/// Geschrieben werden immer beide zusammen; widersprechen sie sich (ältere Stände, Sicherungen), gilt die vorsichtigere.
enum HealthAnswer {
    static let answerID = "loseHealth"

    /// „Trifft zu“ gewinnt, dann „Nichts davon“; alles andere heißt nie geantwortet.
    static func cautious(_ values: [String?]) -> String? {
        if values.contains(LoseHealthCheck.applies) { return LoseHealthCheck.applies }
        return values.contains(LoseHealthCheck.none) ? LoseHealthCheck.none : nil
    }

    /// Die Angabe, wie sie jetzt gilt.
    static func current() -> String? { cautious([LoseHealthCheck.answer(), OnboardingStore.load()[answerID]]) }

    /// Antworten des Fragebogens für jede neue Rechnung, darin die geltende Angabe.
    static func answers() -> OnboardingAnswers {
        var answers: OnboardingAnswers = OnboardingStore.load()
        answers[answerID] = current()
        return answers
    }

    /// Schreibt beide Orte. Ohne gespeicherte Antworten bleibt der Fragebogen leer.
    static func write(_ value: String) {
        LoseHealthCheck.save(value)
        var answers: OnboardingAnswers = OnboardingStore.load()
        guard !answers.values.isEmpty else { return }
        answers[answerID] = value
        OnboardingStore.save(answers)
    }

    /// Dieselbe Regel für das Zielgewicht: „Begrüßung noch einmal“ zeigt es vorgewählt und darf kein altes zurückbringen (N8).
    static func noteTargetWeight(_ plan: GainPlan?) {
        var answers: OnboardingAnswers = OnboardingStore.load()
        guard let plan, answers["target"] != nil else { return }
        answers["target"] = String(plan.targetWeight)
        OnboardingStore.save(answers)
    }

    /// Nach dem Fragebogen: Die Antwort von eben gilt; wurde die Frage nicht beantwortet, bleibt die bisherige Angabe.
    static func adopt(_ result: OnboardingAnswers) -> OnboardingAnswers {
        guard let value = cautious([result[answerID]]) ?? LoseHealthCheck.answer() else { return result }
        var answers = result
        answers[answerID] = value
        LoseHealthCheck.save(value)
        OnboardingStore.save(answers)
        return answers
    }

    /// Beim Start und nach dem Einlesen einer Sicherung (`earlier`: Angabe davor): beide Orte und den Plan auf einen Stand bringen.
    /// „Trifft zu“ geht dabei nie verloren.
    @MainActor
    static func reconcile(planStore: PlanStore, earlier: String? = nil) {
        OwnTargets.migrate(planStore: planStore)
        guard let value = cautious([current(), earlier]) else { return }
        let changed: Bool = value != LoseHealthCheck.answer()
        write(value)
        guard value == LoseHealthCheck.applies, let plan = planStore.plan else { return }
        let change: HealthProtein.Change = HealthProtein.change(plan, to: value)
        // Unveränderte Angabe und Plan: eine schon beantwortete Frage nicht noch einmal stellen.
        if changed || change.plan != plan { HealthProtein.apply(change, planStore: planStore) }
    }
}
