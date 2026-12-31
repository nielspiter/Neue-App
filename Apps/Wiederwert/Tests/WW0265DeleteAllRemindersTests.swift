import XCTest
@testable import Wiederwert

/// WW-0265: „Alle Daten löschen“ sagt geplante Ladenhüter-Mitteilungen ab. Zuerst müssen die Teile wirklich gelöscht sein: Scheitert das,
/// bleibt alles, auch die Erinnerungen.
final class WW0265DeleteAllRemindersTests: XCTestCase {
    private func source(_ path: String) throws -> String {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        guard let text = try? String(contentsOf: app.appendingPathComponent(path), encoding: .utf8) else {
            throw XCTSkip("Quelltext nicht lesbar: \(path)")
        }
        return text
    }

    func testAbsagenErstNachGelungenemLoeschen() throws {
        let views = try source("Sources/Views/OtherViews.swift")
        let start = try XCTUnwrap(views.range(of: "private func deleteAll() {"))
        let delete = try XCTUnwrap(views.range(of: "try store.delete(model: ClosetItem.self)", range: start.upperBound..<views.endIndex))
        let clear = try XCTUnwrap(views.range(of: "DataReset.clearNotifications()", range: start.upperBound..<views.endIndex))
        XCTAssertLessThan(delete.lowerBound, clear.lowerBound)
        XCTAssertFalse(views.contains("try? context.delete(model:"), "kein stilles Löschen")
    }

    /// Die Absage läuft genau einmal über die eingesetzte Funktion (Standard: alle geplanten und zugestellten entfernen).
    func testAbsageFunktion() throws {
        var calls = 0
        DataReset.clearNotifications { calls += 1 }
        XCTAssertEqual(calls, 1)
        let reset = try source("Sources/DataReset.swift")
        XCTAssertTrue(reset.contains("center.removePendingNotificationRequests(withIdentifiers: DataReset.removable(requests.map(\\.identifier)))"))
        XCTAssertTrue(reset.contains("center.removeAllDeliveredNotifications()"))
    }

    /// Alle geplanten Mitteilungen gehen, nur die versprochene Test-Ende-Erinnerung der Bezahlseite bleibt.
    func testTestErinnerungBleibt() {
        XCTAssertEqual(DataReset.removable(["stale-1", "core.trial", "other"]), ["stale-1", "other"])
        XCTAssertEqual(DataReset.removable(["core.trial"]), [])
    }

    /// Die Kennung stimmt mit der des Kerns überein (sonst ginge die Test-Erinnerung doch verloren).
    func testKennungWieImKern() throws {
        let core = try source("../../Packages/PhotoCore/Sources/PhotoCore/Shell/Reminders.swift")
        XCTAssertTrue(core.contains("UNNotificationRequest(identifier: \"core.trial\""))
    }
}
