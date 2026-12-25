import XCTest
@testable import GainPlate

/// GP-0131 (Inventar Nr. 49, 51, 52, 53): Plus-Kacheln für Training, Weg „Kalorien selbst eintragen“, Stärke-Schieber,
/// Minutenfeld und Stift im Ergebnis – nur Stufe 2, im Schutzfall ohne eigene kcal-Zahl.
final class Z2Gp0131TrainingTests: XCTestCase {
    private func defaults(stage2: Bool, newSurface: Bool = true) -> UserDefaults {
        let d = UserDefaults(suiteName: "z2gp0131a-" + UUID().uuidString)!
        d.set(newSurface, forKey: NewSurface.defaultsKey)
        d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    func testOnlyStage2OfNewSurface() {
        XCTAssertTrue(Z2TrainingModes.isOn(defaults: defaults(stage2: true)))
        XCTAssertFalse(Z2TrainingModes.isOn(defaults: defaults(stage2: false)))
        XCTAssertFalse(Z2TrainingModes.isOn(defaults: defaults(stage2: true, newSurface: false)))
    }

    func testPlusSheetTrainingIsATile() {
        let all = NewEntryChoice.visible(exerciseOffered: true, weightOffered: true)
        // GP-0180 (Masterplan Nr. 1, E13): Training nicht mehr im Plus-Blatt, sondern auf „Fortschritt“.
        XCTAssertFalse(Z2PlusSheet.tiles(from: all).contains(.training))
        XCTAssertTrue(Z2PlusSheet.movedOut.contains(.training))
        // Schutzfall: Training und Gewicht werden nicht angeboten, also auch keine Kachel.
        let protected = NewEntryChoice.visible(exerciseOffered: false, weightOffered: false)
        XCTAssertFalse(Z2PlusSheet.tiles(from: protected).contains(.training))
        XCTAssertFalse(Z2PlusSheet.tiles(from: protected).contains(.weight))
    }

    func testManualModeOnlyWithNumbers() {
        XCTAssertEqual(Z2TrainingModes.modes(showsKcal: true), [.timed, .manual])
        XCTAssertEqual(Z2TrainingModes.modes(showsKcal: false), [.timed])
        // Die Regel dahinter: im Schutzfall und zahlenarm keine kcal.
        XCTAssertFalse(ExerciseRules.showsKcal(GateState(protection: true)))
        XCTAssertFalse(ExerciseRules.showsKcal(GateState(fewNumbersChosen: true)))
    }

    func testIntensitySlider() {
        XCTAssertEqual(Z2TrainingModes.intensity(slider: 0), .light)
        XCTAssertEqual(Z2TrainingModes.intensity(slider: 0.6), .moderate)
        XCTAssertEqual(Z2TrainingModes.intensity(slider: 2), .vigorous)
        XCTAssertEqual(Z2TrainingModes.intensity(slider: 9), .vigorous)
        XCTAssertEqual(Z2TrainingModes.intensity(slider: -3), .light)
        XCTAssertEqual(Z2TrainingModes.intensity(slider: .nan), .moderate)
        for i in ExerciseIntensity.allCases {
            XCTAssertEqual(Z2TrainingModes.intensity(slider: Z2TrainingModes.slider(i)), i)
        }
    }

    func testMinutesField() {
        XCTAssertNil(Z2TrainingModes.minutes(field: nil))
        XCTAssertNil(Z2TrainingModes.minutes(field: 0))
        XCTAssertEqual(Z2TrainingModes.minutes(field: 42), 40)
        XCTAssertEqual(Z2TrainingModes.minutes(field: 1), NewQuickSheetsLogic.minMinutes)
        XCTAssertEqual(Z2TrainingModes.minutes(field: 900), NewQuickSheetsLogic.maxMinutes)
    }

    func testManualKcal() {
        XCTAssertNil(Z2TrainingModes.manualKcal(nil))
        XCTAssertNil(Z2TrainingModes.manualKcal(0))
        XCTAssertEqual(Z2TrainingModes.manualKcal(320), 320)
        XCTAssertEqual(Z2TrainingModes.manualKcal(99_999), Double(NewQuickSheetsLogic.maxManualKcal))
        XCTAssertFalse(Z2TrainingModes.canSave(mode: .manual, manual: nil))
        XCTAssertTrue(Z2TrainingModes.canSave(mode: .manual, manual: 200))
        XCTAssertTrue(Z2TrainingModes.canSave(mode: .timed, manual: nil))
        XCTAssertEqual(Z2TrainingModes.savedKcal(mode: .timed, estimate: 180, manual: 400), 180)
        XCTAssertEqual(Z2TrainingModes.savedKcal(mode: .manual, estimate: 180, manual: 400), 400)
    }

    func testEditAfterSaving() {
        XCTAssertNil(Z2TrainingModes.editedKcal(nil, current: 250))
        XCTAssertNil(Z2TrainingModes.editedKcal(0, current: 250))
        XCTAssertNil(Z2TrainingModes.editedKcal(250, current: 249.6), "unverändert")
        XCTAssertEqual(Z2TrainingModes.editedKcal(300, current: 250), 300)
        XCTAssertEqual(Z2TrainingModes.editedKcal(5000, current: 250), Double(NewQuickSheetsLogic.maxManualKcal))
    }

    func testTapTargets() {
        XCTAssertGreaterThanOrEqual(Z2TrainingModes.minTap, 44)
    }

    func testTextsInBothLanguages() throws {
        for language in ["de", "en"] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                    subdirectory: nil, localization: language), language)
            let table = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
            for key in Z2TrainingModes.keys {
                let text = try XCTUnwrap(table[key], "\(language): \(key)")
                XCTAssertFalse(text.isEmpty, "\(language): \(key)")
                XCTAssertFalse(text.contains("ca."), "\(language): \(key) – kein zusätzliches „ca.“")
            }
        }
    }
}
