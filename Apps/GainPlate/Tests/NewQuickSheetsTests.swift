import XCTest
@testable import GainPlate

/// Paket P14: Rechenlogik der schlanken Blätter „Training“ und „Gewicht“.
final class NewQuickSheetsTests: XCTestCase {
    func testKindsAreExistingKinds() {
        XCTAssertFalse(NewQuickSheetsLogic.trainingKinds.isEmpty)
        XCTAssertLessThanOrEqual(NewQuickSheetsLogic.trainingKinds.count, ExerciseKind.allCases.count)
        for kind in NewQuickSheetsLogic.trainingKinds { XCTAssertTrue(ExerciseKind.allCases.contains(kind)) }
    }

    func testMinutesAreClampedAndStepped() {
        XCTAssertEqual(NewQuickSheetsLogic.clampedMinutes(0), 5)
        XCTAssertEqual(NewQuickSheetsLogic.clampedMinutes(32), 30)
        XCTAssertEqual(NewQuickSheetsLogic.clampedMinutes(600), 240)
    }

    func testKcalOnlyWhenRuleShowsIt() {
        XCTAssertNil(NewQuickSheetsLogic.shownKcal(kind: .running, intensity: .moderate, minutes: 30, weightKg: 70,
                                                   showsKcal: false))
        let shown = NewQuickSheetsLogic.shownKcal(kind: .running, intensity: .moderate, minutes: 30, weightKg: 70,
                                                  showsKcal: true)
        XCTAssertEqual(shown, Int(ExerciseMET.kcal(kind: .running, intensity: .moderate, minutes: 30, weightKg: 70).rounded()))
        XCTAssertGreaterThan(shown ?? 0, 0)
    }

    func testStoredKcalMatchesMET() {
        XCTAssertEqual(NewQuickSheetsLogic.storedKcal(kind: .cycling, intensity: .light, minutes: 45, weightKg: 80),
                       ExerciseMET.kcal(kind: .cycling, intensity: .light, minutes: 45, weightKg: 80))
    }

    func testInitialKgIsRoundedAndBounded() {
        XCTAssertEqual(NewQuickSheetsLogic.initialKg(72.3), 72.5)
        XCTAssertEqual(NewQuickSheetsLogic.initialKg(10), 35)
        XCTAssertEqual(NewQuickSheetsLogic.initialKg(500), 200)
        XCTAssertEqual(NewQuickSheetsLogic.initialKg(.nan), 70)
    }

    func testPoundsRangeAndRoundTrip() {
        let range = NewQuickSheetsLogic.displayRange(.lb)
        XCTAssertEqual(range.lowerBound, 35 * Units.poundsPerKg, accuracy: 0.001)
        XCTAssertEqual(NewQuickSheetsLogic.clampedDisplay(1000, .lb), range.upperBound)
        let kg = NewQuickSheetsLogic.kgToStore(display: 160.0, .lb)
        XCTAssertEqual(kg * Units.poundsPerKg, 160.0, accuracy: 0.001)
        XCTAssertEqual(NewQuickSheetsLogic.kgToStore(display: 72.46, .kg), 72.5)
        XCTAssertEqual(NewQuickSheetsLogic.kgToStore(display: 5, .kg), 35)
    }

    func testDateIsNeverInTheFuture() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertEqual(NewQuickSheetsLogic.clampedDate(now.addingTimeInterval(86_400), now: now), now)
        let past = now.addingTimeInterval(-86_400)
        XCTAssertEqual(NewQuickSheetsLogic.clampedDate(past, now: now), past)
    }

    func testStringsExistInBothLanguages() throws {
        for language in ["de", "en"] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                    subdirectory: nil, localization: language))
            let table = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String])
            for key in ["np14.training.title", "np14.training.duration", "np14.training.kcal", "np14.weight.title",
                        "np14.weight.less", "np14.weight.more", "np14.save", "np14.cancel"] {
                XCTAssertFalse((table[key] ?? "").isEmpty, "\(language) fehlt: \(key)")
            }
        }
    }

    /// D52: eigener Wert ersetzt den Richtwert, begrenzt auf 0 bis 1500 kcal.
    func testManualKcalCapped() {
        XCTAssertEqual(NewQuickSheetsLogic.savedKcal(estimate: 210, manual: nil), 210)
        XCTAssertEqual(NewQuickSheetsLogic.savedKcal(estimate: 210, manual: 350), 350)
        XCTAssertEqual(NewQuickSheetsLogic.savedKcal(estimate: 210, manual: 9000), 1500)
        XCTAssertEqual(NewQuickSheetsLogic.savedKcal(estimate: 210, manual: -5), 0)
    }
}
