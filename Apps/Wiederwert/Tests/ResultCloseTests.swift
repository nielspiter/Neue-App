import XCTest
@testable import Wiederwert

/// „Schließen“ vor dem Ablegen fragt nach, statt eine gezählte Bewertung stillschweigend zu verwerfen.
final class ResultCloseTests: XCTestCase {
    func testAsksForUnsavedRealResult() {
        XCTAssertTrue(ResultClose.shouldAsk(usable: true, isDemo: false, saved: false, storable: true))
    }

    func testNoQuestionWhenSavedDemoOrUnusable() {
        XCTAssertFalse(ResultClose.shouldAsk(usable: true, isDemo: false, saved: true, storable: true))
        XCTAssertFalse(ResultClose.shouldAsk(usable: true, isDemo: true, saved: false, storable: true))
        XCTAssertFalse(ResultClose.shouldAsk(usable: false, isDemo: false, saved: false, storable: true))
        XCTAssertFalse(ResultClose.shouldAsk(usable: true, isDemo: false, saved: false, storable: false))
    }
}
