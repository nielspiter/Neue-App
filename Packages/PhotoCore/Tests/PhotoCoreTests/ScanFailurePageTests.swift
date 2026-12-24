import XCTest
import SwiftUI
@testable import PhotoCore

/// Eigene Fehlerseite der App (`ScanFlowConfig.failurePage`): freiwillig, ohne sie bleibt alles wie bisher.
@MainActor
final class ScanFailurePageTests: XCTestCase {
    private func page(_ reason: ScanFailure.Reason, retry: @escaping () -> Void = {}) -> ScanFailurePage {
        let image = ImagePrep.placeholder(color: .gray, size: CGSize(width: 20, height: 20))
        let failure = ScanFailure(captureID: UUID(), images: [image], reason: reason, userDescription: "")
        return ScanFailurePage(failure: failure, retry: retry, retake: {}, close: {})
    }

    func testNoOwnPageByDefault() {
        XCTAssertNil(ScanFlowConfig(title: "t", tips: [], analyzingSteps: []).failurePage)
        var seen: [ScanFailure.Reason] = []
        let config = ScanFlowConfig(title: "t", tips: [], analyzingSteps: [], failurePage: { page in
            seen.append(page.failure.reason)
            return AnyView(EmptyView())
        })
        _ = config.failurePage?(page(.analysis(.offline)))
        XCTAssertEqual(seen, [.analysis(.offline)])
    }

    func testRetryOnlyWhereItCanHelp() {
        var retried = 0
        page(.analysis(.offline), retry: { retried += 1 }).retry?()
        XCTAssertEqual(retried, 1)
        XCTAssertNotNil(page(.analysis(.server(retryable: true))).retry)
        XCTAssertNil(page(.analysis(.notConfigured)).retry)
        XCTAssertNil(page(.rejected(ScanRejection(tip: "Näher heran."))).retry)
    }
}
