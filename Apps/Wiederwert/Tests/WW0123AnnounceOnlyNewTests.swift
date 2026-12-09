import XCTest
@testable import Wiederwert

/// WW-0123: VoiceOver sagt nur neu entstehende Hinweise an; dauernde Karten bleiben still; Fortschritt nach dem Wechsel.
final class WW0123AnnounceOnlyNewTests: XCTestCase {
    private func source(_ name: String) throws -> String {
        try String(contentsOf: URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/\(name)"), encoding: .utf8)
    }

    func testDauerndeKartenStill() throws {
        let stack = try source("StackView.swift")
        XCTAssertTrue(stack.contains("QuietNoticeCard(notice: .firstStart(), announces: false"))
        XCTAssertTrue(stack.contains("surfaced: true, announces: false, onAction: { _ in opened = item }"), "Ladenhüter")
        XCTAssertTrue(try source("OtherViews.swift").contains("QuietNoticeCard(notice: .noEarnings(), announces: false"))
        XCTAssertTrue(try source("Quiet.swift").contains("guard announces else { return }"))  // WW-0170: still bleibt still, auch bei Rückkehr-Ansagen
        XCTAssertTrue(try source("Quiet.swift").contains("ReturnSpeech.hold("))
    }

    func testFehlerWerdenWeiterAngesagt() throws {
        let stack = try source("StackView.swift")
        // WW-0135: Den Fehler sagt die Fehlerseite des Ablaufs; die Karte im Stapel bleibt still.
        XCTAssertTrue(stack.contains("QuietNoticeCard(notice: failureNotice, announces: false, onAction: onFailureNotice)"))
        XCTAssertTrue(try source("ItemPhotosCard.swift").contains("QuietNoticeCard(notice: failedNotice, surfaced: true)"),
                      "neu entstehende Fehler: Standard = ansagen")
    }

    func testFortschrittNachDemWechsel() throws {
        XCTAssertGreaterThan(Announce.transitionDelay, 0.3)
        XCTAssertTrue(try source("BoerseBoardSheet.swift").contains("Announce.sayAfterTransition(T(\"board.progress\""))
    }
}
