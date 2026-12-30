import SwiftData
import XCTest
@testable import Farbsaison

/// Spitzenplan 30.12.2026: gregorianische Daten, ehrliches Merken, Rückgängig, Abbruch des Tücher-Tests.
@MainActor
final class SpitzenplanTests: XCTestCase {
    private var container: ModelContainer!
    private var context: ModelContext { container.mainContext }

    override func setUp() async throws {
        container = try ModelContainer(for: TypeReading.self, CheckedItem.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func items() throws -> [CheckedItem] {
        try context.fetch(FetchDescriptor<CheckedItem>(sortBy: [SortDescriptor(\.date, order: .reverse)]))
    }

    func testDatesStayGregorianOnDeviceWithIslamicCalendar() {
        let day = Date(timeIntervalSince1970: 1_797_000_000)
        let saudi = Locale(identifier: "en_SA@calendar=islamic-umalqura")
        XCTAssertTrue(day.shown(.dateTime.year(), locale: saudi).contains("2026"))
    }

    func testFailedSaveLeavesNothingBehind() throws {
        struct Full: Error {}
        context.insert(CheckedItem(color: 0x336699, thumbnail: nil))
        XCTAssertFalse(context.keep(by: { _ in throw Full() }))
        XCTAssertTrue(try items().isEmpty)
    }

    func testDeletedItemComesBackToItsPlace() throws {
        for (back, color) in [(0, 0x111111), (1, 0x222222), (2, 0x333333)] {
            let item = CheckedItem(color: UInt32(color), thumbnail: Data([UInt8(back)]))
            item.date = Date(timeIntervalSince1970: 1_797_000_000 - Double(back) * 86_400)
            context.insert(item)
        }
        XCTAssertTrue(context.keep())
        let middle = try items()[1]
        let backup = CheckedItemBackup(middle)
        context.delete(middle)
        XCTAssertTrue(context.keep())
        context.insert(backup.item())
        XCTAssertTrue(context.keep())
        XCTAssertEqual(try items().map(\.hexValue), [0x111111, 0x222222, 0x333333])
        XCTAssertEqual(try items()[1].thumbnail, Data([1]))
    }

    func testClosingAsksOnlyWhileTheTestIsRunning() {
        var test = DrapeTest()
        XCTAssertFalse(test.hasProgress)
        test.answer(0)
        XCTAssertTrue(test.hasProgress)
        for _ in 1..<DrapeTest.pairs.count { test.answer(nil) }
        XCTAssertFalse(test.hasProgress)
    }
}
