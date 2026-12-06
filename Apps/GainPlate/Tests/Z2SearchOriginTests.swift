import XCTest
@testable import GainPlate

/// GP-0023: Zuordnung des Herkunfts-Etiketts je Suchtreffer.
final class Z2SearchOriginTests: XCTestCase {
    func testBasicFoodIdGivesBasicFood() {
        XCTAssertEqual(Z2SearchOrigin.forProduct(id: BasicFoods.idPrefix + "apple"), .basicFood)
    }

    func testBarcodeIdGivesPackage() {
        XCTAssertEqual(Z2SearchOrigin.forProduct(id: "4008400401621"), .package)
    }

    func testEstimateWinsOverProductKind() {
        XCTAssertEqual(Z2SearchOrigin.forProduct(id: "4008400401621", isEstimate: true), .estimated)
        XCTAssertEqual(Z2SearchOrigin.forOwn(isEstimate: true), .estimated)
    }

    func testOwnFoodGivesOwnValues() {
        XCTAssertEqual(Z2SearchOrigin.forOwn(), .ownValues)
    }

    func testEveryOriginHasItsOwnTextKey() {
        let keys = Z2SearchOrigin.allCases.map(\.textKey)
        XCTAssertEqual(Set(keys).count, keys.count)
        for key in keys { XCTAssertNotEqual(T(key), key, "Text fehlt: \(key)") }
    }

    func testLabelIsHiddenByDefaultAndShownWithStage2() {
        let off = UserDefaults(suiteName: "Z2SearchOriginTests-off")!
        off.removePersistentDomain(forName: "Z2SearchOriginTests-off")
        XCTAssertFalse(Z2SearchOrigin.isShown(defaults: off))
        let on = UserDefaults(suiteName: "Z2SearchOriginTests-on")!
        on.removePersistentDomain(forName: "Z2SearchOriginTests-on")
        on.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(Z2SearchOrigin.isShown(defaults: on))
    }
}
