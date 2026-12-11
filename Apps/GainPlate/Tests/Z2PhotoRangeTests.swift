import XCTest
@testable import GainPlate

/// GP-0022 (D197): Spanne und Herkunft im Foto-Ergebnis, nur hinter dem Schalter `surfaceStage2`.
final class Z2PhotoRangeTests: XCTestCase {
    private func freshDefaults() -> UserDefaults {
        let name = "Z2PhotoRangeTests-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: name)!
        d.removePersistentDomain(forName: name)
        return d
    }

    func testSwitchIsOffByDefaultAndFollowsKey() {
        let d = freshDefaults()
        XCTAssertFalse(Z2PhotoRange.isOn(defaults: d, shown: true))
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(Z2PhotoRange.isOn(defaults: d, shown: true))
        // GP-0197 (F4): ab Werk keine Spanne, auch in Stufe 2.
        XCTAssertFalse(Z2PhotoRange.shown)
        XCTAssertFalse(Z2PhotoRange.isOn(defaults: d))
    }

    func testNoLineWhenSwitchOff() {
        XCTAssertNil(Z2PhotoRange.line(low: 520, high: 640, enabled: false))
    }

    func testNoLineForUselessRanges() {
        XCTAssertNil(Z2PhotoRange.line(low: 0, high: 300, enabled: true))
        XCTAssertNil(Z2PhotoRange.line(low: 500, high: 500, enabled: true))
        XCTAssertNil(Z2PhotoRange.line(low: 600, high: 500, enabled: true))
        XCTAssertNil(Z2PhotoRange.line(low: .nan, high: 500, enabled: true))
        XCTAssertNil(Z2PhotoRange.line(low: 500, high: .infinity, enabled: true))
    }

    func testBoundsAreTakenUnchanged() {
        let b = Z2PhotoRange.bounds(low: 520, high: 640)
        XCTAssertEqual(b?.low, 520)
        XCTAssertEqual(b?.high, 640)
    }

    func testLineContainsBothBoundsAndOneLineOnly() throws {
        let line = try XCTUnwrap(Z2PhotoRange.line(low: 520, high: 640, enabled: true))
        XCTAssertTrue(line.contains("520"))
        XCTAssertTrue(line.contains("640"))
        XCTAssertFalse(line.contains("\n"))
        XCTAssertFalse(line.lowercased().contains("ca."), "kein zweites „ca.“ neben der großen Zahl")
        XCTAssertFalse(line.lowercased().contains("approx"), "kein zweites „approx.“ neben der großen Zahl")
        XCTAssertFalse(line.contains("~"))
        XCTAssertFalse(line.contains("z2.range"), "Text-Schlüssel muss übersetzt sein")
    }
}
