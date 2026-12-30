import XCTest
import PhotoCore
@testable import Laechelcheck

/// Jede Frage wirkt im Ergebnis; Schablone beim ersten Foto.
@MainActor
final class VorteileTests: XCTestCase {
    private func answers(_ goal: String?, born: Int? = 1990) -> OnboardingAnswers {
        var values: [String: String] = [:]
        if let goal { values["goal"] = goal }
        if let born { values["birthYear"] = "\(born)" }
        return OnboardingAnswers(values: values)
    }

    func testEveryGoalHasItsOwnLineInTheResult() throws {
        var details = Set<String>()
        for goal in GoalView.goals {
            XCTAssertEqual(GoalNote.key(answers(goal)), goal)
            let note = try XCTUnwrap(GoalNote.make(answers(goal)), goal)
            XCTAssertFalse(note.title.contains("%"), goal)
            XCTAssertNotEqual(note.detail, "result.goal.\(goal)")
            details.insert(note.detail)
        }
        XCTAssertEqual(details.count, GoalView.goals.count)
    }

    func testNoLineWithoutAGoalAndNoWhiteningForMinors() {
        XCTAssertNil(GoalNote.make(answers(nil)))
        XCTAssertNil(GoalNote.make(answers("unbekannt")))
        let thisYear = Calendar.current.component(.year, from: .now)
        XCTAssertEqual(GoalNote.key(answers("whitening", born: thisYear - 16)), "curious")
    }

    func testTemplateKeepsPaperLeftOfTheMouthAndInside() {
        for size in [CGSize(width: 393, height: 520), CGSize(width: 320, height: 160), CGSize(width: 430, height: 300)] {
            let layout = MouthTemplate(size)
            let frame = CGRect(origin: .zero, size: size)
            XCTAssertTrue(frame.contains(layout.paper), "\(size)")
            XCTAssertTrue(frame.contains(layout.mouth), "\(size)")
            XCTAssertLessThan(layout.paper.maxX, layout.mouth.minX, "\(size)")
        }
    }
}
