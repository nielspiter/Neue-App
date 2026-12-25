import SwiftUI
import XCTest
@testable import PhotoCore

/// Ruhiger Kamera-Aufbau und eigene Bezahlseite (Kartenwert): additiv, ohne Angabe bleibt alles wie bisher.
final class CaptureFaceTests: XCTestCase {
    func testDefaultsKeepTheClassicScreens() {
        XCTAssertNil(ScanFlowConfig(title: "t", tips: [], analyzingSteps: []).captureFace)
        XCTAssertNil(EnvironmentValues().paywallPage)
    }

    func testCardOutlineKeepsTheCardRatioAndStaysInside() {
        let face = CaptureFace(outline: .card, freeWord: "gratis")
        for size in [CGSize(width: 393, height: 548), CGSize(width: 375, height: 380), CGSize(width: 430, height: 620)] {
            let outline = face.outlineSize(in: size)
            XCTAssertEqual(outline.width / outline.height, 63.0 / 88, accuracy: 0.001)
            XCTAssertLessThanOrEqual(outline.width, size.width - 84 + 0.01)
            XCTAssertLessThanOrEqual(outline.height, size.height - 130 + 0.01)
        }
    }

    func testCoinOutlineIsRound() {
        let outline = CaptureFace(outline: .circle, freeWord: "gratis").outlineSize(in: CGSize(width: 393, height: 548))
        XCTAssertEqual(outline.width, outline.height)
    }

    /// Ohne Angabe bleiben die vier Striche und die bloße Zahl; beides lässt sich einzeln ändern.
    func testFocusAndFreeCountAreOptional() {
        let plain = CaptureFace(outline: .card, freeWord: "gratis")
        XCTAssertFalse(plain.dimsOutside)
        XCTAssertNil(plain.freeCount)
        let own = CaptureFace(outline: .card, freeWord: "gratis", freeCount: { "Noch \($0)" }, dimsOutside: true)
        XCTAssertTrue(own.dimsOutside)
        XCTAssertEqual(own.freeCount?(1), "Noch 1")
    }

    func testModesKeepOrderAndAction() {
        var tapped = ""
        let face = CaptureFace(outline: .card, modes: [
            .init(title: "Karte", isOn: true) { tapped = "card" },
            .init(title: "Münze", isOn: false) { tapped = "coin" }
        ], freeWord: "gratis")
        let config = ScanFlowConfig(title: "t", tips: [], analyzingSteps: [], captureFace: face)
        XCTAssertEqual(config.captureFace?.modes.map(\.title), ["Karte", "Münze"])
        config.captureFace?.modes[1].action()
        XCTAssertEqual(tapped, "coin")
    }

    @MainActor
    func testOwnPaywallPageReceivesClose() {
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
