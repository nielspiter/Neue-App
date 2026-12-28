import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0114: neue Seiten im Fragebogen der neuen Oberfläche (andere Apps, Hindernisse, Mut-Seite, Apple Health).
/// Nur vorhandene Fragearten des Kerns; Antworten nur auf dem iPhone, Plan unverändert, Rücksetzen mit dem Fragebogen.
final class Z2Gp0114StartPagesTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func base(goal: String = NewQuestionnaire.buildRaw, ed: String = "no",
                      height: String = "180", weight: String = "70") -> OnboardingAnswers {
        var values: [String: String] = [
            "goal": goal, "sex": "male", "birthYear": "1990", "height": height, "weight": weight,
            "activity": "medium", "trainingDays": "4", "edHistory": ed
        ]
        if goal == NewQuestionnaire.buildRaw { values["target"] = "75" }
        if goal == RecompGoal.raw { values["loseHealth"] = LoseHealthCheck.none }
        return OnboardingAnswers(values: values)
    }

    private func withNewAnswers(_ answers: OnboardingAnswers, health: String = NewQuestionnaire.HealthChoice.connect) -> OnboardingAnswers {
        var result = answers
        result[NewQuestionnaire.otherAppsID] = "yes"
        result[NewQuestionnaire.hurdlesID] = "time,appetite,results"
        result[NewQuestionnaire.healthID] = health
        return result
    }

    private func plan(_ input: OnboardingAnswers) -> GainPlan {
        P8Questionnaire.adjust(GainPlan.make(from: NewQuestionnaire.planAnswers(input), now: now), answers: input)
    }

    private func question(_ id: String) -> OnboardingQuestion? {
        Recipe.questionsNewSurface.first { $0.id == id }
    }

    private func optionIDs(_ question: OnboardingQuestion?) -> [String] {
        guard let question else { return [] }
        switch question.kind {
        case .choice(let list), .multiChoice(let list): return list.map(\.id)
        default: return []
        }
    }

    // MARK: Reihenfolge

    func testOrderOfNewPages() {
        let ids: [String] = Recipe.questionsNewSurface.map(\.id)
        func at(_ id: String) -> Int { ids.firstIndex(of: id) ?? -1 }
        // Mut-Seite direkt nach dem Ziel.
        XCTAssertEqual(at(NewQuestionnaire.motivationID), at("goal") + 1)
        // Andere Apps, dann Hindernisse, nach Training und Tempo, vor der Ernährungsform.
        XCTAssertGreaterThan(at(NewQuestionnaire.otherAppsID), at(NewQuestionnaire.paceID))
        XCTAssertEqual(at(NewQuestionnaire.hurdlesID), at(NewQuestionnaire.otherAppsID) + 1)
        XCTAssertLessThan(at(NewQuestionnaire.hurdlesID), at(NewQuestionnaire.dietID))
        // Apple Health ganz am Ende, nach der Essstörungs-Frage (Schutzfall blendet sie aus); die Mitteilungs-Frage kommt
        // erst nach dem ersten Foto, also danach.
        // GP-0116: danach nur noch „Verbrannte Kalorien zum Tagesziel?“ (D47).
        XCTAssertEqual(ids.last, Z2Activity.burnedAnswerID)
        XCTAssertEqual(at(Z2Activity.burnedAnswerID), at(NewQuestionnaire.healthID) + 1)
        XCTAssertEqual(at(NewQuestionnaire.healthID), at("edHistory") + 1)
        // Alte Oberfläche bleibt unverändert.
        let old: [String] = Recipe.questions.map(\.id)
        for id in [NewQuestionnaire.motivationID] + NewQuestionnaire.gp0114AnswerIDs {
            XCTAssertFalse(old.contains(id), id)
        }
    }

    func testPagesUseExistingCoreKinds() {
        if case .info(_, let bullets) = question(NewQuestionnaire.motivationID)?.kind {
            XCTAssertEqual(bullets.count, 4)
        } else {
            XCTFail("Mut-Seite ist keine Erklärseite")
        }
        XCTAssertEqual(optionIDs(question(NewQuestionnaire.otherAppsID)), ["yes", "no"])
        if case .multiChoice = question(NewQuestionnaire.hurdlesID)?.kind {} else { XCTFail("Hindernisse ohne Mehrfachwahl") }
        XCTAssertEqual(optionIDs(question(NewQuestionnaire.hurdlesID)), NewQuestionnaire.hurdleRaws)
        XCTAssertEqual(optionIDs(question(NewQuestionnaire.healthID)),
                       [NewQuestionnaire.HealthChoice.connect, NewQuestionnaire.HealthChoice.later])
        XCTAssertTrue(question(NewQuestionnaire.otherAppsID)?.isSkippable ?? false)
        XCTAssertTrue(question(NewQuestionnaire.hurdlesID)?.isSkippable ?? false)
        XCTAssertFalse(question(NewQuestionnaire.healthID)?.isSkippable ?? true)
    }

    // MARK: Sichtbarkeit

    func testMotivationAppsAndHurdlesForEveryGoalAndProtectionCase() {
        for goal in [NewQuestionnaire.buildRaw, "maintain", RecompGoal.raw] {
            for ed in ["no", "yes", "skip"] {
                let answers: OnboardingAnswers = base(goal: goal, ed: ed)
                XCTAssertTrue(NewQuestionnaire.motivationPage(trimmed: { false }).isVisible(answers), "motivation \(goal) \(ed)")
                // GP-0196: in Stufe 2 ausgeblendet; die Regel selbst bleibt sichtbar für alle Ziele, wenn nicht gekürzt.
                XCTAssertTrue(NewQuestionnaire.otherAppsPage(trimmed: { false }).isVisible(answers), "otherApps \(goal) \(ed)")
                XCTAssertTrue(NewQuestionnaire.hurdlesPage(trimmed: { false }).isVisible(answers), "hurdles \(goal) \(ed)")
            }
        }
    }

    func testHealthPageOnlyWithHealthNothingOnAndNoProtection() {
        let page: OnboardingQuestion = NewQuestionnaire.healthPage(available: { true }, anyOn: { false })
        XCTAssertTrue(page.isVisible(base()))
        XCTAssertTrue(page.isVisible(base(goal: "maintain")))
        // Ohne Health auf dem Gerät, oder schon etwas eingeschaltet: keine Seite.
        XCTAssertFalse(NewQuestionnaire.healthPage(available: { false }, anyOn: { false }).isVisible(base()))
        XCTAssertFalse(NewQuestionnaire.healthPage(available: { true }, anyOn: { true }).isVisible(base()))
        // Schutzfall: Essstörung „ja“ oder „möchte ich nicht sagen“, niedriger BMI.
        XCTAssertFalse(page.isVisible(base(ed: "yes")))
        XCTAssertFalse(page.isVisible(base(ed: "skip")))
        let thin: OnboardingAnswers = base(goal: "maintain", height: "190", weight: "50")
        XCTAssertTrue(plan(thin).lowBMI)
        XCTAssertFalse(page.isVisible(thin))
        // Gleiche Regel wie das bisherige Angebot nach dem Fragebogen.
        for answers in [base(), base(ed: "yes"), thin] {
            XCTAssertEqual(NewQuestionnaire.showsHealthPage(answers, available: true, anyOn: false),
                           P8Start.offersHealth(plan: plan(answers), available: true, anyOn: false))
        }
    }

    // MARK: Plan unverändert, nur lokal

    func testNewAnswersDoNotChangeThePlan() {
        for goal in [NewQuestionnaire.buildRaw, "maintain", RecompGoal.raw] {
            let without: OnboardingAnswers = base(goal: goal)
            for health in [NewQuestionnaire.HealthChoice.connect, NewQuestionnaire.HealthChoice.later] {
                XCTAssertEqual(plan(withNewAnswers(without, health: health)), plan(without), "Ziel \(goal)")
            }
        }
    }

    func testHealthChoiceOnlySteersTheExistingOffer() {
        let defaults = UserDefaults(suiteName: "z2gp0114-" + UUID().uuidString)!
        NewQuestionnaire.applyHealthChoice(withNewAnswers(base(), health: NewQuestionnaire.HealthChoice.later), defaults: defaults)
        XCTAssertTrue(defaults.bool(forKey: P8Start.healthAskedKey))
        NewQuestionnaire.applyHealthChoice(withNewAnswers(base(), health: NewQuestionnaire.HealthChoice.connect), defaults: defaults)
        XCTAssertEqual(defaults.object(forKey: P8Start.healthAskedKey) as? Bool, false)
        // Ohne Antwort (alte Oberfläche, Seite nicht gezeigt): nichts ändert sich.
        defaults.set(true, forKey: P8Start.healthAskedKey)
        NewQuestionnaire.applyHealthChoice(base(), defaults: defaults)
        XCTAssertTrue(defaults.bool(forKey: P8Start.healthAskedKey))
        XCTAssertTrue(NewQuestionnaire.connectsHealthRightAway(withNewAnswers(base())))
        XCTAssertFalse(NewQuestionnaire.connectsHealthRightAway(withNewAnswers(base(), health: NewQuestionnaire.HealthChoice.later)))
        XCTAssertFalse(NewQuestionnaire.connectsHealthRightAway(base()))
        // Nach dem Fragebogen gilt wie bisher: Grundlagen, dann das Angebot nur, wenn noch nicht beantwortet.
        XCTAssertEqual(P8Start.step(basicsSeen: true, healthAsked: false, healthOffered: true), .health)
        XCTAssertEqual(P8Start.step(basicsSeen: true, healthAsked: true, healthOffered: true), .plan)
    }

    // MARK: Rücksetzen

    func testResetClearsNewAnswers() {
        let saved: OnboardingAnswers = OnboardingStore.load()
        let stageKeys: [String] = ["core.stage", "core.onboarding.index"]
        let savedStage: [String: Any] = Dictionary(uniqueKeysWithValues: stageKeys.compactMap { key in
            UserDefaults.standard.object(forKey: key).map { (key, $0) }
        })
        defer {
            OnboardingStore.save(saved)
            for (key, value) in savedStage { UserDefaults.standard.set(value, forKey: key) }
        }
        OnboardingStore.save(withNewAnswers(base()))
        for id in NewQuestionnaire.gp0114AnswerIDs { XCTAssertNotNil(OnboardingStore.load()[id], id) }
        // „Fragen neu beantworten“ und „Alles löschen“ rufen `core.resetOnboarding()`, das `OnboardingStore.reset()` nutzt.
        OnboardingStore.reset()
        for id in NewQuestionnaire.gp0114AnswerIDs { XCTAssertNil(OnboardingStore.load()[id], id) }
        // „Alles löschen“ setzt auch den Merker des Health-Angebots zurück.
        XCTAssertTrue(P8Start.allKeys.contains(P8Start.healthAskedKey))
    }

    // MARK: Texte

    func testTextsHonestWithoutNumbersPressureOrLoseWords() {
        let motivation: [String] = ["nq114.motivation.title", "nq114.motivation.sub", "nq114.motivation.b1",
                                    "nq114.motivation.b2", "nq114.motivation.b3", "nq114.motivation.b4"].map { T($0) }
        for text in motivation {
            XCTAssertNil(text.rangeOfCharacter(from: .decimalDigits), text)
            for word in ["kg", "Gewicht", "Ziel", "garantiert", "Studie", "%", "weight", "goal", "guarantee", "study"] {
                XCTAssertFalse(text.localizedCaseInsensitiveContains(word), "\(word) in: \(text)")
            }
        }
        var all: [String] = motivation
        for id in [NewQuestionnaire.otherAppsID, NewQuestionnaire.hurdlesID, NewQuestionnaire.healthID] {
            guard let q = question(id) else { XCTFail(id); continue }
            all.append(q.title)
            if let sub = q.subtitle { all.append(sub) }
            switch q.kind {
            case .choice(let list), .multiChoice(let list): all += list.map(\.title)
            default: break
            }
        }
        for text in all {
            XCTAssertFalse(text.isEmpty)
            XCTAssertTrue(NoLoseAdvertisingTests.loseHits(text).isEmpty, text)
            XCTAssertFalse(text.contains("ca."), text)
        }
    }
}
