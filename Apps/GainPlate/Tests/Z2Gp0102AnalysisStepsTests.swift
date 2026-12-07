import XCTest
@testable import GainPlate

/// GP-0102 (D272): Foto-Analyse läuft in Stufe 2: drei ruhige Schritte, keine Prozentzahl, Abbrechen, ohne bewegte Anzeige
/// bei „Bewegung reduzieren“.
final class Z2Gp0102AnalysisStepsTests: XCTestCase {
    private func defaults(stage2: Bool?, newSurface: Bool = true) -> UserDefaults {
        let name = "z2gp0102-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: name)!
        d.removePersistentDomain(forName: name)
        if let stage2 { d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey) }
        d.set(newSurface, forKey: NewSurface.defaultsKey)
        return d
    }

    func testStage2HasThreeStepsInOrder() {
        XCTAssertEqual(Z2AnalysisSteps.Step.allCases, [.recognize, .amounts, .nutrients])
        XCTAssertEqual(Z2AnalysisSteps.coreStepKeys(stage2: true).count, 3)
    }

    func testStage1KeepsItsFourSteps() {
        XCTAssertEqual(Z2AnalysisSteps.coreStepKeys(stage2: false), ["scan.step.1", "scan.step.2", "scan.step.3", "scan.step.4"])
    }

    func testStageComesFromSurfaceStyle() {
        XCTAssertTrue(Z2AnalysisSteps.isOn(defaults: defaults(stage2: true)))
        XCTAssertFalse(Z2AnalysisSteps.isOn(defaults: defaults(stage2: false)))
        XCTAssertFalse(Z2AnalysisSteps.isOn(defaults: defaults(stage2: true, newSurface: false)))
    }

    func testNoPercentAndReduceMotionStopsSpinning() {
        XCTAssertFalse(Z2AnalysisSteps.showsPercent)
        XCTAssertFalse(Z2AnalysisSteps.spins(reduceMotion: true))
        XCTAssertTrue(Z2AnalysisSteps.spins(reduceMotion: false))
    }

    func testCancelIsBigEnough() {
        XCTAssertGreaterThanOrEqual(Z2AnalysisSteps.cancelMinHeight, 44)
    }

    func testTextsExistInGermanAndEnglish() {
        for key in Z2AnalysisSteps.Step.allCases.map(\.titleKey) + ["z2.analysis.cancel"] {
            XCTAssertNotEqual(T(key), key, key)
        }
    }

    func testNoPercentSignInStepTexts() {
        for step in Z2AnalysisSteps.Step.allCases { XCTAssertFalse(T(step.titleKey).contains("%")) }
    }
}
