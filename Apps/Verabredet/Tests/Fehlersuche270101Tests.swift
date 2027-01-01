import UserNotifications
import XCTest
@testable import Verabredet

/// Fehlersuche 1.1.2027.
@MainActor
final class Fehlersuche270101Tests: XCTestCase {
    /// Die Rückmelde-Erinnerung kommt auch, während die App offen ist.
    func testReminderShowsWhileTheAppIsOpen() {
        XCTAssertTrue(UNUserNotificationCenter.current().delegate is OpenAppReminders)
    }

    /// Lassen sich die Fotos nicht löschen, erfährt es die App.
    func testPhotosThatCannotBeDeletedAreReported() throws {
        let base = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let photos = base.appendingPathComponent("Profilfotos", isDirectory: true)
        try FileManager.default.createDirectory(at: photos, withIntermediateDirectories: true)
        defer {
            try? FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: base.path)
            try? FileManager.default.removeItem(at: base)
        }
        try FileManager.default.setAttributes([.posixPermissions: 0o555], ofItemAtPath: base.path)
        XCTAssertFalse(PhotoStore.deleteAll(in: photos))
        try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: base.path)
        XCTAssertTrue(PhotoStore.deleteAll(in: photos))
    }

    /// „09.30 - 11.00“ galt als Rufnummer, und der Plan ließ sich nicht veröffentlichen.
    func testTimeRangeWithDotsIsNoPhoneNumber() {
        for text in ["Brunch 09.30 - 11.00 Uhr", "Frühstück von 08.30-10.00", "Kaffee, 9.00-10.30."] {
            XCTAssertNil(TextGuard.problem(in: text), text)
        }
        for text in ["06.76.12.34.56", "0664 12.34-12.34", "+43 01.23-12.34", "01.23-12.34 567"] {
            XCTAssertEqual(TextGuard.problem(in: text), .contact, text)
        }
    }
}
