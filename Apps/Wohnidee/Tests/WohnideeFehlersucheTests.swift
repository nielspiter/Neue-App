import SwiftData
import XCTest
import PhotoCore
@testable import Wohnidee

/// Fehlersuche 1.1.2027.
@MainActor
final class WohnideeFehlersucheTests: XCTestCase {
    /// Foto gewählt, und während es noch lädt, den Raum gelöscht.
    func testLatePhotoIsNotWrittenToADeletedRoom() throws {
        let container = try ModelContainer(for: SavedRoom.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let room = SavedRoom.manual(name: "Flur", kind: "living", budget: 500, photo: nil)
        context.insert(room)
        try context.save()
        XCTAssertTrue(room.attach(photo: Data([1]), isAfter: false))
        XCTAssertTrue(room.attach(photo: Data([2]), isAfter: true))
        XCTAssertEqual(room.photo, Data([1]))
        XCTAssertEqual(room.afterPhoto, Data([2]))
        context.delete(room)
        try context.save()
        XCTAssertFalse(room.attach(photo: Data([3]), isAfter: false))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<SavedRoom>()), 0)
    }
}
