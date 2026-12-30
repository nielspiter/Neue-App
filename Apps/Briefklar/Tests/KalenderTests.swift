import XCTest
import PhotoCore
@testable import Briefklar

/// Führt das iPhone einen islamischen Kalender (z. B. Region Saudi-Arabien), müssen Fristen und Daten trotzdem gregorianisch bleiben.
@MainActor
final class KalenderTests: XCTestCase {
    private var islamic: Calendar {
        var calendar = Calendar(identifier: .islamicUmmAlQura)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return calendar
    }

    private var gregorian: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return calendar
    }

    func testDayFromTheLetterStaysGregorian() throws {
        let date = try XCTUnwrap(Letters.parseDay("2026-12-28", device: islamic))
        let parts = gregorian.dateComponents([.year, .month, .day], from: date)
        XCTAssertEqual(parts.year, 2026)
        XCTAssertEqual(parts.month, 12)
        XCTAssertEqual(parts.day, 28)
    }

    func testShownDatesStayGregorian() throws {
        let date = try XCTUnwrap(Letters.parseDay("2026-12-28", device: gregorian))
        XCTAssertEqual(AppLang.printedDay(date, device: islamic), "28.12.2026")
        let shown = date.formatted(AppLang.dateStyle(Locale(identifier: "de_SA"), device: islamic).day().month(.wide).year())
        XCTAssertTrue(shown.contains("2026"), shown)
    }
}
