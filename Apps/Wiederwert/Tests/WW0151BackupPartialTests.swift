import XCTest
@testable import Wiederwert

/// WW-0151: Scheitert das Einlesen nach einigen gespeicherten Schritten, heißt die Meldung „Teilerfolg“, nicht „Fehler“.
final class WW0151BackupPartialTests: XCTestCase {
    private struct Full: Error {}

    func testTeilerfolgMitGespeichertenTeilen() {
        XCTAssertEqual(StackBackup.failure(after: Full(), saved: 40) as? StackBackup.Failure, .partial(saved: 40))
        XCTAssertTrue(StackBackup.failure(after: Full(), saved: 0) is Full, "nichts gespeichert: echter Fehler")
    }

    func testAbbruchImDrittenSchritt() {
        /// 8.12.2026, 12:00 UTC.
        let now = Date(timeIntervalSince1970: 1_796_731_200)
        let items = (0..<50).map { _ in ClosetItem(restoringID: UUID()) }
        let file = StackBackup.make(items, now: now)
        var commits = 0
        var saved = 0
        var pending = 0
        XCTAssertThrowsError(try StackBackup.restoreStreaming(file, existing: [], chunk: 20, insert: { _ in pending += 1 }, commit: {
            commits += 1
            if commits == 3 { throw Full() }
            saved += pending
            pending = 0
        }))
        XCTAssertEqual(saved, 40, "zwei Schritte zu je 20 sind gespeichert")
    }

    func testText() {
        XCTAssertNotEqual(T("backup.partial", 40), "backup.partial")
        XCTAssertTrue(T("backup.partial", 40).contains("40"))
    }
}
