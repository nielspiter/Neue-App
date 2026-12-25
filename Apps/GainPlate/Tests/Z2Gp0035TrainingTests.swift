import XCTest
@testable import GainPlate

/// GP-0035 (D206, Nr. 24, D155 Nr. 3): Ergebniszeile, Reihenfolge der häufigen Arten, Dauer-Schnellwahl.
final class Z2Gp0035TrainingTests: XCTestCase {
    private func table(_ language: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                subdirectory: nil, localization: language), language)
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
    }

    func testDurationChoices() {
        XCTAssertEqual(Stage2Training.durationChoices, [15, 30, 45, 60, 90])
        for m in Stage2Training.durationChoices {
            XCTAssertEqual(NewQuickSheetsLogic.clampedMinutes(m), m, "Schnellwahl muss im erlaubten Raster liegen")
            XCTAssertTrue(Stage2Training.isQuickChoice(m))
        }
        XCTAssertFalse(Stage2Training.isQuickChoice(20))
    }

    func testButtonsAtLeast44() {
        XCTAssertGreaterThanOrEqual(Stage2Training.minButtonHeight, 44)
        XCTAssertEqual(Stage2Training.bigButtonCount, 3)
    }

    func testNoHistoryKeepsFixedOrder() {
        XCTAssertEqual(Stage2Training.orderedKinds(history: []), NewQuickSheetsLogic.trainingKinds)
        XCTAssertEqual(Stage2Training.bigKinds(history: []), [.walking, .running, .cycling])
    }

    func testFrequentKindsComeFirstTiesKeepFixedOrder() {
        let history = ["strength", "strength", "strength", "swimming", "swimming", "workout", "workout"]
        let ordered = Stage2Training.orderedKinds(history: history)
        XCTAssertEqual(Array(ordered.prefix(3)), [.strength, .swimming, .workout])
        XCTAssertEqual(Array(ordered.dropFirst(3)), [.walking, .running, .cycling, .other])
        XCTAssertEqual(Stage2Training.bigKinds(history: history), [.strength, .swimming, .workout])
        XCTAssertEqual(Stage2Training.otherKinds(history: history), [.walking, .running, .cycling, .other])
    }

    func testOrderIsCompleteAndIgnoresUnknownKinds() {
        let ordered = Stage2Training.orderedKinds(history: ["kite", "yoga", "other", "other"])
        XCTAssertEqual(Set(ordered), Set(NewQuickSheetsLogic.trainingKinds))
        XCTAssertEqual(ordered.count, NewQuickSheetsLogic.trainingKinds.count)
        XCTAssertEqual(ordered.first, .other)
    }

    func testResultKeys() {
        XCTAssertEqual(Stage2Training.resultKey(kcal: 250, changesTarget: false), "s2.training.result")
        XCTAssertEqual(Stage2Training.resultKey(kcal: nil, changesTarget: false), "s2.training.resultNoNumber")
        // Würde Bewegung das Ziel ändern, darf der Satz „bleibt gleich“ nie erscheinen.
        XCTAssertEqual(Stage2Training.resultKey(kcal: 250, changesTarget: true), "np14.training.kcal")
        XCTAssertNil(Stage2Training.resultKey(kcal: nil, changesTarget: true))
    }

    func testSentenceMatchesCodeRule() {
        XCTAssertFalse(ExerciseRules.changesDailyTarget, "Der Satz „Tagesziel bleibt gleich“ gilt nur, solange das stimmt")
    }

    func testResultLineText() throws {
        let line = try XCTUnwrap(Stage2Training.resultLine(kcal: 250, changesTarget: false))
        XCTAssertTrue(line.contains("250"))
        XCTAssertNil(Stage2Training.resultLine(kcal: nil, changesTarget: true))
        XCTAssertNotNil(Stage2Training.resultLine(kcal: nil, changesTarget: false))
    }

    func testStringsExistInGermanAndEnglishWithoutPromises() throws {
        for language in ["de", "en"] {
            let t = try table(language)
            for key in ["s2.training.result", "s2.training.resultNoNumber", "s2.training.otherKinds"] {
                XCTAssertFalse((t[key] ?? "").isEmpty, "\(language): \(key)")
            }
            XCTAssertTrue((t["s2.training.result"] ?? "").contains("%d"), language)
        }
        XCTAssertTrue(try table("de")["s2.training.result"]!.hasPrefix("Etwa"))
    }

    func testGatingFollowsFactoryDefaultAndStoredChoice() {
        let d = UserDefaults(suiteName: "gp0035-\(UUID().uuidString)")!
        d.set(true, forKey: NewSurface.defaultsKey)
        // Ohne gespeicherte Wahl gilt der Ab-Werk-Wert.
        XCTAssertTrue(Stage2Training.isActive(defaults: d, fallback: true))
        XCTAssertFalse(Stage2Training.isActive(defaults: d, fallback: false))
        // Gespeicherte Wahl gewinnt.
        d.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(Stage2Training.isActive(defaults: d, fallback: true))
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(Stage2Training.isActive(defaults: d, fallback: false))
    }
}
