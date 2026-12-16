import XCTest
@testable import Haltungscheck

/// Kurz-Anleitungen je Übung (SOLL.md 6b „Anleitungen“, Resources/<sprache>.lproj/Instructions.strings).
final class ExerciseHowToTests: XCTestCase {
    override func tearDown() {
        AppLanguage.chosen = ""
        super.tearDown()
    }

    func testEveryLibraryExerciseHasStepsInGermanAndEnglish() {
        for code in ["de", "en"] {
            AppLanguage.chosen = code
            XCTAssertEqual(AppLanguage.effective, code)
            for ex in ExerciseLibrary.all {
                let howTo = ExerciseHowTo.forLift(ex.id)
                XCTAssertNotNil(howTo, "keine Anleitung für \(ex.id) in \(code)")
                XCTAssertNotNil(ExerciseHowTo.text("lift.howto.\(ex.id).1", bundle: AppLanguage.bundle), "\(ex.id) Schritt 1 \(code)")
                XCTAssertGreaterThanOrEqual(howTo?.steps.count ?? 0, 3, "\(ex.id) \(code)")
                XCTAssertNotNil(howTo?.mistake, "\(ex.id) Fehler \(code)")
            }
        }
    }

    func testLanguagesShowDifferentTextAndSafetyOnlyWhereNeeded() {
        AppLanguage.chosen = "de"
        let german = ExerciseHowTo.forLift("deadlift")
        AppLanguage.chosen = "en"
        let english = ExerciseHowTo.forLift("deadlift")
        XCTAssertNotNil(german?.safety)
        XCTAssertNotNil(english?.safety)
        XCTAssertNotEqual(german?.steps.first, english?.steps.first)
        XCTAssertNil(ExerciseHowTo.forLift("lateral_raise")?.safety)
    }

    func testCustomAndUnknownExercisesHaveNoHowTo() {
        AppLanguage.chosen = "en"
        XCTAssertNil(ExerciseHowTo.forLift("custom.12345"))
        XCTAssertNil(ExerciseHowTo.forLift("gibt_es_nicht"))
        XCTAssertNil(ExerciseHowTo.text("lift.howto.gibt_es_nicht.1", bundle: AppLanguage.bundle))
    }
}
