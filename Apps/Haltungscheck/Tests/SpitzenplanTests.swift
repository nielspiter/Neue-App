import AVFoundation
import SwiftData
import XCTest
@testable import Haltungscheck

/// Spitzenplan 30.12.2026: Dauer nach langer Lücke, Rückgängig, Sichern.
@MainActor
final class SpitzenplanTests: XCTestCase {
    private let began = Date(timeIntervalSinceReferenceDate: 800_000_000)

    private func minutes(_ count: Double) -> Date { began.addingTimeInterval(count * 60) }

    private func draft() -> ActiveWorkout {
        var draft = ActiveWorkout(title: "A")
        draft.start = began
        return draft
    }

    // MARK: Lange Lücke

    func testLongGapIsShownButNeverSubtractedByItself() {
        var workout = draft()
        workout.noteDone(now: minutes(5))
        workout.noteDone(now: minutes(30))
        XCTAssertNil(workout.idle, "25 Minuten sind noch keine Lücke")
        workout.noteDone(now: minutes(210))
        XCTAssertEqual(workout.idle ?? 0, 180 * 60, accuracy: 0.01)
        XCTAssertEqual(workout.minutesForSaving(now: minutes(215)), 215)

        workout.countIdle(false)
        XCTAssertEqual(workout.minutesForSaving(now: minutes(215)), 35)
        XCTAssertEqual(workout.startedAt, began, "Der wirkliche Beginn bleibt")
        workout.countIdle(false)
        XCTAssertEqual(workout.minutesForSaving(now: minutes(215)), 35, "Zweimal tippen zieht nicht doppelt ab")
        workout.countIdle(true)
        XCTAssertEqual(workout.minutesForSaving(now: minutes(215)), 215)
        XCTAssertNil(workout.startedAt)
    }

    func testEnduranceSetIsNoGap() {
        var workout = draft()
        workout.noteDone(now: minutes(5))
        workout.noteDone(now: minutes(70), timed: 60 * 60)
        XCTAssertNil(workout.idle)
        XCTAssertEqual(workout.minutesForSaving(now: minutes(71)), 71)
    }

    /// Die Übung selbst sagt, ob ihr Satz eine Zeit ist; eigene Übungen auch.
    func testSessionKnowsTimedLifts() throws {
        let session = WorkoutSession()
        session.discard()
        defer { session.discard() }
        let own = CustomLift(name: "Rudern draußen", muscle: .cardio, equipment: .other, measure: .time)
        session.know([own])
        session.startEmpty()
        session.add(liftIDs: [own.liftID, "squat"])
        session.current?.start = Date.now.addingTimeInterval(-3_600)
        let entries = try XCTUnwrap(session.current?.entries)
        session.toggleDone(LoggedSet(id: entries[0].sets[0].id, reps: 3_000), in: entries[0].id, rest: false)
        XCTAssertNil(session.current?.idle)
        session.current?.lastDoneAt = Date.now.addingTimeInterval(-3_600)
        session.toggleDone(LoggedSet(id: entries[1].sets[0].id, kg: 60, reps: 8), in: entries[1].id, rest: false)
        XCTAssertEqual(session.current?.idle ?? 0, 3_600, accuracy: 5)
    }

    func testSecondGapIsShownAgain() {
        var workout = draft()
        workout.noteDone(now: minutes(60))
        workout.countIdle(false)
        workout.noteDone(now: minutes(120))
        XCTAssertNil(workout.skipsIdle)
        XCTAssertEqual(workout.idle ?? 0, 120 * 60, accuracy: 0.01)
        XCTAssertEqual(workout.start.timeIntervalSince(began), 0, accuracy: 0.01)
    }

    func testPauseIsNoGap() {
        var workout = draft()
        workout.noteDone(now: minutes(10))
        workout.pause(now: minutes(12))
        workout.resume(now: minutes(200))
        workout.noteDone(now: minutes(203))
        XCTAssertNil(workout.idle)
        XCTAssertEqual(workout.minutesForSaving(now: minutes(204)), 16)
    }

    // MARK: Dauer von Hand

    func testChosenMinutesAreSavedAndEndWithTheNextSet() throws {
        let session = WorkoutSession()
        session.discard()
        defer { session.discard() }
        session.startEmpty()
        session.add(liftIDs: ["squat"])
        session.current?.start = Date.now.addingTimeInterval(-1_200)
        let entry = try XCTUnwrap(session.current?.entries.first)
        session.setMinutes(45)
        XCTAssertEqual(session.current?.chosenMinutes, 45)
        session.toggleDone(LoggedSet(id: entry.sets[0].id, kg: 60, reps: 8), in: entry.id, rest: false)
        XCTAssertNil(session.current?.chosenMinutes, "Weitertrainiert: Die Uhr gilt wieder")

        session.setMinutes(45)
        let saved = try session.finish(title: "A", note: "", feeling: 0) { _ in }
        XCTAssertEqual(saved?.duration ?? 0, 2_700, accuracy: 0.01)
    }

    func testMinutesStayInRange() {
        let session = WorkoutSession()
        session.discard()
        defer { session.discard() }
        session.startEmpty()
        session.setMinutes(0)
        XCTAssertEqual(session.current?.chosenMinutes, 1)
        session.setMinutes(5_000)
        XCTAssertEqual(session.current?.chosenMinutes, WorkoutSession.longest)
    }

    // MARK: Rückgängig

    func testDeletedSetComesBackInPlace() throws {
        let session = WorkoutSession()
        session.discard()
        defer { session.discard() }
        session.startEmpty()
        session.add(liftIDs: ["squat"])
        let id = try XCTUnwrap(session.current?.entries.first?.id)
        session.addSet(to: id)
        let before = try XCTUnwrap(session.current?.entries.first?.sets)
        session.removeSet(before[0].id, from: id)
        XCTAssertEqual(session.current?.entries.first?.sets.count, 1)
        session.restore(sets: before, in: id)
        XCTAssertEqual(session.current?.entries.first?.sets, before)
    }

    func testUndoEndsWithTheNextChange() {
        let step = UndoStep(text: "", before: [1, 2], after: [1])
        XCTAssertTrue(step.isValid(for: [1]))
        XCTAssertFalse(step.isValid(for: [1, 3]))
    }

    // MARK: Kamera und Sichern

    func testBlockedCameraIsRecognised() {
        XCTAssertTrue(TimerCamera.blocks(.denied))
        XCTAssertTrue(TimerCamera.blocks(.restricted))
        XCTAssertFalse(TimerCamera.blocks(.notDetermined))
        XCTAssertFalse(TimerCamera.blocks(.authorized))
    }

    func testSaveOrRestoreReportsSuccess() throws {
        let store = try ModelContainer(for: Workout.self, Routine.self, CustomLift.self, BodyMeasure.self, TechniqueCheck.self, DrillLog.self,
                                       configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        store.mainContext.insert(Routine(name: "A", items: []))
        XCTAssertTrue(store.mainContext.saveOrRestore())
        XCTAssertEqual(try store.mainContext.fetchCount(FetchDescriptor<Routine>()), 1)
    }

    /// „Alle Daten löschen“ geht ganz oder gar nicht.
    func testFailedDeleteEverythingKeepsTheDiary() throws {
        struct Full: Error {}
        let store = try ModelContainer(for: Workout.self, Routine.self, CustomLift.self, BodyMeasure.self, TechniqueCheck.self, DrillLog.self,
                                       configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = store.mainContext
        context.insert(Routine(name: "A", items: []))
        context.insert(BodyMeasure(date: .now, weightKg: 80))
        try context.save()
        XCTAssertFalse(context.deleteEverything(saving: { _ in throw Full() }))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Routine>()), 1)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<BodyMeasure>()), 1)
        XCTAssertTrue(context.deleteEverything())
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Routine>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<BodyMeasure>()), 0)
    }

    /// Ein unlesbarer Entwurf wird beiseitegelegt, nicht vom nächsten Training überschrieben.
    @MainActor
    func testDamagedDraftIsSetAside() {
        let defaults = UserDefaults.standard, key = "satzbuch.activeWorkout"
        let before = defaults.data(forKey: key)
        defer {
            defaults.set(before, forKey: key)
            defaults.removeObject(forKey: WorkoutSession.damagedKey)
        }
        let broken = Data("kaputt".utf8)
        defaults.set(broken, forKey: key)
        let session = WorkoutSession()
        XCTAssertNil(session.current)
        session.startEmpty()
        XCTAssertEqual(defaults.data(forKey: WorkoutSession.damagedKey), broken)
        session.discard()
    }

    /// Kleines iPhone: Was über dem festen Knopf nicht mehr ganz passt, beginnt erst darunter.
    @MainActor
    func testNoBlockIsCutAboveTheFixedButton() {
        let cut = WholeBlocks.tops([400, 60, 60, 80], viewport: 500)
        XCTAssertEqual(cut.tops, [0, 400, 500, 560])
        XCTAssertEqual(cut.total, 640)
        XCTAssertEqual(WholeBlocks.tops([300, 200], viewport: 500).tops, [0, 300], "Passt genau")
        XCTAssertEqual(WholeBlocks.tops([300, 900], viewport: 500).tops, [0, 300], "Höher als der Ausschnitt")
        XCTAssertEqual(WholeBlocks.tops([300, 400], viewport: .infinity).tops, [0, 300])
    }
}
