import XCTest
@testable import GainPlate

final class Z2WaterSheetTests: XCTestCase {
    private func suite() throws -> UserDefaults {
        let name = "test.z2WaterSheet.\(UUID().uuidString)"
        return try XCTUnwrap(UserDefaults(suiteName: name))
    }

    func testOnlyStage2AndNewSurface() throws {
        let d = try suite()
        d.set(true, forKey: NewSurface.defaultsKey)
        XCTAssertFalse(Z2WaterSheet.isOn(defaults: d, fallback: false), "Stufe 1: nie")
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(Z2WaterSheet.isOn(defaults: d, fallback: false))
        d.set(false, forKey: NewSurface.defaultsKey)
        XCTAssertFalse(Z2WaterSheet.isOn(defaults: d, fallback: false), "alte Oberfläche: nie")
    }

    func testStartArgumentNeedsStage2() throws {
        let d = try suite()
        d.set("YES", forKey: Z2WaterSheet.screenshotKey)
        d.set(true, forKey: NewSurface.defaultsKey)
        XCTAssertFalse(Z2WaterSheet.opensAtStart(defaults: d, fallback: false))
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(Z2WaterSheet.opensAtStart(defaults: d, fallback: false))
    }

    func testMillilitersIsGlassSizeTimesCount() {
        XCTAssertEqual(Z2WaterSheet.milliliters(count: 3, glassMl: 250), 750)
        XCTAssertEqual(Z2WaterSheet.milliliters(count: 0, glassMl: 250), 0)
        XCTAssertEqual(Z2WaterSheet.milliliters(count: 2, glassMl: 5000), 1000, "Glasgröße wird auf 500 begrenzt")
        XCTAssertEqual(Z2WaterSheet.milliliters(count: 2, glassMl: 10), 200, "Glasgröße wird auf 100 angehoben")
    }

    func testGlassChoicesAreInsideRange() {
        for ml in Z2WaterSheet.glassChoices {
            XCTAssertTrue(EverydaySettings.glassRange.contains(ml))
        }
    }

    func testCountLimits() {
        XCTAssertEqual(Z2WaterSheet.clampedCount(0, currentGlasses: 0), 1)
        XCTAssertEqual(Z2WaterSheet.clampedCount(99, currentGlasses: 0), EverydaySettings.maxGlasses)
        XCTAssertEqual(Z2WaterSheet.clampedCount(5, currentGlasses: EverydaySettings.maxGlasses - 2), 2)
        XCTAssertEqual(Z2WaterSheet.clampedCount(1, currentGlasses: EverydaySettings.maxGlasses), 0)
        XCTAssertEqual(Z2WaterSheet.room(currentGlasses: EverydaySettings.maxGlasses + 5), 0)
    }

    func testTotal() {
        XCTAssertEqual(Z2WaterSheet.totalMl(currentGlasses: 2, adding: 3, glassMl: 250), 1250)
        XCTAssertEqual(Z2WaterSheet.totalMl(currentGlasses: 0, adding: 0, glassMl: 250), 0)
        XCTAssertEqual(Z2WaterSheet.totalMl(currentGlasses: 39, adding: 5, glassMl: 250), 40 * 250, "höchstens 40 Gläser")
    }

    func testAddUsesExistingStorage() throws {
        let d = try suite()
        let log = EverydayLog(defaults: d)
        let day = Date()
        XCTAssertEqual(Z2WaterSheet.add(count: 3, on: day, log: log), 3)
        XCTAssertEqual(log.glasses(on: day), 3)
        XCTAssertEqual(Z2WaterSheet.add(count: 2, on: day, log: log), 5)
        XCTAssertEqual(Z2WaterSheet.add(count: 1000, on: day, log: log), EverydaySettings.maxGlasses, "oben begrenzt")
        XCTAssertEqual(Z2WaterSheet.add(count: 1, on: day, log: log), EverydaySettings.maxGlasses, "voll: nichts mehr")
    }
}
