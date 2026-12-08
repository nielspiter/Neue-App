import XCTest
@testable import Wiederwert

/// WW-0135: Fehler-Hinweis im Stapel still (schon auf der Fehlerseite gesagt); „Grenze erreicht“ nach dem Erscheinen angesagt.
final class WW0135AnnounceRestTests: XCTestCase {
    private func source(_ name: String) throws -> String {
        try String(contentsOf: URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/\(name)"), encoding: .utf8)
    }

    func testStellen() throws {
        XCTAssertTrue(try source("StackView.swift").contains("QuietNoticeCard(notice: failureNotice, announces: false, onAction: onFailureNotice)"))
        let root = try source("RootView.swift")
        XCTAssertTrue(root.contains("QuietNoticeCard(notice: notice, announces: false, onAction: { _ in onStack() })"))
        XCTAssertTrue(root.contains(".onAppear { Announce.sayAfterTransition(Announce.noticeText(notice)) }"))
    }
}
