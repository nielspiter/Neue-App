import XCTest
import PhotoCore
@testable import Zutatenklar

/// Funktionsmessung 28.12.2026, FM1 und FM2.
@MainActor
final class Fm12Tests: XCTestCase {
    func testTheFirstPhotoIsAnalysedAtOnceAndExtrasStayAvailable() {
        for rest in [false, true] {
            let scan = AppRecipe.scanConfig(rest: rest)
            XCTAssertTrue(scan.autoAnalyzeAfterFirstShot)
            XCTAssertEqual(scan.extraShots.count, 2, "Rest- und Siegelfoto bleiben freiwillig möglich")
        }
    }

    func testTheFirstCheckButtonOpensTheCamera() {
        let core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
        core.wantsImmediateScan = false
        var wantedWhenContinuing = false
        PlanView.startFirstCheck(core) { wantedWhenContinuing = core.wantsImmediateScan }
        XCTAssertTrue(wantedWhenContinuing, "Der Wunsch steht schon, wenn die Hauptseite erscheint")
    }
}
