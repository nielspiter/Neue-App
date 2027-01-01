import SwiftData
import UIKit
import UserNotifications
import XCTest
import PhotoCore
@testable import Farbsaison

/// Fehlersuche 1.1.2027.
@MainActor
final class FarbsaisonFehlersucheTests: XCTestCase {
    private var container: ModelContainer!
    private var context: ModelContext { container.mainContext }

    override func setUp() async throws {
        container = try ModelContainer(for: TypeReading.self, CheckedItem.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func all() throws -> [TypeReading] {
        try context.fetch(FetchDescriptor<TypeReading>(sortBy: [SortDescriptor(\.date, order: .reverse)]))
    }

    func testRemindersAreShownWhileTheAppIsOpen() {
        XCTAssertTrue(UNUserNotificationCenter.current().delegate is OpenAppReminders)
    }

    /// „Erinnere mich“ angetippt, dann „Das bin nicht ich“: Ohne Selfie gibt es kein zweites zu bestätigen.
    func testRemovingTheOnlySelfieCancelsItsReminder() throws {
        var cancelled = 0
        let only = try XCTUnwrap(SelfieLog.record(.example, photoHash: "a", imageHash: "a", readings: [], context: context))
        XCTAssertTrue(SelfieLog.remove(only, selfie: nil, readings: try all(), context: context, cancelReminder: { cancelled += 1 }))
        XCTAssertEqual(cancelled, 1)

        let first = try XCTUnwrap(SelfieLog.record(.example, photoHash: "b", imageHash: "b", readings: [], context: context))
        first.reading.date = Date(timeIntervalSinceNow: -172_800)
        let second = try XCTUnwrap(SelfieLog.record(.example, photoHash: "c", imageHash: "c", readings: try all(), context: context))
        XCTAssertTrue(SelfieLog.remove(second, selfie: nil, readings: try all(), context: context, cancelReminder: { cancelled += 1 }))
        XCTAssertEqual(cancelled, 1, "das eigene Selfie bleibt, seine Erinnerung auch")
    }

    /// Foto gewählt, und während es noch lädt, den neuesten Eintrag gelöscht: Es landet beim nächsten, nicht im gelöschten.
    func testLatePhotoSkipsADeletedReading() throws {
        let old = TypeReading(manual: .softAutumn)
        old.date = Date(timeIntervalSinceNow: -86_400)
        let new = TypeReading(manual: .softAutumn)
        context.insert(old)
        context.insert(new)
        try context.save()
        let before = try all()
        context.delete(new)
        try context.save()
        let image = UIGraphicsImageRenderer(size: CGSize(width: 8, height: 8)).image { $0.fill(CGRect(x: 0, y: 0, width: 8, height: 8)) }
        XCTAssertTrue(DrapePhoto.store(image, readings: before, context: context))
        XCTAssertNotNil(try all().first?.photo)
    }
}
