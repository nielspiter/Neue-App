import Foundation
import Observation
import PhotoCore

/// GP-0116 (Inventar Nr. 23, D7, D47): Karten „Schritte“ und „Verbrannt“ auf der dritten Wischseite von „Heute“ und die
/// Fragebogen-Seite „Verbrannte Kalorien zum Tagesziel?“. Nur neue Oberfläche mit Stufe 2, nur mit Apple Health
/// (iPhone). Gelesen wird nur (Schritte, aktive Energie), angezeigt und nicht gespeichert; nichts davon geht an die KI.
///
/// Tagesziel: Ab Werk „Nein“. Bei „Ja“ wächst das Kalorienziel des Tages um die aktive Energie aus Apple Health, höchstens
/// um `maxBonusKcal`. Im Schutzfall nie (keine Zielerhöhung, keine Karte „Verbrannt“, keine Fragebogen-Seite).
/// Eiweiß, Kohlenhydrate und Fett bleiben, wie der Plan sie vorgibt. Eigene Trainings-Einträge ändern das Ziel weiter
/// nicht (`ExerciseRules.changesDailyTarget`), damit nichts doppelt zählt: gezählt wird nur Apple Health.
enum Z2Activity {
    /// Antwort im Fragebogen (liegt wie alle Antworten nur in `OnboardingStore` auf dem iPhone).
    static let burnedAnswerID = "burnedToGoal"

    enum BurnedChoice {
        static let no = "no"
        static let yes = "yes"
    }

    /// Obergrenze der Zielerhöhung je Tag in kcal. Begründung:
    /// 1. Das Grundziel enthält schon den Alltag aus dem Fragebogen (Aktivität, Trainingstage, `GainPlan.make`); was die
    ///    Uhr als aktive Energie zählt, steckt zum Teil schon darin. Ohne Grenze würde das doppelt gezählt.
    /// 2. Geräte schätzen den Verbrauch ungenau: In der Stanford-Studie (Shcherbina u. a., J. Pers. Med. 2017, 7(2):3)
    ///    lag der mittlere Fehler der Energieschätzung je nach Gerät zwischen 27 % und 93 %, also meist zu hoch.
    /// 3. 500 kcal entsprechen etwa einer Stunde zügigem Laufen bei 70 kg (MET 7 nach Ainsworth u. a. 2011:
    ///    7 × 70 kg × 1 h = 490 kcal). Mehr als das an einem Tag zusätzlich zu essen, nur weil die Uhr es schätzt,
    ///    würde das Ziel vor allem um Messfehler verschieben.
    static let maxBonusKcal: Double = 500
    /// Die Erhöhung wird nach unten auf 10 kcal gerundet (nie mehr als gemessen).
    static let bonusStep: Double = 10

    /// Neue Oberfläche und Stufe 2 an (nie den Schlüssel roh lesen, Test D237).
    static func isActive(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults, fallback: fallback)
    }

    /// Hat die Person „Ja“ gewählt? Ohne Antwort (alter Fragebogen, Seite nicht gezeigt, übersprungen) gilt „Nein“.
    static func optedIn(_ answers: OnboardingAnswers) -> Bool { answers[burnedAnswerID] == BurnedChoice.yes }

    /// Dritte Wischseite mit den Karten: Stufe 2, Apple Health da, nicht im Schutzfall (Schritte zählen zu
    /// `GatedOutput.waterSteps`, im Schutzfall ausgeblendet).
    static func showsCards(active: Bool, healthAvailable: Bool, gate: GateState) -> Bool {
        active && healthAvailable && ProtectionGate.shows(.waterSteps, gate)
    }

    /// Karte „Verbrannt“ mit Zahl: wie kcal der Bewegung (nicht zahlenarm, nicht im Schutzfall).
    static func showsBurned(_ gate: GateState) -> Bool { ExerciseRules.showsKcal(gate) }

    /// Fragebogen-Seite: Stufe 2, Apple Health da, kein Schutzfall nach den bisherigen Antworten.
    /// GP-0191 (Masterplan Nr. 1, E10; Messlatte A18): Solange `addsToGoal` aus ist, hätte die Antwort keine Wirkung,
    /// darum erscheint die Seite nicht (`enabled`). Tests prüfen die Regel weiter mit `enabled: true`.
    static func showsQuestion(_ answers: OnboardingAnswers, active: Bool, healthAvailable: Bool,
                              enabled: Bool = Z2Activity.addsToGoal) -> Bool {
        guard enabled, active, healthAvailable else { return false }
        return !Protection(plan: GainPlan.make(from: NewQuestionnaire.planAnswers(answers))).isActive
    }

    /// Um wie viel kcal das Tagesziel wächst. 0, wenn nicht gewählt, im Schutzfall, ohne Stufe 2 oder ohne Wert.
    static func goalBonus(burnedKcal: Double?, optedIn: Bool, protection: Bool, active: Bool) -> Double {
        guard active, optedIn, !protection, let burned = burnedKcal, burned.isFinite, burned > 0 else { return 0 }
        return (min(burned, maxBonusKcal) / bonusStep).rounded(.down) * bonusStep
    }

    /// GP-0178 (GainPlate · Masterplan Nr. 1, E10): Verbrannte Kalorien werden NICHT aufs Tagesziel gerechnet
    /// (getrennt). Die Karte „Verbrannt“ bleibt als reine Anzeige; die Wahl im Profil entfällt. Die Regel oben bleibt im
    /// Code, wirksam wird sie nur, wenn ein späterer Masterplan das beschließt.
    static let addsToGoal = false

    /// Dasselbe mit dem, was die Karten zuletzt aus Apple Health gelesen haben.
    @MainActor
    static func goalBonus(day: Date, gate: GateState, store: Z2ActivityStore = .shared,
                          defaults: UserDefaults = .standard, enabled: Bool = Z2Activity.addsToGoal) -> Double {
        guard enabled else { return 0 }
        return goalBonus(burnedKcal: store.burnedKcal(on: day), optedIn: store.optedIn, protection: gate.protection,
                  active: isActive(defaults: defaults) && HealthBridge.isAvailable)
    }

    /// Antwort ändern (Profil › Apple Health); „Fragen neu beantworten“ setzt sie mit zurück auf „Nein“.
    @MainActor
    static func setOptedIn(_ on: Bool, store: Z2ActivityStore = .shared) {
        var answers: OnboardingAnswers = OnboardingStore.load()
        answers[burnedAnswerID] = on ? BurnedChoice.yes : BurnedChoice.no
        OnboardingStore.save(answers)
        store.optedIn = on
    }

    /// Nach dem Fragebogen: „Ja“ schaltet das Lesen der aktiven Energie ein (Apple fragt erst beim Verbinden selbst).
    /// „Nein“ oder keine Antwort ändern nichts.
    static func applyAnswer(_ answers: OnboardingAnswers, defaults: UserDefaults = .standard) {
        if optedIn(answers) { defaults.set(true, forKey: HealthSettings.readActiveEnergy) }
    }

    /// Fragebogen-Seite (D47), Standard „Nein“ steht oben.
    static func burnedPage(active: @escaping () -> Bool = { Z2Activity.isActive() },
                           healthAvailable: @escaping () -> Bool = { HealthBridge.isAvailable },
                           enabled: @escaping () -> Bool = { Z2Activity.addsToGoal }) -> OnboardingQuestion {
        OnboardingQuestion(
            id: burnedAnswerID, title: T("gp116.q.title"), subtitle: T("gp116.q.sub", Int(maxBonusKcal)),
            kind: .choice([
                OnboardingOption(BurnedChoice.no, title: T("gp116.q.no"), subtitle: T("gp116.q.no.sub"), systemImage: "equal"),
                OnboardingOption(BurnedChoice.yes, title: T("gp116.q.yes"), subtitle: T("gp116.q.yes.sub", Int(maxBonusKcal)),
                                 systemImage: "plus")
            ]),
            isSkippable: true,
            isVisible: { answers in
                showsQuestion(answers, active: active(), healthAvailable: healthAvailable(), enabled: enabled())
            }
        )
    }
}

/// Zuletzt gelesene Tageswerte aus Apple Health (nur im Speicher, nie gesichert, nie gesendet).
@MainActor
@Observable
final class Z2ActivityStore {
    static let shared = Z2ActivityStore()

    /// Schritte und aktive Energie je Tag („yyyy-MM-dd“).
    private(set) var steps: [String: Double] = [:]
    private(set) var burned: [String: Double] = [:]
    /// Tage, für die schon gelesen wurde (auch ohne Werte), damit die Karte „keine Werte“ statt „lädt“ zeigt.
    private(set) var loaded: Set<String> = []
    var optedIn: Bool = false

    func stepCount(on day: Date) -> Double? { steps[HealthMerge.dayKey(day)] }
    func burnedKcal(on day: Date) -> Double? { burned[HealthMerge.dayKey(day)] }
    func isLoaded(_ day: Date) -> Bool { loaded.contains(HealthMerge.dayKey(day)) }

    /// Liest nur, was eingeschaltet ist; Ausgeschaltetes wird vergessen.
    func load(day: Date, defaults: UserDefaults = .standard) async {
        let key: String = HealthMerge.dayKey(day)
        optedIn = Z2Activity.optedIn(OnboardingStore.load())
        let readsSteps: Bool = defaults.bool(forKey: HealthSettings.readSteps)
        let readsEnergy: Bool = defaults.bool(forKey: HealthSettings.readActiveEnergy)
        let newSteps: Double? = readsSteps ? await HealthBridge.daySteps(on: day) : nil
        let newBurned: Double? = readsEnergy ? await HealthBridge.dayActiveEnergy(on: day) : nil
        steps[key] = newSteps
        burned[key] = newBurned
        loaded.insert(key)
    }

    /// Nur für Tests: Werte setzen, ohne Apple Health.
    func setForTesting(day: Date, steps: Double?, burned: Double?) {
        let key: String = HealthMerge.dayKey(day)
        self.steps[key] = steps
        self.burned[key] = burned
        loaded.insert(key)
    }
}
