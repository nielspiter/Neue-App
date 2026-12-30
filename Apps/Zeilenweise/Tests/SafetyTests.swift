import SwiftData
import XCTest
@testable import Zeilenweise

/// Spitzenplan 30.12.2026: keine Seite und keine Eingabe geht still verloren.
@MainActor
final class SafetyTests: XCTestCase {
    func testAnUnsavedPageIsOfferedBeforeTheCameraReplacesIt() {
        XCTAssertEqual(ScanStep.next(hasDraft: true, isBlocked: false, canScan: true), .offerDraft)
        XCTAssertEqual(ScanStep.next(hasDraft: true, isBlocked: true, canScan: false), .offerDraft)
        XCTAssertEqual(ScanStep.next(hasDraft: false, isBlocked: true, canScan: true), .showLimit)
        XCTAssertEqual(ScanStep.next(hasDraft: false, isBlocked: false, canScan: false), .paywall)
        XCTAssertEqual(ScanStep.next(hasDraft: false, isBlocked: false, canScan: true), .camera)
    }

    func testAFailedChangeIsReported() throws {
        struct Full: Error {}
        let container = try ModelContainer(for: SavedDocument.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        XCTAssertFalse(SavedDocument.keep(container.mainContext) { _ in throw Full() })
        XCTAssertTrue(SavedDocument.keep(container.mainContext))
        for key in ["edit.failed.title", "edit.failed.text", "line.discard.title", "line.keep"] { XCTAssertNotEqual(T(key), key) }
    }

    func testTypedCorrectionsAreNotClosedSilently() {
        XCTAssertFalse(LineEditView.isChanged(typed: ["a", "b", ""], before: ["a", "b", ""], moved: false))
        XCTAssertTrue(LineEditView.isChanged(typed: ["a", "c", ""], before: ["a", "b", ""], moved: false))
        XCTAssertTrue(LineEditView.isChanged(typed: ["a", "b", ""], before: ["a", "b", ""], moved: true))
    }

    /// Das nächste Datum der Monatsmenge bleibt gregorianisch.
    func testTheRenewalDayIsGregorian() throws {
        let calendar = Calendar(identifier: .gregorian)
        let date = try XCTUnwrap(calendar.date(from: DateComponents(year: 2027, month: 1, day: 1, hour: 12)))
        let text = date.dayAndMonth
        XCTAssertTrue(text.contains("1"), text)
        XCTAssertTrue(date.longDay.contains("2027"), date.longDay)
    }
}
