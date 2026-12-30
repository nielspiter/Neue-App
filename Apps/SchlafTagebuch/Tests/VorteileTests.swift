import XCTest
@testable import SchlafTagebuch

@MainActor
final class VorteileTests: XCTestCase {
    func testOfferAfterSetupComesOnceAndNeverWithPlus() throws {
        let name = "vorteile.tests"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defaults.removePersistentDomain(forName: name)
        XCTAssertFalse(SetupOffer.take(hasAccess: true, defaults: defaults))
        XCTAssertTrue(SetupOffer.take(hasAccess: false, defaults: defaults))
        XCTAssertFalse(SetupOffer.take(hasAccess: false, defaults: defaults))
        defaults.removePersistentDomain(forName: name)
    }

    func testNightsUntilComparisonCountOnlyRatedNights() {
        func night(_ feeling: Int, _ day: Double) -> NightFacts {
            let bed = Date(timeIntervalSince1970: day * 86_400)
            return NightFacts(bedtime: bed, wakeTime: bed.addingTimeInterval(8 * 3600), feeling: feeling)
        }
        XCTAssertEqual(SleepMath.nightsUntilComparison([]), 4)
        XCTAssertEqual(SleepMath.nightsUntilComparison([night(3, 1), night(0, 2)]), 3)
        XCTAssertEqual(SleepMath.nightsUntilComparison((1...6).map { night(4, Double($0)) }), 0)
    }
}
