import XCTest
import PhotoCore
@testable import Wortlaut

/// Neue Gestaltung (`LookVariant.bold`): der Schalter und die Lage der Röhre auf der Bezahlseite.
final class LookVariantTests: XCTestCase {
    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
    }

    /// Auf jedem Bildschirm bleibt die Röhre im Seitenrand, und das graue Stück endet vor dem Bogen.
    func testPipeStaysInsideTheMargins() {
        for width in [320, 375, 393, 440] as [CGFloat] {
            for (runs, lane, gap) in [(3, 44, 36), (3, 40, 28), (2, 44, 32), (2, 32, 14)] as [(Int, CGFloat, CGFloat)] {
                let pipe = PipeLayout(runs: runs, lane: lane, gap: gap)
                let outer = pipe.right(width) + pipe.bend + lane / 2
                XCTAssertEqual(outer, width - AppRecipe.margin, accuracy: 0.01)
                XCTAssertEqual(pipe.left() - pipe.bend - lane / 2, AppRecipe.margin, accuracy: 0.01)
                XCTAssertLessThanOrEqual(pipe.freeEnd(width), pipe.right(width))
                XCTAssertGreaterThan(pipe.right(width) - pipe.left(), 100, "Platz für „Mit Plus unbegrenzt“")
                XCTAssertEqual(pipe.middle(runs - 1) + lane / 2, pipe.height, accuracy: 0.01)
            }
        }
    }
}
