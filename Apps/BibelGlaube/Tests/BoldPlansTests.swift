import XCTest
import PhotoCore
@testable import BibelGlaube

/// „Pläne“ in der neuen Gestaltung: die Zahlen, die Tagesleiste und die Farben unter dem Buch.
final class BoldPlansTests: XCTestCase {
    private let calendar = TextLanguage.calendar

    private func day(_ month: Int, _ day: Int, _ year: Int = 2026) throws -> Date {
        try XCTUnwrap(calendar.inGregorian.date(from: DateComponents(year: year, month: month, day: day)))
    }

    /// Psalmen in 30 Tagen, begonnen am 23. Dezember, heute ist der 27.
    private func facts(_ done: Set<Int>, length: Int = 30, start: Date? = nil) throws -> PlanFacts {
        let progress = PlanProgress(length: length, startDate: try start ?? day(12, 23), completed: done)
        return PlanFacts(progress, now: try day(12, 27), calendar: calendar)
    }

    func testFactsWhileTodayIsDue() throws {
        let made = try facts([0, 1, 2, 3])
        XCTAssertEqual(made.day, 4)
        XCTAssertEqual(made.done, 4)
        XCTAssertEqual(made.ahead, 25)
        XCTAssertEqual(made.done + 1 + made.ahead, 30)
        XCTAssertEqual(made.nowTitle, T("tab.today"))
        XCTAssertEqual(made.end, try day(1, 21, 2027))
    }

    /// Heute ist gelesen: Das blaue Blatt gehört zu morgen.
    func testFactsWhenTodayIsRead() throws {
        let made = try facts([0, 1, 2, 3, 4])
        XCTAssertEqual(made.done, 5)
        XCTAssertEqual(made.ahead, 24)
        XCTAssertEqual(made.nowTitle, T("common.tomorrow"))
        // Einen Tag vorausgelesen: kein falsches „Morgen“.
        XCTAssertEqual(try facts([0, 1, 2, 3, 4, 5]).nowTitle, T("plan.day", 7))
    }

    func testFactsAtBothEnds() throws {
        let first = try facts([], start: day(12, 27))
        XCTAssertEqual(first.done, 0)
        XCTAssertEqual(first.ahead, 29)
        XCTAssertEqual(first.nowTitle, T("tab.today"))
        let upcoming = try facts([], start: day(1, 1, 2027))
        XCTAssertEqual(upcoming.ahead, 29)
        XCTAssertEqual(upcoming.nowTitle, T("plan.day", 1))
        let last = try facts(Set(0..<4), length: 5)
        XCTAssertEqual(last.ahead, 0)
        XCTAssertEqual(last.end, try day(12, 27))
        let finished = PlanFacts(finished: 16)
        XCTAssertEqual(finished.done, 16)
        XCTAssertEqual(finished.ahead, 0)
        XCTAssertNil(finished.nowTitle)
    }

    /// Die Leiste zeigt immer den Tag, der dran ist, und davor bis zu vier frühere.
    func testStripKeepsReadDaysInView() {
        XCTAssertEqual(PlanStripDays.shown(length: 30, day: 0), 0..<7)
        XCTAssertEqual(PlanStripDays.shown(length: 30, day: 4), 0..<7)
        XCTAssertEqual(PlanStripDays.shown(length: 30, day: 7), 3..<10)
        XCTAssertEqual(PlanStripDays.shown(length: 30, day: 29), 23..<30)
        XCTAssertEqual(PlanStripDays.shown(length: 5, day: 3), 0..<5)
        XCTAssertTrue(PlanStripDays.shown(length: 0, day: 0).isEmpty)
        for length in [5, 7, 10, 30, 365] {
            for day in 0..<length {
                let shown = PlanStripDays.shown(length: length, day: day)
                XCTAssertTrue(shown.contains(day), "\(length), \(day)")
                XCTAssertEqual(shown.count, min(7, length))
                XCTAssertTrue(day == 0 || shown.contains(day - 1), "\(length), \(day)")
            }
        }
    }

    /// Ein langer Plan sieht nie aus wie sieben Tage: Der letzte Tag steht hinter Auslassungspunkten, der Tag von heute ist immer dabei.
    func testStripShowsThatThePlanGoesOn() {
        XCTAssertEqual(PlanStripDays.window(length: 30, day: 4), .init(days: 0..<6, hasEarlier: false, last: 29))
        XCTAssertEqual(PlanStripDays.window(length: 30, day: 11), .init(days: 7..<13, hasEarlier: true, last: 29))
        XCTAssertEqual(PlanStripDays.window(length: 30, day: 29), .init(days: 23..<30, hasEarlier: true, last: nil))
        XCTAssertEqual(PlanStripDays.window(length: 7, day: 2), .init(days: 0..<7, hasEarlier: false, last: nil))
        for length in [5, 7, 8, 10, 30, 365] {
            for day in 0..<length {
                let window = PlanStripDays.window(length: length, day: day)
                XCTAssertTrue(window.days.contains(day), "\(length), \(day)")
                XCTAssertTrue(day == 0 || window.days.contains(day - 1), "\(length), \(day)")
                XCTAssertEqual((window.last ?? window.days.upperBound - 1), length - 1)
                XCTAssertLessThanOrEqual(window.days.count + (window.last == nil ? 0 : 1), PlanStripDays.most)
            }
        }
    }

    /// Das Ende des Plans ist neben „Alle Tage“ kürzer als ausgeschrieben und bricht nicht um.
    @MainActor
    func testTheEndOfThePlanIsShort() throws {
        let end = try day(1, 21), now = try day(6, 1)
        XCTAssertFalse(PrayersPage.shortDay(end, now: now, calendar: calendar).contains(" "))
        XCTAssertLessThanOrEqual(PrayersPage.shortDay(end, now: now, calendar: calendar).count, PrayersPage.day(end, now: now, calendar: calendar).count)
    }

    /// Erklärt werden nur Farben, die gerade vorkommen.
    func testKeyNamesOnlyShownColors() throws {
        let middle = PlanKeyItem.items(try facts([0, 1, 2, 3]))
        XCTAssertEqual(middle.map(\.tone), [.read, .now, .open])
        XCTAssertEqual(middle[1].text, T("tab.today"))
        XCTAssertEqual(middle[0].text.lowercased(), T("week.read").lowercased())
        XCTAssertEqual(middle[2].text.lowercased(), T("plan.open").lowercased())
        XCTAssertEqual(PlanKeyItem.items(try facts([], start: day(12, 27))).map(\.tone), [.now, .open])
        XCTAssertEqual(PlanKeyItem.items(try facts(Set(0..<4), length: 5)).map(\.tone), [.read, .now])
        XCTAssertEqual(PlanKeyItem.items(PlanFacts(finished: 16)).map(\.tone), [.read])
    }

    /// Der abgezogene Rand der Bilder ist wirklich leer: Kein Blatt ragt in den Kopf.
    func testBlankEdgeHoldsNoLeaf() throws {
        let top = PlanBookRoom.blank(isShort: false).top * CGFloat(PlanBook.pixelWidth)
        for count in PlanBook.sets {
            let map = try XCTUnwrap(PlanBook.map(count))
            let first = try XCTUnwrap(map.firstIndex { $0 > 0 })
            XCTAssertGreaterThanOrEqual(CGFloat(first / PlanBook.pixelWidth), top, "\(count)")
        }
        for page: CGFloat in [320, 375, 393, 440] {
            for isShort in [true, false] {
                XCTAssertLessThanOrEqual(PlanBookRoom.width(page: page, isLow: false, isShort: isShort), page)
            }
        }
    }
}
