import SwiftUI
import XCTest
import PhotoCore
@testable import Laechelcheck

/// Neue Gestaltung des Ergebnisses: was nach einem Foto kommt, das nicht zählt, und die Größe der Fotos.
@MainActor
final class FirstResultTests: XCTestCase {
    private func conditions(_ lighting: String = "daylight", paper: Bool = true, teeth: String = "full") throws -> PhotoConditions {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoSmile", withExtension: "json"))
        var photo = try JSONDecoder().decode(SmileAnalysis.self, from: Data(contentsOf: url)).photo
        photo.lighting = lighting
        photo.whiteReference = paper ? "paper_visible" : "none"
        return PhotoConditions(photo: photo, teethVisible: teeth)
    }

    func testMissingThingComesFirst() throws {
        XCTAssertEqual(RetakePlan.steps(try conditions("too_warm"), light: LightCheck.Result(warmth: 0.3, cast: .warm)), [1, 2, 3])
        XCTAssertEqual(RetakePlan.steps(try conditions(teeth: "partial"), light: nil), [3, 1, 2])
        XCTAssertEqual(RetakePlan.steps(try conditions(paper: false), light: nil), [2, 1, 3])
    }

    func testTooBrightNeverSendsToTheWindow() throws {
        XCTAssertFalse(RetakePlan.steps(try conditions("too_bright"), light: nil).contains(1))
        XCTAssertFalse(RetakePlan.steps(try conditions(), light: LightCheck.Result(warmth: 0, cast: .clipped)).contains(1))
    }

    func testReminderLeadsOnlyWithoutDaylight() {
        for hour in [0, 8, 16, 19, 23] { XCTAssertTrue(RetakePlan.remindsFirst(hour: hour), "\(hour)") }
        for hour in [9, 12, 15] { XCTAssertFalse(RetakePlan.remindsFirst(hour: hour), "\(hour)") }
    }

    func testPhotosAreLowerOnTheSmallestPhone() {
        XCTAssertEqual(ResultPhotos.heights(screen: 507, hasBefore: true).new, 112)
        XCTAssertEqual(ResultPhotos.heights(screen: 680, hasBefore: true).new, 200)
        XCTAssertEqual(ResultPhotos.heights(screen: 571, hasBefore: false).new, 140)
        XCTAssertEqual(ResultPhotos.heights(screen: 0, hasBefore: false).new, 220, "noch nicht gemessen")
    }

    /// Eine Spanne ohne Ende der Leiste sagt niemandem etwas.
    func testShadeNamesTheEndOfTheScale() throws {
        for code in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: code))
            let texts = try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
            XCTAssertTrue(try XCTUnwrap(texts["story.shade"]).hasSuffix("16"), code)
        }
    }
}
