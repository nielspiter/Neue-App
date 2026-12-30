import SwiftUI
import XCTest
@testable import PhotoCore

/// Eine abgebrochene Neuauswertung oder Rückfrage lässt das alte Ergebnis stehen.
@MainActor
final class CancelReanalysisTests: XCTestCase {
    private typealias Flow = ScanFlowView<Int, EmptyView>

    private let kept = Flow.Kept(images: [], output: 5, corrections: ["Marke": "A"], question: nil, reanalysesLeft: 2)

    func testCancelledReanalysisReturnsToTheOldResult() {
        guard case .result(_, let output) = Flow.phaseAfterCancel(isReanalysis: true, kept: kept) else { return XCTFail("altes Ergebnis verloren") }
        XCTAssertEqual(output, 5)
    }

    func testCancelledFirstAnalysisGoesToTheCamera() {
        for old in [nil, kept] {
            guard case .capture = Flow.phaseAfterCancel(isReanalysis: false, kept: old) else { return XCTFail("neues Foto zeigt ein altes Ergebnis") }
        }
        guard case .capture = Flow.phaseAfterCancel(isReanalysis: true, kept: nil) else { return XCTFail("kein Ergebnis zum Zurückkehren") }
    }
}
