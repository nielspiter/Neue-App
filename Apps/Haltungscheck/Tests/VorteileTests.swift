import XCTest
@testable import Haltungscheck

/// Übung in einer Routine tauschen; neuer und alter Wert nach dem Training.
@MainActor
final class VorteileTests: XCTestCase {
    private func workout(daysAgo: Double, routineID: UUID?, liftID: String, kg: Double?, reps: Int) -> Workout {
        let start = Date.now.addingTimeInterval(-daysAgo * 86_400)
        let sets = [LoggedSet(kind: .normal, kg: kg, reps: reps, done: true)]
        return Workout(start: start, end: start.addingTimeInterval(3_600), title: "T", routineID: routineID,
                       entries: [LoggedExercise(liftID: liftID, sets: sets)])
    }

    func testSwapKeepsPlaceAndRestButDropsWeight() {
        let old = RoutineItem(liftID: "squat", sets: 4, reps: 8, kg: 60, restSeconds: 120)
        let same = old.swapped(from: LiftLibrary.lift("squat"), to: LiftLibrary.lift("leg_press"))
        XCTAssertEqual(same, RoutineItem(id: old.id, liftID: "leg_press", sets: 4, reps: 8, kg: nil, restSeconds: 120))
        let hold = old.swapped(from: LiftLibrary.lift("squat"), to: LiftLibrary.lift("plank"))
        XCTAssertEqual(hold.id, old.id)
        XCTAssertEqual(hold.reps, 30, "Aus 8 Wiederholungen werden keine 8 Sekunden")
        XCTAssertEqual(hold.restSeconds, 120)
        XCTAssertEqual(old.swapped(from: LiftLibrary.lift("squat"), to: LiftLibrary.lift("squat")), old)
    }

    func testRepRecordShowsNewAndOldValue() {
        let before = workout(daysAgo: 7, routineID: nil, liftID: "bench_press", kg: 50, reps: 8)
        let now = workout(daysAgo: 0, routineID: nil, liftID: "bench_press", kg: 50, reps: 10)
        let values = WorkoutSummaryView.recordValues(liftID: "bench_press", kind: "reps", in: now, all: [before, now], unit: .kg)
        XCTAssertEqual(values?.now, T("set.text.reps", 10))
        XCTAssertEqual(values?.before, T("set.text.reps", 8))
        XCTAssertNil(WorkoutSummaryView.recordValues(liftID: "bench_press", kind: "reps", in: before, all: [before, now], unit: .kg))
    }

    func testVolumeLineComparesWithSameRoutineOnly() {
        let routine = UUID()
        let last = workout(daysAgo: 7, routineID: routine, liftID: "squat", kg: 50, reps: 10)
        let other = workout(daysAgo: 3, routineID: UUID(), liftID: "squat", kg: 90, reps: 10)
        let now = workout(daysAgo: 0, routineID: routine, liftID: "squat", kg: 60, reps: 10)
        let all = [last, other, now]
        let line = WorkoutSummaryView.volumeLine(now, all: all, showsMoved: false, unit: .kg)
        XCTAssertEqual(line, T("focus.last") + ": " + WeightUnit.kg.movedText(500))
        XCTAssertNil(WorkoutSummaryView.volumeLine(last, all: all, showsMoved: false, unit: .kg))
        XCTAssertEqual(WorkoutSummaryView.volumeLine(last, all: all, showsMoved: true, unit: .kg),
                       T("finish.moved", WeightUnit.kg.movedText(500)))
    }
}
