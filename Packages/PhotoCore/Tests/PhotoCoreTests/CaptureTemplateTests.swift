import XCTest
@testable import PhotoCore

/// Vorlage und Wasserwaage in der Kamera: ohne Angabe der App bleibt alles wie bisher.
@MainActor
final class CaptureTemplateTests: XCTestCase {
    private let tilted = LevelReading(gravityX: 0.07, y: -0.99, z: -0.05)

    func testDefaultsStayAsBefore() {
        let config = ScanFlowConfig(title: "t", tips: [], analyzingSteps: [])
        XCTAssertEqual(config.referenceOpacity, 0.35)
        XCTAssertNil(config.levelText)
        XCTAssertEqual(LevelGuide.text(for: tilted, own: nil), L("capture.level.tilt", 4))
        XCTAssertEqual(LevelGuide.text(for: LevelReading(gravityX: 0, y: -1, z: 0), own: nil), L("capture.level.ok"))
    }

    func testAppCanNameTheDirection() {
        XCTAssertEqual(LevelGuide.text(for: tilted, own: { $0.roll > 0 ? "links" : "rechts" }), "links")
        XCTAssertEqual(LevelGuide.text(for: tilted, own: { _ in nil }), L("capture.level.tilt", 4), "ohne eigenen Text gilt der des Kerns")
    }
}
