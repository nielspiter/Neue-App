import XCTest
import SwiftData
import PhotoCore
@testable import Menuewahl

@MainActor
final class SichernTests: XCTestCase {
    func testFailedSaveIsReported() throws {
        let container = try ModelContainer(for: Visit.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        struct Voll: Error {}
        XCTAssertFalse(container.mainContext.keep(by: { throw Voll() }))
        XCTAssertTrue(container.mainContext.keep())
    }

    /// Daten werden mit dem übergebenen Kalender geschrieben, nicht mit dem des iPhones, und der ist immer gregorianisch.
    func testDatesUseTheGivenCalendar() throws {
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = TimeZone.current
        let date = try XCTUnwrap(gregorian.date(from: DateComponents(year: 2026, month: 12, day: 30, hour: 12)))
        let saudi = Calendar(identifier: .islamicUmmAlQura)
        let style = MenuInsights.dateStyle(calendar: gregorian).day().month(.wide).year()
        let islamic = MenuInsights.dateStyle(calendar: saudi).day().month(.wide).year()
        XCTAssertTrue(date.formatted(style).contains("2026"))
        XCTAssertFalse(date.formatted(islamic).contains("2026"))
        XCTAssertEqual(TextLanguage.calendar(device: saudi).identifier, .gregorian)
        XCTAssertEqual(MenuInsights.dateStyle().calendar.identifier, .gregorian)
    }
}
