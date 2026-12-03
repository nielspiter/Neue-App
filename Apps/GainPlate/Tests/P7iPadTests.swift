import XCTest
import SwiftUI
@testable import GainPlate

/// Paket P7, Nr. 37: iPad und Querformat. Lesbare Spalte an einer Stelle (`GPReadable`), mehr Spalten im Raster nur
/// bei regulärer Breite, iPhone unverändert.
final class P7iPadTests: XCTestCase {

    // MARK: Lesbare Breite

    func testReadableWidthIsSetForLargeScreens() {
        XCTAssertEqual(GPReadable.maxWidth, 700)
        // Breiter als jedes iPhone im Hochformat (dort ändert sich nichts), schmaler als jedes iPad im Hochformat.
        XCTAssertGreaterThan(GPReadable.maxWidth, 440)
        XCTAssertLessThan(GPReadable.maxWidth, 744)
    }

    func testContentWidthNeverExceedsReadableWidth() {
        XCTAssertEqual(GPReadable.contentWidth(available: 393), 393, "iPhone: volle Breite wie bisher")
        XCTAssertEqual(GPReadable.contentWidth(available: 1024), GPReadable.maxWidth, "iPad: lesbare Spalte")
        XCTAssertEqual(GPReadable.contentWidth(available: 1366), GPReadable.maxWidth, "iPad quer: lesbare Spalte")
        XCTAssertEqual(GPReadable.contentWidth(available: -5), 0)
    }

    // MARK: Raster

    func testGridColumnsDoubleOnRegularWidth() {
        XCTAssertEqual(GPReadable.columns(phone: 2, sizeClass: .compact), 2)
        XCTAssertEqual(GPReadable.columns(phone: 2, sizeClass: nil), 2)
        XCTAssertEqual(GPReadable.columns(phone: 2, sizeClass: .regular), 4)
        XCTAssertEqual(GPReadable.columns(phone: 3, sizeClass: .regular), 6)
    }

    func testLargeTypeKeepsOneColumn() {
        XCTAssertEqual(GPReadable.columns(phone: 2, sizeClass: .regular, largeType: true), 1)
        XCTAssertEqual(GPReadable.columns(phone: 2, sizeClass: .compact, largeType: true), 1)
    }

    func testColumnsNeverZero() {
        XCTAssertEqual(GPReadable.columns(phone: 0, sizeClass: .compact), 1)
        XCTAssertEqual(GPReadable.columns(phone: 0, sizeClass: .regular), 2)
    }

    // MARK: Gerätearten

    /// iPad bleibt aus, bis die Kern-Seiten auf dem iPad passen (siehe project.yml); die App läuft immer auf dem iPhone.
    func testAppTargetsIPhone() throws {
        guard let families = Bundle.main.object(forInfoDictionaryKey: "UIDeviceFamily") as? [Int] else {
            throw XCTSkip("Info.plist der Gastgeber-App nicht lesbar")
        }
        XCTAssertTrue(families.contains(1), "iPhone")
    }
}
