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
