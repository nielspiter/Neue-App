import XCTest
@testable import Monatsrest

final class MonatsrestTests: XCTestCase {
    private var cal: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return c
    }()

    private func d(_ y: Int, _ m: Int, _ day: Int) -> Date {
        cal.date(from: DateComponents(year: y, month: m, day: day, hour: 12))!
    }

    func testMonthStartsOnPayday() {
        let m = BudgetMonth(containing: d(2026, 12, 10), startDay: 25, calendar: cal)
        XCTAssertEqual(cal.component(.month, from: m.start), 11)
        XCTAssertEqual(cal.component(.day, from: m.start), 25)
        XCTAssertEqual(cal.component(.month, from: m.end), 12)
        let jan = BudgetMonth(containing: d(2027, 1, 3), startDay: 25, calendar: cal)
        XCTAssertEqual(cal.component(.year, from: jan.start), 2026)
        XCTAssertEqual(cal.component(.month, from: jan.start), 12)
    }

    func testCalendarMonthAndDaysLeft() {
        let m = BudgetMonth(containing: d(2026, 12, 14), startDay: 1, calendar: cal)
        XCTAssertEqual(m.days(calendar: cal).count, 31)
        XCTAssertEqual(m.daysLeft(from: d(2026, 12, 14), calendar: cal), 18)
    }

    func testRestAndPerDay() {
        let m = BudgetMonth(containing: d(2026, 12, 14), startDay: 1, calendar: cal)
        let salary = FixedCost(name: "Gehalt", amount: 2400, category: .income, firstDue: d(2026, 1, 1), isIncome: true)
        let rent = FixedCost(name: "Miete", amount: 780, category: .housing, firstDue: d(2026, 1, 3))
        let insurance = FixedCost(name: "Haftpflicht", amount: 60, category: .insurance, rhythm: .yearly, firstDue: d(2026, 3, 1))
        let entries = [
            Entry(amount: 42.5, category: .groceries, date: d(2026, 12, 5)),
            Entry(amount: 7.5, category: .eating_out, date: d(2026, 12, 13)),
            Entry(amount: 99, category: .other, date: d(2026, 11, 30)),
        ]
        let s = MonthSummary.make(month: m, entries: entries, fixed: [salary, rent, insurance], now: d(2026, 12, 14), calendar: cal)
        XCTAssertEqual(s.income, 2400)
        XCTAssertEqual(s.fixed, 780)          // Haftpflicht ist im März fällig
        XCTAssertEqual(s.spent, 50)
        XCTAssertEqual(s.rest, 1570)
        XCTAssertEqual(s.daysLeft, 18)
        XCTAssertEqual(s.perDay.cents, Decimal(string: "87.22"))
    }

    func testBookedFixedCountsOnce() {
        let m = BudgetMonth(containing: d(2026, 12, 14), startDay: 1, calendar: cal)
        let rent = FixedCost(name: "Miete", amount: 780, category: .housing, firstDue: d(2026, 1, 3))
        let booked = Entry(amount: 780, category: .housing, date: d(2026, 12, 3), source: .fixed, fixedID: rent.id)
        let s = MonthSummary.make(month: m, entries: [booked], fixed: [rent], now: d(2026, 12, 14), calendar: cal)
        XCTAssertEqual(s.fixed, 780)
        XCTAssertEqual(s.spent, 0)
        XCTAssertEqual(s.fixedOpen, 0)
    }

    func testNegativeRestHasNoPerDay() {
        let m = BudgetMonth(containing: d(2026, 12, 14), startDay: 1, calendar: cal)
        let s = MonthSummary.make(month: m, entries: [Entry(amount: 10, category: .other, date: d(2026, 12, 2))], fixed: [], now: d(2026, 12, 14), calendar: cal)
        XCTAssertEqual(s.rest, -10)
        XCTAssertEqual(s.perDay, 0)
    }

    func testYearlyShareAndNotice() {
        let c = FixedCost(name: "Kfz", amount: 360, category: .insurance, rhythm: .yearly, firstDue: d(2026, 1, 1), noticeMonths: 1, contractEnd: d(2027, 1, 1))
        XCTAssertEqual(c.monthlyShare, 30)
        XCTAssertEqual(c.yearly, 360)
        XCTAssertEqual(cal.component(.month, from: c.noticeDeadline(calendar: cal)!), 12)
        XCTAssertEqual(c.dues(from: d(2026, 1, 1), to: d(2028, 1, 1), calendar: cal).count, 2)
    }

    func testParseAmounts() {
        XCTAssertEqual(Decimal.parse("12,5"), Decimal(string: "12.5"))
        XCTAssertEqual(Decimal.parse("1.234,56"), Decimal(string: "1234.56"))
        XCTAssertEqual(Decimal.parse("1,234.56"), Decimal(string: "1234.56"))
        XCTAssertEqual(Decimal.parse("7 €"), 7)
        XCTAssertNil(Decimal.parse(""))
        XCTAssertNil(Decimal.parse("abc"))
    }

    func testReceiptCategoryFallback() {
        XCTAssertEqual(Category(receipt: "groceries"), .groceries)
        XCTAssertEqual(Category(receipt: "unknown"), .other)
    }
    func testDemoReceiptDecodesAndDrafts() throws {
        let data = try XCTUnwrap(AppRecipe.demoReceipt)
        let reading = try JSONDecoder().decode(ReceiptReading.self, from: data)
        XCTAssertTrue(reading.is_receipt)
        XCTAssertTrue(reading.needsCheck)
        let draft = reading.draft(now: d(2026, 12, 20))
        XCTAssertEqual(draft.amount, Decimal(string: "13.8"))
        XCTAssertEqual(draft.category, .groceries)
        XCTAssertEqual(draft.source, .receipt)
        XCTAssertEqual(draft.items.count, 6)
        XCTAssertEqual(draft.items.filter { $0.category == .household }.count, 1)
    }

    @MainActor
    func testIncomeFixedDuesAndBooking() {
        let store = BudgetStore(fileName: "test-\(UUID().uuidString).json")
        let now = Date()
        store.now = { now }
        store.setMonthlyIncome(2000)
        XCTAssertEqual(store.monthlyIncome, 2000)
        store.setMonthlyIncome(2100)
        XCTAssertEqual(store.fixed.filter(\.isIncome).count, 1)
        XCTAssertEqual(store.monthlyIncome, 2100)
        let rent = FixedCost(name: "Miete", amount: 700, category: .housing, firstDue: store.currentMonth.start)
        store.upsertFixed(rent)
        let dues = store.fixedDues()
        XCTAssertEqual(dues.count, 1)
        XCTAssertFalse(dues[0].booked)
        let before = store.summary()
        store.bookFixed(dues[0])
        XCTAssertTrue(store.fixedDues()[0].booked)
        // Gebuchte Fixkosten zählen nicht doppelt.
        XCTAssertEqual(store.summary().rest, before.rest)
        store.unbookFixed(store.fixedDues()[0])
        XCTAssertFalse(store.fixedDues()[0].booked)
        store.setMonthlyIncome(0)
        XCTAssertEqual(store.monthlyIncome, 0)
        store.eraseAll()
    }
}
