import XCTest
import UIKit
@testable import Pendelplan

/// Spitzenplan 30.12.2026: Löschen lässt sich zurücknehmen, Belegfotos gehen nie still verloren.
@MainActor
final class UndoTests: XCTestCase {
    private let place = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)

    private var image: UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: 4, height: 4)).image { $0.fill(CGRect(x: 0, y: 0, width: 4, height: 4)) }
    }

    private func expense() -> Expense {
        Expense(title: "Jacke", amountCents: 100, day: CivilDay(2027, 3, 1), category: .clothing)
    }

    func testDeletedExpenseComesBackWithItsPhoto() throws {
        let store = DataStore(folder: place, holidayFile: nil)
        XCTAssertTrue(store.saveExpense(expense(), photo: image))
        let saved = try XCTUnwrap(store.data.expenses.first)
        store.remove("weg") { $0.expenses = [] }
        store.removeOrphanReceipts()
        XCTAssertNotNil(store.receiptImage(saved.receiptFile), "solange „Rückgängig“ da steht, bleibt das Foto")
        store.undo()
        XCTAssertEqual(store.data.expenses, [saved])
        XCTAssertNil(store.undoOffer)
        store.remove("weg") { $0.expenses = [] }
        store.dismissUndo()
        XCTAssertNil(store.receiptImage(saved.receiptFile))
    }

    /// Nach einer anderen Änderung würde „Rückgängig“ diese mit zurücknehmen: Dann ist das Angebot weg.
    func testAnotherChangeEndsTheOffer() {
        let store = DataStore(folder: place, holidayFile: nil)
        store.update { $0.expenses = [expense()] }
        store.remove("weg") { $0.expenses = [] }
        store.update { $0.otherParentName = "Jana" }
        XCTAssertNil(store.undoOffer)
        store.undo()
        XCTAssertTrue(store.data.expenses.isEmpty)
        XCTAssertEqual(store.data.otherParentName, "Jana")
    }

    // MARK: Anfrage auf „Heute“ beantworten

    private func request(_ day: Int, by role: ParentRole = .other) -> SwapRequest {
        var swap = SwapRequest(day: CivilDay(2027, 3, day), newCaretaker: .other, requestedBy: role)
        swap.returnDay = CivilDay(2027, 3, day + 7)
        return swap
    }

    func testAnswerOnTodayAndUndo() throws {
        let store = DataStore(folder: place, holidayFile: nil)
        store.freeze(at: CivilDay(2027, 3, 10).date(minutes: 600))
        let swap = request(20)
        store.update { $0.swaps = [swap] }
        XCTAssertEqual(TodayRequest.pick(store.data.swaps, pending: store.pendingSwaps, answered: nil)?.openID, swap.id)
        for response in [SwapResponse.accepted, .declined] {
            store.remove(SwapText.outcome(response)) { $0.answerSwap(swap.id, response, on: CivilDay(2027, 3, 10)) }
            let saved = try XCTUnwrap(store.data.swaps.first)
            XCTAssertEqual(saved.response, response)
            XCTAssertEqual(saved.respondedOn, CivilDay(2027, 3, 10))
            XCTAssertEqual(saved.returnDay, swap.returnDay)
            XCTAssertEqual(store.undoOffer?.text, SwapText.outcome(response))
            XCTAssertEqual(TodayRequest.pick(store.data.swaps, pending: store.pendingSwaps, answered: swap.id), .answered(saved))
            store.undo()
            let back = try XCTUnwrap(store.data.swaps.first)
            XCTAssertEqual(back.response, .pending)
            XCTAssertNil(back.respondedOn)
            XCTAssertEqual(TodayRequest.pick(store.data.swaps, pending: store.pendingSwaps, answered: swap.id), .open(back))
        }
        store.update { $0.answerSwap(UUID(), .accepted, on: CivilDay(2027, 3, 10)) }
        XCTAssertEqual(store.data.swaps.first?.response, .pending, "unbekannte Anfrage ändert nichts")
    }

    /// Nur wer gefragt wurde, stimmt hier zu; danach rückt die nächste Anfrage erst nach „Fertig“ nach.
    func testOnlyRequestsToMeGetButtons() {
        let mine = request(12, by: .me), first = request(14), second = request(16)
        XCTAssertNil(TodayRequest.pick([mine], pending: [mine], answered: nil))
        XCTAssertNil(TodayRequest.pick([], pending: [], answered: UUID()))
        XCTAssertEqual(TodayRequest.pick([mine, first, second], pending: [mine, first, second], answered: nil), .open(first))
        var done = first
        done.response = .accepted
        XCTAssertEqual(TodayRequest.pick([mine, done, second], pending: [mine, second], answered: first.id), .answered(done))
        XCTAssertNil(TodayRequest.answered(done).openID)
        XCTAssertEqual(TodayRequest.pick([mine, done, second], pending: [mine, second], answered: nil), .open(second))
    }

    /// Was mit Knöpfen oben steht, steht nicht noch einmal unter „Noch offen“; die Zeile nennt den Tag dafür.
    func testShownRequestIsNotListedTwice() throws {
        let store = DataStore(folder: place, holidayFile: nil)
        store.freeze(at: CivilDay(2027, 3, 10).date(minutes: 600))
        let mine = request(12, by: .me), asked = request(14)
        store.update { $0.swaps = [mine, asked] }
        let rest = OpenItem.all(store, hidden: asked.id)
        XCTAssertFalse(rest.contains { $0.id == asked.id.uuidString })
        let row = try XCTUnwrap(rest.first { $0.id == mine.id.uuidString })
        XCTAssertEqual(row.back?.contains(Fmt.dayShort(CivilDay(2027, 3, 19))), true)
        XCTAssertTrue(OpenItem.all(store).contains { $0.id == asked.id.uuidString })
    }

    func testPhotoThatCannotBeWrittenKeepsTheOldOne() throws {
        let store = DataStore(folder: place, holidayFile: nil)
        XCTAssertTrue(store.saveExpense(expense(), photo: image))
        let saved = try XCTUnwrap(store.data.expenses.first)
        // Statt des Ordners liegt dort eine Datei: Schreiben scheitert.
        let receipts = place.appendingPathComponent("Belege")
        try FileManager.default.removeItem(at: receipts)
        try Data().write(to: receipts)
        var changed = saved
        changed.title = "Schuhe"
        XCTAssertFalse(store.saveExpense(changed, photo: image))
        XCTAssertEqual(store.data.expenses, [saved])
    }

    func testDamagedFileKeepsItsReceipts() throws {
        let first = DataStore(folder: place, holidayFile: nil)
        XCTAssertTrue(first.saveExpense(expense(), photo: image))
        try Data("{kaputt".utf8).write(to: first.fileURL)
        let second = DataStore(folder: place, holidayFile: nil)
        XCTAssertTrue(second.foundDamagedFile)
        XCTAssertTrue(second.saveExpense(expense(), photo: nil))
        let names = try FileManager.default.contentsOfDirectory(atPath: place.path)
        let kept = try XCTUnwrap(names.first { $0.hasPrefix("Belege-zu-") })
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: place.appendingPathComponent(kept).path).count, 1)
    }

    func testClosingAfterAPhotoAsksOnlyIfSomethingWouldBeLost() {
        XCTAssertTrue(DocumentReviewView.losesResult(isDemo: false, events: 2, hasExpense: false, expenseSaved: false))
        XCTAssertTrue(DocumentReviewView.losesResult(isDemo: false, events: 0, hasExpense: true, expenseSaved: false))
        XCTAssertFalse(DocumentReviewView.losesResult(isDemo: false, events: 0, hasExpense: true, expenseSaved: true))
        XCTAssertFalse(DocumentReviewView.losesResult(isDemo: true, events: 2, hasExpense: false, expenseSaved: false))
    }
}
