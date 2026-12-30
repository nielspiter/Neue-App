import XCTest
@testable import Farbsaison

/// Jede gestellte Frage zur Person steht beim Ergebnis; offene Angaben fehlen.
final class AngabenImErgebnisTests: XCTestCase {
    func testEveryGivenAnswerIsListed() {
        let all = SelfHints(hair: .red, dyed: .dyed, sun: .burns, veins: .green, eyes: .blue)
        XCTAssertEqual(all.listed.count, 5)
        XCTAssertTrue(all.listed.first?.hasSuffix(HairHint.red.title) == true)
        XCTAssertEqual(SelfHints(sun: .tans).listed.count, 1)
        XCTAssertTrue(SelfHints().listed.isEmpty)
    }
}
