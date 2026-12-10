import XCTest
@testable import Wiederwert

/// WW-0265: „Alle Daten löschen“ sagt geplante Ladenhüter-Mitteilungen ab, bevor die Teile gelöscht werden.
final class WW0265DeleteAllRemindersTests: XCTestCase {
    private func source(_ path: String) throws -> String {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        guard let text = try? String(contentsOf: app.appendingPathComponent(path), encoding: .utf8) else {
            throw XCTSkip("Quelltext nicht lesbar: \(path)")
        }
        return text
    }

    func testAbsagenVorDemLoeschen() throws {
        let views = try source("Sources/Views/OtherViews.swift")
        let cancel = try XCTUnwrap(views.range(of: "Reminders.cancel(all.map { Selling.staleReminderID(for: $0.id) })\n        try? context.delete(model: ClosetItem.self)"))
        let start = try XCTUnwrap(views.range(of: "private func deleteAll() {"))
        XCTAssertLessThan(start.lowerBound, cancel.lowerBound)
    }
}
