import XCTest
@testable import Zutatenklar

/// Fehlersuche 30.12.2026: gregorianische Daten, begonnene Eingaben gehen nicht durch Wegwischen verloren.
@MainActor
final class GrundfehlerTests: XCTestCase {
    func testDatesStayGregorianOnAnIslamicCalendarDevice() {
        let day = Calendar(identifier: .gregorian).date(from: DateComponents(year: 2027, month: 1, day: 7, hour: 12))!
        let style = Date.appStyle(device: Calendar(identifier: .islamicUmmAlQura)).day().month(.wide).year()
        let text = day.formatted(style)
        XCTAssertTrue(text.contains("2027"), text)
    }

    func testSheetsNoticeWhatWouldBeLost() {
        XCTAssertFalse(OverrideSheet.hasChanges(source: nil, alcoholFree: false, current: nil))
        XCTAssertTrue(OverrideSheet.hasChanges(source: .plant, alcoholFree: false, current: nil))
        XCTAssertFalse(OverrideSheet.hasChanges(source: .plant, alcoholFree: false, current: Override(source: .plant, alcoholFree: false)))
        let reading = LabelReading.empty
        XCTAssertFalse(EditTextSheet.hasChanges(text: "", name: "A", brand: "", complete: false, reading: reading, oldName: "A", oldBrand: ""))
        XCTAssertTrue(EditTextSheet.hasChanges(text: "Zucker", name: "A", brand: "", complete: false, reading: reading, oldName: "A", oldBrand: ""))
    }
}
