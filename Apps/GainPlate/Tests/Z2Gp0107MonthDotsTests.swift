import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0107 (D277): Kalender Stufe 2 – ein Punkt je Tag mit Eintrag, ohne Serie, ohne Wertung, ohne Ziel-Bezug.
final class Z2Gp0107MonthDotsTests: XCTestCase {
    private var cal: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        c.firstWeekday = 2
        return c
    }()

    private func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 12) -> Date {
        cal.date(from: DateComponents(year: y, month: m, day: d, hour: h))!
    }

    func testOnlyDaysWithEntriesGetADot() {
        let dates = [date(2026, 12, 3), date(2026, 12, 3, 20), date(2026, 12, 10)]
        XCTAssertEqual(Z2MonthDots.daysWithEntries(dates: dates, month: date(2026, 12, 1), calendar: cal), [3, 10])
    }

    func testMonthBoundariesAreRespected() {
        let dates = [date(2026, 11, 30, 23), date(2026, 12, 1, 0), date(2026, 12, 31, 23), date(2027, 1, 1, 0)]
        XCTAssertEqual(Z2MonthDots.daysWithEntries(dates: dates, month: date(2026, 12, 15), calendar: cal), [1, 31])
        XCTAssertEqual(Z2MonthDots.daysWithEntries(dates: dates, month: date(2026, 11, 15), calendar: cal), [30])
        XCTAssertEqual(Z2MonthDots.daysWithEntries(dates: dates, month: date(2027, 1, 15), calendar: cal), [1])
    }

    func testNoDataNoDots() {
        XCTAssertTrue(Z2MonthDots.daysWithEntries(dates: [], month: date(2026, 12, 1), calendar: cal).isEmpty)
    }

    func testGridHasLeadingBlanksAndAllDays() {
        // 1.12.2026 ist ein Dienstag, Woche beginnt Montag: ein leeres Feld vorn, 31 Tage.
        let grid = Z2MonthDots.grid(month: date(2026, 12, 20), calendar: cal)
        XCTAssertEqual(grid.count, 1 + 31)
        XCTAssertNil(grid[0])
        XCTAssertEqual(grid.compactMap { $0 }.count, 31)
        XCTAssertEqual(cal.component(.day, from: grid[1]!), 1)
        // Februar 2028 hat 29 Tage (Schaltjahr).
        XCTAssertEqual(Z2MonthDots.grid(month: date(2028, 2, 10), calendar: cal).compactMap { $0 }.count, 29)
    }

    func testMarkStage2VersusLegacy() {
        XCTAssertEqual(Z2MonthDots.mark(stage2: true, hasEntry: true), .dot)
        XCTAssertEqual(Z2MonthDots.mark(stage2: true, hasEntry: false), .empty)
        XCTAssertEqual(Z2MonthDots.mark(stage2: false, hasEntry: true), .legacy)
        XCTAssertEqual(Z2MonthDots.mark(stage2: false, hasEntry: false), .legacy)
    }

    func testProtectedCaseLooksTheSameAndNamesNoGoal() {
        // Die Ansicht liest weder Ziel noch Schutzstand: Punkt und Vorlesetext hängen nur am Eintrag.
        let gate = GateState(protection: true)
        XCTAssertFalse(ProtectionGate.display(.todayDayCard, gate).showsNumbers)
        XCTAssertEqual(Z2MonthDots.mark(stage2: true, hasEntry: true), .dot)
        for key in ["z2.month.day.has", "z2.month.day.none", "z2.month.legend"] {
            let text = T(key).lowercased()
            for word in ["ziel", "kcal", "goal", "streak", "serie", "gut", "schlecht"] {
                XCTAssertFalse(text.contains(word), "\(key) enthält \(word)")
            }
        }
    }

    func testVoiceOverLabel() {
        let en = Locale(identifier: "en_US")
        let de = Locale(identifier: "de_DE")
        let withEntry = Z2MonthDots.label(date: date(2026, 12, 3), hasEntry: true, locale: de, calendar: cal)
        XCTAssertTrue(withEntry.contains("Dezember") || withEntry.contains("December"))
        XCTAssertTrue(withEntry.hasPrefix("3"))
        XCTAssertNotEqual(withEntry, Z2MonthDots.label(date: date(2026, 12, 3), hasEntry: false, locale: de, calendar: cal))
        XCTAssertTrue(Z2MonthDots.label(date: date(2026, 12, 3), hasEntry: true, locale: en, calendar: cal).contains("December"))
    }

    func testStage2OnlyViaSharedQuestion() {
        let suite = "gp0107.\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        defer { d.removePersistentDomain(forName: suite) }
        XCTAssertEqual(Z2MonthDots.isStage2(defaults: d), NewSurface.isOn(defaults: d) && SurfaceStyle.isStage2(defaults: d))
    }
}
