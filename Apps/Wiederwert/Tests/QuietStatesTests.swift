import XCTest
import PhotoCore
@testable import Wiederwert

/// Paket WW-0019: leere Zustände und Fehlerzustände der nahen Fassung, auf Logik-Ebene geprüft:
/// Zu jedem Zustand gibt es Text (nicht der Schlüssel selbst) und einen Knopf, der weiterführt.
final class QuietStatesTests: XCTestCase {
    private func assertHasText(_ notice: QuietNotice, file: StaticString = #filePath, line: UInt = #line) {
        for text in [notice.title, notice.body, notice.actionTitle] {
            XCTAssertFalse(text.isEmpty, file: file, line: line)
            XCTAssertFalse(text.hasPrefix("quiet."), "Übersetzung fehlt: \(text)", file: file, line: line)
            XCTAssertFalse(text.hasPrefix("stack."), "Übersetzung fehlt: \(text)", file: file, line: line)
        }
    }

    /// Erster Start ohne Teile: Text da, der Knopf öffnet die Kamera.
    func testFirstStartHasTextAndLeadsToScan() {
        let notice = QuietNotice.firstStart()
        assertHasText(notice)
        XCTAssertEqual(notice.action, .scan)
    }

    func testNoEarningsHasTextAndLeadsToScan() {
        let notice = QuietNotice.noEarnings()
        assertHasText(notice)
        XCTAssertEqual(notice.action, .scan)
    }

    /// Kein Netz: eigener Text, nächster Schritt ist ein neues Foto.
    func testOfflineLeadsToScan() throws {
        let notice = try XCTUnwrap(QuietNotice.failure(.offline))
        assertHasText(notice)
        XCTAssertEqual(notice.action, .scan)
        XCTAssertEqual(notice.title, T("quiet.offline.title"))
    }

    /// Fehlgeschlagene Auswertung (kurze Störung, unlesbare Antwort): neues Foto.
    func testFailedAnalysisLeadsToScan() throws {
        for error in [AnalysisError.server(retryable: true), .unreadable, .notConfigured] {
            let notice = try XCTUnwrap(QuietNotice.failure(error))
            assertHasText(notice)
            XCTAssertEqual(notice.action, .scan)
            XCTAssertEqual(notice.title, T("quiet.failed.title"))
        }
    }

    /// Pause oder Dienstfehler: nichts zu tun außer später; der Knopf schließt nur den Hinweis.
    func testPausedOrBlockedOnlyDismisses() throws {
        for error in [AnalysisError.paused, .rateLimited, .server(retryable: false)] {
            let notice = try XCTUnwrap(QuietNotice.failure(error))
            assertHasText(notice)
            XCTAssertEqual(notice.action, .dismiss)
            XCTAssertEqual(notice.title, T("quiet.paused.title"))
        }
    }

    /// Fehlende Zustimmung fragt der Kern selbst; die App legt keinen zweiten Hinweis darüber.
    func testMissingConsentHasNoNotice() {
        XCTAssertNil(QuietNotice.failure(.consentMissing))
    }

    /// Ruhig und ehrlich: kein Druck, kein Versprechen, keine Zahl im Text.
    func testNoticesStayCalm() throws {
        let all = [QuietNotice.firstStart(), .noEarnings()]
            + [AnalysisError.offline, .paused, .unreadable].compactMap { QuietNotice.failure($0) }
        for notice in all {
            let text = (notice.title + " " + notice.body).lowercased()
            XCTAssertFalse(text.contains("!"), text)
            XCTAssertFalse(text.contains("garant"), text)
            XCTAssertFalse(text.contains("sofort"), text)
        }
    }
}
