import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0191 (Masterplan Nr. 1, E10; Messlatte A18): Die Frage „Verbrannte Kalorien zum Tagesziel?“ erscheint nicht,
/// solange verbrannte Kalorien nie aufs Tagesziel zählen (`Z2Activity.addsToGoal = false`): Eine Antwort ohne Wirkung
/// wäre unehrlich.
final class Z2Gp0191BurnedQuestionHiddenTests: XCTestCase {
    private func base() -> OnboardingAnswers {
        OnboardingAnswers(values: [
            "goal": NewQuestionnaire.buildRaw, "sex": "male", "birthYear": "1995", "height": "180", "weight": "70",
            "activity": "medium", "trainingDays": "4", "edHistory": "no", "target": "75"
        ])
    }

    func testBurnedNeverAddsToGoal() {
        XCTAssertFalse(Z2Activity.addsToGoal)
    }

    func testQuestionHiddenWhileRuleIsOff() {
        let page = Z2Activity.burnedPage(active: { true }, healthAvailable: { true })
        XCTAssertFalse(page.isVisible(base()), "Ab Werk: keine Frage ohne Wirkung")
        XCTAssertFalse(Z2Activity.showsQuestion(base(), active: true, healthAvailable: true))
    }

    func testRuleStillWorksWhenALaterPlanEnablesIt() {
        XCTAssertTrue(Z2Activity.showsQuestion(base(), active: true, healthAvailable: true, enabled: true))
        XCTAssertFalse(Z2Activity.showsQuestion(base(), active: false, healthAvailable: true, enabled: true))
    }

    func testNewQuestionnaireSkipsThePage() {
        let page = NewQuestionnaire.questions.first { $0.id == Z2Activity.burnedAnswerID }
        XCTAssertNotNil(page, "Seite bleibt in der Liste, nur unsichtbar")
        XCTAssertFalse(page?.isVisible(base()) ?? true)
    }
}
