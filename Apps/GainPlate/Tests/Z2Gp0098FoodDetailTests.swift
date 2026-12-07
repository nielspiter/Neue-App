import XCTest
@testable import GainPlate

/// GP-0098 (D268): Lebensmittel-Detail aus der Suche in Stufe 2, zweite Karte mit Ballaststoffen, Zucker und Natrium.
final class Z2Gp0098FoodDetailTests: XCTestCase {
    func testStage2OnlyThroughSurfaceStyle() {
        let on = UserDefaults(suiteName: "gp0098.on")!, off = UserDefaults(suiteName: "gp0098.off")!
        on.removePersistentDomain(forName: "gp0098.on"); off.removePersistentDomain(forName: "gp0098.off")
        on.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        off.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertEqual(Z2FoodDetail.isOn(defaults: on), NewSurface.isOn(defaults: on))
        XCTAssertFalse(Z2FoodDetail.isOn(defaults: off))
    }

    func testThreeRingsWithReference() throws {
        let r = Z2FoodDetail.rings(from: ["fiber": 15, "sugars": 4, "sodium": 600], grams: 100, showsTargets: true)
        XCTAssertEqual(r.map(\.key), ["fiber", "sugars", "sodium"])
        XCTAssertEqual(try XCTUnwrap(r[0].fill), 0.5, accuracy: 0.0001)
        XCTAssertEqual(r[1].valueText, "4 g")
        XCTAssertNil(r[1].fill)
        XCTAssertEqual(try XCTUnwrap(r[2].fill), 0.25, accuracy: 0.0001)
    }

    func testProtectionCaseHasNoReferences() {
        let r = Z2FoodDetail.rings(from: ["fiber": 15, "sugars": 4, "sodium": 600], grams: 100, showsTargets: false)
        for ring in r {
            XCTAssertNil(ring.reference)
            XCTAssertNil(ring.fill)
            XCTAssertNil(ring.percent)
            XCTAssertEqual(ring.referenceText, "")
        }
        XCTAssertEqual(r[0].valueText, "15 g")
        XCTAssertEqual(Z2FoodDetail.noteKeys(showsTargets: false), ["ns.micro.note"])
        XCTAssertEqual(Z2FoodDetail.noteKeys(showsTargets: true).count, 2)
    }

    func testMissingValuesAreNotInventedAsZero() {
        let r = Z2FoodDetail.rings(from: ["fiber": 2], grams: 100, showsTargets: true)
        XCTAssertEqual(r[0].valueText, "2 g")
        for ring in r.dropFirst() {
            XCTAssertNil(ring.amount)
            XCTAssertNil(ring.fill)
            XCTAssertEqual(ring.valueText, "–")
        }
        let none = Z2FoodDetail.rings(from: [:], grams: 100, showsTargets: true)
        XCTAssertTrue(none.allSatisfy { $0.amount == nil && $0.valueText == "–" })
    }

    func testNoValidAmountMeansUnknown() {
        for g in [nil, 0, -5, Double.nan] as [Double?] {
            let r = Z2FoodDetail.rings(from: ["fiber": 15], grams: g, showsTargets: true)
            XCTAssertTrue(r.allSatisfy { $0.amount == nil && $0.valueText == "–" })
        }
    }

    func testTwoPages() {
        XCTAssertEqual(Z2FoodDetail.pageCount, 2)
    }
}
