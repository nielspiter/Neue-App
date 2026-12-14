import XCTest
@testable import Pendelplan

/// Neue Logik aus den Platz-1-Entwürfen: Mitgabe, Änderungsspur, Größen, Rechenweg, Foto-Prüfung, Testwoche.
final class DesignLogicTests: XCTestCase {
    func testPackItemIsCheckedOnlyForOneHandover() {
        var item = PackItem(title: "Rucksack")
        let wednesday = CivilDay(2026, 12, 16)
        XCTAssertFalse(item.isChecked(for: wednesday))
        item.checkedFor = wednesday
        XCTAssertTrue(item.isChecked(for: wednesday))
        XCTAssertFalse(item.isChecked(for: CivilDay(2026, 12, 23)), "bei der nächsten Übergabe wieder offen")
    }

    func testChildChangeTrailAndMeasuredDay() {
        var old = Child(name: "Mia")
        old.clothingSize = "104"
        old.shoeSize = "27"
        old.allergies = "Erdnuss"
        var new = old
        new.clothingSize = "110"
        new.shoeSize = "28"
        new.medications = "Adrenalin-Pen"
        let today = CivilDay(2026, 12, 2)
        let saved = old.recordingChanges(to: new, at: Date(timeIntervalSince1970: 0), today: today)
        let fields = Set(saved.history.map(\.field))
        XCTAssertEqual(fields, ["clothing", "shoes", "medications"])
        XCTAssertEqual(saved.history.first { $0.field == "clothing" }?.old, "104")
        XCTAssertEqual(saved.history.first { $0.field == "clothing" }?.new, "110")
        XCTAssertEqual(saved.sizesMeasured, today)
        // Ohne Änderung keine neuen Einträge, Messdatum bleibt.
        let again = saved.recordingChanges(to: saved, at: Date(timeIntervalSince1970: 60), today: CivilDay(2026, 12, 3))
        XCTAssertEqual(again.history.count, 3)
        XCTAssertEqual(again.sizesMeasured, today)
    }

    func testSizeNumber() {
        XCTAssertEqual(Child.sizeNumber("110"), 110)
        XCTAssertEqual(Child.sizeNumber("28,5"), 28.5)
        XCTAssertEqual(Child.sizeNumber("110/116"), 110)
        XCTAssertNil(Child.sizeNumber("M"))
        XCTAssertNil(Child.sizeNumber(""))
    }

    func testFormulaTermsAddUpToBalance() {
        let expenses = [
            Expense(title: "Winterjacke Leo", amountCents: 5990, day: CivilDay(2026, 12, 14), category: .clothing,
                    myShare: 50, paidBy: .me),
            Expense(title: "Schwimmkurs Leo", amountCents: 2640, day: CivilDay(2026, 12, 10), category: .activities,
                    myShare: 50, paidBy: .me),
            Expense(title: "Kita-Beitrag", amountCents: 18200, day: CivilDay(2026, 12, 1), category: .childcare,
                    myShare: 0, paidBy: .other, status: .paid),
            Expense(title: "Brille Mia", amountCents: 12000, day: CivilDay(2026, 12, 8), category: .health,
                    myShare: 60, paidBy: .me, status: .declined)
        ]
        let terms = ExpenseBalance.formulaTerms(expenses)
        XCTAssertEqual(terms, [1320, 2995], "nach Tag sortiert, nur offene Posten")
        XCTAssertEqual(terms.reduce(0, +), ExpenseBalance(expenses).cents)
        XCTAssertEqual(ExpenseBalance(expenses).cents, 4315)
        XCTAssertEqual(ExpenseBalance.advanced(expenses, by: .me), 8630)
        XCTAssertEqual(ExpenseBalance.advanced(expenses, by: .other), 0)
        XCTAssertEqual(expenses[0].otherShareCents, 2995)
    }

    func testUncertainEventIsNotPreselected() {
        let sure = EventDraft(title: "Schulfrei", day: CivilDay(2027, 1, 22), hasTime: false, minutes: 480, endMinutes: nil,
                              bring: [], quote: "Am Freitag, 22. Januar ist schulfrei", uncertainReason: nil)
        var unsure = EventDraft(title: "Elternabend", day: CivilDay(2027, 1, 7), hasTime: true, minutes: 19 * 60,
                                endMinutes: nil, bring: [], quote: "7. Januar, um 19 Uhr", uncertainReason: "Uhrzeit unsicher")
        XCTAssertTrue(sure.selected)
        XCTAssertFalse(unsure.selected)
        XCTAssertEqual(EventDraft.counts([sure, unsure]).take, 1)
        XCTAssertEqual(EventDraft.counts([sure, unsure]).check, 1)
        unsure.confirm()
        XCTAssertTrue(unsure.selected)
        XCTAssertEqual(EventDraft.counts([sure, unsure]).take, 2)
        XCTAssertEqual(EventDraft.counts([sure, unsure]).check, 0)
    }

    func testTrialReminderOnFifthDay() {
        let schedule = TrialSchedule(start: CivilDay(2026, 12, 14), days: 7)
        XCTAssertEqual(schedule.reminderDay, CivilDay(2026, 12, 18), "Fr 18.12., der 5. Tag")
        XCTAssertEqual(schedule.chargeDay, CivilDay(2026, 12, 21), "Mo 21.12.")
        XCTAssertEqual(TrialSchedule(start: CivilDay(2026, 12, 14), days: 3).reminderDay, CivilDay(2026, 12, 16))
        XCTAssertNil(TrialSchedule(start: CivilDay(2026, 12, 14), days: 1).reminderDay)
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        let date = schedule.reminderDate(calendar: calendar)
        XCTAssertEqual(date.map { calendar.component(.hour, from: $0) }, 18)
    }

    @MainActor
    func testShareTiltLeansToMoreDays() {
        XCTAssertGreaterThan(ShareScale.tilt(CareShare(me: 15, other: 16)), 0)
        XCTAssertLessThan(ShareScale.tilt(CareShare(me: 16, other: 15)), 0)
        XCTAssertEqual(ShareScale.tilt(CareShare(me: 0, other: 0)), 0)
    }
}
