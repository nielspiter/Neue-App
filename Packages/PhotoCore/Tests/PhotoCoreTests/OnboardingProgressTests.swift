import XCTest
import SwiftUI
@testable import PhotoCore

/// Fortschritt im Fragebogen, wenn eine App danach noch eigene Seiten zeigt.
final class OnboardingProgressTests: XCTestCase {
    func testWithoutExtraStepsNothingChanges() {
        XCTAssertEqual(OnboardingFlow.progress(index: 0, questions: 4, extra: 0), 0.25)
        XCTAssertEqual(OnboardingFlow.progress(index: 3, questions: 4, extra: 0), 1)
        XCTAssertEqual(OnboardingFlow.progress(index: 0, questions: 0, extra: 0), 0)
        XCTAssertEqual(Theme(accent: .blue, accentSecondary: .blue).onboardingExtraSteps, 0)
        XCTAssertNil(Theme(accent: .blue, accentSecondary: .blue).onboardingStepColor)
    }

    func testExtraStepsCount() {
        XCTAssertEqual(OnboardingFlow.progress(index: 1, questions: 2, extra: 1), 2.0 / 3, accuracy: 0.0001)
        XCTAssertEqual(OnboardingFlow.progress(index: 0, questions: 1, extra: -3), 1)
    }

    /// Der Platz für den Zurück-Knopf fällt nur auf der ersten Seite weg, und nur wenn die App es einschaltet.
    func testBackSlot() {
        XCTAssertFalse(Theme(accent: .blue, accentSecondary: .blue).onboardingAligned)
        XCTAssertTrue(OnboardingFlow.reservesBack(index: 0, isAligned: false))
        XCTAssertFalse(OnboardingFlow.reservesBack(index: 0, isAligned: true))
        XCTAssertTrue(OnboardingFlow.reservesBack(index: 1, isAligned: true))
    }

    /// Ohne eigene Angabe bleibt die Knopfhöhe, wie sie war.
    func testPrimaryButtonHeight() {
        var theme = Theme(accent: .blue, accentSecondary: .blue)
        XCTAssertEqual(theme.premiumButtonHeight, PremiumMetrics.buttonHeight)
        theme.buttonArrow = true
        XCTAssertEqual(theme.premiumButtonHeight, 66)
        theme.primaryButtonHeight = 56
        XCTAssertEqual(theme.premiumButtonHeight, 56)
    }
}
