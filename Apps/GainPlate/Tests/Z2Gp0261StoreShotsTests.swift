import XCTest
@testable import GainPlate

/// GP-0261: Startschalter für Store-Bild 5 (Kalender auf Monat) und 7 (Körperwerte im Fortschritt).
final class Z2Gp0261StoreShotsTests: XCTestCase {
    func testCalendarZoomFromStartArgument() {
        XCTAssertEqual(Z2StoreShots.calendarZoom("month"), .month)
        XCTAssertEqual(Z2StoreShots.calendarZoom("week"), .week)
        XCTAssertEqual(Z2StoreShots.calendarZoom("year"), .year)
        XCTAssertNil(Z2StoreShots.calendarZoom(nil))
        XCTAssertNil(Z2StoreShots.calendarZoom("monat"))
    }

    func testCalendarZoomReadsOnlyItsOwnKey() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "gp0261"))
        defaults.removePersistentDomain(forName: "gp0261")
        XCTAssertNil(Z2StoreShots.calendarZoom(defaults: defaults))
        defaults.set("year", forKey: Z2StoreShots.calendarZoomKey)
        XCTAssertEqual(Z2StoreShots.calendarZoom(defaults: defaults), .year)
        defaults.removePersistentDomain(forName: "gp0261")
    }

    func testProgressScrollTargets() {
        XCTAssertEqual(Z2StoreShots.progressScrollID("energy"), "energy")
        XCTAssertEqual(Z2StoreShots.progressScrollID("body"), "body")
        XCTAssertNil(Z2StoreShots.progressScrollID("dishes"))
        XCTAssertNil(Z2StoreShots.progressScrollID(nil))
    }

    func testViewsAndScreenshotListAreWired() throws {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        func read(_ path: String) throws -> String {
            try String(contentsOf: app.appendingPathComponent(path), encoding: .utf8)
        }
        let today = try read("Sources/Views/NewTodayView.swift")
        // GP-0292: Kalender klappt an Ort und Stelle auf; für Bilder gleich in der gewünschten Ansicht.
        XCTAssertTrue(today.contains("if calendarOn, let shot = Z2StoreShots.calendarZoom() {"))
        XCTAssertTrue(today.contains("calendarZoom = shot"))
        let progress = try read("Sources/Views/NewProgressView.swift")
        XCTAssertTrue(progress.contains("Z2BodyValuesCard(gate: gate).id(Z2StoreShots.bodyScrollID)"))
        XCTAssertTrue(progress.contains("Z2StoreShots.progressScrollID(ScreenshotSupport.scrollTarget)"))
        let shots = try read("screenshots.txt")
        XCTAssertTrue(shots.contains("privat-gp0261-kalender-monat-s2-hell ") && shots.contains("-shotCalendarZoom month"))
        XCTAssertTrue(shots.contains("privat-gp0261-koerperwerte-s2-hell ") && shots.contains("-scrollTo body"))
    }
}
