import XCTest
import PhotoCore
@testable import GainPlate

/// Paket P6 des Neuaufbaus: kurzer Fragebogen der neuen Oberfläche.
final class NewQuestionnaireTests: XCTestCase {
    private let start: Date = Date(timeIntervalSince1970: 1_800_000_000)

    private func options(_ question: OnboardingQuestion?) -> [OnboardingOption] {
        guard let question else { return [] }
        if case .choice(let list) = question.kind { return list }
        return []
    }

    private func answers(goal: String, pace: String? = nil) -> OnboardingAnswers {
        var values: [String: String] = [
            "goal": goal, "sex": "male", "birthYear": "1990", "height": "180", "weight": "70",
            "activity": "medium", "trainingDays": "4", "edHistory": "no"
        ]
        if goal == NewQuestionnaire.buildRaw {
            values["target"] = "75"
            if let pace { values[NewQuestionnaire.paceID] = pace }
        }
        if goal == RecompGoal.raw { values["loseHealth"] = LoseHealthCheck.none }
        return OnboardingAnswers(values: values)
    }

    private func plan(_ input: OnboardingAnswers) -> GainPlan {
        let normalized: OnboardingAnswers = NewQuestionnaire.planAnswers(input)
        return P8Questionnaire.adjust(GainPlan.make(from: normalized, now: start), answers: input)
    }

    func testGoalHasExactlyThreeOptionsWithoutLoseOrDefine() {
        let goal: OnboardingQuestion? = Recipe.questionsNewSurface.first { $0.id == "goal" }
        let ids: [String] = options(goal).map { $0.id }
        XCTAssertEqual(ids, [NewQuestionnaire.buildRaw, "maintain", RecompGoal.raw])
        XCTAssertFalse(LoseRules.released)
        XCTAssertFalse(LoseRules.offered)
        XCTAssertFalse(ids.contains("lose"))
    }

    func testNoTextOfTheNewListHasLoseWords() {
        var texts: [String] = []
        for question in Recipe.questionsNewSurface {
            texts.append(question.title)
            if let sub = question.subtitle { texts.append(sub) }
            for option in options(question) {
                texts.append(option.title)
                if let sub = option.subtitle { texts.append(sub) }
            }
        }
        XCTAssertFalse(texts.isEmpty)
        for text in texts {
            XCTAssertTrue(NoLoseAdvertisingTests.loseHits(text).isEmpty, "Abnehm-Wort in: \(text)")
        }
    }

    func testListKeepsAgeGateHealthProtectionAndConsent() {
        let ids: [String] = Recipe.questionsNewSurface.map { $0.id }
        XCTAssertTrue(ids.contains("birthYear"))
        XCTAssertTrue(ids.contains("loseHealth"))
        XCTAssertTrue(ids.contains("edHistory"))
        XCTAssertEqual(Recipe.config.minimumAge, 18)
        XCTAssertTrue(Recipe.config.showsEatingDisorderHelp)
        XCTAssertNotNil(Recipe.config.texts["consent.agree"])
        XCTAssertNotNil(Recipe.config.texts["consent.what.title"])
    }

    func testOrderAndDroppedQuestions() {
        let ids: [String] = Recipe.questionsNewSurface.map { $0.id }
        // GP-0114: Mut-Seite nach dem Ziel, andere Apps und Hindernisse vor der Ernährungsform, Apple Health am Ende.
        // GP-0120: „Sprache“ nach dem Willkommen, „Woher“ vor den anderen Apps (beide nur Stufe 2).
        XCTAssertEqual(ids, ["welcome", Z2StartExtras.languageID, "goal", "motivation", "sex", "birthYear", "height", "weight",
                             "target", "activity", "trainingDays", "pace", Z2StartExtras.sourceID, "otherApps", "hurdles",
                             "diet", "wishes", "loseHealth", "edHistory", "healthConnect", Z2Activity.burnedAnswerID])
        for dropped in ["appetite", "trainingExperience", P8Questionnaire.trainingTypeID, P8Questionnaire.proteinPreferenceID] {
            XCTAssertFalse(ids.contains(dropped))
        }
        // Alte Liste bleibt unverändert.
        XCTAssertTrue(Recipe.questions.map { $0.id }.contains("appetite"))
        XCTAssertTrue(Recipe.questions.map { $0.id }.contains("trainingExperience"))
    }

    func testTargetAndPaceOnlyForBuild() {
        let target: OnboardingQuestion? = Recipe.questionsNewSurface.first { $0.id == "target" }
        let pace: OnboardingQuestion? = Recipe.questionsNewSurface.first { $0.id == NewQuestionnaire.paceID }
        let build = OnboardingAnswers(values: ["goal": NewQuestionnaire.buildRaw])
        let hold = OnboardingAnswers(values: ["goal": "maintain"])
        XCTAssertEqual(target?.isVisible(build), true)
        XCTAssertEqual(pace?.isVisible(build), true)
        XCTAssertEqual(target?.isVisible(hold), false)
        XCTAssertEqual(pace?.isVisible(hold), false)
    }

    func testPlanWithDroppedQuestionsEqualsPlanWithExplicitDefaults() {
        for goal in [NewQuestionnaire.buildRaw, "maintain", RecompGoal.raw] {
            let base: OnboardingAnswers = answers(goal: goal, pace: "standard")
            var explicit: OnboardingAnswers = base
            for (key, value) in NewQuestionnaire.droppedDefaults { explicit[key] = value }
            // Der Plan merkt sich die Roh-Antwort (z. B. `appetite`), darum die Zahlen vergleichen, nicht den ganzen Plan.
            let a: GainPlan = plan(base), b: GainPlan = plan(explicit)
            XCTAssertEqual(a.kcalTarget, b.kcalTarget, "Ziel \(goal)")
            XCTAssertEqual(a.proteinTarget, b.proteinTarget, "Ziel \(goal)")
            XCTAssertEqual(a.carbsTarget, b.carbsTarget, "Ziel \(goal)")
            XCTAssertEqual(a.fatTarget, b.fatTarget, "Ziel \(goal)")
            XCTAssertEqual(a.weeklyGainKg, b.weeklyGainKg, "Ziel \(goal)")
            XCTAssertEqual(a.goal, b.goal, "Ziel \(goal)")
        }
        // Trainingserfahrung: ohne Antwort dieselbe Wirkung wie der Standard „1 bis 2 Jahre“.
        XCTAssertEqual(TrainingExperience.effect(nil, goal: .both), TrainingExperience.effect(.intermediate, goal: .both))
    }

    func testPaceMapsToExistingBuildMathAndPlanHasAllNumbers() {
        let slow: GainPlan = plan(answers(goal: NewQuestionnaire.buildRaw, pace: "slow"))
        let standard: GainPlan = plan(answers(goal: NewQuestionnaire.buildRaw, pace: "standard"))
        let fast: GainPlan = plan(answers(goal: NewQuestionnaire.buildRaw, pace: "fast"))
        XCTAssertEqual(slow.weeklyGainKg, 0.25, accuracy: 0.001)
        XCTAssertEqual(standard.weeklyGainKg, 0.3, accuracy: 0.001)
        XCTAssertEqual(fast.weeklyGainKg, 0.4, accuracy: 0.001)
        XCTAssertLessThan(slow.kcalTarget, standard.kcalTarget)
        XCTAssertLessThan(standard.kcalTarget, fast.kcalTarget)
        for built in [slow, standard, fast] {
            XCTAssertTrue(built.goal.isGain)
            XCTAssertGreaterThan(built.kcalTarget, 0)
            XCTAssertGreaterThan(built.proteinTarget, 0)
            XCTAssertGreaterThan(built.carbsTarget, 0)
            XCTAssertGreaterThan(built.fatTarget, 0)
        }
        // Ohne Tempo-Antwort gilt „empfohlen“.
        XCTAssertEqual(plan(answers(goal: NewQuestionnaire.buildRaw)), standard)
    }

    func testMaintainAndRecompStayMaintain() {
        XCTAssertEqual(plan(answers(goal: "maintain")).goal, .maintain)
        let recomp: GainPlan = plan(answers(goal: RecompGoal.raw))
        XCTAssertEqual(recomp.goal, .maintain)
        XCTAssertTrue(recomp.isRecomp)
    }

    func testOldGoalAnswersPassThroughUnchanged() {
        let old: OnboardingAnswers = answers(goal: "both")
        XCTAssertEqual(NewQuestionnaire.planAnswers(old), old)
    }

    func testWelcomeAndPaceTextsHaveNoLoseWordsAndCaOnce() {
        let keys: [String] = ["q.welcome.title", "q.welcome.sub", "q.welcome.l2", "q.welcome.l3", "q.welcome.foot",
                              "nq6.pace.sub", "nq6.pace.slow.sub", "nq6.pace.standard.sub", "nq6.pace.fast.sub",
                              "nq6.goal.build", "nq6.goal.build.sub"]
        for key in keys {
            let text: String = T(key)
            XCTAssertTrue(NoLoseAdvertisingTests.loseHits(text).isEmpty, key)
        }
        for key in ["nq6.pace.slow.sub", "nq6.pace.standard.sub", "nq6.pace.fast.sub"] {
            XCTAssertEqual(T(key).components(separatedBy: "ca.").count - 1, 1, key)
        }
    }

    /// D41: Ernährungsform und Wünsche ändern den Plan nicht.
    func testDietAndWishesDoNotChangePlan() {
        var base: OnboardingAnswers = OnboardingAnswers()
        base["goal"] = NewQuestionnaire.buildRaw
        var withExtras: OnboardingAnswers = base
        withExtras[NewQuestionnaire.dietID] = "vegan"
        withExtras[NewQuestionnaire.wishesID] = "energy,routine"
        XCTAssertEqual(NewQuestionnaire.planAnswers(withExtras)["goal"], NewQuestionnaire.planAnswers(base)["goal"])
    }

    /// D44: Wünsche umschalten, feste Reihenfolge, leer wird nil.
    func testToggledWishes() {
        XCTAssertEqual(NewQuestionnaire.toggledWishes([], "routine"), "routine")
        XCTAssertEqual(NewQuestionnaire.toggledWishes(["routine"], "healthier"), "healthier,routine")
        XCTAssertNil(NewQuestionnaire.toggledWishes(["energy"], "energy"))
    }
}
