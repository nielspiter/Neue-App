import XCTest
import SwiftData
@testable import Haltungscheck

/// Rechnungen des Trainings-Tagebuchs (Soll P4, P9, P11, V2).
final class TrainingLogTests: XCTestCase {
    private func set(_ kg: Double?, _ reps: Int, kind: SetKind = .normal, done: Bool = true) -> LoggedSet {
        LoggedSet(kind: kind, kg: kg, reps: reps, done: done)
    }

    private func workout(daysAgo: Double, _ entries: [LoggedExercise]) -> Workout {
        let start = Date.now.addingTimeInterval(-daysAgo * 86_400)
        return Workout(start: start, end: start.addingTimeInterval(3_600), title: "T", entries: entries)
    }

    func testStarterPlansUseLibraryExercises() {
        for plan in StarterPlan.all {
            XCTAssertNotEqual(plan.title, "starter.\(plan.id)")
            for item in plan.items {
                XCTAssertNotNil(ExerciseLibrary.exercise(id: item.liftID), item.liftID)
            }
        }
        XCTAssertEqual(LiftLibrary.lift("plank").measure, .time)
        XCTAssertEqual(LiftLibrary.lift("push_up").measure, .reps)
        XCTAssertEqual(LiftLibrary.lift("gibt_es_nicht").name, T("lift.unknown"))
    }

    func testOneRepMax() {
        XCTAssertEqual(LogMath.oneRepMax(kg: 100, reps: 1), 100)
        XCTAssertEqual(LogMath.oneRepMax(kg: 100, reps: 10), 100 * (1 + 10.0 / 30), accuracy: 0.001)
        XCTAssertEqual(LogMath.oneRepMax(kg: 0, reps: 10), 0)
    }

    func testAdviceIncreaseWhenAllSetsReachTarget() {
        let squat = LiftLibrary.lift("squat")
        let previous = [set(20, 10, kind: .warmup), set(60, 8), set(60, 8), set(60, 9)]
        XCTAssertEqual(LogMath.advice(lift: squat, previous: previous, target: 8), .increase(from: 60, step: 5, sets: 3, reps: 8))
        let bench = LiftLibrary.lift("bench_press")
        XCTAssertEqual(LogMath.advice(lift: bench, previous: [set(50, 8), set(50, 8)], target: 8), .increase(from: 50, step: 2.5, sets: 2, reps: 8))
    }

    func testAdviceHoldNamesShortSet() {
        let squat = LiftLibrary.lift("squat")
        let previous = [set(60, 8), set(60, 8), set(60, 6)]
        XCTAssertEqual(LogMath.advice(lift: squat, previous: previous, target: 8), .hold(setNumber: 3, got: 6, target: 8))
        // Ohne Ziel aus der Routine gilt 10.
        XCTAssertEqual(LogMath.advice(lift: squat, previous: previous, target: nil), .hold(setNumber: 1, got: 8, target: 10))
        // Ein Satz reicht nicht für eine Aussage.
        XCTAssertNil(LogMath.advice(lift: squat, previous: [set(60, 12)], target: 8))
    }

    func testAdviceBodyweightAndTime() {
        XCTAssertEqual(LogMath.advice(lift: LiftLibrary.lift("push_up"), previous: [set(nil, 12), set(nil, 11)], target: 10), .moreReps(reps: 1))
        XCTAssertEqual(LogMath.advice(lift: LiftLibrary.lift("plank"), previous: [set(nil, 30), set(nil, 30)], target: 30), .moreTime(seconds: 5))
    }

    func testVolumeCountsOnlyDoneSets() {
        let entry = LoggedExercise(liftID: "squat", sets: [set(60, 10), set(60, 10, done: false)])
        XCTAssertEqual(entry.volume, 600)
        let w = workout(daysAgo: 0, [entry])
        XCTAssertEqual(w.volume, 600)
        XCTAssertEqual(w.doneSetCount, 1)
        XCTAssertEqual(w.entries, [entry], "Übungen überstehen das Speichern als JSON")
    }

    func testRecordsAndNewRecords() {
        let old = workout(daysAgo: 7, [LoggedExercise(liftID: "bench_press", sets: [set(50, 8), set(50, 8)])])
        let new = workout(daysAgo: 0, [LoggedExercise(liftID: "bench_press", sets: [set(52.5, 6)]),
                                      LoggedExercise(liftID: "deadlift", sets: [set(100, 5)])])
        let all = [old, new]
        let records = LogMath.records(liftID: "bench_press", in: all)
        XCTAssertEqual(records.heaviest, 52.5)
        XCTAssertEqual(records.mostReps, 8)
        let found = LogMath.newRecords(in: new, all: all)
        // Kreuzheben zum ersten Mal: Startwert, kein Rekord.
        XCTAssertEqual(found.map { $0.liftID }, ["bench_press"])
        XCTAssertEqual(found.first?.kind, "heaviest")
        XCTAssertEqual(LogMath.recordCounts(all)[new.id], 1)
        XCTAssertEqual(LogMath.recordCounts(all)[old.id], 0)
    }

    func testPreviousSetsSkipsEmptyAndLaterWorkouts() {
        let a = workout(daysAgo: 10, [LoggedExercise(liftID: "squat", sets: [set(60, 8)])])
        let b = workout(daysAgo: 3, [LoggedExercise(liftID: "squat", sets: [set(70, 5, done: false)])])
        let c = workout(daysAgo: 0, [LoggedExercise(liftID: "squat", sets: [set(80, 3)])])
        let previous = LogMath.previousSets(liftID: "squat", before: Date.now.addingTimeInterval(-3_600), in: [a, b, c])
        XCTAssertEqual(previous.map { $0.kg ?? 0 }, [60])
    }

    func testWeekStreak() {
        let calendar = Calendar(identifier: .iso8601)
        let now = Date.now
        let thisWeek = workout(daysAgo: 0, [])
        let lastWeek = workout(daysAgo: 7, [])
        let twoAgo = workout(daysAgo: 14, [])
        XCTAssertEqual(LogMath.weekStreak([thisWeek, lastWeek, twoAgo], now: now, calendar: calendar), 3)
        // Laufende Woche ohne Training bricht die Serie nicht.
        XCTAssertEqual(LogMath.weekStreak([lastWeek, twoAgo], now: now, calendar: calendar), 2)
        XCTAssertEqual(LogMath.weekStreak([twoAgo], now: now, calendar: calendar), 0)
    }

    func testNumberParsing() {
        XCTAssertEqual(NumberCell.parse("62,5"), 62.5)
        XCTAssertEqual(NumberCell.parse("62."), 62)
        XCTAssertNil(NumberCell.parse(""))
        XCTAssertNil(NumberCell.parse("abc"))
        XCTAssertEqual(NumberCell.format(62.5, decimals: true), LogMath.kg(62.5))
        XCTAssertEqual(NumberCell.format(8, decimals: false), "8")
    }

    func testSessionStartsRoutineWithPreviousWeights() {
        let session = WorkoutSession()
        session.discard()
        session.start(title: "R", routineID: nil, items: [RoutineItem(liftID: "squat", sets: 3, reps: 5)]) { _ in
            [LoggedSet(kind: .normal, kg: 80, reps: 5, done: true), LoggedSet(kind: .normal, kg: 82.5, reps: 5, done: true)]
        }
        let sets = session.current?.entries.first?.sets ?? []
        XCTAssertEqual(sets.count, 3)
        XCTAssertEqual(sets.map(\.kg), [80, 82.5, 82.5])
        XCTAssertEqual(session.current?.entries.first?.targetReps, 5)
        if let first = sets.first, let entry = session.current?.entries.first?.id {
            session.toggleDone(first, in: entry)
            XCTAssertEqual(session.current?.doneSetCount, 1)
        }
        session.discard()
        XCTAssertNil(session.current)
    }

    func testPlatesPerSide() {
        let a = LogMath.platesPerSide(target: 100, bar: 20)
        XCTAssertEqual(a.plates, [20, 20])
        XCTAssertEqual(a.rest, 0)
        let b = LogMath.platesPerSide(target: 142.5, bar: 20)
        XCTAssertEqual(b.plates, [20, 20, 20, 1.25])
        XCTAssertEqual(b.rest, 0)
        XCTAssertTrue(LogMath.platesPerSide(target: 20, bar: 20).plates.isEmpty)
        XCTAssertEqual(LogMath.platesPerSide(target: 21, bar: 20).rest, 0.5)
    }

    func testSupersetRotation() {
        var a = LoggedExercise(liftID: "bench", sets: [LoggedSet(), LoggedSet()])
        a.linkedNext = true
        let b = LoggedExercise(liftID: "row", sets: [LoggedSet(), LoggedSet()])
        let c = LoggedExercise(liftID: "squat", sets: [LoggedSet()])
        var entries = [a, b, c]
        XCTAssertEqual(LogMath.supersetGroup(entries, at: 1), [0, 1])
        XCTAssertEqual(LogMath.supersetGroup(entries, at: 2), [2])
        entries[0].sets[0].done = true
        let next = LogMath.nextInSuperset(entries, after: 0)
        XCTAssertEqual(next?.index, 1)
        XCTAssertEqual(next?.wraps, false)
        entries[1].sets[0].done = true
        let back = LogMath.nextInSuperset(entries, after: 1)
        XCTAssertEqual(back?.index, 0)
        XCTAssertEqual(back?.wraps, true)
        XCTAssertNil(LogMath.nextInSuperset(entries, after: 2))
    }

    func testWarmupSets() {
        let sets = LogMath.warmupSets(workKg: 100, bar: 20, step: 2.5)
        XCTAssertEqual(sets.map(\.kg), [20, 40, 60, 80])
        XCTAssertEqual(sets.map(\.reps), [10, 5, 3, 2])
        XCTAssertTrue(sets.allSatisfy { $0.kind == .warmup && !$0.done })
        XCTAssertEqual(LogMath.warmupSets(workKg: 30, bar: 20, step: 2.5).map(\.kg), [20, 22.5])
        XCTAssertTrue(LogMath.warmupSets(workKg: 20, bar: 20, step: 2.5).isEmpty)
    }

    func testReplaceKeepsSetCountAndClearsValues() {
        let session = WorkoutSession()
        session.discard()
        session.startEmpty()
        session.add(liftIDs: ["bench"])
        guard let entry = session.current?.entries.first else { return XCTFail("kein Eintrag") }
        session.addSet(to: entry.id)
        session.replace(entry: entry.id, with: "squat")
        XCTAssertEqual(session.current?.entries.first?.liftID, "squat")
        XCTAssertEqual(session.current?.entries.first?.sets.count, 2)
        XCTAssertNil(session.current?.entries.first?.sets.first?.kg)
        session.discard()
    }

    func testCompleteFilledSetsOnFinish() {
        let session = WorkoutSession()
        session.discard()
        session.startEmpty()
        session.add(liftIDs: ["bench"])
        guard let entry = session.current?.entries.first, let first = entry.sets.first else { return XCTFail("kein Eintrag") }
        session.update(LoggedSet(id: first.id, kind: .normal, kg: 60, reps: 8, done: false), in: entry.id)
        session.addSet(to: entry.id)
        XCTAssertEqual(session.current?.openFilledCount, 2)
        session.completeFilledSets()
        XCTAssertEqual(session.current?.doneSetCount, 2)
        XCTAssertEqual(session.current?.openFilledCount, 0)
        session.discard()
    }

    /// Befund P4 (FREIGABE.md): Vorwerte nach Satz-Art zuordnen, Aufwärmsätze zählen bei Arbeitssätzen nicht mit.
    func testPreviousSetMatchesByKind() {
        let lastTime = [set(40, 10, kind: .warmup), set(65, 8), set(67.5, 8), set(70, 6)]
        // Heute ohne Aufwärmsatz: Satz 1 bekommt 65 kg, nicht den Aufwärmsatz.
        let today = [LoggedSet(), LoggedSet(), LoggedSet()]
        XCTAssertEqual(LogMath.previousSet(at: 0, in: today, previous: lastTime)?.kg, 65)
        XCTAssertEqual(LogMath.previousSet(at: 2, in: today, previous: lastTime)?.kg, 70)
        // Heute mit Aufwärmsatz: Aufwärm ↔ Aufwärm, Arbeitssatz 1 ↔ Arbeitssatz 1.
        let withWarmup = [LoggedSet(kind: .warmup), LoggedSet(), LoggedSet()]
        XCTAssertEqual(LogMath.previousSet(at: 0, in: withWarmup, previous: lastTime)?.kg, 40)
        XCTAssertEqual(LogMath.previousSet(at: 1, in: withWarmup, previous: lastTime)?.kg, 65)
        XCTAssertEqual(LogMath.previousSet(at: 2, in: withWarmup, previous: lastTime)?.kg, 67.5)
        // Zwei Aufwärmsätze heute, letztes Mal nur einer: Spalte leer, „Letztes Mal“ nimmt den letzten Aufwärmsatz.
        let twoWarmups = [LoggedSet(kind: .warmup), LoggedSet(kind: .warmup), LoggedSet()]
        XCTAssertNil(LogMath.previousSet(at: 1, in: twoWarmups, previous: lastTime))
        XCTAssertEqual(LogMath.previousSet(at: 1, in: twoWarmups, previous: lastTime, fallbackToLast: true)?.kg, 40)
        XCTAssertEqual(LogMath.previousSet(at: 2, in: twoWarmups, previous: lastTime)?.kg, 65)
        // Mehr Arbeitssätze als letztes Mal: nur mit Rückfall der letzte Arbeitssatz, nie ein Aufwärmsatz.
        let four = [LoggedSet(), LoggedSet(), LoggedSet(), LoggedSet()]
        XCTAssertNil(LogMath.previousSet(at: 3, in: four, previous: lastTime))
        XCTAssertEqual(LogMath.previousSet(at: 3, in: four, previous: lastTime, fallbackToLast: true)?.kg, 70)
        // Letztes Mal nur Aufwärmsätze: kein Vorwert für Arbeitssätze.
        XCTAssertNil(LogMath.previousSet(at: 0, in: today, previous: [set(40, 10, kind: .warmup)], fallbackToLast: true))
        XCTAssertNil(LogMath.previousSet(at: 5, in: today, previous: lastTime))
    }

    /// Startwerte einer Routine und „Letztes Mal“ zeigen denselben Satz (kein Aufwärmsatz in Satz 1).
    func testRoutineStartIgnoresWarmupsLikeFocusRow() {
        let lastTime = [set(40, 10, kind: .warmup), set(65, 8), set(67.5, 8)]
        let session = WorkoutSession()
        session.discard()
        session.start(title: "R", routineID: nil, items: [RoutineItem(liftID: "squat", sets: 3, reps: 8)]) { _ in lastTime }
        let sets = session.current?.entries.first?.sets ?? []
        XCTAssertEqual(sets.map(\.kg), [65, 67.5, 67.5])
        for index in sets.indices {
            XCTAssertEqual(LogMath.previousSet(at: index, in: sets, previous: lastTime, fallbackToLast: true)?.kg, sets[index].kg)
        }
        session.discard()
    }

    /// Soll P12: Entwurf und Pausen-Uhr überstehen einen Neustart (neue `WorkoutSession` liest den Entwurf).
    func testDraftAndRestTimerSurviveRestart() {
        let first = WorkoutSession()
        first.discard()
        first.startEmpty()
        first.add(liftIDs: ["squat"])
        first.startRest(seconds: 120)
        let end = first.restEnd

        let second = WorkoutSession()
        XCTAssertEqual(second.current?.entries.first?.liftID, "squat")
        XCTAssertNotNil(second.restEnd)
        XCTAssertEqual(second.restEnd?.timeIntervalSinceReferenceDate ?? 0, end?.timeIntervalSinceReferenceDate ?? -1, accuracy: 0.01)
        XCTAssertEqual(second.restTotal, 120)
        XCTAssertNotNil(second.restRemaining())

        // Beendete Pause wird nicht wiederhergestellt.
        second.stopRest()
        XCTAssertNil(WorkoutSession().restEnd)
        second.discard()
        XCTAssertNil(WorkoutSession().current)
    }

    /// Ältere Entwürfe ohne Pausen-Felder bleiben lesbar.
    func testOldDraftWithoutRestFieldsDecodes() throws {
        let old = #"{"start":0,"title":"Alt","entries":[]}"#
        let decoded = try JSONDecoder().decode(ActiveWorkout.self, from: Data(old.utf8))
        XCTAssertEqual(decoded.title, "Alt")
        XCTAssertNil(decoded.restEnd)
        XCTAssertNil(decoded.restTotal)
    }

    /// Soll 6b „Pausen-Uhr je Übung“: Ältere Trainings und Routinen (ohne Pause je Übung) bleiben lesbar.
    func testOldEntriesAndRoutineItemsWithoutRestDecode() throws {
        let oldEntry = #"""
        [{"id":"8C0B5B9E-7C55-4B7A-9B0A-1D2E3F405162","liftID":"squat","note":"",
          "sets":[{"id":"1C0B5B9E-7C55-4B7A-9B0A-1D2E3F405162","kind":"normal","kg":60,"reps":5,"done":true}],
          "targetReps":5}]
        """#
        let entries = try JSONDecoder().decode([LoggedExercise].self, from: Data(oldEntry.utf8))
        XCTAssertEqual(entries.first?.liftID, "squat")
        XCTAssertNil(entries.first?.restSeconds)
        XCTAssertNil(entries.first?.restChanged)
        XCTAssertNil(entries.first?.linkedNext)

        let oldItems = #"[{"id":"2C0B5B9E-7C55-4B7A-9B0A-1D2E3F405162","liftID":"bench_press","sets":3,"reps":8}]"#
        let items = try JSONDecoder().decode([RoutineItem].self, from: Data(oldItems.utf8))
        XCTAssertEqual(items.first?.reps, 8)
        XCTAssertNil(items.first?.restSeconds)

        // Gespeicherte Routine mit altem JSON liest sich über `items`, neue Werte überstehen Speichern und Lesen.
        let routine = Routine(name: "R", items: [])
        routine.itemsData = Data(oldItems.utf8)
        XCTAssertEqual(routine.items.count, 1)
        var changed = routine.items
        changed[0].restSeconds = 150
        routine.items = changed
        XCTAssertEqual(routine.items.first?.restSeconds, 150)
    }

    /// Pause nach einem Satz: eigener Wert der Übung, sonst Standard; im Supersatz gilt die letzte Übung der Runde.
    func testRestSelectionPerExercise() {
        var a = LoggedExercise(liftID: "bench", sets: [LoggedSet()])
        var b = LoggedExercise(liftID: "row", sets: [LoggedSet()])
        var c = LoggedExercise(liftID: "squat", sets: [LoggedSet()])
        let d = LoggedExercise(liftID: "plank", sets: [LoggedSet()])
        c.restSeconds = 180
        XCTAssertEqual(LogMath.restSeconds([a, b, c, d], at: 2, fallback: 90), 180)
        XCTAssertEqual(LogMath.restSeconds([a, b, c, d], at: 3, fallback: 90), 90)
        XCTAssertEqual(LogMath.restSeconds([a, b, c, d], at: 3, fallback: 0), 0)
        // Supersatz a+b: Wert von b gilt für beide, a's eigener Wert zählt nicht.
        a.linkedNext = true
        a.restSeconds = 30
        b.restSeconds = 120
        XCTAssertEqual(LogMath.restSeconds([a, b, c, d], at: 0, fallback: 90), 120)
        XCTAssertEqual(LogMath.restSeconds([a, b, c, d], at: 1, fallback: 90), 120)
        // Letzte Übung der Runde ohne eigenen Wert: Standard.
        b.restSeconds = nil
        XCTAssertEqual(LogMath.restSeconds([a, b, c, d], at: 0, fallback: 75), 75)
        // Ungültiger Index: Standard, nie negativ.
        XCTAssertEqual(LogMath.restSeconds([a], at: 5, fallback: 60), 60)
        XCTAssertEqual(LogMath.restSeconds([a], at: 5, fallback: -1), 0)
    }

    /// Routine → Training übernimmt die Pause; der Haken startet die Pause der Übung.
    func testSessionUsesExerciseRest() {
        let session = WorkoutSession()
        session.discard()
        var item = RoutineItem(liftID: "squat", sets: 2, reps: 5)
        item.restSeconds = 45
        session.start(title: "R", routineID: nil, items: [item]) { _ in [] }
        guard let entry = session.current?.entries.first, let first = entry.sets.first else { return XCTFail("kein Eintrag") }
        XCTAssertEqual(entry.restSeconds, 45)
        XCTAssertNil(entry.restChanged)
        session.toggleDone(first, in: entry.id)
        XCTAssertEqual(session.restTotal, 45)
        session.setRest(150, for: entry.id)
        XCTAssertEqual(session.current?.entries.first?.restSeconds, 150)
        XCTAssertEqual(session.current?.entries.first?.restChanged, true)
        XCTAssertEqual(session.restSeconds(for: entry.id), 150)
        session.setRest(nil, for: entry.id)
        XCTAssertEqual(session.restSeconds(for: entry.id), session.restDefault)
        session.discard()
    }

    /// Beim Speichern gehen nur im Training geänderte Pausen in die Routine (erste passende Übung je Eintrag).
    func testApplyChangedRestToRoutine() {
        var items = [RoutineItem(liftID: "squat"), RoutineItem(liftID: "bench"), RoutineItem(liftID: "squat")]
        items[1].restSeconds = 60
        items[2].restSeconds = 240
        var squat1 = LoggedExercise(liftID: "squat", sets: [LoggedSet()])
        squat1.restSeconds = 120
        squat1.restChanged = true
        let bench = LoggedExercise(liftID: "bench", sets: [LoggedSet()]) // unverändert: bleibt 60
        var squat2 = LoggedExercise(liftID: "squat", sets: [LoggedSet()])
        squat2.restChanged = true // auf Standard zurückgesetzt
        let extra = LoggedExercise(liftID: "plank", sets: [LoggedSet()]) // nicht in der Routine
        let result = LogMath.applyChangedRest(from: [squat1, bench, squat2, extra], to: items)
        XCTAssertEqual(result.map(\.restSeconds), [120, 60, nil])
        XCTAssertEqual(result.map(\.liftID), ["squat", "bench", "squat"])
        // Ohne Änderung bleibt alles gleich.
        XCTAssertEqual(LogMath.applyChangedRest(from: [bench], to: items), items)
    }

    func testRoutineFromFreeWorkout() {
        let entries = [
            LoggedExercise(liftID: "squat", sets: [set(40, 10, kind: .warmup), set(80, 5), set(85, 5), set(90, 4, done: false)]),
            LoggedExercise(liftID: "bench", sets: [set(60, 8, done: false)]),
        ]
        let items = LogMath.routineItems(from: entries)
        XCTAssertEqual(items.count, 1)
        XCTAssertEqual(items.first?.liftID, "squat")
        XCTAssertEqual(items.first?.sets, 2)
        XCTAssertEqual(items.first?.reps, 5)
        XCTAssertEqual(items.first?.kg, 85)
    }

    /// Übungs-Auswahl: Suche, Muskel und Gerät wirken zusammen, eigene Übungen inklusive (Soll 6b, Filter nach Gerät).
    func testPickerFilterCombinesMuscleEquipmentAndSearch() {
        let ownCable = Lift(id: "custom.a", name: "Kabel-Crossover eng", muscle: .chest, equipment: .cable, measure: .weightReps, technique: nil)
        let ownBarbell = Lift(id: "custom.b", name: "Schrägbank breit", muscle: .chest, equipment: .barbell, measure: .weightReps, technique: nil)
        let own = [ownCable, ownBarbell]

        // Ohne Filter: alle eigenen zuerst, dann die ganze Bibliothek.
        let all = LiftLibrary.filtered(own: own, query: "", muscle: nil, equipment: nil)
        XCTAssertEqual(all.count, own.count + ExerciseLibrary.all.count)
        XCTAssertEqual(all.first?.id, "custom.a")

        // Nur Gerät: jede Übung hat genau dieses Gerät.
        let barbell = LiftLibrary.filtered(own: own, query: "", muscle: nil, equipment: .barbell)
        XCTAssertFalse(barbell.isEmpty)
        XCTAssertTrue(barbell.allSatisfy { $0.equipment == .barbell })
        XCTAssertTrue(barbell.contains { $0.id == "custom.b" })
        XCTAssertFalse(barbell.contains { $0.id == "custom.a" })
        XCTAssertTrue(barbell.contains { $0.id == "squat" })

        // Muskel und Gerät zusammen.
        let chestBarbell = LiftLibrary.filtered(own: own, query: "", muscle: .chest, equipment: .barbell)
        XCTAssertTrue(chestBarbell.allSatisfy { $0.equipment == .barbell && $0.muscle == .chest }, "nur Hauptmuskel")
        XCTAssertTrue(chestBarbell.contains { $0.id == "bench_press" })
        XCTAssertFalse(chestBarbell.contains { $0.id == "push_up" })
        XCTAssertFalse(chestBarbell.contains { $0.id == "squat" })

        let chestBodyweight = LiftLibrary.filtered(own: own, query: "", muscle: .chest, equipment: .bodyweight)
        XCTAssertTrue(chestBodyweight.contains { $0.id == "push_up" })
        XCTAssertFalse(chestBodyweight.contains { $0.id == "bench_press" })

        // Suche dazu: deutscher und englischer Name, ohne Groß/klein und Akzente.
        let benchBarbell = LiftLibrary.filtered(own: own, query: "bench", muscle: .chest, equipment: .barbell).map(\.id)
        XCTAssertTrue(benchBarbell.contains("bench_press"))
        XCTAssertFalse(benchBarbell.contains("db_bench_press"))
        XCTAssertFalse(benchBarbell.contains("custom.b"))
        let benchDE = LiftLibrary.filtered(own: own, query: "Bankdrucken", muscle: .chest, equipment: .dumbbell).map(\.id)
        XCTAssertTrue(benchDE.contains("db_bench_press"))
        XCTAssertFalse(benchDE.contains("bench_press"))
        XCTAssertTrue(LiftLibrary.filtered(own: own, query: "bench press", muscle: .chest, equipment: .bodyweight).isEmpty, "Bankdrücken gibt es nicht mit Eigengewicht (Bankdips zählen nicht)")
        XCTAssertEqual(LiftLibrary.filtered(own: own, query: "crossover", muscle: .chest, equipment: .cable).first?.id, "custom.a")
        XCTAssertFalse(LiftLibrary.filtered(own: own, query: "crossover", muscle: .back, equipment: nil).contains { $0.id == "custom.a" })
    }
    /// Soll 6b „RPE je Satz“: Sätze ohne `rpe` (ältere Daten) bleiben lesbar, ein eingetragener Wert übersteht Speichern und Lesen.
    func testOldSetWithoutRPEDecodesAndNewValueRoundTrips() throws {
        let old = #"[{"id":"1C0B5B9E-7C55-4B7A-9B0A-1D2E3F405162","kind":"normal","kg":60,"reps":5,"done":true}]"#
        let sets = try JSONDecoder().decode([LoggedSet].self, from: Data(old.utf8))
        XCTAssertEqual(sets.count, 1)
        XCTAssertEqual(sets.first?.reps, 5)
        XCTAssertNil(sets.first?.rpe)

        var entry = LoggedExercise(liftID: "squat", sets: sets)
        entry.sets[0].rpe = 7.5
        let saved = workout(daysAgo: 1, [entry])
        XCTAssertEqual(saved.entries.first?.sets.first?.rpe, 7.5)
    }

    /// Steigern-Hinweis: „noch Luft“ nur, wenn jeder erledigte Arbeitssatz eine RPE bis 8 hat (Aufwärmsätze zählen nicht).
    func testAllSetsEasyNeedsRPEOnEveryWorkingSet() {
        var a = set(60, 10), b = set(60, 10)
        var warmup = set(20, 10, kind: .warmup)
        XCTAssertFalse(LogMath.allSetsEasy([]))
        XCTAssertFalse(LogMath.allSetsEasy([a, b]))
        a.rpe = 7
        XCTAssertFalse(LogMath.allSetsEasy([a, b]))
        b.rpe = 8
        warmup.rpe = 10
        XCTAssertTrue(LogMath.allSetsEasy([warmup, a, b]))
        b.rpe = 8.5
        XCTAssertFalse(LogMath.allSetsEasy([a, b]))
        XCTAssertEqual(RPE.choices, [6, 7, 7.5, 8, 8.5, 9, 9.5, 10])
    }

    /// Export: letzte Spalte RPE, leer ohne Angabe.
    func testCSVHasRPEColumn() {
        var rated = set(60, 5)
        rated.rpe = 8
        let entry = LoggedExercise(liftID: "squat", sets: [rated, set(60, 5)])
        let lines = LogExport.csv([workout(daysAgo: 1, [entry])], custom: [], unit: .kg).split(separator: "\n").map(String.init)
        XCTAssertEqual(lines.count, 3)
        XCTAssertEqual(lines[0].components(separatedBy: ";").last, T("rpe.short"))
        XCTAssertEqual(lines[1].components(separatedBy: ";").last, "8")
        XCTAssertEqual(lines[2].components(separatedBy: ";").last, "")
        XCTAssertEqual(lines[2].components(separatedBy: ";").count, lines[0].components(separatedBy: ";").count)
    }

    // MARK: Statistik je Woche und Körpermaße (Soll 6b)

    private func fixedCalendar() -> Calendar {
        var calendar = Calendar(identifier: .iso8601)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .current
        return calendar
    }

    /// Dauer (Minuten), Wiederholungen (nur erledigte Arbeitssätze, ohne Halte-Übungen), Trainings und Volumen je Woche.
    func testWeeklyDurationRepsAndCount() {
        let calendar = fixedCalendar()
        // Mittwoch, 16.12.2026, 12:00 UTC.
        let now = Date(timeIntervalSince1970: 1_797_422_400)
        func at(daysAgo: Int, minutes: Double, _ entries: [LoggedExercise]) -> Workout {
            let start = calendar.date(byAdding: .day, value: -daysAgo, to: now) ?? now
            return Workout(start: start, end: start.addingTimeInterval(minutes * 60), title: "T", entries: entries)
        }
        let a = at(daysAgo: 1, minutes: 60, [
            LoggedExercise(liftID: "squat", sets: [set(40, 10, kind: .warmup), set(60, 8), set(60, 8), set(60, 8, done: false)]),
            LoggedExercise(liftID: "plank", sets: [set(nil, 40)])
        ])
        let b = at(daysAgo: 0, minutes: 30, [LoggedExercise(liftID: "push_up", sets: [set(nil, 12)])])
        let c = at(daysAgo: 7, minutes: 45, [LoggedExercise(liftID: "bench_press", sets: [set(50, 5), set(50, 5), set(50, 5)])])
        let old = at(daysAgo: 30, minutes: 90, [LoggedExercise(liftID: "squat", sets: [set(60, 8)])])
        let all = [a, b, c, old]

        XCTAssertEqual(LogMath.repCount(a), 16, "Aufwärmsatz, offener Satz und Halte-Übung zählen nicht")
        XCTAssertEqual(LogMath.weeklyMinutes(all, weeks: 2, now: now, calendar: calendar).map { $0.value }, [45, 90])
        XCTAssertEqual(LogMath.weeklyReps(all, weeks: 2, now: now, calendar: calendar).map { $0.value }, [15, 28])
        XCTAssertEqual(LogMath.weeklyWorkoutCount(all, weeks: 2, now: now, calendar: calendar).map { $0.value }, [1, 2])
        let volume = LogMath.weeklyMetric(all, metric: .volume, weeks: 2, now: now, calendar: calendar)
        XCTAssertEqual(volume.map { $0.value }, [750, a.volume + b.volume])
        // Gleiche Wochen wie das bisherige Volumen-Diagramm.
        let legacy = LogMath.weeklyVolume(all, weeks: 2, now: now, calendar: calendar)
        XCTAssertEqual(volume.map { $0.week }, legacy.map { $0.week })
        XCTAssertEqual(volume.map { $0.value }, legacy.map { $0.volume })
        XCTAssertEqual(LogMath.weeklyMetric(all, metric: .reps, weeks: 6, now: now, calendar: calendar).count, 6)
        XCTAssertTrue(LogMath.weeklyMetric(all, metric: .reps, weeks: 0, now: now, calendar: calendar).isEmpty)
    }

    func testPercentChange() {
        XCTAssertEqual(LogMath.percentChange([10, 10, 15, 15], weeks: 2), 50)
        XCTAssertEqual(LogMath.percentChange([20, 20, 10, 10], weeks: 2), -50)
        XCTAssertNil(LogMath.percentChange([0, 0, 5, 5], weeks: 2), "ohne Wert davor kein Prozent")
        XCTAssertNil(LogMath.percentChange([5, 5, 5], weeks: 2), "zu kurzer Zeitraum")
    }

    /// Alte Einträge ohne Art bleiben Körpergewicht; neue Arten werden als Text gespeichert.
    func testBodyMeasureKindIsBackwardCompatible() {
        let old = BodyMeasure(weightKg: 78.4)
        XCTAssertNil(old.kind)
        XCTAssertEqual(old.measureKind, .weight)
        let waist = BodyMeasure(kind: .waist, value: 85)
        XCTAssertEqual(waist.kind, "waist")
        XCTAssertEqual(waist.measureKind, .waist)
        XCTAssertEqual(waist.weightKg, 85)
        XCTAssertNil(BodyMeasure(kind: .weight, value: 80).kind)
        waist.kind = "neck_later"
        XCTAssertNil(waist.measureKind, "unbekannte spätere Art wird nicht als Gewicht gezeigt")
        XCTAssertEqual(BodyMeasureKind.bodyFat.rawValue, "body_fat")
        XCTAssertEqual(BodyMeasureKind.upperArm.rawValue, "upper_arm")
        for kind in BodyMeasureKind.allCases {
            XCTAssertFalse(kind.title.hasPrefix("measure.kind."), kind.rawValue)
        }
    }

    /// Umfänge in cm, bei Einheit lb in Zoll (2,54 cm); Körperfett bleibt Prozent, Gewicht folgt kg/lb.
    func testBodyMeasureUnitConversion() {
        XCTAssertEqual(BodyMeasureKind.centimeters(fromInches: 1), 2.54, accuracy: 1e-12)
        XCTAssertEqual(BodyMeasureKind.inches(fromCentimeters: 100), 39.37, accuracy: 1e-9)
        for typed in [10, 12.5, 33.1, 34.25, 40] as [Double] {
            let stored = BodyMeasureKind.waist.stored(from: typed, unit: .lb)
            XCTAssertEqual(BodyMeasureKind.waist.value(stored, unit: .lb), typed, accuracy: 1e-9, "\(typed) in")
        }
        XCTAssertEqual(BodyMeasureKind.waist.stored(from: 85, unit: .kg), 85)
        XCTAssertEqual(BodyMeasureKind.thigh.value(55, unit: .kg), 55)
        XCTAssertEqual(BodyMeasureKind.bodyFat.stored(from: 18.5, unit: .lb), 18.5)
        XCTAssertEqual(BodyMeasureKind.bodyFat.value(18.5, unit: .lb), 18.5)
        XCTAssertEqual(BodyMeasureKind.weight.stored(from: 100, unit: .lb), WeightUnit.lb.kilograms(from: 100), accuracy: 1e-12)
        XCTAssertEqual(BodyMeasureKind.weight.format(80, unit: .lb), WeightUnit.lb.format(80))
        XCTAssertTrue(BodyMeasureKind.waist.format(85, unit: .kg).contains(LogMath.kg(85)))
        XCTAssertTrue(BodyMeasureKind.waist.format(85, unit: .lb).contains(LogMath.kg(33.5)))
        XCTAssertEqual(BodyMeasureKind.waist.symbol(unit: .kg), T("measures.unit.cm"))
        XCTAssertEqual(BodyMeasureKind.waist.symbol(unit: .lb), T("measures.unit.in"))
        // Tippfehler werden abgefangen.
        XCTAssertNil(BodyMeasureKind.bodyFat.parse(180, unit: .kg))
        XCTAssertNil(BodyMeasureKind.weight.parse(nil, unit: .kg))
        XCTAssertEqual(BodyMeasureKind.bodyFat.parse(18, unit: .kg), 18)
        XCTAssertNil(BodyMeasureKind.upperArm.parse(350, unit: .kg))
        XCTAssertEqual(BodyMeasureKind.upperArm.parse(14, unit: .lb) ?? 0, 35.56, accuracy: 1e-9)
    }
}
