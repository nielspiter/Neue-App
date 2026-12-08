import XCTest
@testable import Wiederwert

/// WW-0132: „Alle prüfen“ sagt Fortschritt und Ende für VoiceOver an.
final class WW0132AllCheckAnnounceTests: XCTestCase {
    func testFortschrittMitNamen() {
        let text = AllCheck.announcement(position: 1, count: 4, checked: 1, title: "Jacke")
        XCTAssertTrue(text.contains("2") && text.contains("4") && text.contains("Jacke"), text)
    }

    func testEnde() {
        XCTAssertEqual(AllCheck.announcement(position: 4, count: 4, checked: 3, title: nil), T("allcheck.done.many", 3))
        XCTAssertEqual(AllCheck.announcement(position: 1, count: 1, checked: 1, title: nil), T("allcheck.done.one"))
    }

    func testAnsageImAblauf() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/AllCheckSheet.swift")
        XCTAssertTrue(try String(contentsOf: url, encoding: .utf8).contains("Announce.say(AllCheck.announcement("))
    }
}
