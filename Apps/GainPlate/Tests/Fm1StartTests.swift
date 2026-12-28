import XCTest
import PhotoCore
@testable import GainPlate

/// Funktionsmessung 28.12.2026, FM1: Vor dem ersten Ergebnis keine Seite ohne Wirkung; Grundlagen und Erinnerungen erst
/// nach der ersten Mahlzeit.
final class Fm1StartTests: XCTestCase {
    private func answers() -> OnboardingAnswers {
        OnboardingAnswers(values: ["goal": NewQuestionnaire.buildRaw, "sex": "male", "birthYear": "1995", "height": "180",
                                   "weight": "70", "activity": "medium", "trainingDays": "4", "edHistory": "no", "target": "75"])
    }

    func testLanguageAndMotivationPagesAreGoneInStage2() {
        for id in [Z2StartExtras.languageID, NewQuestionnaire.motivationID] {
            XCTAssertTrue(Z2StartTrim.pageIDs.contains(id), id)
            XCTAssertNil(Z2StartUsers.users[id], id)
        }
        XCTAssertFalse(NewQuestionnaire.motivationPage(trimmed: { true }).isVisible(answers()))
        XCTAssertEqual(Z2StartUsers.stage2PageIDs(NewQuestionnaire.questions.map(\.id)).count, 15)
        // Die Sprache ändert den Plan nicht.
        var with = answers()
        with[Z2StartExtras.languageID] = Z2StartExtras.LanguageChoice.keep
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertEqual(GainPlan.make(from: NewQuestionnaire.planAnswers(answers()), now: now),
                       GainPlan.make(from: NewQuestionnaire.planAnswers(with), now: now))
    }

    func testNoNameAndNoRemindersBeforeTheFirstResult() {
        XCTAssertFalse(Z2StartName.inFirstStart(on: true, stage: 0, chosen: true, asked: false, onboardingIndex: 0))
        let plan = GainPlan.make(from: NewQuestionnaire.planAnswers(answers()))
        XCTAssertFalse(Z2StartReminders.inFirstStart(on: true, asked: false, plan: plan))
        // Die Frage selbst bleibt für nach der ersten Mahlzeit.
        XCTAssertTrue(Protection.offersReminders(plan: plan))
    }

    func testBasicsComeAfterTheFirstMeal() {
        XCTAssertEqual(P8Start.step(basicsSeen: false, healthAsked: true, healthOffered: false, basicsLater: true), .plan)
        XCTAssertEqual(P8Start.step(basicsSeen: false, healthAsked: false, healthOffered: true, basicsLater: true), .health)
        XCTAssertFalse(P8Start.offersBasicsLater(on: true, basicsSeen: false, hasMeal: false))
        XCTAssertTrue(P8Start.offersBasicsLater(on: true, basicsSeen: false, hasMeal: true))
        XCTAssertFalse(P8Start.offersBasicsLater(on: true, basicsSeen: true, hasMeal: true))
        XCTAssertFalse(P8Start.offersBasicsLater(on: false, basicsSeen: false, hasMeal: true), "Stufe 1 wie bisher")
    }

    func testRemindersAreOfferedOnTodayAfterAManualFirstMeal() {
        let plan = GainPlan.make(from: NewQuestionnaire.planAnswers(answers()))
        func offers(asked: Bool = false, on: Bool = false, meal: Bool = true) -> Bool {
            Z2StartReminders.offersOnToday(on: true, asked: asked, remindersOn: on, plan: plan, hasMeal: meal)
        }
        XCTAssertTrue(offers())
        XCTAssertFalse(offers(meal: false), "erst nach der ersten Mahlzeit")
        XCTAssertFalse(offers(asked: true), "niemand wird zweimal gefragt")
        XCTAssertFalse(offers(on: true), "schon eingeschaltet")
        XCTAssertFalse(Z2StartReminders.offersOnToday(on: true, asked: false, remindersOn: false, plan: nil, hasMeal: true))
    }
}
