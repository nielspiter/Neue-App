import XCTest
@testable import Rotstift

/// Erklärung in Stufen: höchstens zwei Sätze, „einfacher“ und „ausführlicher“ nur, wenn sich etwas ändert.
final class ExplanationTests: XCTestCase {
    private let long = "Beim Plus gehst du vorwärts. 8 und 5 sind 13. Du kannst auch zuerst bis 10 rechnen."

    func testAtMostTwoSentencesAtFirst() {
        XCTAssertEqual(Explanation.text(.normal, explanation: long), "Beim Plus gehst du vorwärts. 8 und 5 sind 13.")
        XCTAssertEqual(Explanation.text(.simple, explanation: long), "8 und 5 sind 13.")
    }

    func testFullKeepsEverythingAndAddsTheHintOnce() {
        let full = Explanation.text(.full, explanation: long, extras: ["Leg Plättchen.", "", "8 und 5 sind 13."])
        XCTAssertEqual(full, long + " Leg Plättchen.")
    }

    func testButtonsOnlyWhenTheyChangeSomething() {
        XCTAssertTrue(Explanation.offers(.simple, explanation: long))
        XCTAssertTrue(Explanation.offers(.full, explanation: long))
        XCTAssertFalse(Explanation.offers(.simple, explanation: "Nomen schreibt man groß."))
        XCTAssertFalse(Explanation.offers(.full, explanation: "Nomen schreibt man groß.", extras: [""]))
        XCTAssertTrue(Explanation.offers(.full, explanation: "Nomen schreibt man groß.", extras: ["Schau auf den Artikel."]))
    }

    func testAbbreviationDoesNotEndASentence() {
        XCTAssertEqual(Explanation.sentences("Wörter wie z. B. Haus sind Nomen. Man schreibt sie groß.").count, 2)
        XCTAssertEqual(Explanation.sentences("Nimm z. B. 8 und 5. Rechne dann zusammen.").count, 2)
        XCTAssertEqual(Explanation.sentences("Am 3. Mai beginnt es. Schau in Aufg. 4 nach.").count, 2)
        XCTAssertEqual(Explanation.sentences("").count, 0)
        XCTAssertEqual(Explanation.text(.normal, explanation: ""), "")
    }
}
