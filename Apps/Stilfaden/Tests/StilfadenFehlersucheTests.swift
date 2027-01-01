import SwiftData
import UIKit
import UserNotifications
import XCTest
import PhotoCore
@testable import Stilfaden

/// Fehlersuche 1.1.2027.
@MainActor
final class StilfadenFehlersucheTests: XCTestCase {
    func testRemindersAreShownWhileTheAppIsOpen() {
        XCTAssertTrue(UNUserNotificationCenter.current().delegate is OpenAppReminders)
    }

    /// Excel liest Zellen, die mit = + - @ beginnen, als Formel.
    func testNamesNeverBecomeFormulas() {
        let names = ["=1+1", "-Jeans", "+Gr. 38", "@Zara"]
        let rows = names.map { ClosetExport.Row(name: $0, category: "Oberteil", color: "Weiß", price: nil, wears: 0, lastWorn: nil) }
        let lines = ClosetExport.csv(rows).components(separatedBy: "\n").dropFirst()
        XCTAssertEqual(lines.map { String($0.prefix(while: { $0 != ";" })) }, names.map { "'" + $0 })
    }

    /// Foto gewählt und das Teil gelöscht, während das Foto noch freigestellt wurde.
    func testLatePhotoIsNotWrittenToADeletedPiece() throws {
        let container = try ModelContainer(for: Garment.self, Look.self, WearEvent.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let piece = Garment(name: "Hemd", category: .top, colorName: "Weiß", colorHex: "#FFFFFF")
        context.insert(piece)
        try context.save()
        XCTAssertTrue(piece.store(photo: Data([1]), in: context))
        XCTAssertEqual(piece.photo, Data([1]))
        context.delete(piece)
        try context.save()
        XCTAssertFalse(piece.store(photo: Data([2]), in: context))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Garment>()), 0)
    }

    /// Kachel und Tag müssen mit demselben Kalender gerechnet sein, auch wenn das iPhone einen islamischen führt.
    func testMonthDayMatchesItsTile() {
        var device = Calendar(identifier: .islamicUmmAlQura)
        device.timeZone = TimeZone(identifier: "Asia/Riyadh") ?? .current
        let calendar = TextLanguage.calendar(device: device)
        let month = calendar.date(from: DateComponents(year: 2027, month: 4, day: 15, hour: 12)) ?? .now
        XCTAssertEqual(WearCalendar.layout(for: month, calendar: calendar).count, 30)
        let day = calendar.dateComponents([.year, .month, .day], from: WearCalendar.date(12, in: month, calendar: calendar))
        XCTAssertEqual([day.year, day.month, day.day], [2027, 4, 12])
    }
}
