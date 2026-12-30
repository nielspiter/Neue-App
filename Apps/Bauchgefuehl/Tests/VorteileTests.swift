import XCTest
@testable import Bauchgefuehl

/// Nach der Frage steht immer ein Satz, was jetzt zu tun ist. Nie eine Entwarnung ohne Antwort.
final class HandlungssatzTests: XCTestCase {
    private func analysis(_ name: String, _ status: String, risk: String = "none", question: String = "") throws -> FoodCheckAnalysis {
        var analysis = try JSONDecoder().decode(FoodCheckAnalysis.self, from: JSONEncoder().encode(DemoCheck.toast()))
        analysis.dishName = name
        analysis.verdict = status
        analysis.caffeineMg = 0
        analysis.containsAlcohol = false
        analysis.items = [FoodItem(name: name, status: status, risk: risk, reason: "", saferOption: "",
                                   question: question, ifYes: "ok", ifNo: "avoid")]
        return analysis
    }

    private func todo(_ analysis: FoodCheckAnalysis, _ answers: SafetyRules.Answers = [:], doesNotKnow: Bool = false) -> String? {
        let verdict = SafetyRules.finalVerdict(analysis, answers: answers)
        return ResultHeadline.todo(analysis, verdict: verdict, answers: answers, doesNotKnow: doesNotKnow)
    }

    func testOpenQuestionAsksForAnswerOrSaysDoNotEat() throws {
        let unclear = try analysis("Räucherlachs", "caution", risk: "listeria", question: "Durchgegart?")
        XCTAssertEqual(todo(unclear), "todo.answer")
        XCTAssertEqual(todo(unclear, doesNotKnow: true), "todo.ask")
    }

    /// Jede Antwort führt zu einem Satz; ist noch etwas offen, endet „Weiß ich nicht“ bei „nachfragen“.
    func testEveryAnswerEndsWithASentence() throws {
        let unclear = try analysis("Räucherlachs", "caution", risk: "listeria", question: "Durchgegart?")
        let question = try XCTUnwrap(SafetyRules.openQuestion(unclear))
        for answer in [true, false] {
            let answers: SafetyRules.Answers = [question.key: answer]
            XCTAssertNotNil(todo(unclear, answers, doesNotKnow: true), "Antwort \(answer)")
        }
    }

    func testRedSaysDoNotEat() throws {
        XCTAssertEqual(todo(try analysis("Sashimi vom Lachs", "ok")), "todo.avoid")
    }

    func testUnreadableAndMenuHaveNoSentence() throws {
        var blurry = try analysis("Teller", "ok")
        blurry.photoQuality = "poor"
        XCTAssertNil(todo(blurry))
        var menu = try analysis("Karte", "avoid")
        menu.photoKind = "menu"
        XCTAssertNil(todo(menu))
    }
}

final class FirstOfferTests: XCTestCase {
    func testOfferComesOnceAfterAResult() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "first-offer-test"))
        defaults.removePersistentDomain(forName: "first-offer-test")
        XCTAssertFalse(FirstOffer.take(hasResult: false, hasAccess: false, defaults: defaults))
        XCTAssertFalse(FirstOffer.take(hasResult: true, hasAccess: true, defaults: defaults))
        XCTAssertTrue(FirstOffer.take(hasResult: true, hasAccess: false, defaults: defaults))
        XCTAssertFalse(FirstOffer.take(hasResult: true, hasAccess: false, defaults: defaults))
        defaults.removePersistentDomain(forName: "first-offer-test")
    }
}
