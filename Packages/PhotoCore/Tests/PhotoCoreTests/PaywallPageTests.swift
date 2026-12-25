import XCTest
import SwiftUI
@testable import PhotoCore

/// Eigene Bezahlseite einer App (`\.paywallPage`): ohne Angabe bleibt alles wie bisher.
final class PaywallPageTests: XCTestCase {
    func testWithoutOwnPageTheCorePaywallStays() {
        XCTAssertNil(EnvironmentValues().paywallPage)
    }

    func testConsentHeroIsOptional() {
        var values = EnvironmentValues()
        XCTAssertNil(values.consentHero, "ohne Angabe bleibt die Zustimmung wie bisher")
        values.consentHero = AnyView(EmptyView())
        XCTAssertNotNil(values.consentHero)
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
}
