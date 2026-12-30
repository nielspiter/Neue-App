import XCTest
import SwiftData
import PhotoCore
@testable import Ketoblick

/// Löschen mit „Rückgängig“, neuer Tag ohne Neustart, Doppeltipp, begonnene Eingaben, gregorianische Daten.
@MainActor
final class UndoTests: XCTestCase {
    private var container: ModelContainer?

    private func makeContext() throws -> ModelContext {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: KetoMeal.self, configurations: configuration)
        self.container = container
        return ModelContext(container)
    }

    func testDeletedMealComesBackUnchanged() throws {
        let context = try makeContext()
        let meal = KetoMeal(date: Date(timeIntervalSince1970: 1_800_000_000), name: "Omelett",
                            macros: KetoMacros(netCarbs: 4, fiber: 1, protein: 20, fat: 25, kcal: 320), confidence: "medium",
                            photo: Data([1, 2, 3]))
        // Nach einem Flug eingetragen: Der gespeicherte Tag bleibt.
        meal.day = "2027-01-14"
        let id = meal.id
        context.insert(meal)
        try context.save()
        let undo = UndoCenter()

        XCTAssertTrue(context.remove(meal, undo: undo))
        XCTAssertEqual(try context.fetch(FetchDescriptor<KetoMeal>()).count, 0)

        undo.undo()
        let back = try XCTUnwrap(context.fetch(FetchDescriptor<KetoMeal>()).first)
        XCTAssertEqual(back.id, id)
        XCTAssertEqual(back.day, "2027-01-14")
        XCTAssertEqual(back.netCarbs, 4)
        XCTAssertEqual(back.confidence, "medium")
        XCTAssertEqual(back.photo, Data([1, 2, 3]))
        XCTAssertNil(undo.offer)
    }

    func testDayClockMovesOn() {
        var now = Date(timeIntervalSince1970: 1_800_000_000)
        let clock = DayClock(source: { now })
        now = now.addingTimeInterval(86_400)
        NotificationCenter.default.post(name: .NSCalendarDayChanged, object: nil)
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.2))
        XCTAssertEqual(clock.now, now, "Das Signal des iPhones genügt")
    }

    func testDoubleTapAddsOnce() {
        var guarded = DoubleTapGuard()
        let meal = UUID()
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertTrue(guarded.allows(meal, now: start))
        XCTAssertFalse(guarded.allows(meal, now: start.addingTimeInterval(0.2)))
        XCTAssertTrue(guarded.allows(UUID(), now: start.addingTimeInterval(0.3)))
        XCTAssertTrue(guarded.allows(meal, now: start.addingTimeInterval(5)))
    }

    func testTypedEntryCounts() {
        let opened = ManualDraft(name: "", net: "", protein: "", fat: "", date: Date(timeIntervalSince1970: 0), usesLabel: false,
                                 label: LabelEntry(region: "DE"))
        var typed = opened
        typed.net = "12"
        XCTAssertNotEqual(opened, typed)
    }

    func testDatesStayGregorian() {
        var islamic = Date.FormatStyle(date: .numeric, time: .omitted)
        islamic.calendar = Calendar(identifier: .islamicUmmAlQura)
        XCTAssertEqual(islamic.gregorian.calendar.identifier, .gregorian)
    }
}
