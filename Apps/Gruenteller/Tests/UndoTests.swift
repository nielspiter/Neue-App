import XCTest
import SwiftData
import PhotoCore
@testable import Gruenteller

/// Löschen mit „Rückgängig“, sichtbares Scheitern beim Sichern, begonnene Eingaben, gregorianische Daten.
@MainActor
final class UndoTests: XCTestCase {
    private var container: ModelContainer?

    private func makeContext() throws -> ModelContext {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Plate.self, SupplementLog.self, ShoppingItem.self, configurations: configuration)
        self.container = container
        return ModelContext(container)
    }

    func testDeletedPlateComesBackUnchanged() throws {
        let context = try makeContext()
        let date = Date(timeIntervalSince1970: 1_800_000_000)
        let plate = Plate(date: date, name: "Linsen", amounts: NutrientAmounts(protein: 20, iron: 6, b12: 1), photo: Data([1, 2, 3]),
                          source: "table", b12Confirmed: true)
        plate.portionFactor = 0.5
        let id = plate.id
        context.insert(plate)
        try context.save()
        let undo = UndoCenter()

        XCTAssertTrue(context.remove(plate, undo: undo))
        XCTAssertEqual(try context.fetch(FetchDescriptor<Plate>()).count, 0)
        XCTAssertNotNil(undo.offer)

        undo.undo()
        let back = try XCTUnwrap(context.fetch(FetchDescriptor<Plate>()).first)
        XCTAssertEqual(back.id, id)
        XCTAssertEqual(back.date, date)
        XCTAssertEqual(back.photo, Data([1, 2, 3]))
        // Die Menge zählt nicht doppelt: 20 g bei halber Portion bleiben 10 g.
        XCTAssertEqual(back.amounts.protein, 10, accuracy: 0.001)
        XCTAssertNil(undo.offer)
    }

    /// Ein zweiter Tipp auf „Löschen“ rührt den gelöschten Teller nicht an, und „Rückgängig“ holt genau einen zurück.
    func testSecondTapOnDeleteDoesNothing() throws {
        let context = try makeContext()
        let plate = Plate(name: "Linsen", amounts: NutrientAmounts(protein: 20))
        context.insert(plate)
        try context.save()
        let undo = UndoCenter()

        XCTAssertTrue(context.remove(plate, undo: undo))
        let offer = undo.offer?.id
        XCTAssertFalse(context.remove(plate, undo: undo))
        XCTAssertEqual(undo.offer?.id, offer)
        undo.undo()
        XCTAssertEqual(try context.fetch(FetchDescriptor<Plate>()).count, 1)
    }

    func testClearedShoppingItemsComeBackInPlace() throws {
        let context = try makeContext()
        let first = ShoppingItem(title: "Tofu", nutrient: .protein, source: "gap", foodID: "tofu")
        first.done = true
        let created = first.createdAt
        let second = ShoppingItem(title: "Brot", nutrient: nil, source: "own")
        context.insert(first)
        context.insert(second)
        try context.save()
        let undo = UndoCenter()

        XCTAssertTrue(context.remove([first, second], undo: undo))
        undo.undo()

        let items = try context.fetch(FetchDescriptor<ShoppingItem>(sortBy: [SortDescriptor(\.createdAt)]))
        XCTAssertEqual(items.map(\.title), ["Tofu", "Brot"])
        XCTAssertEqual(items.first?.createdAt, created)
        XCTAssertEqual(items.first?.done, true)
        XCTAssertEqual(items.first?.nutrient, .protein)
    }

    func testFailedSaveIsReportedAndUndone() throws {
        struct Full: Error {}
        let context = try makeContext()
        context.insert(ShoppingItem(title: "Tofu", nutrient: nil, source: "own"))
        XCTAssertFalse(context.keep(tells: false) { _ in throw Full() })
        XCTAssertEqual(try context.fetch(FetchDescriptor<ShoppingItem>()).count, 0)
    }

    func testFailedDeleteAllKeepsEverythingAndTells() throws {
        struct Full: Error {}
        SaveNotice.shared.isShown = false
        defer { SaveNotice.shared.isShown = false }
        let context = try makeContext()
        context.insert(ShoppingItem(title: "Tofu", nutrient: nil, source: "own"))
        try context.save()
        XCTAssertFalse(context.deleteEverything { _ in throw Full() })
        XCTAssertTrue(SaveNotice.shared.isShown)
        XCTAssertEqual(try context.fetch(FetchDescriptor<ShoppingItem>()).count, 1)
        XCTAssertTrue(context.deleteEverything())
        XCTAssertEqual(try context.fetch(FetchDescriptor<ShoppingItem>()).count, 0)
    }

    func testStartedEntryCounts() {
        XCTAssertFalse(QuickDraft.hasContent(sentence: "  ", picked: 0))
        XCTAssertFalse(QuickDraft.hasContent(sentence: "Beispiel", prefill: "Beispiel", picked: 0))
        XCTAssertTrue(QuickDraft.hasContent(sentence: "Haferbrei", picked: 0))
        XCTAssertTrue(QuickDraft.hasContent(sentence: "", picked: 1))
    }

    func testDatesStayGregorian() {
        var islamic = Date.FormatStyle(date: .numeric, time: .omitted)
        islamic.calendar = Calendar(identifier: .islamicUmmAlQura)
        XCTAssertEqual(islamic.gregorian.calendar.identifier, .gregorian)
    }
}
