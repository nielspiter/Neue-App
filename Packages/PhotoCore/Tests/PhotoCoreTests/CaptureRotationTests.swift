import XCTest
@testable import PhotoCore

/// Quer gehaltenes Gerät: Das Foto muss aufrecht ankommen. Hochformat bleibt, wie es war.
final class CaptureRotationTests: XCTestCase {
    func testPhoneTurnsOnlyWhenHeldSideways() {
        XCTAssertEqual(CaptureRotation.angle(horizon: 0, usual: 90, isPad: false), 0)
        XCTAssertEqual(CaptureRotation.angle(horizon: 180, usual: 90, isPad: false), 180)
        XCTAssertEqual(CaptureRotation.angle(horizon: 90, usual: 90, isPad: false), 90)
        XCTAssertEqual(CaptureRotation.angle(horizon: 270, usual: 90, isPad: false), 90, "Auf dem Kopf wie bisher")
    }

    /// Nach einem Querfoto muss das nächste Hochformat wieder den üblichen Winkel haben.
    func testPortraitAfterSidewaysIsUsualAgain() {
        for usual: CGFloat in [0, 90] {
            XCTAssertEqual(CaptureRotation.angle(horizon: 90, usual: usual, isPad: false), usual)
            XCTAssertEqual(CaptureRotation.angle(horizon: nil, usual: usual, isPad: false), usual)
        }
    }

    func testPadAlwaysFollowsTheDevice() {
        for angle: CGFloat in [0, 90, 180, 270] { XCTAssertEqual(CaptureRotation.angle(horizon: angle, usual: 90, isPad: true), angle) }
        XCTAssertEqual(CaptureRotation.angle(horizon: nil, usual: 90, isPad: true), 90)
    }

    func testMeasuringDistanceKeepsPortraitOnThePhone() {
        XCTAssertEqual(CaptureRotation.angle(horizon: 0, usual: 90, isPad: false, keepsPortrait: true), 90)
        XCTAssertEqual(CaptureRotation.angle(horizon: 0, usual: 90, isPad: true, keepsPortrait: true), 0)
    }
}
