import PhotoCore
import SwiftData
import XCTest
@testable import Rezeptheft

@MainActor
final class SpitzenplanTests: XCTestCase {
    /// Region Saudi-Arabien: Wochen- und Tagesangaben bleiben gregorianisch.
    func testDatesStayGregorian() {
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        var islamic = Calendar(identifier: .islamicUmmAlQura)
        islamic.timeZone = gregorian.timeZone
        let start = Date(timeIntervalSince1970: 1_798_459_200) // 28.12.2026
        XCTAssertEqual(WeekLabel.range(start, calendar: islamic), WeekLabel.range(start, calendar: gregorian))
        XCTAssertEqual(AppLanguage.dateStyle.calendar.identifier, .gregorian)
    }

    func testFailedSaveLeavesNothingBehind() throws {
        struct Full: Error {}
        let container = try ModelContainer(for: ShoppingExtra.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        context.insert(ShoppingExtra(text: "Milch"))
        XCTAssertFalse(context.sichern { _ in throw Full() })
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<ShoppingExtra>()), 0)
        context.insert(ShoppingExtra(text: "Brot"))
        XCTAssertTrue(context.sichern())
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<ShoppingExtra>()), 1)
    }

    /// Voller Speicher beim Löschen: Die Rezepte sind danach alle noch da.
    func testFailedDeleteKeepsRecipe() throws {
        struct Full: Error {}
        let container = try ModelContainer(for: SavedRecipe.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        var draft = RecipeDraft()
        draft.title = "Risotto"
        let recipe = SavedRecipe(draft: draft)
        context.insert(recipe)
        try context.save()
        context.delete(recipe)
        XCTAssertFalse(context.sichern { _ in throw Full() })
        XCTAssertFalse(context.hasChanges)
        XCTAssertEqual(try context.fetch(FetchDescriptor<SavedRecipe>()).map(\.title), ["Risotto"])
    }

    func testDeletedEntryComesBackAsItWas() throws {
        let container = try ModelContainer(for: ShoppingExtra.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let entry = ShoppingExtra(text: "2 l Milch")
        entry.checked = true
        context.insert(entry)
        try context.save()
        let copy = entry.copy
        context.delete(entry)
        try context.save()
        context.insert(ShoppingExtra(copy))
        try context.save()
        let back = try context.fetch(FetchDescriptor<ShoppingExtra>())
        XCTAssertEqual(back.map(\.copy), [copy])
    }
}
