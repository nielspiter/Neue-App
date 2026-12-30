import SwiftData
import XCTest
@testable import Blattkunde

/// Nichts geht still verloren: entfernte Einträge kommen zurück, Entwürfe und Diagnosen fragen nach, Daten bleiben gregorianisch.
@MainActor
final class UndoAndDraftTests: XCTestCase {
    func testDatesStayGregorianOnIslamicDevice() {
        var components = DateComponents()
        components.year = 2026
        components.month = 12
        components.day = 30
        components.hour = 12
        let date = Calendar(identifier: .gregorian).date(from: components) ?? .now
        let style = Date.FormatStyle.plant(device: Calendar(identifier: .islamicUmmAlQura)).year()
        XCTAssertTrue(date.formatted(style).contains("2026"))
    }

    func testRemovedCareEventComesBack() throws {
        let container = try ModelContainer(for: Specimen.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let specimen = Specimen(ownName: "Farn", photo: nil, waterEveryDays: 7)
        container.mainContext.insert(specimen)
        let older = Date(timeIntervalSinceNow: -5 * 86_400)
        Watering.markWatered(specimen, at: older)
        Watering.markWatered(specimen, at: .now)
        let newest = try XCTUnwrap(specimen.careLog.first)
        let before = specimen.careLog
        Watering.remove(newest, from: specimen)
        XCTAssertEqual(specimen.careLog.count, 1)
        Watering.restore(newest, to: specimen)
        XCTAssertEqual(specimen.careLog, before)
        XCTAssertEqual(specimen.lastWatered, newest.date)
    }

    func testRetakeWithoutScansKeepsTheFind() {
        XCTAssertTrue(Keep.keepsOnRetake(isDemo: false, isSaved: false, hasFailed: false, canScan: false))
        XCTAssertFalse(Keep.keepsOnRetake(isDemo: false, isSaved: false, hasFailed: false, canScan: true))
        XCTAssertFalse(Keep.keepsOnRetake(isDemo: false, isSaved: true, hasFailed: false, canScan: false))
        XCTAssertFalse(Keep.keepsOnRetake(isDemo: true, isSaved: false, hasFailed: false, canScan: false))
    }

    func testUnsavedDiagnosisAsksBeforeDiscard() {
        XCTAssertTrue(Keep.asksBeforeDiscard(isDemo: false, isSaved: false))
        XCTAssertFalse(Keep.asksBeforeDiscard(isDemo: false, isSaved: true))
        XCTAssertFalse(Keep.asksBeforeDiscard(isDemo: true, isSaved: false))
    }

    func testStartedPlantCountsAsDraft() {
        XCTAssertFalse(AddPlantView.isDraft(name: "  ", hasPhoto: false, everyDays: 0))
        XCTAssertTrue(AddPlantView.isDraft(name: "Farn", hasPhoto: false, everyDays: 0))
        XCTAssertTrue(AddPlantView.isDraft(name: "", hasPhoto: true, everyDays: 0))
        XCTAssertTrue(AddPlantView.isDraft(name: "", hasPhoto: false, everyDays: 7))
    }
}
