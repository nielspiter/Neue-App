import XCTest
import SwiftData
import UserNotifications
import PhotoCore
@testable import Haltungscheck

/// Umbau 12/2026: prüft die Wirkung (was ist nach einem Neustart da, was ist wirklich geplant), nicht nur den Schalter.
@MainActor
final class UmbauTests: XCTestCase {
    /// Merkt sich, was wirklich geplant und was zurückgezogen wird.
    final class AlertSpy: RestAlerting {
        var allowed = true
        /// Wartet vor der Antwort, um „Pause schon beendet“ nachzustellen.
        var delay: UInt64 = 0
        var pending: [String: UNNotificationRequest] = [:]
        var addCount = 0

        func isAllowed() async -> Bool {
            if delay > 0 { try? await Task.sleep(nanoseconds: delay) }
            return allowed
        }
        func add(_ request: UNNotificationRequest) {
            addCount += 1
            pending[request.identifier] = request
        }
        func cancel(id: String) { pending[id] = nil }
    }

    private func set(_ kg: Double?, _ reps: Int, kind: SetKind = .normal) -> LoggedSet {
        LoggedSet(kind: kind, kg: kg, reps: reps, done: true)
    }

    private func workout(daysAgo: Double, _ entries: [LoggedExercise]) -> Workout {
        let start = Date.now.addingTimeInterval(-daysAgo * 86_400)
        return Workout(start: start, end: start.addingTimeInterval(3_600), title: "T", entries: entries)
    }

    private func wait(_ seconds: Double) async {
        try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
    }

    private func cleanSession(_ spy: AlertSpy) -> WorkoutSession {
        let session = WorkoutSession(alerts: spy)
        session.discard()
        session.startEmpty()
        session.add(liftIDs: ["squat"])
        return session
    }

    // MARK: Pause

    func testRestSchedulesOneAlertAtItsEnd() async {
        let spy = AlertSpy()
        let session = cleanSession(spy)
        defer { session.discard() }
        session.startRest(seconds: 90)
        await wait(0.3)
        XCTAssertEqual(spy.pending.count, 1)
        let trigger = spy.pending[RestAlert.id]?.trigger as? UNTimeIntervalNotificationTrigger
        XCTAssertEqual(trigger?.timeInterval ?? 0, 90, accuracy: 2)
        XCTAssertTrue(spy.pending[RestAlert.id]?.content.body.contains(LiftLibrary.lift("squat").name) ?? false)

        // +15 Sekunden: dieselbe eine Mitteilung, nur später.
        session.adjustRest(by: 15)
        await wait(0.3)
        XCTAssertEqual(spy.pending.count, 1)
        let later = spy.pending[RestAlert.id]?.trigger as? UNTimeIntervalNotificationTrigger
        XCTAssertEqual(later?.timeInterval ?? 0, 105, accuracy: 2)

        session.stopRest()
        await wait(0.2)
        XCTAssertTrue(spy.pending.isEmpty)
    }

    /// Früher kam eine Meldung für eine Pause, die schon beendet war, wenn iOS die Erlaubnis langsam beantwortet hat.
    func testNoGhostAlertWhenRestEndsWhileAsking() async {
        let spy = AlertSpy()
        spy.delay = 300_000_000
        let session = cleanSession(spy)
        defer { session.discard() }
        session.startRest(seconds: 60)
        session.stopRest()
        await wait(0.8)
        XCTAssertEqual(spy.addCount, 0)
    }

    func testNoAlertWithoutPermission() async {
        let spy = AlertSpy()
        spy.allowed = false
        let session = cleanSession(spy)
        defer { session.discard() }
        session.startRest(seconds: 60)
        await wait(0.3)
        XCTAssertEqual(spy.addCount, 0)
        XCTAssertNotNil(session.restEnd, "die Uhr selbst läuft trotzdem")
    }

    /// Die Pause endet auch, wenn das Training verkleinert ist (keine Ansicht nötig), und zieht ihre Mitteilung nicht zurück.
    func testRestEndsByItselfWithoutAnyView() async {
        let spy = AlertSpy()
        let session = cleanSession(spy)
        defer { session.discard() }
        session.isPresented = false
        session.startRest(seconds: 2)
        await wait(3)
        XCTAssertNil(session.restEnd)
        XCTAssertNil(WorkoutSession(alerts: spy).restEnd)
        XCTAssertEqual(spy.addCount, 1)
        XCTAssertNotNil(spy.pending[RestAlert.id], "die Mitteilung zum Ende darf nicht zurückgezogen werden")
    }

    func testRestThatEndedWhileAppWasClosedIsCleared() {
        let spy = AlertSpy()
        let session = cleanSession(spy)
        session.current?.restEnd = Date.now.addingTimeInterval(-30)
        session.current?.restTotal = 90
        let reopened = WorkoutSession(alerts: spy)
        XCTAssertNil(reopened.restEnd)
        XCTAssertNil(reopened.current?.restEnd)
        XCTAssertNotNil(reopened.current, "das Training selbst ist noch da")
        reopened.discard()
    }

    func testLiveStateShowsRestAndNextSet() {
        let start = Date(timeIntervalSinceReferenceDate: 1_000)
        let end = start.addingTimeInterval(600)
        let state = WorkoutLive.state(start: start, restEnd: end, restTotal: 90, next: "Kniebeuge")
        XCTAssertEqual(state.restStart, end.addingTimeInterval(-90))
        XCTAssertTrue(state.isResting(at: end.addingTimeInterval(-1)))
        XCTAssertFalse(state.isResting(at: end))
        XCTAssertNil(WorkoutLive.state(start: start, restEnd: nil, restTotal: 0, next: "").restStart)
        let session = cleanSession(AlertSpy())
        XCTAssertEqual(session.nextText, LiftLibrary.lift("squat").name + " · " + T("focus.set", 1, 1))
        session.discard()
    }

    func testNextOpenFollowsSupersetThenSameExerciseThenFirst() {
        var a = LoggedExercise(liftID: "bench_press", sets: [LoggedSet(), LoggedSet()])
        let b = LoggedExercise(liftID: "squat", sets: [LoggedSet()])
        XCTAssertEqual(LogMath.nextOpen([a, b], after: b.id)?.entry, 1)
        a.linkedNext = true
        a.sets[0].done = true
        XCTAssertEqual(LogMath.nextOpen([a, b], after: a.id)?.entry, 1, "Supersatz: Partner zuerst")
        XCTAssertEqual(LogMath.nextOpen([a, b], after: nil)?.set, 1)
        XCTAssertNil(LogMath.nextOpen([], after: nil))
    }

    // MARK: Bewegungsbogen

    func testMotionArcNumbers() {
        XCTAssertEqual(MotionArc.height(reps: 8, target: 8), 1)
        XCTAssertEqual(MotionArc.height(reps: 12, target: 8), 1)
        XCTAssertLessThan(MotionArc.height(reps: 4, target: 8), 1)
        XCTAssertGreaterThanOrEqual(MotionArc.height(reps: 1, target: 20), MotionArc.lowest)
        XCTAssertEqual(MotionArc.lineWidth(kg: 100, heaviest: 100), 7)
        XCTAssertEqual(MotionArc.lineWidth(kg: 40, heaviest: 100), 2)
        XCTAssertEqual(MotionArc.lineWidth(kg: nil, heaviest: 0), 3)
        let end = Date(timeIntervalSinceReferenceDate: 100)
        XCTAssertEqual(MotionArc.progress(end: end, total: 100, now: Date(timeIntervalSinceReferenceDate: 25)), 0.25, accuracy: 0.001)
        XCTAssertEqual(MotionArc.progress(end: end, total: 100, now: Date(timeIntervalSinceReferenceDate: 200)), 1)
        // Die Stange ist spiegelbildlich: beide Enden auf der Grundlinie, die Mitte um `rise` höher.
        let curve = LoadBarCurve(left: 0, right: 300, base: 100, rise: 40)
        XCTAssertEqual(curve.point(0).y, 100, accuracy: 0.001)
        XCTAssertEqual(curve.point(300).y, 100, accuracy: 0.001)
        XCTAssertEqual(curve.point(150).y, 60, accuracy: 0.001)
        XCTAssertEqual(curve.slope(100), -curve.slope(200), accuracy: 0.001)
    }

    func testStepMath() {
        XCTAssertEqual(StepMath.advance(60, steps: 2, step: 2.5, snap: false), 65)
        XCTAssertEqual(StepMath.advance(2, steps: -3, step: 2.5, snap: false), 0)
        XCTAssertEqual(StepMath.advance(132.3, steps: 1, step: 5, snap: true), 135)
        XCTAssertEqual(StepMath.advance(132.3, steps: -1, step: 5, snap: true), 130)
        XCTAssertEqual(StepMath.steps(forDrag: -60), 2)
        XCTAssertEqual(StepMath.steps(forDrag: 60), -2)
        XCTAssertEqual(StepMath.steps(forDrag: 10), 0)
    }

    // MARK: Steigerung und Rekorde

    func testSameExerciseTwiceCountsTogether() {
        let twice = workout(daysAgo: 5, [LoggedExercise(liftID: "squat", sets: [set(60, 8)]),
                                         LoggedExercise(liftID: "bench_press", sets: [set(50, 8)]),
                                         LoggedExercise(liftID: "squat", sets: [set(80, 5)])])
        XCTAssertEqual(LogMath.previousSets(liftID: "squat", before: .now, in: [twice]).map(\.kg), [60, 80])
        XCTAssertEqual(LogMath.bestPerWorkout(liftID: "squat", in: [twice]).first?.kg, 80)

        let now = workout(daysAgo: 0, [LoggedExercise(liftID: "squat", sets: [set(85, 5)]),
                                       LoggedExercise(liftID: "squat", sets: [set(90, 3)])])
        XCTAssertEqual(LogMath.newRecords(in: now, all: [twice, now]).count, 1, "ein Rekord je Übung, nicht je Eintrag")
        XCTAssertEqual(LogMath.recordCounts([twice, now])[now.id], 1)
    }

    /// Abschluss und Verlauf nennen immer dieselbe Zahl.
    func testSummaryAndHistoryAgreeOnRecords() {
        let all = [workout(daysAgo: 9, [LoggedExercise(liftID: "plank", sets: [set(nil, 30)]), LoggedExercise(liftID: "squat", sets: [set(60, 8)])]),
                   workout(daysAgo: 6, [LoggedExercise(liftID: "plank", sets: [set(nil, 45)]), LoggedExercise(liftID: "squat", sets: [set(60, 10)])]),
                   workout(daysAgo: 3, [LoggedExercise(liftID: "plank", sets: [set(nil, 45)]), LoggedExercise(liftID: "squat", sets: [set(40, 12)])])]
        let counts = LogMath.recordCounts(all)
        for item in all { XCTAssertEqual(LogMath.newRecords(in: item, all: all).count, counts[item.id]) }
        XCTAssertEqual(LogMath.newRecords(in: all[1], all: all).map { $0.kind }, ["time", "orm"], "Halten zählt als Zeit, nicht als Wdh.")
        XCTAssertNotEqual(T("record.kind.time"), "record.kind.time")
    }

    func testAdviceIgnoresDropSetsAndNeedsATimeGoal() {
        let squat = LiftLibrary.lift("squat")
        let previous = [set(60, 8), set(60, 8), set(40, 12, kind: .drop)]
        XCTAssertEqual(LogMath.advice(lift: squat, previous: previous, target: 8), .increase(from: 60, step: 5, sets: 2, reps: 8))
        XCTAssertNil(LogMath.advice(lift: LiftLibrary.lift("plank"), previous: [set(nil, 30), set(nil, 30)], target: nil))
    }

    func testAdviceLinkFillsAllOpenSets() {
        let session = WorkoutSession(alerts: AlertSpy())
        session.discard()
        defer { session.discard() }
        let last = [set(60, 8), set(60, 8), set(60, 8)]
        session.start(title: "R", routineID: nil, items: [RoutineItem(liftID: "squat", sets: 3, reps: 8)]) { _ in last }
        guard let entry = session.current?.entries.first, let first = entry.sets.first else { return XCTFail("kein Eintrag") }
        guard let advice = LogMath.advice(lift: LiftLibrary.lift("squat"), previous: last, target: 8),
              let offer = AdviceOffer(advice, measure: .weightReps, previous: last, unit: .kg) else { return XCTFail("kein Vorschlag") }
        XCTAssertEqual(offer.kg, 65)
        XCTAssertFalse(offer.isApplied(to: first))
        session.applyAdvice(kg: offer.kg, reps: offer.reps, to: entry.id)
        XCTAssertEqual(session.current?.entries.first?.sets.map(\.kg), [65, 65, 65])
        XCTAssertNil(AdviceOffer(.hold(setNumber: 1, got: 5, target: 8), measure: .weightReps, previous: last, unit: .kg))
        XCTAssertEqual(AdviceOffer(.moreReps(reps: 1), measure: .reps, previous: [set(nil, 12), set(nil, 11)], unit: .kg)?.reps, 12)
    }

    // MARK: Speichern, Bearbeiten, Sichern

    /// Bleiben bis zum Ende der Prüfung am Leben; ein Kontext ohne seinen Behälter ist nicht benutzbar.
    private var containers: [ModelContainer] = []

    private func diskContainer(_ url: URL) throws -> ModelContainer {
        let container = try ModelContainer(for: TechniqueCheck.self, DrillLog.self, Workout.self, Routine.self, CustomLift.self,
                                           BodyMeasure.self, configurations: ModelConfiguration(url: url))
        containers.append(container)
        return container
    }

    private func tempFile(_ ext: String) -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("umbau-\(UUID().uuidString).\(ext)")
    }

    func testFinishKeepsDraftWhenSavingFails() throws {
        struct Full: Error {}
        let session = cleanSession(AlertSpy())
        defer { session.discard() }
        guard let entry = session.current?.entries.first, let first = entry.sets.first else { return XCTFail("kein Eintrag") }
        session.toggleDone(LoggedSet(id: first.id, kg: 60, reps: 8), in: entry.id, rest: false)
        XCTAssertThrowsError(try session.finish(title: "A", note: "", feeling: 0) { _ in throw Full() })
        XCTAssertEqual(WorkoutSession(alerts: AlertSpy()).current?.doneSetCount, 1, "Entwurf muss auch nach einem Neustart da sein")

        var saved: Workout?
        let result = try session.finish(title: "A", note: "n", feeling: 4) { saved = $0 }
        XCTAssertEqual(result?.entries.first?.sets.map(\.kg), [60])
        XCTAssertEqual(saved?.title, "A")
        XCTAssertNil(WorkoutSession(alerts: AlertSpy()).current)
    }

    func testEditedAndAddedWorkoutsSurviveReopening() throws {
        let url = tempFile("store")
        do {
            let container = try diskContainer(url)
            let context = container.mainContext
            let original = workout(daysAgo: 3, [LoggedExercise(liftID: "squat", sets: [set(60, 8), set(60, 8)])])
            context.insert(original)
            try context.save()

            var draft = WorkoutDraft(original)
            draft.title = "Beine"
            var changed = draft.entries[0].sets[0]
            changed.kg = 65
            draft.update(changed, in: draft.entries[0].id)
            draft.removeSet(draft.entries[0].sets[1].id, from: draft.entries[0].id)
            draft.apply(to: original)

            var added = WorkoutDraft()
            XCTAssertFalse(added.canSave, "ohne Satz gibt es nichts zu speichern")
            added.title = "Nachgetragen"
            added.add(liftIDs: ["bench_press"])
            var first = added.entries[0].sets[0]
            first.kg = 50
            first.reps = 10
            added.update(first, in: added.entries[0].id)
            XCTAssertTrue(added.canSave)
            context.insert(added.make())
            try context.save()
        }
        let reopened = try diskContainer(url)
        let stored = try reopened.mainContext.fetch(FetchDescriptor<Workout>(sortBy: [SortDescriptor(\Workout.start)]))
        XCTAssertEqual(stored.map(\.title), ["Beine", "Nachgetragen"])
        XCTAssertEqual(stored.first?.entries.first?.sets.map(\.kg), [65])
        XCTAssertEqual(stored.first?.duration ?? 0, 3_600, accuracy: 0.01)
        XCTAssertEqual(stored.last?.volume, 500)
        XCTAssertLessThan(stored.last?.start ?? .now, .now)
    }

    func testBackupRestoresEverythingOnAnotherPhoneOnce() throws {
        let source = try diskContainer(tempFile("store")).mainContext
        let custom = CustomLift(name: "Kabel-Trick", muscle: .back, equipment: .other, measure: .weightReps)
        source.insert(custom)
        var entry = LoggedExercise(liftID: custom.liftID, sets: [set(42.5, 9), set(20, 12, kind: .warmup)])
        entry.sets[0].rpe = 8.5
        let original = workout(daysAgo: 2, [entry])
        original.note = "gut \"geschlafen\""
        source.insert(original)
        source.insert(Routine(name: "Push", folder: "PPL", items: [RoutineItem(liftID: "bench_press", sets: 4, reps: 6)]))
        source.insert(BodyMeasure(date: .now, kind: .waist, value: 81))
        try source.save()

        let url = try XCTUnwrap(try LogBackup.writeFile(from: source))
        let backup = try LogBackup.read(try Data(contentsOf: url))

        let targetURL = tempFile("store")
        do {
            let target = try diskContainer(targetURL).mainContext
            let first = try backup.restore(into: target)
            XCTAssertEqual(first, LogBackup.Result(workouts: 1, routines: 1, lifts: 1, measures: 1))
            XCTAssertEqual(try backup.restore(into: target).total, 0, "zweimal einlesen legt nichts doppelt an")
        }
        let target = try diskContainer(targetURL).mainContext
        let stored = try XCTUnwrap(try target.fetch(FetchDescriptor<Workout>()).first)
        XCTAssertEqual(stored.id, original.id)
        XCTAssertEqual(stored.entries, original.entries)
        XCTAssertEqual(stored.note, original.note)
        let lifts = try target.fetch(FetchDescriptor<CustomLift>())
        XCTAssertEqual(LiftLibrary.lift(custom.liftID, custom: lifts).name, "Kabel-Trick")
        XCTAssertEqual(try target.fetch(FetchDescriptor<Routine>()).first?.items.first?.sets, 4)
        XCTAssertEqual(try target.fetch(FetchDescriptor<BodyMeasure>()).first?.measureKind, .waist)
    }

    func testBadBackupChangesNothing() throws {
        XCTAssertThrowsError(try LogBackup.read(Data("kein json".utf8))) { XCTAssertEqual($0 as? LogBackup.Failure, .unreadable) }
        XCTAssertThrowsError(try LogBackup.read(Data(#"{"app":"andere","version":1}"#.utf8))) { XCTAssertEqual($0 as? LogBackup.Failure, .unreadable) }
        XCTAssertThrowsError(try LogBackup.read(Data(#"{"app":"setfolio","version":99}"#.utf8))) { XCTAssertEqual($0 as? LogBackup.Failure, .newer) }
    }

    func testSharedFilesAndOldVideosAreCleared() throws {
        let shared = try ShareFolder.file("probe.csv")
        try Data("x".utf8).write(to: shared)
        let video = FileManager.default.temporaryDirectory.appendingPathComponent("haltungscheck-probe.mov")
        try Data("x".utf8).write(to: video)
        ShareFolder.clear()
        XCTAssertFalse(FileManager.default.fileExists(atPath: shared.path))
        XCTAssertFalse(FileManager.default.fileExists(atPath: video.path))
    }

    // MARK: Ehrliche Texte und Sprache

    func testCoreTextsNameNoAIService() {
        for code in AppLanguage.all.map(\.code) {
            AppLanguage.chosen = code
            let texts = AppRecipe.kernTexts
            for key in ["settings.privacy.title", "settings.privacy.body", "settings.consent.none", "consent.privacyOf",
                        "settings.delete.message", "settings.noFree"] {
                let text = texts[key] ?? ""
                XCTAssertFalse(text.isEmpty || text.hasPrefix("kern."), "\(key) fehlt in \(code)")
                XCTAssertFalse(text.contains("OpenAI") || text.contains("%@"), "\(key) in \(code)")
            }
        }
        AppLanguage.chosen = ""
        XCTAssertEqual(AppRecipe.config.aiService.name, "Setfolio")
    }

    func testChosenLanguageIsHandedToTheSystemForTheNextStart() {
        AppLanguage.chosen = "fr"
        XCTAssertEqual(UserDefaults.standard.stringArray(forKey: "AppleLanguages"), ["fr"])
        let date = Date(timeIntervalSince1970: 1_765_000_000)
        XCTAssertTrue(date.text(date: .long, time: .omitted).contains("décembre"))
        XCTAssertEqual(AppLanguage.calendar.firstWeekday, Calendar.current.firstWeekday)
        AppLanguage.chosen = ""
        XCTAssertNotEqual(UserDefaults.standard.stringArray(forKey: "AppleLanguages"), ["fr"])
    }

    func testVerdictSentence() {
        func result(_ joint: Joint, _ degrees: Double) -> AngleResult {
            AngleResult(joint: joint, degrees: degrees, measured: true, check: Exercise.squat.check(for: joint), comment: "")
        }
        XCTAssertEqual(AngleVerdict.text(exercise: .squat, results: [result(.knee, 85), result(.hip, 80), result(.trunkLean, 70)]),
                       T("verdict.depth.yes") + ". " + T("verdict.trunk_lean.high"))
        XCTAssertEqual(AngleVerdict.text(exercise: .squat, results: [result(.knee, 140), result(.hip, 80), result(.trunkLean, 30)]),
                       T("verdict.depth.no"))
        XCTAssertNil(AngleVerdict.text(exercise: .plank, results: []))
        for joint in Joint.allCases {
            for side in ["high", "low"] {
                let key = "verdict.\(joint.rawValue).\(side)"
                XCTAssertNotEqual(T(key), key)
            }
        }
    }
}
