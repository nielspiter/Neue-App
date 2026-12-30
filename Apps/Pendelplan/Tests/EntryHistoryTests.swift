import XCTest
@testable import Pendelplan

/// Nachweis mit Eintragszeit: angelegt, geändert und der alte Wert, im Bericht sichtbar.
final class EntryHistoryTests: XCTestCase {
    private let first = Date(timeIntervalSince1970: 1_800_000_000)
    private let later = Date(timeIntervalSince1970: 1_800_090_000)
    private let names = ParentNames(me: "Alex", other: "Jana")

    private func expense() -> Expense {
        Expense(title: "Brille", amountCents: 5990, day: CivilDay(2027, 3, 6), category: .health)
    }

    private func report(_ data: AppData, swapNotes: Bool = false, handoverNotes: Bool = false) -> [String] {
        CareReport(range: .month(2027, 3), sections: Set(CareReport.Section.allCases), data: data, calculator: nil, names: names,
                   includesHandoverNotes: handoverNotes, includesSwapNotes: swapNotes).lines().map(\.text)
    }

    func testChangedExpenseShowsOldAndNewAmountAndBothTimes() {
        var data = AppData()
        data.expenses = [expense()]
        data.recordTimes(since: AppData(), at: first)
        XCTAssertEqual(data.expenses[0].createdAt, first)
        XCTAssertNil(data.expenses[0].history)
        let before = data
        data.expenses[0].amountCents = 6990
        data.recordTimes(since: before, at: later)
        XCTAssertEqual(data.expenses[0].createdAt, first)
        XCTAssertEqual(data.expenses[0].history, [EntryChange(at: later, field: .amount, old: "5990", new: "6990")])
        let lines = report(data)
        XCTAssertTrue(lines.contains(T("report.record.created", Fmt.dateTime(first))))
        XCTAssertTrue(lines.contains(T("report.record.changed", Fmt.dateTime(later), T("report.field.amount"),
                                       Money2.format(5990), Money2.format(6990))))
        XCTAssertTrue(lines.contains(T("report.record.note")))
    }

    func testStaleCopyCannotEraseHistoryOrCreationTime() {
        var data = AppData()
        data.expenses = [expense()]
        data.recordTimes(since: AppData(), at: first)
        let stale = data.expenses[0]
        var before = data
        data.expenses[0].amountCents = 6990
        data.recordTimes(since: before, at: later)
        before = data
        data.expenses[0] = stale
        data.recordTimes(since: before, at: later.addingTimeInterval(60))
        XCTAssertEqual(data.expenses[0].createdAt, first)
        XCTAssertEqual(data.expenses[0].history?.map(\.new), ["6990", "5990"])
    }

    func testSavingWithoutChangeAddsNothing() {
        var data = AppData()
        data.expenses = [expense()]
        data.swaps = [SwapRequest(day: CivilDay(2027, 3, 3), newCaretaker: .other)]
        data.recordTimes(since: AppData(), at: first)
        let before = data
        data.recordTimes(since: before, at: later)
        XCTAssertNil(data.expenses[0].history)
        XCTAssertNil(data.swaps[0].history)
    }

    func testOldEntryWithoutTimeSaysSo() {
        var data = AppData()
        data.expenses = [expense()]
        XCTAssertTrue(report(data).contains(T("report.record.unknown")))
    }

    func testOldNotesStayPrivateUntilChosen() {
        var data = AppData()
        data.swaps = [SwapRequest(day: CivilDay(2027, 3, 3), newCaretaker: .other, note: "GEHEIM-ALT")]
        data.handoverNotes = [HandoverNote(day: CivilDay(2027, 3, 8), outcome: .onTime, text: "GEHEIM-NOTIZ")]
        let before = data
        data.swaps[0].note = "GEHEIM-NEU"
        data.swaps[0].response = .accepted
        data.handoverNotes[0].outcome = .late
        data.handoverNotes[0].minutesLate = 20
        data.recordTimes(since: before, at: later)
        let plain = report(data).joined(separator: "\n")
        XCTAssertFalse(plain.contains("GEHEIM"), plain)
        XCTAssertTrue(plain.contains(T("report.field.response")))
        let full = report(data, swapNotes: true, handoverNotes: true).joined(separator: "\n")
        XCTAssertTrue(full.contains("GEHEIM-ALT"))
        XCTAssertTrue(full.contains(T("report.field.outcome")))
    }

    @MainActor
    func testStoreRecordsTimesButImportDoesNot() {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = DataStore(folder: folder, holidayFile: nil)
        var imported = AppData()
        imported.expenses = [expense()]
        store.replace(with: imported)
        XCTAssertNil(store.data.expenses[0].createdAt)
        store.update { $0.expenses[0].amountCents = 100 }
        XCTAssertEqual(store.data.expenses[0].history?.count, 1)
        let added = expense()
        store.update { $0.expenses.append(added) }
        XCTAssertNotNil(store.data.expenses[1].createdAt)
        let reloaded = DataStore(folder: folder, holidayFile: nil)
        XCTAssertEqual(reloaded.data.expenses[0].history?.first?.new, "100")
    }

    func testOldFileWithoutHistoryStillLoads() throws {
        let json = """
        {"id":"00000000-0000-0000-0000-000000000001","title":"Alt","amountCents":100,"day":{"year":2027,"month":3,"day":1},
         "category":"school","myShare":50,"paidBy":"me","status":"open","childIDs":[],"note":""}
        """
        let old = try JSONDecoder.store.decode(Expense.self, from: Data(json.utf8))
        XCTAssertNil(old.createdAt)
        XCTAssertNil(old.history)
    }
}
