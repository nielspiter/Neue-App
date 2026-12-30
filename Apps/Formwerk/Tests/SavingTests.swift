import SwiftData
import UIKit
import XCTest
import PhotoCore
@testable import Formwerk

/// Speichern scheitert nicht still, Umzug alter Fotos ganz oder gar nicht, Doppeltipp, gregorianische Datumsanzeige.
@MainActor
final class SavingTests: XCTestCase {
    private struct Full: Error {}

    private func memory() throws -> ModelContext {
        let configuration = ModelConfiguration(schema: FormStore.schema, isStoredInMemoryOnly: true)
        return ModelContext(try ModelContainer(for: FormStore.schema, configurations: [configuration]))
    }

    override func tearDown() async throws {
        SaveNotice.shared.isShown = false
    }

    func testAFailedSaveIsToldAndUndone() throws {
        let context = try memory()
        context.insert(BodyMeasure(weightKg: 80))
        XCTAssertFalse(context.keep(by: { _ in throw Full() }))
        XCTAssertTrue(SaveNotice.shared.isShown)
        XCTAssertEqual(try context.fetch(FetchDescriptor<BodyMeasure>()).count, 0)
    }

    func testADeleteThatCannotBeSavedKeepsThePhotos() throws {
        let context = try memory()
        try CheckInStore.add(images: [ExampleBody.room(size: CGSize(width: 300, height: 400))], outline: nil, analysis: nil, in: context)
        let checkIn = try XCTUnwrap(context.fetch(FetchDescriptor<CheckIn>()).first)
        let name = checkIn.photoFile
        defer { PhotoVault.remove([name]) }
        CheckInStore.delete(checkIn, in: context, saving: { _ in throw Full() })
        XCTAssertNotNil(PhotoVault.load(name))
        XCTAssertEqual(try context.fetch(FetchDescriptor<CheckIn>()).count, 1)
    }

    func testOldPhotosMoveAllOrNone() {
        var removed: [String] = []
        var count = 0
        let none = CheckInStore.moveOut([Data([1]), Data([2])], save: { _ in
            count += 1
            if count == 2 { throw Full() }
            return "eins.jpg"
        }, remove: { removed = $0 })
        XCTAssertNil(none)
        XCTAssertEqual(removed, ["eins.jpg"])
        XCTAssertEqual(CheckInStore.moveOut([Data([1])], save: { _ in "a.jpg" }, remove: { _ in }), ["a.jpg"])
    }

    func testDoubleTapLogsOneWorkout() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertFalse(Workout.isDoubleTap(last: nil, now: now))
        XCTAssertTrue(Workout.isDoubleTap(last: now.addingTimeInterval(-0.4), now: now))
        XCTAssertFalse(Workout.isDoubleTap(last: now.addingTimeInterval(-60), now: now))
    }

    func testDatesAreShownGregorian() {
        XCTAssertEqual(Date.dayStyle.calendar.identifier, .gregorian)
    }
}
