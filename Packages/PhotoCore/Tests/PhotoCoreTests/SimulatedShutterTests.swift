import XCTest
@testable import PhotoCore

/// KERN-QA-Auslöser: `-qaShutter YES` macht den Auslöser im Simulator ohne Kamera bedienbar (nur Debug).
final class SimulatedShutterTests: XCTestCase {
    private let key = "qaShutter"

    override func tearDown() {
        UserDefaults.standard.removeObject(forKey: key)
        super.tearDown()
    }

    func testOffWithoutLaunchArgument() {
        UserDefaults.standard.removeObject(forKey: key)
        XCTAssertFalse(QA.simulatedShutter)
        // Ohne Schalter bleibt die Kamera wie heute: vor dem Start unbekannt, nicht bereit.
        XCTAssertEqual(CameraModel().status, .unknown)
    }

    func testShutterIsReadyAndCaptureReturnsTheSampleShot() {
        UserDefaults.standard.set(true, forKey: key)
        #if DEBUG
        XCTAssertTrue(QA.simulatedShutter)
        let camera = CameraModel()
        camera.start()
        XCTAssertEqual(camera.status, .ready)
        let done = expectation(description: "Foto")
        camera.capture { image, depth in
            XCTAssertNotNil(image)
            XCTAssertNil(depth)
            done.fulfill()
        }
        wait(for: [done], timeout: 2)
        #else
        XCTAssertFalse(QA.simulatedShutter, "In Release-Bauten nie aktiv")
        #endif
    }
}
