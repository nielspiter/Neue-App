import XCTest
@testable import GainPlate

/// GP-0162: Widgets im StandBy wie der Sperrbildschirm. Reine Regel, keine Uhrzeit.
final class Z2Gp0162StandByTests: XCTestCase {
    func testStandByLikeIsDetectedByDimmingOrMissingBackground() {
        XCTAssertTrue(GainWidget.isStandByLike(luminanceReduced: true, showsContainerBackground: true))
        XCTAssertTrue(GainWidget.isStandByLike(luminanceReduced: false, showsContainerBackground: false))
        XCTAssertTrue(GainWidget.isStandByLike(luminanceReduced: true, showsContainerBackground: false))
        XCTAssertFalse(GainWidget.isStandByLike(luminanceReduced: false, showsContainerBackground: true))
    }

    func testStandByHidesNumbersUnlessLockNumbersChosen() {
        XCTAssertTrue(GainWidget.hidesNumbers(numberFree: false, lockNumbers: false, isLockScreen: false, standByLike: true))
        XCTAssertFalse(GainWidget.hidesNumbers(numberFree: false, lockNumbers: true, isLockScreen: false, standByLike: true))
        XCTAssertTrue(GainWidget.hidesNumbers(numberFree: true, lockNumbers: true, isLockScreen: false, standByLike: true))
    }

    func testHomeScreenUnchanged() {
        XCTAssertFalse(GainWidget.hidesNumbers(numberFree: false, lockNumbers: false, isLockScreen: false))
        XCTAssertFalse(GainWidget.hidesNumbers(numberFree: false, lockNumbers: false, isLockScreen: false, standByLike: false))
        XCTAssertTrue(GainWidget.hidesNumbers(numberFree: true, lockNumbers: false, isLockScreen: false, standByLike: false))
    }

    func testMealNameNeverShownInStandBy() {
        XCTAssertFalse(GainWidget.showsMealName(standByLike: true))
        XCTAssertTrue(GainWidget.showsMealName(standByLike: false))
    }
}
