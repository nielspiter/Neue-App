import XCTest
import SwiftData
import PhotoCore
@testable import Habgut

/// Rückgängig nach dem Löschen, gregorianische Daten und die Dauer des Signaturmoments.
@MainActor
final class UndoAndDatesTests: XCTestCase {
    private func container() throws -> ModelContainer {
        try ModelContainer(for: Room.self, Item.self, ItemPhoto.self, RoomPhoto.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    func testDeletedItemComesBackWithPhotosAndReceipt() throws {
        let context = ModelContext(try container())
        let room = Room(kind: .living)
        context.insert(room)
        let item = Item(name: "Fernseher", category: .electronics)
        item.photo = Data([1])
        context.insert(item)
        item.room = room
        let extra = ItemPhoto(data: Data([2]))
        context.insert(extra)
        extra.item = item
        item.setReceipt([Data([3])])
        item.ownNewValue = 900
        try context.save()

        let record = BackupFile.ItemRecord(item)
        context.delete(item)
        try context.save()
        XCTAssertTrue(try context.fetch(FetchDescriptor<Item>()).isEmpty)

        record.reinsert(into: room, context: context)
        try context.save()
        let back = try XCTUnwrap(try context.fetch(FetchDescriptor<Item>()).first)
        XCTAssertEqual(back.id, record.id)
        XCTAssertEqual(back.name, "Fernseher")
        XCTAssertEqual(back.room?.id, room.id)
        XCTAssertEqual(back.allPhotos, [Data([1]), Data([2])])
        XCTAssertEqual(back.receiptPages, [Data([3])])
        XCTAssertEqual(back.ownNewValue, 900)
    }

    func testDatesStayGregorianOnIslamicDevice() throws {
        let gregorian = Calendar(identifier: .gregorian)
        let day = try XCTUnwrap(gregorian.date(from: DateComponents(year: 2026, month: 12, day: 30, hour: 12)))
        let islamic = Calendar(identifier: .islamicUmmAlQura)
        XCTAssertTrue(day.formatted(Date.FormatStyle.app(.long, device: islamic)).contains("2026"))
        XCTAssertTrue(day.formatted(Date.FormatStyle.app(.numeric, device: islamic)).contains("2026"))
    }

    /// Zwei Mondjahre wären rund 22 Tage zu kurz.
    func testWarrantyRunsTwoSolarYears() throws {
        let gregorian = Calendar(identifier: .gregorian)
        let bought = try XCTUnwrap(gregorian.date(from: DateComponents(year: 2025, month: 3, day: 14, hour: 12)))
        let calendar = TextLanguage.calendar(device: Calendar(identifier: .islamicUmmAlQura))
        let until = Item.suggestedWarranty(from: bought, calendar: calendar)
        XCTAssertEqual(gregorian.dateComponents([.year, .month, .day], from: until), DateComponents(year: 2027, month: 3, day: 14))
    }

    /// Letztes Möbel inklusive Einblendung (0,32 s) nach höchstens einer Sekunde.
    func testRoomFillsWithinOneSecond() {
        for count in [1, 2, 5, 20, 200] {
            let total = RoomDoneView.arrivalStep(count: count) * Double(count - 1) + 0.32
            XCTAssertLessThanOrEqual(total, 1.001, "\(count)")
        }
    }
}
