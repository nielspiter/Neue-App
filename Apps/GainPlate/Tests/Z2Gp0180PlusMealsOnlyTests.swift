import XCTest
@testable import GainPlate

/// GP-0180 (GainPlate · Masterplan Nr. 1, E13): Plus-Blatt nur Mahlzeiten; Training auf „Fortschritt“, Gewicht dort schon.
final class Z2Gp0180PlusMealsOnlyTests: XCTestCase {
    private func defaults(stage2: Bool, newSurface: Bool = true) -> UserDefaults {
        let d = UserDefaults(suiteName: "z2gp0180-" + UUID().uuidString)!
        d.set(newSurface, forKey: NewSurface.defaultsKey)
        d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    func testPlusSheetOnlyMeals() {
        let all = NewEntryChoice.visible(exerciseOffered: true, weightOffered: true)
        XCTAssertEqual(Z2PlusSheet.tiles(from: all), [.photo, .barcode, .search, .saved])
        XCTAssertEqual(Z2PlusSheet.rows(from: all), [])
        XCTAssertEqual(Set(Z2PlusSheet.movedOut), [.training, .weight])
    }

    func testTrainingCardOnlyStage2AndWhereOffered() {
        XCTAssertTrue(Z2TrainingEntry.isOn(defaults: defaults(stage2: true)))
        XCTAssertFalse(Z2TrainingEntry.isOn(defaults: defaults(stage2: false)))
        XCTAssertFalse(Z2TrainingEntry.isOn(defaults: defaults(stage2: true, newSurface: false)))
        XCTAssertTrue(Z2TrainingEntry.shows(on: true, gate: .normal))
        XCTAssertFalse(Z2TrainingEntry.shows(on: false, gate: .normal))
        for state in GateState.allCombinations {
            XCTAssertEqual(Z2TrainingEntry.shows(on: true, gate: state), ExerciseRules.showsSection(state), state.refreshKey)
        }
        XCTAssertFalse(Z2TrainingEntry.shows(on: true, gate: .protectionCase))
    }

    func testTextsInBothLanguages() throws {
        for lang in ["de", "en"] {
            let bundle = Bundle(for: PlanStore.self)
            let path = try XCTUnwrap(bundle.path(forResource: lang, ofType: "lproj"))
            let table = try XCTUnwrap(Bundle(path: path))
            for key in Z2TrainingEntry.keys {
                XCTAssertNotEqual(table.localizedString(forKey: key, value: "__fehlt__", table: nil), "__fehlt__", "\(key) \(lang)")
            }
        }
    }
}
