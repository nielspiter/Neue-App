import XCTest
import SwiftUI
@testable import PhotoCore

/// Eigene Kamera-Seite einer App (`\.capturePage`): ohne Angabe bleibt alles wie bisher.
final class CapturePageTests: XCTestCase {
    func testWithoutOwnPageTheCoreCameraStays() {
        XCTAssertNil(EnvironmentValues().capturePage)
    }

    func testOwnPageReceivesTheCoreActions() {
        var shots = 0
        var closed = 0
        var received: CapturePageContext?
        var values = EnvironmentValues()
        values.capturePage = { context in
            received = context
            return AnyView(EmptyView())
        }
        let context = CapturePageContext(
            preview: AnyView(EmptyView()), title: "Titel", isReady: true, loadFailed: false, freeScansLeft: 3, privacyText: "Satz",
            libraryItem: .constant(nil), wantsMoreShots: nil, shoot: { shots += 1 }, switchCamera: {}, close: { closed += 1 }
        )
        _ = values.capturePage?(context)
        received?.shoot()
        received?.close()
        XCTAssertEqual(shots, 1)
        XCTAssertEqual(closed, 1)
        XCTAssertEqual(received?.privacyText, "Satz")
    }
}
