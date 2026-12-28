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

    func testSealPhotoIsOfferedWithTheRestAndKeepsTheList() {
        var reading = LabelReading.empty
        reading.readable = .partial
        XCTAssertTrue(RestPhoto.offersSeal(reading))
        reading.seals = [Seal(label: "V-Label", kind: .vegan)]
        XCTAssertFalse(RestPhoto.offersSeal(reading), "Siegel schon gesehen")
        reading.seals = []
        reading.readable = .full
        XCTAssertFalse(RestPhoto.offersSeal(reading), "nur dort, wo auch „Rest fotografieren“ steht")

        let scan = AppRecipe.scanConfig(rest: true, seal: true)
        XCTAssertFalse(scan.autoAnalyzeAfterFirstShot, "nach der Liste folgt gleich das Siegel")
        XCTAssertEqual(scan.extraShots.map(\.title), [T("scan.extra.seal")])
        XCTAssertEqual(scan.tips.first, T("scan.seal.tip"))
        XCTAssertTrue(scan.isFreeOfCharge)
    }
}
