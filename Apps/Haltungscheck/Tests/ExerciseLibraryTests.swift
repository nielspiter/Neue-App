import XCTest
@testable import Haltungscheck

final class ExerciseLibraryTests: XCTestCase {
    func testAboutOneHundredTwentyExercisesWithUniqueIDs() {
        let ids = ExerciseLibrary.all.map(\.id)
        XCTAssertGreaterThanOrEqual(ids.count, 115)
        XCTAssertEqual(Set(ids).count, ids.count, "Kennungen müssen eindeutig sein")
    }

    func testNamesInBothLanguages() {
        for ex in ExerciseLibrary.all {
            XCTAssertFalse(ex.de.trimmingCharacters(in: .whitespaces).isEmpty, ex.id)
            XCTAssertFalse(ex.en.trimmingCharacters(in: .whitespaces).isEmpty, ex.id)
        }
        XCTAssertEqual(Set(ExerciseLibrary.all.map(\.de)).count, ExerciseLibrary.all.count, "deutsche Namen doppelt")
        XCTAssertEqual(Set(ExerciseLibrary.all.map(\.en)).count, ExerciseLibrary.all.count, "englische Namen doppelt")
    }

    func testEveryTechniqueExerciseIsInLibraryOnce() {
        for technique in Exercise.allCases {
            XCTAssertEqual(ExerciseLibrary.all.filter { $0.technique == technique }.count, 1, technique.rawValue)
        }
    }

    func testSearchBothLanguagesAndFilters() {
        XCTAssertEqual(ExerciseLibrary.search("kniebeuge").first?.id, "squat")
        XCTAssertTrue(ExerciseLibrary.search("bench").contains { $0.id == "bench_press" })
        XCTAssertTrue(ExerciseLibrary.search("rucken").contains { $0.id == "back_extension" }, "ohne Umlaut finden")
        XCTAssertTrue(ExerciseLibrary.search("", muscle: .chest).allSatisfy { $0.primary == .chest }, "nur Hauptmuskel")
        XCTAssertTrue(ExerciseLibrary.search("", equipment: .machine).allSatisfy { $0.equipment == .machine })
        XCTAssertEqual(ExerciseLibrary.search("").count, ExerciseLibrary.all.count)
        XCTAssertTrue(ExerciseLibrary.search("xyz kein treffer").isEmpty)
    }

    func testLookupAndLogKinds() {
        XCTAssertEqual(ExerciseLibrary.exercise(id: "plank")?.kind, .duration)
        XCTAssertNil(ExerciseLibrary.exercise(id: "gibt_es_nicht"))
        XCTAssertTrue(LogKind.weightReps.usesWeight && LogKind.weightReps.usesReps)
        XCTAssertFalse(LogKind.repsOnly.usesWeight)
        XCTAssertTrue(LogKind.distanceDuration.usesDistance && LogKind.distanceDuration.usesDuration)
    }

    func testEveryMuscleGroupExceptNoneHasExercises() {
        for muscle in MuscleGroup.allCases {
            XCTAssertFalse(ExerciseLibrary.search("", muscle: muscle).isEmpty, muscle.rawValue)
        }
    }
}
