import SwiftData
import XCTest
import PhotoCore
@testable import Fangbuch

/// Das Fangbuch in der neuen Gestaltung: Aufteilung der Kacheln und „Rückgängig“ nach dem Löschen.
@MainActor
final class BoldLogTests: XCTestCase {
    private struct SaveError: Error {}

    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return calendar
    }()

    private func day(_ d: Int, _ m: Int) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: m, day: d, hour: 12))!
    }

    private func make(_ date: Date, water: String = "Bergfluss", photo: Data? = nil) -> Catch {
        ManualEntryView.makeCatch(species: .pike, region: .by, lengthCm: 70, bait: .worm, rig: "", water: water, note: "Notiz",
                                  released: true, photo: photo, date: date)
    }

    private func container() throws -> ModelContainer {
        try ModelContainer(for: Catch.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func all(_ context: ModelContext) throws -> [Catch] { try context.fetch(FetchDescriptor<Catch>()) }

    func testShapeLeavesNoGap() {
        let known: [Int: [Int]] = [0: [], 1: [1], 2: [1, 1], 3: [1, 2], 4: [1, 2, 1], 5: [1, 2, 2], 6: [1, 2, 1, 2]]
        for (count, shape) in known { XCTAssertEqual(BoldLogMath.shape(count), shape, "\(count)") }
        for count in 0...60 {
            let shape = BoldLogMath.shape(count)
            XCTAssertEqual(shape.reduce(0, +), count)
            XCTAssertTrue(shape.allSatisfy { $0 == 1 || $0 == 2 })
        }
    }

    func testRowsKeepEveryCatchByMonth() {
        let items = [day(20, 6), day(18, 6), day(18, 6).addingTimeInterval(3600), day(2, 6), day(30, 5)].map { make($0) }
        let days = LogPage.days(items, calendar: calendar)
        for isSingle in [false, true] {
            var counts: [Int] = [], dates: [Date] = []
            for row in BoldLogMath.rows(days, isSingleColumn: isSingle) {
                switch row.kind {
                case .month(_, let count): counts.append(count)
                case .wide(let item): dates.append(item.date)
                case .pair(let left, let right):
                    XCTAssertFalse(isSingle)
                    dates += [left.date, right.date]
                }
            }
            XCTAssertEqual(counts, [4, 1])
            XCTAssertEqual(dates, items.map(\.date).sorted(by: >))
        }
        XCTAssertTrue(BoldLogMath.rows([]).isEmpty)
    }

    func testMeasures() {
        XCTAssertEqual(BoldLogMath.wideHeight(380), 170)
        XCTAssertEqual(BoldLogMath.wideHeight(335), 158)
        XCTAssertNil(BoldLogImages.shrink(Data([1, 2, 3]), pixels: 100))
    }

    func testWaterOnlyOnTheWideTile() {
        let item = make(day(18, 6))
        XCTAssertTrue(BoldLogMath.detail(item, now: day(20, 6), isWide: true).contains("Bergfluss"))
        XCTAssertFalse(BoldLogMath.detail(item, now: day(20, 6), isWide: false).contains("Bergfluss"))
    }

    func testDeletedCatchComesBackWhole() throws {
        let container = try self.container(), context = container.mainContext, undo = CatchUndo()
        let item = make(day(18, 6), photo: Data([1, 2, 3]))
        item.cutout = Data([4, 5])
        item.cutoutTried = true
        let uid = item.uid, date = item.date
        context.insert(item)
        try context.save()

        try undo.delete(item, from: context)
        XCTAssertTrue(try all(context).isEmpty)
        XCTAssertNotNil(undo.step)

        try undo.restore(into: context)
        let back = try XCTUnwrap(try all(context).first)
        XCTAssertEqual(back.uid, uid)
        XCTAssertEqual(back.date.timeIntervalSince1970, date.timeIntervalSince1970, accuracy: 1)
        XCTAssertEqual(back.photo, Data([1, 2, 3]))
        XCTAssertEqual(back.cutout, Data([4, 5]))
        XCTAssertTrue(back.cutoutTried)
        XCTAssertEqual(back.water, "Bergfluss")
        XCTAssertEqual(back.note, "Notiz")
        XCTAssertEqual(back.lengthCm, 70)
        XCTAssertNil(undo.step)
        // Ein zweiter Tipp legt nichts doppelt an.
        try undo.restore(into: context)
        XCTAssertEqual(try all(context).count, 1)
    }

    /// Der zweite Tipp auf „Löschen“ liest den gelöschten Fang nicht mehr und lässt „Rückgängig“ stehen.
    func testSecondDeleteDoesNothing() throws {
        let container = try self.container(), context = container.mainContext, undo = CatchUndo()
        let item = make(day(18, 6))
        context.insert(item)
        try context.save()
        try undo.delete(item, from: context)
        let step = try XCTUnwrap(undo.step?.id)
        try undo.delete(item, from: context)
        XCTAssertEqual(undo.step?.id, step)
        try undo.restore(into: context)
        XCTAssertEqual(try all(context).count, 1)
    }

    func testFailuresLoseNothing() throws {
        let container = try self.container(), context = container.mainContext, undo = CatchUndo()
        let item = make(day(18, 6))
        context.insert(item)
        try context.save()
        XCTAssertThrowsError(try undo.delete(item, from: context) { _ in throw SaveError() })
        XCTAssertNil(undo.step)
        XCTAssertEqual(try all(context).count, 1)

        let kept = try XCTUnwrap(try all(context).first)
        try undo.delete(kept, from: context)
        XCTAssertThrowsError(try undo.restore(into: context) { _ in throw SaveError() })
        XCTAssertNotNil(undo.step, "„Rückgängig“ bleibt stehen")
        try undo.restore(into: context)
        XCTAssertEqual(try all(context).count, 1)
    }

    func testOnlyItsOwnStepExpires() throws {
        let container = try self.container(), context = container.mainContext, undo = CatchUndo()
        let items = [make(day(18, 6)), make(day(19, 6))]
        items.forEach { context.insert($0) }
        try context.save()
        try undo.delete(items[0], from: context)
        let first = try XCTUnwrap(undo.step?.id)
        try undo.delete(items[1], from: context)
        undo.forget(first)
        XCTAssertNotNil(undo.step)
        undo.forget()
        XCTAssertNil(undo.step)
    }
}
