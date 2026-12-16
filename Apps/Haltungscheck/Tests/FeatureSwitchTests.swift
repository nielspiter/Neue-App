import XCTest
import PhotoCore
@testable import Haltungscheck

/// Version 1.0 erscheint ohne KI-Foto-Prüfung (Entscheidung 16.12.2026, `Sources/Features.swift`).
/// Prüft, dass der Schalter aus ist, die Regel mit dem Startargument stimmt und das Abo nicht mit KI-Checks wirbt.
@MainActor
final class FeatureSwitchTests: XCTestCase {
    func testReleaseSwitchIsOffForVersion1() {
        XCTAssertFalse(Features.aiPhotoCheckRelease)
        // Ohne `-featureAIPhoto YES` (Tests starten ohne dieses Startargument) ist die Foto-Prüfung nicht verfügbar.
        XCTAssertFalse(Features.aiPhotoCheck)
    }

    func testRuleOnlyOnWithSwitchOrOverride() {
        let suite = "setfolio.tests.features"
        guard let defaults = UserDefaults(suiteName: suite) else { return XCTFail("UserDefaults fehlt") }
        defaults.removePersistentDomain(forName: suite)
        defer { defaults.removePersistentDomain(forName: suite) }

        XCTAssertFalse(Features.isOn(releaseSwitch: false, defaults: defaults))
        XCTAssertTrue(Features.isOn(releaseSwitch: true, defaults: defaults))
        defaults.set(true, forKey: Features.overrideKey)
        XCTAssertTrue(Features.isOn(releaseSwitch: false, defaults: defaults))
    }

    func testNoFreeAIChecksWithoutPhotoCheck() {
        // Kein Gratis-Zähler „Auswertungen“ im Kern, und der Preis-Hinweis im Fragebogen nennt mehr Routinen und Übungen.
        XCTAssertEqual(AppRecipe.config.freeScans, 0)
        XCTAssertNotNil(AppRecipe.kernTexts["onboarding.price.nofree"])
        XCTAssertNotNil(AppRecipe.kernTexts["onboarding.price.nofree.trial"])
        XCTAssertNotNil(AppRecipe.kernTexts["onboarding.price.nofree.unknown"])
    }

    func testPaywallSellsNoAIChecksWithoutPhotoCheck() {
        let off = AppRecipe.paywallBenefits(aiPhotoCheck: false).map(\.systemImage)
        XCTAssertFalse(off.contains("angle"))
        // Was das Abo weiter freischaltet: mehr Routinen, mehr eigene Übungen.
        XCTAssertTrue(off.contains("list.bullet.rectangle.fill"))
        XCTAssertTrue(off.contains("dumbbell.fill"))

        let on = AppRecipe.paywallBenefits(aiPhotoCheck: true).map(\.systemImage)
        XCTAssertTrue(on.contains("angle"))

        let content = AppRecipe.paywall()
        XCTAssertFalse(content.benefits.contains { $0.systemImage == "angle" })
        XCTAssertEqual(content.headline, T("paywall.headline.diary"))
    }
}
