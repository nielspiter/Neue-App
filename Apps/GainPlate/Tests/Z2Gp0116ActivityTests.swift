import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0116 (D7, D47, Inventar Nr. 23): Karten „Schritte“ und „Verbrannt“ aus Apple Health, Fragebogen-Seite
/// „Verbrannte Kalorien zum Tagesziel?“ mit Standard „Nein“, Zielerhöhung mit Obergrenze, nie im Schutzfall.
@MainActor
final class Z2Gp0116ActivityTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)
    private var defaults: UserDefaults!
    private let suite = "Z2Gp0116ActivityTests"

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: suite)
        defaults.removePersistentDomain(forName: suite)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
        super.tearDown()
    }

    private func base(ed: String = "no", weight: String = "70") -> OnboardingAnswers {
        OnboardingAnswers(values: [
            "goal": NewQuestionnaire.buildRaw, "sex": "male", "birthYear": "1990", "height": "180", "weight": weight,
            "target": "75", "activity": "medium", "trainingDays": "4", "edHistory": ed
        ])
    }

    private func optionIDs(_ question: OnboardingQuestion) -> [String] {
        if case .choice(let list) = question.kind { return list.map(\.id) }
        return []
    }

    // MARK: Standard „Nein“

    func testDefaultIsNo() {
        XCTAssertFalse(Z2Activity.optedIn(OnboardingAnswers()))
        XCTAssertFalse(Z2Activity.optedIn(OnboardingAnswers(values: [Z2Activity.burnedAnswerID: Z2Activity.BurnedChoice.no])))
        XCTAssertTrue(Z2Activity.optedIn(OnboardingAnswers(values: [Z2Activity.burnedAnswerID: Z2Activity.BurnedChoice.yes])))
        // „Nein“ steht oben, Überspringen heißt „Nein“.
        let page = Z2Activity.burnedPage(active: { true }, healthAvailable: { true })
        XCTAssertEqual(optionIDs(page), [Z2Activity.BurnedChoice.no, Z2Activity.BurnedChoice.yes])
        XCTAssertTrue(page.isSkippable)
        // Ohne Antwort keine Erhöhung, auch mit Werten aus Apple Health.
        XCTAssertEqual(Z2Activity.goalBonus(burnedKcal: 400, optedIn: Z2Activity.optedIn(base()), protection: false, active: true), 0)
    }

    func testAnswerYesSwitchesOnReadingActiveEnergyOnly() {
        Z2Activity.applyAnswer(base(), defaults: defaults)
        XCTAssertFalse(defaults.bool(forKey: HealthSettings.readActiveEnergy))
        var yes = base()
        yes[Z2Activity.burnedAnswerID] = Z2Activity.BurnedChoice.yes
        Z2Activity.applyAnswer(yes, defaults: defaults)
        XCTAssertTrue(defaults.bool(forKey: HealthSettings.readActiveEnergy))
        XCTAssertFalse(defaults.bool(forKey: HealthSettings.readSteps))
    }

    // MARK: Zielerhöhung mit Obergrenze

    func testBonusFollowsBurnedUpToCap() {
        XCTAssertEqual(Z2Activity.maxBonusKcal, 500)
        func bonus(_ kcal: Double?) -> Double {
            Z2Activity.goalBonus(burnedKcal: kcal, optedIn: true, protection: false, active: true)
        }
        XCTAssertEqual(bonus(320), 320)
        XCTAssertEqual(bonus(327.9), 320, "nach unten auf 10 kcal, nie mehr als gemessen")
        XCTAssertEqual(bonus(500), 500)
        XCTAssertEqual(bonus(505), 500)
        XCTAssertEqual(bonus(1450), 500)
        XCTAssertEqual(bonus(nil), 0)
        XCTAssertEqual(bonus(0), 0)
        XCTAssertEqual(bonus(-20), 0)
        XCTAssertEqual(bonus(.nan), 0)
        XCTAssertEqual(bonus(.infinity), 0)
    }

    func testNoBonusInProtectionOrWithoutStage2() {
        XCTAssertEqual(Z2Activity.goalBonus(burnedKcal: 400, optedIn: true, protection: true, active: true), 0)
        XCTAssertEqual(Z2Activity.goalBonus(burnedKcal: 400, optedIn: true, protection: false, active: false), 0)
        XCTAssertEqual(Z2Activity.goalBonus(burnedKcal: 400, optedIn: false, protection: false, active: true), 0)
    }

    func testDailyTargetGrowsByBonusOnly() {
        let plan = GainPlan.make(from: NewQuestionnaire.planAnswers(base()), now: now)
        let plain = NewTodaySummary.make(plan: plan, meals: [], day: now)
        let more = NewTodaySummary.make(plan: plan, meals: [], day: now, extraKcal: 300)
        XCTAssertEqual(more.targets.kcal, plain.targets.kcal + 300, accuracy: 0.001)
        // Eiweiß, Kohlenhydrate und Fett bleiben.
        XCTAssertEqual(more.targets.protein, plain.targets.protein)
        XCTAssertEqual(more.targets.carbs, plain.targets.carbs)
        XCTAssertEqual(more.targets.fat, plain.targets.fat)
        // Ohne Erhöhung (Standard) bleibt alles gleich.
        XCTAssertEqual(NewTodaySummary.make(plan: plan, meals: [], day: now, extraKcal: 0), plain)
        XCTAssertEqual(NewTodaySummary.make(plan: plan, meals: [], day: now, extraKcal: -50), plain)
    }

    // MARK: Ohne Freigabe

    func testWithoutHealthValuesNoBonus() {
        defaults.set(true, forKey: NewSurface.defaultsKey)
        defaults.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        let store = Z2ActivityStore()
        store.optedIn = true
        // Nie gelesen (keine Freigabe): kein Wert, keine Erhöhung.
        XCTAssertNil(store.burnedKcal(on: now))
        XCTAssertFalse(store.isLoaded(now))
        XCTAssertEqual(Z2Activity.goalBonus(day: now, gate: .normal, store: store, defaults: defaults), 0)
        // Gelesen, aber Apple Health lieferte nichts (z. B. abgelehnt).
        store.setForTesting(day: now, steps: nil, burned: nil)
        XCTAssertTrue(store.isLoaded(now))
        XCTAssertEqual(Z2Activity.goalBonus(day: now, gate: .normal, store: store, defaults: defaults), 0)
        // Mit Wert: Erhöhung nur, wo Apple Health da ist (iPhone).
        store.setForTesting(day: now, steps: 8000, burned: 640)
        // GP-0178: ab Werk zählt nichts zum Ziel (Masterplan Nr. 1, E10); die Regel selbst mit `enabled: true`.
        XCTAssertEqual(Z2Activity.goalBonus(day: now, gate: .normal, store: store, defaults: defaults), 0)
        XCTAssertEqual(Z2Activity.goalBonus(day: now, gate: .normal, store: store, defaults: defaults, enabled: true),
                       HealthBridge.isAvailable ? 500 : 0)
        XCTAssertEqual(Z2Activity.goalBonus(day: now, gate: .protectionCase, store: store, defaults: defaults), 0)
        // Anderer Tag: kein Wert.
        XCTAssertEqual(Z2Activity.goalBonus(day: now.addingTimeInterval(-86_400 * 2), gate: .normal, store: store,
                                            defaults: defaults), 0)
    }

    func testHealthIsOffByDefaultAndClearedWithAllData() {
        XCTAssertFalse(defaults.bool(forKey: HealthSettings.readActiveEnergy))
        XCTAssertTrue(HealthSettings.allKeys.contains(HealthSettings.readActiveEnergy))
    }

    // MARK: Stufe 2 und Schutzfall

    func testOnlyNewSurfaceWithStage2() {
        XCTAssertFalse(Z2Activity.isActive(defaults: defaults, fallback: false))
        defaults.set(true, forKey: NewSurface.defaultsKey)
        XCTAssertFalse(Z2Activity.isActive(defaults: defaults, fallback: false), "Stufe 1 bleibt unverändert")
        defaults.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(Z2Activity.isActive(defaults: defaults, fallback: false))
        XCTAssertFalse(Z2Activity.showsCards(active: false, healthAvailable: true, gate: .normal))
        XCTAssertFalse(Z2Activity.showsCards(active: true, healthAvailable: false, gate: .normal), "nur mit Apple Health")
        XCTAssertTrue(Z2Activity.showsCards(active: true, healthAvailable: true, gate: .normal))
        XCTAssertTrue(Z2Activity.showsCards(active: true, healthAvailable: true, gate: .littleAppetiteOnly))
    }

    func testProtectionHidesCardsBurnedNumbersAndQuestion() {
        XCTAssertFalse(Z2Activity.showsCards(active: true, healthAvailable: true, gate: .protectionCase))
        XCTAssertFalse(Z2Activity.showsBurned(.protectionCase))
        XCTAssertFalse(Z2Activity.showsBurned(.fewNumbersOnly))
        XCTAssertTrue(Z2Activity.showsBurned(.normal))
        // GP-0191: Regel weiter geprüft, als wäre `addsToGoal` an.
        let page = Z2Activity.burnedPage(active: { true }, healthAvailable: { true }, enabled: { true })
        XCTAssertTrue(page.isVisible(base()))
        XCTAssertFalse(page.isVisible(base(ed: "yes")), "Essstörung: keine Ziel-Frage")
        XCTAssertFalse(page.isVisible(base(ed: "skip")))
        XCTAssertFalse(page.isVisible(base(weight: "50")), "niedriger BMI: keine Ziel-Frage")
        XCTAssertFalse(Z2Activity.burnedPage(active: { false }, healthAvailable: { true }).isVisible(base()))
        XCTAssertFalse(Z2Activity.burnedPage(active: { true }, healthAvailable: { false }).isVisible(base()))
    }

    func testOldQuestionnaireUnchanged() {
        XCTAssertFalse(Recipe.questions.map(\.id).contains(Z2Activity.burnedAnswerID))
        XCTAssertTrue(Recipe.questionsNewSurface.map(\.id).contains(Z2Activity.burnedAnswerID))
    }

    func testTextsExistInBothLanguagesWithoutLoseWords() {
        let keys = ["gp116.q.title", "gp116.q.sub", "gp116.q.no", "gp116.q.no.sub", "gp116.q.yes", "gp116.q.yes.sub",
                    "gp116.steps.title", "gp116.burned.title", "gp116.bonus.on", "gp116.bonus.off", "gp116.access.title",
                    "gp116.access.body", "gp116.access.button", "gp116.nodata", "gp116.health.toGoal", "gp116.health.toGoal.d"]
        for lang in ["de", "en"] {
            guard let path = Bundle(for: PlanStore.self).path(forResource: lang, ofType: "lproj"), let bundle = Bundle(path: path) else {
                XCTFail("Sprache \(lang) fehlt"); continue
            }
            for key in keys {
                let text = bundle.localizedString(forKey: key, value: "§", table: nil)
                XCTAssertNotEqual(text, "§", "\(lang) \(key)")
                XCTAssertTrue(NoLoseAdvertisingTests.loseHits(text).isEmpty, "\(lang) \(key): \(text)")
                XCTAssertFalse(text.contains("ca."), "\(lang) \(key)")
            }
        }
    }
}
