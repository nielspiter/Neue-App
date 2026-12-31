import XCTest
import PhotoCore
@testable import MedizinWissen

/// Neue Gestaltung zum Testen: nie im App Store, und der zweite Versuch zeigt genau die übrigen Antworten.
@MainActor
final class LookVariantTests: XCTestCase {
    func testOnlyTestBuildsShowTheNewLook() {
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic)
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: true, enabled: false))
    }

    func testDeletingEverythingResetsTheLook() {
        XCTAssertTrue(ProfileScreen.ownKeys.contains(LookVariant.storageKey))
    }

    func testSecondTryOffersEveryOtherAnswer() {
        XCTAssertEqual(LearnView.remaining(5, after: 0), [1, 2, 3, 4])
        XCTAssertEqual(LearnView.remaining(5, after: 4), [0, 1, 2, 3])
        XCTAssertEqual(LearnView.remaining(3, after: nil), [0, 1, 2])
        XCTAssertEqual(LearnView.remaining(0, after: 0), [])
    }
}
