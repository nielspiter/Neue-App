import XCTest
@testable import PhotoCore

/// Belegfotos (Messlatte): eigener Datenschutz-Satz an der Kamera ist opt-in; Startschalter wirken nur mit Argument.
final class ShotProofTests: XCTestCase {
    func testPrivacyLineIsOptInAndKeptAsGiven() {
        let plain = ScanFlowConfig(title: "t", tips: [], analyzingSteps: [])
        XCTAssertNil(plain.capturePrivacyLine)
        let own = ScanFlowConfig(title: "t", tips: [], analyzingSteps: [], capturePrivacyLine: "Eigener Satz")
        XCTAssertEqual(own.capturePrivacyLine, "Eigener Satz")
    }

    func testShotSwitchesAreOffWithoutLaunchArguments() {
        XCTAssertFalse(UserDefaults.standard.bool(forKey: "shotCameraPreview"))
        XCTAssertFalse(UserDefaults.standard.bool(forKey: "shotCorrect"))
        XCTAssertNotEqual(UserDefaults.standard.string(forKey: "shotScrollTo"), "subscription")
    }
}
