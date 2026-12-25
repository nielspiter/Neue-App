import SwiftUI
import XCTest
@testable import PhotoCore

/// Eigene Kamera-Seite einer App (`ScanFlowConfig.capturePage`): ohne Angabe bleibt alles wie bisher.
final class OwnCapturePageTests: XCTestCase {
    func testStandardHasNoOwnPage() {
        XCTAssertNil(ScanFlowConfig(title: "t", tips: [], analyzingSteps: []).capturePage)
    }

    @MainActor
    func testOwnPageGetsBothCallbacks() {
        var config = ScanFlowConfig(title: "t", tips: [], analyzingSteps: [])
        config.capturePage = { submit, close in
            submit([UIImage(), UIImage()])
            close()
            return AnyView(EmptyView())
        }
        var count = 0
        var closed = false
        _ = config.capturePage?({ count = $0.count }, { closed = true })
        XCTAssertEqual(count, 2)
        XCTAssertTrue(closed)
    }
}
