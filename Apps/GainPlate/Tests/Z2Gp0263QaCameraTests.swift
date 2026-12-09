import XCTest
@testable import GainPlate

/// GP-0263: Mit `-qaShutter YES` (nur Debug) gilt die Kamera als erlaubt, damit der UI-Test im Simulator zum Auslöser kommt.
final class Z2Gp0263QaCameraTests: XCTestCase {
    func testQaShutterAllowsCameraOnlyInDebugSource() throws {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let source = try String(contentsOf: app.appendingPathComponent("Sources/Booking.swift"), encoding: .utf8)
        let range = try XCTUnwrap(source.range(of: "if UserDefaults.standard.bool(forKey: \"qaShutter\") { return .allowed }"))
        let before = source[..<range.lowerBound]
        let debugOpen = try XCTUnwrap(before.range(of: "#if DEBUG", options: .backwards))
        XCTAssertNil(before[debugOpen.upperBound...].range(of: "#endif"), "Der QA-Schalter muss innerhalb von #if DEBUG stehen")
    }

    func testWithoutSwitchTheRealRuleStays() {
        XCTAssertEqual(CameraGate.photoStart(access: .denied, canEstimate: true), .cameraOff)
        XCTAssertEqual(CameraGate.photoStart(access: .allowed, canEstimate: true), .open)
    }
}
