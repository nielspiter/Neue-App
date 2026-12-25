import XCTest
import PhotoCore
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

    /// Der Kern erinnert zwei Tage vor Ende des Gratis-Tests, also an Tag 5 von 7.
    func testTrialReminderTwoDaysBeforeEnd() {
        XCTAssertEqual(Reminders.trialReminderDay(trialDays: AppRecipe.config.subscriptions.trialDays), 5)
    }

    @MainActor
    func testShareTiltLeansToMoreDays() {
        XCTAssertGreaterThan(ShareScale.tilt(CareShare(me: 15, other: 16)), 0)
        XCTAssertLessThan(ShareScale.tilt(CareShare(me: 16, other: 15)), 0)
        XCTAssertEqual(ShareScale.tilt(CareShare(me: 0, other: 0)), 0)
    }

    /// Die Häuser zeigen den Anteil, lassen beiden Seiten aber Platz für Name und Zahl.
    @MainActor
    func testShareHousesKeepRoomForBoth() {
        XCTAssertEqual(ShareScale.leftShare(CareShare(me: 0, other: 0)), 0.5)
        XCTAssertEqual(ShareScale.leftShare(CareShare(me: 15, other: 15)), 0.5)
        XCTAssertEqual(ShareScale.leftShare(CareShare(me: 30, other: 0)), 0.7)
        XCTAssertEqual(ShareScale.leftShare(CareShare(me: 2, other: 28)), 0.3)
    }

    /// Kalenderwochen: März 2027 beginnt an einem Montag, Mai 2027 an einem Samstag.
    @MainActor
    func testMonthWeeks() {
        let march = MonthGrid.days(first: CivilDay(2027, 3, 1), leading: 0, count: 31, row: 0)
        XCTAssertEqual(march.first, CivilDay(2027, 3, 1))
        XCTAssertEqual(march.last, CivilDay(2027, 3, 7))
        let may = MonthGrid.days(first: CivilDay(2027, 5, 1), leading: 5, count: 31, row: 0)
        XCTAssertEqual(may.filter { $0 == nil }.count, 5)
        XCTAssertEqual(may[5], CivilDay(2027, 5, 1))
        XCTAssertEqual(MonthGrid.days(first: CivilDay(2027, 5, 1), leading: 5, count: 31, row: 5)[0], CivilDay(2027, 5, 31))
    }

    /// Unter dem Kaufknopf stehen Tag der ersten Abbuchung und Preis; ohne Gratis-Tage kein Datum.
    @MainActor
    func testPlusFinePrint() {
        let today = CivilDay(2026, 12, 25)
        XCTAssertEqual(PlusPlan.chargeDay(after: 7, from: today), CivilDay(2027, 1, 1))
        let trial = PlusPlan.finePrint(priceLine: "29,99 € im Jahr", trialDays: 7, today: today)
        XCTAssertTrue(trial.contains(Fmt.day(CivilDay(2027, 1, 1))))
        XCTAssertTrue(trial.contains("29,99 € im Jahr"))
        let plain = PlusPlan.finePrint(priceLine: "3,99 € im Monat", trialDays: 0, today: today)
        XCTAssertTrue(plain.contains("3,99 € im Monat"))
        XCTAssertFalse(plain.contains("2027"))
    }

    /// Eine Erinnerung wird nur zugesagt, wenn sie kommen kann.
    @MainActor
    func testReminderIsOnlyPromisedWhenPossible() {
        XCTAssertNotNil(PlusPlan.reminderText(trialDays: 7, promise: .sure))
        XCTAssertNotNil(PlusPlan.reminderText(trialDays: 7, promise: .ifAllowed))
        XCTAssertNil(PlusPlan.reminderText(trialDays: 7, promise: .none))
        XCTAssertNil(PlusPlan.reminderText(trialDays: 0, promise: .sure))
    }

    /// Beispiel auf Ausgaben- und Bezahlseite: 39 € und 40 € von mir, 30 € von der anderen Seite, je zur Hälfte.
    @MainActor
    func testSampleAddsUp() {
        let sample = ExpenseSample.items(today: CivilDay(2026, 12, 25))
        XCTAssertEqual(ExpenseBalance(sample).cents, 2450)
        XCTAssertEqual(ExpenseBalance(sample).debtor, .other)
        XCTAssertEqual(ExpenseBalance.advanced(sample, by: .me), 7900)
        XCTAssertEqual(ExpenseBalance.advanced(sample, by: .other), 3000)
    }

    func testDatesStayInOneLine() {
        XCTAssertEqual(Fmt.glued("Mi., 16. Dez. 2026"), "Mi., 16.\u{00A0}Dez.\u{00A0}2026")
        XCTAssertEqual(Fmt.glued("Wed, Dec 16, 2026"), "Wed, Dec\u{00A0}16, 2026")
    }
}
