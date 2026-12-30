import XCTest
@testable import Pendelplan

/// Angebot nach dem Plan, Nachrichten ohne App, Kalendertitel, Erinnerung antippen und einzelner Termin einer Reihe.
final class OwnAdvantagesTests: XCTestCase {
    @MainActor
    func testOfferOnlyOnceAfterOwnPlan() {
        XCTAssertTrue(AppRoot.offersPlus(hasPlan: true, hasAccess: false, alreadyOffered: false))
        XCTAssertFalse(AppRoot.offersPlus(hasPlan: false, hasAccess: false, alreadyOffered: false))
        XCTAssertFalse(AppRoot.offersPlus(hasPlan: true, hasAccess: true, alreadyOffered: false))
        XCTAssertFalse(AppRoot.offersPlus(hasPlan: true, hasAccess: false, alreadyOffered: true))
    }

    func testBalanceMessageNamesBothAndTheAmount() {
        var data = AppData()
        data.expenses = [Expense(title: "Brille", amountCents: 10000, day: CivilDay(2027, 3, 6), category: .health, myShare: 60, paidBy: .me)]
        let text = ShareText.balance(data, today: CivilDay(2027, 3, 9), names: ParentNames(me: "Alex", other: "Jana"))
        XCTAssertEqual(text.components(separatedBy: "\n").count, 3)
        XCTAssertTrue(text.contains("Brille"))
        XCTAssertTrue(text.contains("Alex"))
        XCTAssertTrue(text.contains("Jana"))
        XCTAssertTrue(text.contains(Money2.format(4000)))
    }

    func testCalendarTitleNamesChildAndParent() {
        let mia = Child(name: "Mia")
        let leo = Child(name: "Leo")
        XCTAssertEqual(CalendarExport.title("Elternabend", children: [mia, leo], ids: [mia.id], parents: ["Jana"]),
                       "Elternabend · Mia · Jana")
        XCTAssertEqual(CalendarExport.title("Turnen Mia", children: [mia], ids: nil, parents: []), "Turnen Mia")
    }

    func testReminderOpensTheDayAfterIt() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone.current
        let trigger = DateComponents(year: 2027, month: 3, day: 9, hour: 18)
        XCTAssertEqual(ReminderRouter.target(id: "pendelplan.handover.0", trigger: trigger, calendar: calendar), CivilDay(2027, 3, 10))
        XCTAssertEqual(ReminderRouter.target(id: "pendelplan.event.3", trigger: trigger, calendar: calendar), CivilDay(2027, 3, 10))
        XCTAssertNil(ReminderRouter.target(id: "core.trial", trigger: trigger, calendar: calendar))
    }

    func testChangingOneDayKeepsTheSeries() {
        var series = FamilyEvent(title: "Turnen", day: CivilDay(2027, 3, 2))
        series.repeatWeeks = 1
        var data = AppData()
        data.events = [series]
        var changed = series.moved(to: CivilDay(2027, 3, 9))
        changed.title = "Schwimmen"
        data.saveSingleEvent(changed, opened: CivilDay(2027, 3, 9))
        let span = DayRange(CivilDay(2027, 3, 2), CivilDay(2027, 3, 16))
        let list = data.events.flatMap { $0.occurrences(in: span) }.sorted { $0.day < $1.day }
        XCTAssertEqual(list.map(\.title), ["Turnen", "Schwimmen", "Turnen"])
        XCTAssertEqual(list.map(\.day), [CivilDay(2027, 3, 2), CivilDay(2027, 3, 9), CivilDay(2027, 3, 16)])
    }
}
