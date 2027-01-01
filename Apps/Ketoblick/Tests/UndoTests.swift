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

    /// Voller Speicher: Die Leiste erfährt davon, und die Mahlzeit lässt sich später noch zurückholen.
    func testFailedUndoIsReportedAndStaysOffered() {
        let undo = UndoCenter()
        undo.propose("Omelett") { false }
        XCTAssertFalse(undo.undo())
        XCTAssertNotNil(undo.offer)
        undo.propose("Omelett") { true }
        XCTAssertTrue(undo.undo())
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

    func testSecondDeleteDoesNothing() throws {
        let context = try makeContext()
        let meal = KetoMeal(name: "Omelett", macros: .zero)
        context.insert(meal)
        try context.save()
        let undo = UndoCenter()
        XCTAssertTrue(context.remove(meal, undo: undo))
        let offer = undo.offer?.id
        XCTAssertTrue(context.remove(meal, undo: undo))
        XCTAssertEqual(undo.offer?.id, offer, "Das Angebot „Rückgängig“ gehört weiter zur ersten Löschung")
    }

    func testTableUsesLocalTimeAndIsSafeForExcel() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        let parts = DateComponents(year: 2027, month: 1, day: 1, hour: 0, minute: 30)
        let date = try XCTUnwrap(calendar.date(from: parts))
        let meal = KetoMeal(date: date, name: "=Käse \"mild\"", macros: .zero, calendar: calendar)
        let csv = KetoExport.csv(meals: [meal], calendar: calendar)
        // In Weltzeit stünde hier der 31. Dezember, 23:30 Uhr.
        XCTAssertTrue(csv.contains("\n2027-01-01T00:30:00;\"'=Käse \"\"mild\"\"\";"), csv)
        XCTAssertEqual(Array(KetoTable(csv: csv).data.prefix(3)), [0xEF, 0xBB, 0xBF], "Kennung für Umlaute in Excel")
    }

    /// Mit Punkt machte ein deutsches Excel aus 12.5 g den 12. Mai.
    func testNumbersFollowTheRegion() {
        let csv = "a;b;c\n2027-01-01T00:30:00;12.5;\"Käse 3.5 %\";-0.4\nx;7.25"
        XCTAssertEqual(KetoTable.localized(csv, locale: Locale(identifier: "de_DE")), "a;b;c\n2027-01-01T00:30:00;12,5;\"Käse 3.5 %\";-0,4\nx;7,25")
        XCTAssertEqual(KetoTable.localized(csv, locale: Locale(identifier: "de_CH")), csv)
        XCTAssertTrue(KetoTable.localized(csv, locale: Locale(identifier: "en_US")).contains(",12.5,"))
    }
}
