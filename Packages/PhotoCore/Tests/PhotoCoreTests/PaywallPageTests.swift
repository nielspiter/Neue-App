import SwiftUI
import XCTest
@testable import PhotoCore

/// Eigene Bezahlseite einer App: additiv, ohne Angabe bleibt die Seite des Kerns.
final class PaywallPageTests: XCTestCase {
    func testDefaultKeepsTheCorePaywall() {
        XCTAssertNil(EnvironmentValues().paywallPage)
    }

    func testOwnPageReceivesClose() {
        var isClosed = false
        var received: (() -> Void)?
        var environment = EnvironmentValues()
        environment.paywallPage = PaywallPage { close in
            let _ = (received = close)
            Text(verbatim: "eigene Seite")
        }
        _ = environment.paywallPage?.make { isClosed = true }
        received?()
        XCTAssertTrue(isClosed)
    }
}
