import XCTest
import SwiftUI
@testable import PhotoCore

/// Eigene Bezahlseite einer App (`\.paywallPage`): ohne Angabe bleibt alles wie bisher.
final class PaywallPageTests: XCTestCase {
    func testWithoutOwnPageTheCorePaywallStays() {
        XCTAssertNil(EnvironmentValues().paywallPage)
    }

    func testOwnPageReceivesTheCloseAction() {
        var values = EnvironmentValues()
        var closed = 0
        var stored: (() -> Void)?
        values.paywallPage = { onClose in
            stored = onClose
            return AnyView(EmptyView())
        }
        _ = values.paywallPage?({ closed += 1 })
        stored?()
        XCTAssertEqual(closed, 1)
    }

    /// `accentInk` ist freiwillig: Ohne Angabe bleibt die Akzentfarbe überall, wie sie war.
    func testReadableAccentFallsBackToAccent() {
        var theme = Theme(accent: .yellow, accentSecondary: .yellow)
        XCTAssertEqual(theme.readableAccent, theme.accent)
        theme.accentInk = .black
        XCTAssertEqual(theme.readableAccent, .black)
        XCTAssertEqual(theme.accent, .yellow)
    }
}
