import XCTest
import PhotoCore
@testable import Pendelplan

/// Neue Gestaltung (`LookVariant.bold`): der Schalter, die vier Rhythmen auf „Heute“ und die zwei Häuser unter „Ausgaben“.
@MainActor
final class LookVariantTests: XCTestCase {
    func testNewLookOnlyInTestBuilds() {
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic)
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
    }

    /// Die Straße jedes Rhythmus zeigt zwei Wochen und stimmt mit dem Namen überein.
    func testStreetsMatchTheRhythm() {
        for model in RhythmStart.models {
            let nights = RhythmStart.nights(model)
            XCTAssertEqual(nights.count, 14)
            XCTAssertTrue(PlanModel.templates.contains(model), "\(model) gibt es auch im Assistenten")
            XCTAssertEqual(nights.first, true, "\(model) beginnt bei dir")
            XCTAssertEqual(nights.filter { $0 }.count, model == .alternateWeekends ? 12 : 7, "\(model)")
        }
        XCTAssertEqual(RangeBand.runs(RhythmStart.nights(.weekly)).map(\.count), [7, 7])
        XCTAssertEqual(RangeBand.runs(RhythmStart.nights(.twoTwoFiveFive)).map(\.count), [2, 2, 5, 5])
    }

    func testHousesAreFlatterOnSmallPhones() {
        XCTAssertEqual(PaidByStart.height(fold: 0, isLarge: false), 210, "noch nicht gemessen")
        XCTAssertEqual(PaidByStart.height(fold: 700, isLarge: false), 210)
        XCTAssertEqual(PaidByStart.height(fold: 520, isLarge: false), 150)
        XCTAssertEqual(PaidByStart.height(fold: 700, isLarge: true), 150)
    }
}
