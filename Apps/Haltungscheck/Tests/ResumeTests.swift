import XCTest
import SwiftData
@testable import Haltungscheck

/// Training unterbrechen, nach dem Neustart fortsetzen, ein beendetes wieder öffnen: nichts geht verloren, ein Eintrag bleibt einer.
@MainActor
final class ResumeTests: XCTestCase {
    private let now = Date(timeIntervalSinceReferenceDate: 800_000_000)

    private func container() throws -> ModelContainer {
        try ModelContainer(for: Workout.self, Routine.self, CustomLift.self, BodyMeasure.self, TechniqueCheck.self, DrillLog.self,
                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    /// Ein Training von 40 Minuten, das gerade eben (`endedAgo`) endete.
    private func saved(endedAgo: TimeInterval = 60, now: Date = .now) -> Workout {
        let end = now.addingTimeInterval(-endedAgo)
        let sets = [LoggedSet(kind: .normal, kg: 60, reps: 8, done: true)]
        return Workout(start: end.addingTimeInterval(-2_400), end: end, title: "A", note: "gut", feeling: 4,
                       entries: [LoggedExercise(liftID: "squat", sets: sets)])
    }

    func testReopenAddSetAndSaveKeepsOneEntryWithAllData() throws {
        let store = try container()
        let context = store.mainContext
        let workout = saved()
        context.insert(workout)
        try context.save()
        let start = workout.start, id = workout.id

        let session = WorkoutSession()
        session.discard()
        defer { session.discard() }
        XCTAssertTrue(session.reopen(workout))
        XCTAssertEqual(session.current?.reopenedID, id)
        XCTAssertEqual(session.current?.note, "gut")
        XCTAssertEqual(session.current?.feeling, 4)

        let entry = try XCTUnwrap(session.current?.entries.first)
        session.addSet(to: entry.id)
        let added = try XCTUnwrap(session.current?.entries.first?.sets.last)
        session.toggleDone(added, in: entry.id, rest: false)

        let result = try session.finish(title: "A", note: "gut", feeling: 4, existing: workout) { item in
            if item.modelContext == nil { context.insert(item) }
            try context.save()
        }
        XCTAssertEqual(result?.id, id)
        let all = try context.fetch(FetchDescriptor<Workout>())
        XCTAssertEqual(all.count, 1)
        XCTAssertEqual(all.first?.start, start)
        XCTAssertEqual(all.first?.entries.first?.sets.map(\.reps), [8, 8])
        XCTAssertEqual(all.first?.note, "gut")
        XCTAssertEqual(all.first?.feeling, 4)
        XCTAssertEqual(all.first?.duration ?? 0, 2_400, accuracy: 5, "Die Zeit dazwischen zählt nicht")
        XCTAssertNil(session.current)
    }

    func testDiscardAndFailedSaveLeaveTheSavedWorkoutUntouched() throws {
        let workout = saved()
        let before = (end: workout.end, data: workout.entriesData, title: workout.title)
        let session = WorkoutSession()
        session.discard()
        defer { session.discard() }
        XCTAssertTrue(session.reopen(workout))
        let entry = try XCTUnwrap(session.current?.entries.first)
        session.removeSet(entry.sets[0].id, from: entry.id)
        session.add(liftIDs: ["bench_press"])

        // Ohne erledigten Satz wird das gespeicherte nie geleert.
        XCTAssertNil(try session.finish(title: "B", note: "", feeling: 0, existing: workout) { _ in XCTFail("nicht speichern") })
        XCTAssertNotNil(session.current)

        let other = try XCTUnwrap(session.current?.entries.last)
        session.toggleDone(LoggedSet(id: other.sets[0].id, kg: 40, reps: 5), in: other.id, rest: false)
        struct Full: Error {}
        XCTAssertThrowsError(try session.finish(title: "B", note: "", feeling: 0, existing: workout) { _ in throw Full() })
        XCTAssertEqual(workout.end, before.end)
        XCTAssertEqual(workout.entriesData, before.data)
        XCTAssertEqual(workout.title, before.title)
        XCTAssertNotNil(session.current, "Der Entwurf bleibt zum erneuten Speichern")
        session.discard()
        XCTAssertEqual(workout.entriesData, before.data)
    }

    func testDeletedOriginalIsSavedAsNewWorkout() throws {
        let session = WorkoutSession()
        session.discard()
        defer { session.discard() }
        let workout = saved()
        XCTAssertTrue(session.reopen(workout))
        var stored: Workout?
        let result = try session.finish(title: "A", note: "", feeling: 0) { stored = $0 }
        XCTAssertNotNil(result)
        XCTAssertEqual(stored?.doneSetCount, 1)
        XCTAssertEqual(stored?.start, workout.start)
    }

    func testReopenOnlyRecentAndNeverOverARunningWorkout() {
        XCTAssertTrue(WorkoutSession.canReopen(saved(endedAgo: 3_600, now: now), now: now))
        XCTAssertFalse(WorkoutSession.canReopen(saved(endedAgo: 13 * 3_600, now: now), now: now))
        let session = WorkoutSession()
        session.discard()
        defer { session.discard() }
        session.startEmpty()
        session.add(liftIDs: ["bench_press"])
        XCTAssertFalse(session.reopen(saved()))
        XCTAssertEqual(session.current?.entries.map(\.liftID), ["bench_press"])
    }

    func testPauseStopsTheClockAndSurvivesRestart() throws {
        let first = WorkoutSession()
        first.discard()
        defer { WorkoutSession().discard() }
        first.startEmpty()
        first.add(liftIDs: ["squat"])
        let began = try XCTUnwrap(first.current?.start)
        first.pause(now: began.addingTimeInterval(600))
        XCTAssertNil(first.restEnd)

        let second = WorkoutSession()
        XCTAssertEqual(second.current?.isPaused, true)
        XCTAssertEqual(second.current?.elapsed(at: began.addingTimeInterval(5_000)) ?? 0, 600, accuracy: 0.01)
        second.resume(now: began.addingTimeInterval(4_200))
        XCTAssertEqual(second.current?.isPaused, false)
        XCTAssertEqual(second.current?.elapsed(at: began.addingTimeInterval(4_500)) ?? 0, 900, accuracy: 0.01)
        XCTAssertEqual(second.current?.entries.first?.liftID, "squat")

        let workout = try XCTUnwrap(second.makeWorkout(title: "A", note: "", feeling: 0, end: began.addingTimeInterval(4_500)))
        XCTAssertEqual(workout.start.timeIntervalSinceReferenceDate, began.timeIntervalSinceReferenceDate, accuracy: 0.01)
        XCTAssertEqual(workout.duration, 900, accuracy: 0.01)
    }

    func testPausedAndForgottenEndsAtTheRightTime() {
        var draft = ActiveWorkout(title: "A")
        draft.start = now
        draft.lastDoneAt = now.addingTimeInterval(300)
        draft.pause(now: now.addingTimeInterval(400))
        XCTAssertEqual(draft.endForSaving(now: now.addingTimeInterval(90_000)), now.addingTimeInterval(400))
        draft.resume(now: now.addingTimeInterval(1_000))
        XCTAssertEqual(draft.lastDoneAt, now.addingTimeInterval(900))
    }

    /// Entwürfe aus früheren Fassungen bleiben lesbar.
    func testOldDraftWithoutNewFieldsDecodes() throws {
        let old = #"{"start":0,"title":"Alt","entries":[]}"#
        let draft = try JSONDecoder().decode(ActiveWorkout.self, from: Data(old.utf8))
        XCTAssertFalse(draft.isPaused)
        XCTAssertNil(draft.reopenedID)
        XCTAssertNil(draft.startedAt)
    }

    /// Von der Speichern-Seite zurück zum Training: Name, Notiz und Gefühl sind beim nächsten Mal noch da, auch nach einem Neustart.
    func testInputOfTheFinishPageSurvivesGoingBack() {
        let session = WorkoutSession()
        session.discard()
        defer { session.discard() }
        session.startEmpty()
        session.keepFinishing(note: "Knie hat gezwickt", feeling: 2)
        session.keepTitle(" Beine ")
        session.keepTitle("  ")

        let second = WorkoutSession()
        XCTAssertEqual(second.current?.note, "Knie hat gezwickt")
        XCTAssertEqual(second.current?.feeling, 2)
        XCTAssertEqual(second.current?.title, "Beine")
        // Nach dem Speichern gibt es keinen Entwurf mehr, in den etwas zurückfallen könnte.
        session.discard()
        session.keepFinishing(note: "x", feeling: 1)
        XCTAssertNil(session.current)
    }

    /// Eine angefangene Routine schließt nicht ohne Rückfrage.
    func testRoutineEditorKnowsWhenSomethingWouldBeLost() throws {
        let store = try container()
        let items = [RoutineItem(liftID: "squat")]
        let fresh = RoutineDraft(routine: nil)
        XCTAssertFalse(fresh.isChanged(name: "", folder: "", items: []))
        XCTAssertTrue(fresh.isChanged(name: "", folder: "", items: items))

        let routine = Routine(name: "A", folder: "", items: items)
        store.mainContext.insert(routine)
        let edit = RoutineDraft(routine: routine)
        XCTAssertFalse(edit.isChanged(name: "A", folder: "", items: routine.items))
        var more = routine.items
        more[0].sets = 5
        XCTAssertTrue(edit.isChanged(name: "A", folder: "", items: more))
        XCTAssertTrue(edit.isChanged(name: "B", folder: "", items: routine.items))
    }
}
