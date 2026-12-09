import XCTest
@testable import Wiederwert

/// WW-0123/0180: VoiceOver sagt nur neu entstehende Hinweise an; dauernde Karten bleiben still; Fortschritt nach dem Wechsel.
/// Das Verhalten steht als reine Regel (`NoticeSpeech`, `BoerseBoard.progressText`) und wird mit Ein- und Ausgabe geprüft.
final class WW0123AnnounceOnlyNewTests: XCTestCase {
    private let notice = QuietNotice(title: "Titel", body: "Satz.", actionTitle: "OK", action: .dismiss)

    func testStillWennNichtAnsagen() {
        XCTAssertEqual(NoticeSpeech.decide(notice: notice, announces: false), .silent)
        var later = notice
        later.speaksOnReturn = true
        XCTAssertEqual(NoticeSpeech.decide(notice: later, announces: false), .silent, "still bleibt still, auch bei Rückkehr-Ansagen")
    }

    func testNeuerHinweisSofortOderBeiRueckkehr() {
        XCTAssertEqual(NoticeSpeech.decide(notice: notice, announces: true), .now("Titel. Satz."))
        var later = notice
        later.speaksOnReturn = true
        XCTAssertEqual(NoticeSpeech.decide(notice: later, announces: true), .onReturn("Titel. Satz."))
        let empty = QuietNotice(title: "", body: "", actionTitle: "", action: .dismiss)
        XCTAssertEqual(NoticeSpeech.decide(notice: empty, announces: true), .silent)
    }

    func testFortschrittNachDemWechsel() {
        XCTAssertGreaterThan(Announce.transitionDelay, 0.3)
        XCTAssertEqual(BoerseBoard.progressText(position: 1, total: 5), T("board.progress", 2, 5))
    }

    /// Verdrahtung (bewusst als Quelltext-Prüfung, weil kein UI-Rundgang VoiceOver hört): Welche Karten `announces: false`
    /// setzen, ist eine Entscheidung an der Aufrufstelle, nicht in einer Regel.
    func testVerdrahtungDauernderKarten() throws {
        func source(_ name: String) throws -> String {
            try String(contentsOf: URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
                .appendingPathComponent("Sources/Views/\(name)"), encoding: .utf8)
        }
        let stack = try source("StackView.swift")
        XCTAssertTrue(stack.contains("QuietNoticeCard(notice: .firstStart(), announces: false"), "leerer Stapel")
        XCTAssertTrue(stack.contains("surfaced: true, announces: false, onAction: { _ in opened = item }"), "Ladenhüter")
        XCTAssertTrue(stack.contains("QuietNoticeCard(notice: failureNotice, announces: false, onAction: onFailureNotice)"),
                      "Fehler sagt die Fehlerseite an, die Karte im Stapel bleibt still (WW-0135)")
        XCTAssertTrue(try source("OtherViews.swift").contains("QuietNoticeCard(notice: .noEarnings(), announces: false"))
    }
}
