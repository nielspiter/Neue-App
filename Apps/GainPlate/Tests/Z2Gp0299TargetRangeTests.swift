import XCTest
@testable import GainPlate

/// GP-0299 (Rückmeldung Niels 9.12., Teil 1): Sollbereich für die Tageskalorien aus Ziel und Tagesbedarf. Nur Logik.
final class Z2Gp0299TargetRangeTests: XCTestCase {

    private func defaults() -> UserDefaults {
        let suite = "gp299-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        return d
    }

    func testSuggestionsLiveInOnePlace() {
        XCTAssertEqual(Z2TargetRange.suggestions[.hold], .init(lower: -300, upper: 300))
        XCTAssertEqual(Z2TargetRange.suggestions[.lose], .init(lower: -800, upper: -300))
        XCTAssertEqual(Z2TargetRange.suggestions[.gain], .init(lower: 300, upper: 800))
    }

    func testResearchSetIsDefault() {
        let suite = "gp299-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        XCTAssertEqual(Z2TargetRange.preset(defaults: d), .research, "Niels 9.12.: vorgeschlagene Standardwerte")
        let gain = Z2TargetRange.range(goal: .gain, needKcal: 2_500, floorKcal: 1_500, protection: false, preset: .research)
        XCTAssertEqual(gain?.low, 2_630, "+5 % von 2.500, auf 10 gerundet")
        XCTAssertEqual(gain?.high, 2_880, "+15 %")
        let hold = Z2TargetRange.range(goal: .hold, needKcal: 2_500, floorKcal: 1_500, protection: false, preset: .research)
        XCTAssertEqual(hold?.low, 2_300)
        XCTAssertEqual(hold?.high, 2_700)
        let lose = Z2TargetRange.range(goal: .lose, needKcal: 2_500, floorKcal: 1_500, protection: false, loseOffered: true,
                                       preset: .research)
        XCTAssertEqual(lose?.low, 1_800)
        XCTAssertEqual(lose?.high, 2_100)
    }

    func testRangeFromNeedAndGoal() {
        let gain = Z2TargetRange.range(goal: .gain, needKcal: 2_500, floorKcal: 1_500, protection: false, preset: .owner)
        XCTAssertEqual(gain?.low, 2_800)
        XCTAssertEqual(gain?.high, 3_300)
        let hold = Z2TargetRange.range(goal: .hold, needKcal: 2_500, floorKcal: 1_500, protection: false, preset: .owner)
        // GP-0342: Halten höchstens 200 kcal unter dem Bedarf, auch mit Niels' früheren Beispielzahlen (±300).
        XCTAssertEqual(hold?.low, 2_300)
        XCTAssertEqual(hold?.high, 2_800)
        XCTAssertNil(Z2TargetRange.range(goal: .hold, needKcal: 0, floorKcal: 1_500, protection: false, preset: .owner))
    }

    func testLoseOnlyWhenReleasedAndNeverInProtection() {
        let released = Z2TargetRange.range(goal: .lose, needKcal: 2_400, floorKcal: 1_500, protection: false, loseOffered: true, preset: .owner)
        XCTAssertEqual(released?.goal, .lose)
        XCTAssertEqual(released?.low, 1_600)
        XCTAssertEqual(released?.high, 2_100)
        let notReleased = Z2TargetRange.range(goal: .lose, needKcal: 2_400, floorKcal: 1_500, protection: false, loseOffered: false, preset: .owner)
        XCTAssertEqual(notReleased?.goal, .hold)
        let protected = Z2TargetRange.range(goal: .lose, needKcal: 2_400, floorKcal: 1_500, protection: true, loseOffered: true, preset: .owner)
        XCTAssertEqual(protected?.goal, .hold)
        XCTAssertEqual(protected?.low, 2_400, "im Schutzfall nichts unter dem Bedarf")
    }

    func testFloorRaisesLowerBound() {
        let range = Z2TargetRange.range(goal: .lose, needKcal: 1_900, floorKcal: 1_500, protection: false, loseOffered: true, preset: .owner)
        XCTAssertEqual(range?.low, 1_500)
        XCTAssertEqual(range?.high, 1_600)
        XCTAssertEqual(range?.raisedByFloor, true)
        // Liegt die Untergrenze über der oberen Grenze, wird der Bereich zu einem Punkt auf der Untergrenze.
        let tight = Z2TargetRange.range(goal: .lose, needKcal: 1_700, floorKcal: 1_500, protection: false, loseOffered: true, preset: .owner)
        XCTAssertEqual(tight?.low, 1_500)
        XCTAssertEqual(tight?.high, 1_500)
    }

    func testCustomOffsetsAreClampedToThousand() {
        let c = Z2TargetRange.clamped(.init(lower: -1_500, upper: 1_200))
        XCTAssertEqual(c, .init(lower: -1_000, upper: 1_000))
        XCTAssertEqual(Z2TargetRange.clamped(.init(lower: 500, upper: 100)), .init(lower: 100, upper: 500))
        let range = Z2TargetRange.range(goal: .gain, needKcal: 2_500, custom: .init(lower: 200, upper: 2_000),
                                        floorKcal: 1_500, protection: false)
        XCTAssertEqual(range?.high, 3_500)
    }

    func testPositionAndDifference() throws {
        let range = try XCTUnwrap(Z2TargetRange.range(goal: .gain, needKcal: 2_500, floorKcal: 1_500, protection: false, preset: .owner))
        XCTAssertEqual(Z2TargetRange.position(eaten: 2_700, in: range), .below)
        XCTAssertEqual(Z2TargetRange.position(eaten: 2_800, in: range), .inside)
        XCTAssertEqual(Z2TargetRange.position(eaten: 3_300, in: range), .inside)
        XCTAssertEqual(Z2TargetRange.position(eaten: 3_400, in: range), .above)
        XCTAssertEqual(Z2TargetRange.difference(eaten: 2_200, in: range), -300)
        XCTAssertEqual(Z2TargetRange.difference(eaten: 3_000, in: range), 500)
    }

    func testCustomOffsetsStoredPerGoal() {
        let d = defaults()
        XCTAssertNil(Z2TargetRange.customOffsets(for: .gain, defaults: d))
        Z2TargetRange.saveCustom(.init(lower: 250, upper: 1_400), for: .gain, defaults: d)
        XCTAssertEqual(Z2TargetRange.customOffsets(for: .gain, defaults: d), .init(lower: 250, upper: 1_000))
        XCTAssertNil(Z2TargetRange.customOffsets(for: .hold, defaults: d))
        Z2TargetRange.saveCustom(nil, for: .gain, defaults: d)
        XCTAssertNil(Z2TargetRange.customOffsets(for: .gain, defaults: d))
    }
}
