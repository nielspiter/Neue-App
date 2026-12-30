import XCTest
@testable import GainPlate

/// „Eine große Zahl“: Kein Wert steht auf „Heute“ zweimal.
@MainActor
final class EineZahlTests: XCTestCase {
    private let range = Z2TargetRange.Range(goal: .gain, need: 2_610, low: 2_740, high: 3_000, raisedByFloor: false)

    private func values(_ eaten: Double) -> Z2Intake.Values {
        Z2Intake.values(Z2Intake.values(goal: 2_840, eaten: eaten, hasEstimates: false), range: range)
    }

    func testListSumIsHiddenOnlyWhenTheBigNumberIsTheEatenValue() {
        XCTAssertTrue(Z2Intake.bigNumberIsEaten(values(2_790)))
        XCTAssertTrue(Z2Intake.bigNumberIsEaten(values(2_740)), "Untergrenze zählt dazu")
        XCTAssertTrue(Z2Intake.bigNumberIsEaten(values(3_000)), "Obergrenze zählt dazu")
        XCTAssertFalse(Z2Intake.bigNumberIsEaten(values(1_850)), "oben steht der Rest")
        XCTAssertFalse(Z2Intake.bigNumberIsEaten(values(3_400)), "oben steht, was darüber liegt")
        XCTAssertFalse(Z2Intake.bigNumberIsEaten(Z2Intake.values(goal: 2_840, eaten: 2_840, hasEstimates: false)), "ohne Bereich")
    }

    func testRangeLimitsAreNotRepeatedAtThePlate() {
        XCTAssertTrue(Z2Intake.namesLimits(Z2Intake.sentence(values(2_790))))
        XCTAssertTrue(Z2Intake.namesLimits(Z2Intake.sentence(values(1_850))))
        XCTAssertFalse(Z2Intake.namesLimits(Z2Intake.sentence(values(3_400))))
        XCTAssertFalse(Z2Intake.namesLimits(.reached("gp374.planned.reaches")))
        XCTAssertFalse(Z2Intake.namesLimits(nil))
    }
}
