import UserNotifications
import XCTest
import SwiftData
import PhotoCore
@testable import Haltungscheck

/// Gesamtprüfung 24.12.2026: je behobenem Fehler eine Prüfung der Wirkung.
@MainActor
final class PruefungTests: XCTestCase {
    override func tearDown() {
        AppLanguage.chosen = ""
        super.tearDown()
    }

    private func set(_ kg: Double?, _ reps: Int?, done: Bool = true, kind: SetKind = .normal) -> LoggedSet {
        LoggedSet(kind: kind, kg: kg, reps: reps, done: done)
    }

    private func entry(_ id: String, linked: Bool? = nil, _ sets: [LoggedSet] = []) -> LoggedExercise {
        var result = LoggedExercise(liftID: id, sets: sets)
        result.linkedNext = linked
        return result
    }

    private func date(_ text: String) throws -> Date {
        try XCTUnwrap(ISO8601DateFormatter().date(from: text))
    }

    private func zone(_ name: String) throws -> TimeZone {
        try XCTUnwrap(TimeZone(identifier: name))
    }

    // MARK: Tag und Uhrzeit

    /// 23:30 Uhr UTC am 31.12. ist in Wien schon der 1. Januar.
    func testExportsUseTheDayOfTheIPhone() throws {
        let start = try date("2026-12-31T23:30:00Z")
        let vienna = try zone("Europe/Vienna")
        let workout = Workout(start: start, end: start.addingTimeInterval(600), title: "T", entries: [entry("squat", [set(60, 5)])])
        let line = try XCTUnwrap(LogExport.csv([workout], custom: [], unit: .kg, timeZone: vienna).components(separatedBy: "\n").dropFirst().first)
        XCTAssertTrue(line.hasPrefix("2027-01-01"), line)
        XCTAssertTrue(line.contains("00:30"), line)
        XCTAssertEqual(LogBackup.dayStamp(start, timeZone: vienna), "2027-01-01")
        XCTAssertEqual(LogBackup.dayStamp(start, timeZone: try zone("America/New_York")), "2026-12-31")

        let analysis = DemoData.analysis(exercise: .squat, faults: [])
        let check = TechniqueCheck(date: start, exercise: "squat", photo: nil, analysis: analysis)
        XCTAssertTrue(ExportFile.csv([check], timeZone: vienna).contains("2027-01-01"))
    }

    func testHoldsStandUnderSecondsInTheTable() throws {
        let workout = Workout(start: .now, end: .now, title: "T", entries: [entry("plank", [set(nil, 45)]), entry("squat", [set(60, 5)])])
        let lines = LogExport.csv([workout], custom: [], unit: .kg).components(separatedBy: "\n").map { $0.components(separatedBy: ";") }
        let reps = try XCTUnwrap(lines[0].firstIndex(of: T("set.col.reps")))
        let seconds = try XCTUnwrap(lines[0].firstIndex(of: T("set.col.sec")))
        XCTAssertEqual(lines[1][reps], "")
        XCTAssertEqual(lines[1][seconds], "45")
        XCTAssertEqual(lines[2][reps], "5")
        XCTAssertEqual(lines[2][seconds], "")
    }

    func testMeasureForAnEarlierDayCountsFromNoon() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try zone("Europe/Vienna")
        let now = try date("2026-12-24T18:00:00Z")
        XCTAssertEqual(MeasuresScreen.stamp(try date("2026-12-24T05:00:00Z"), now: now, calendar: calendar), now)
        XCTAssertEqual(MeasuresScreen.stamp(try date("2026-12-20T05:00:00Z"), now: now, calendar: calendar), try date("2026-12-20T11:00:00Z"))
    }

    // MARK: Laufendes Training

    /// Beenden vergessen: Das Training endet mit dem letzten Satz, nicht Stunden später.
    func testForgottenWorkoutEndsWithTheLastSet() {
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        var active = ActiveWorkout(title: "T")
        active.start = start
        let late = start.addingTimeInterval(8 * 3_600)
        XCTAssertEqual(active.endForSaving(now: late), late, "ohne erledigten Satz gibt es keinen besseren Zeitpunkt")
        active.lastDoneAt = start.addingTimeInterval(3_000)
        XCTAssertEqual(active.endForSaving(now: late), start.addingTimeInterval(3_000))
        let soon = start.addingTimeInterval(3_600)
        XCTAssertNil(active.forgottenEnd(now: soon))
        XCTAssertEqual(active.endForSaving(now: soon), soon)
    }

    func testDraftWithoutLastSetTimeStillOpens() throws {
        var active = ActiveWorkout(title: "Alt")
        active.lastDoneAt = .now
        let data = try JSONEncoder().encode(active)
        var json = try XCTUnwrap(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        XCTAssertNotNil(json.removeValue(forKey: "lastDoneAt"))
        let old = try JSONDecoder().decode(ActiveWorkout.self, from: try JSONSerialization.data(withJSONObject: json))
        XCTAssertEqual(old.title, "Alt")
        XCTAssertNil(old.lastDoneAt)
    }

    func testSwappingAnExerciseKeepsFinishedSets() throws {
        let session = WorkoutSession()
        session.discard()
        defer { session.discard() }
        session.startEmpty()
        session.add(liftIDs: ["bench_press"])
        let old = try XCTUnwrap(session.current?.entries.first)
        session.update(LoggedSet(id: old.sets[0].id, kg: 60, reps: 8, done: true), in: old.id)
        session.addSet(to: old.id)
        let fresh = session.replace(entry: old.id, with: "db_bench_press")
        let entries = try XCTUnwrap(session.current?.entries)
        XCTAssertEqual(entries.map(\.liftID), ["bench_press", "db_bench_press"])
        XCTAssertEqual(entries[0].sets.map(\.kg), [60])
        XCTAssertEqual(entries[1].id, fresh)
        XCTAssertEqual(entries[1].sets.count, 1)
        XCTAssertNil(entries[1].sets[0].kg)
        XCTAssertFalse(entries[1].sets[0].done)
    }

    /// Supersatz A+B, danach C: Entfernen und Verschieben lassen keine falsche Verbindung zurück.
    func testSupersetSurvivesMovingAndRemoving() throws {
        let list = [entry("a", linked: true), entry("b"), entry("c")]

        let swapped = WorkoutSession.moved(list, from: 0, down: true)
        XCTAssertEqual(swapped.map(\.liftID), ["b", "a", "c"])
        XCTAssertEqual(swapped.map { $0.linkedNext == true }, [true, false, false])

        let above = WorkoutSession.moved(list, from: 2, down: false)
        XCTAssertEqual(above.map(\.liftID), ["c", "a", "b"])
        XCTAssertEqual(above.map { $0.linkedNext == true }, [false, true, false])

        let out = WorkoutSession.moved(list, from: 1, down: true)
        XCTAssertEqual(out.map(\.liftID), ["a", "c", "b"])
        XCTAssertFalse(out.contains { $0.linkedNext == true })

        XCTAssertEqual(WorkoutSession.moved(list, from: 0, down: false), list)

        let session = WorkoutSession()
        session.discard()
        defer { session.discard() }
        session.startEmpty()
        session.add(liftIDs: ["squat", "lunge", "plank"])
        session.current?.entries[0].linkedNext = true
        let partner = try XCTUnwrap(session.current?.entries[1].id)
        session.remove(entry: partner)
        XCTAssertEqual(session.current?.entries.map(\.liftID), ["squat", "plank"])
        XCTAssertNotEqual(session.current?.entries.first?.linkedNext, true)
    }

    /// Der Haken in der Tabelle übernimmt, was blass im Feld steht.
    func testCheckMarkTakesTheShownValues() {
        let squat = LiftLibrary.lift("squat")
        let ready = WorkoutSession.readyToCheck(set(nil, nil, done: false), previous: set(60, 8), lift: squat, target: 10)
        XCTAssertEqual(ready.kg, 60)
        XCTAssertEqual(ready.reps, 8)
        let typed = WorkoutSession.readyToCheck(set(70, 5, done: false), previous: set(60, 8), lift: squat, target: 10)
        XCTAssertEqual(typed.kg, 70)
        XCTAssertEqual(typed.reps, 5)
        XCTAssertNil(WorkoutSession.readyToCheck(set(nil, nil, done: false), previous: nil, lift: squat, target: nil).reps)
    }

    // MARK: Ausdauer in Minuten

    func testCardioCountsMinutes() {
        let running = LiftLibrary.lift("running")
        XCTAssertTrue(running.countsMinutes)
        XCTAssertFalse(LiftLibrary.lift("plank").countsMinutes)
        XCTAssertEqual(running.amountTitle, T("set.col.min"))
        XCTAssertEqual(SetAmount.stored(30, inMinutes: true), 1_800)
        XCTAssertEqual(SetAmount.stored(2.5, inMinutes: true), 150)
        XCTAssertEqual(SetAmount.shown(1_800, inMinutes: true), 30)
        XCTAssertEqual(SetAmount.shown(45, inMinutes: false), 45)
        XCTAssertEqual(SetText.time(45), T("set.text.time", 45))
        XCTAssertEqual(SetText.time(1_800), "30:00 min")
        XCTAssertEqual(SetText.time(3_900), "1:05:00 h")
        XCTAssertNil(LogMath.advice(lift: running, previous: [set(nil, 1_200), set(nil, 1_200)], target: 1_200))
        XCTAssertEqual(RoutineItem.fresh(running).reps, 1_200)
        XCTAssertEqual(RoutineItem.fresh(LiftLibrary.lift("plank")).reps, 30)
        XCTAssertEqual(RoutineItem.fresh(LiftLibrary.lift("squat")).reps, 10)
    }

    // MARK: Statistik

    /// Die laufende Woche zählt nicht mit, und ohne vollen Vergleichszeitraum gibt es keine Zahl.
    func testChangeUsesFullWeeksOnly() {
        let week: TimeInterval = 7 * 86_400
        let first = Date(timeIntervalSince1970: 1_800_000_000)
        let values: [(week: Date, value: Double)] = [100, 150, 10].enumerated().map { index, value in
            (week: first.addingTimeInterval(Double(index) * week), value: value)
        }
        XCTAssertEqual(LogMath.fullWeeksChange(values, weeks: 1, firstWorkout: first.addingTimeInterval(3_600)), 50)
        XCTAssertNil(LogMath.fullWeeksChange(values, weeks: 1, firstWorkout: first.addingTimeInterval(week + 1)))
        XCTAssertNil(LogMath.fullWeeksChange(values, weeks: 1, firstWorkout: nil))
    }

    func testBestSetIsHeaviestThenMostReps() {
        let sets = [set(80, 1, kind: .warmup), set(60, 8), set(70, 5), set(70, 6), set(90, 3, done: false)]
        XCTAssertEqual(LogMath.bestSet(sets)?.kg, 70)
        XCTAssertEqual(LogMath.bestSet(sets)?.reps, 6)
        XCTAssertNil(LogMath.bestSet([]))
    }

    // MARK: Pläne und eigene Übungen

    /// „Zu Hause“ verspricht das eigene Körpergewicht: kein Gerät, keine Hantel, kein Gewichtsfeld.
    func testHomePlanNeedsNoEquipment() throws {
        let plan = try XCTUnwrap(StarterPlan.all.first { $0.id == "home" })
        for item in plan.items {
            let lift = LiftLibrary.lift(item.liftID)
            XCTAssertEqual(lift.equipment, .bodyweight, item.liftID)
            XCTAssertNotEqual(lift.measure, .weightReps, item.liftID)
        }
    }

    func testRemovedCustomLiftKeepsItsNameInHistory() throws {
        let container = try ModelContainer(for: Workout.self, Routine.self, CustomLift.self, BodyMeasure.self, TechniqueCheck.self, DrillLog.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let own = CustomLift(name: "Kabel-Trick", muscle: .back, equipment: .other, measure: .weightReps)
        own.hidden = true
        context.insert(own)
        try context.save()
        XCTAssertFalse(LiftLibrary.allLifts(custom: [own]).contains { $0.id == own.liftID })
        XCTAssertEqual(LiftLibrary.lift(own.liftID, custom: [own]).name, "Kabel-Trick")

        let backup = try LogBackup.make(from: context)
        XCTAssertEqual(backup.lifts.first?.hidden, true)
        let copy = try LogBackup.read(try backup.data())
        let other = try ModelContainer(for: Workout.self, Routine.self, CustomLift.self, BodyMeasure.self, TechniqueCheck.self, DrillLog.self,
                                       configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        _ = try copy.restore(into: other.mainContext)
        XCTAssertEqual(try other.mainContext.fetch(FetchDescriptor<CustomLift>()).first?.hidden, true)
    }

    // MARK: Sprache, Löschen, Abzeichen

    func testLanguageMatchesTheWishesOfTheIPhone() {
        XCTAssertEqual(AppLanguage.match(["pl-PL", "de-AT"]), "pl")
        XCTAssertEqual(AppLanguage.match(["sv-SE", "de-AT"]), "de")
        XCTAssertEqual(AppLanguage.match(["ja-JP"]), "en")
    }

    /// Sprache in den iPhone-Einstellungen geändert: Diese jüngere Wahl gilt.
    func testLanguageChangedInIPhoneSettingsWins() {
        AppLanguage.chosen = "fr"
        AppLanguage.adoptSystemChange()
        XCTAssertEqual(AppLanguage.chosen, "fr", "nichts geändert")
        UserDefaults.standard.set(["it-IT"], forKey: "AppleLanguages")
        AppLanguage.adoptSystemChange()
        XCTAssertEqual(AppLanguage.chosen, "")
        XCTAssertEqual(AppLanguage.effective, "it")
    }

    func testCoreTextsFollowTheChosenLanguageAtOnce() {
        AppLanguage.chosen = "fr"
        AppLanguage.applyToCore()
        let french = CoreText.current("common.close")
        AppLanguage.chosen = "pl"
        AppLanguage.applyToCore()
        XCTAssertNotEqual(CoreText.current("common.close"), french)
        AppLanguage.chosen = ""
        AppLanguage.applyToCore()
    }

    func testDeleteAllResetsSettings() throws {
        let suite = "setfolio.tests.reset"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        // „AppleLanguages“ gibt es auch für das ganze iPhone, der Wert dort bleibt sichtbar.
        let own = AppSettings.keys.filter { $0 != "AppleLanguages" }
        for key in own { defaults.set("x", forKey: key) }
        AppSettings.reset(defaults: defaults)
        for key in own { XCTAssertNil(defaults.object(forKey: key), key) }
        XCTAssertEqual(Set(AppSettings.keys).count, AppSettings.keys.count)
        for id in [TechniqueReminders.drillID, TechniqueReminders.recheckID, RestAlert.id, "haltungscheck.recheck.squat"] {
            XCTAssertTrue(TechniqueReminders.allIDs.contains(id), id)
        }
    }

    /// Version 1.0: nur erreichbare Abzeichen und kein „behoben“ aus einer Schätzung.
    func testBadgesWithoutPhotoCheck() {
        let video = AppRecipe.badges(aiPhotoCheck: false)
        XCTAssertFalse(video.contains { ["one_fault", "no_fault", "two_fewer"].contains($0.id) })
        XCTAssertEqual(video.first { $0.id == "fault_fixed" }?.title, T("badge.fault_fixed.video"))
        XCTAssertGreaterThan(AppRecipe.badges(aiPhotoCheck: true).count, video.count)
        XCTAssertFalse(AppRecipe.config.usesAI)
    }

    /// Fehlersuche 1.1.2027: Excel erkennt Umlaute nur mit dem Kennzeichen am Anfang der Datei.
    func testTablesOpenWithUmlautsInExcel() throws {
        let marker: [UInt8] = [0xEF, 0xBB, 0xBF]
        let workout = Workout(start: .now, end: .now, title: "Drücken", entries: [entry("bench", [set(80, 5)])])
        let log = try XCTUnwrap(LogExport.writeCSV([workout], custom: []))
        XCTAssertEqual(Array(try Data(contentsOf: log).prefix(3)), marker)
        XCTAssertEqual(Array(CSVText.file("Übung").prefix(3)), marker)
    }

    /// Eine Datei, die sich nicht öffnen lässt, wird gemeldet; selbst abbrechen nicht.
    @MainActor
    func testUnreadableFileIsReportedAndCancelIsNot() {
        XCTAssertNil(BackupScreen.openFailure(CocoaError(.userCancelled)))
        XCTAssertEqual(BackupScreen.openFailure(CocoaError(.fileReadNoPermission)), T("backup.failed.read"))
    }

    /// „- Ellbogen eng“ ist eine Notiz und keine Formel; Zahlen bleiben Zahlen.
    func testNotesAreNotReadAsFormulas() {
        XCTAssertEqual(CSVText.cell("- Ellbogen eng"), "'- Ellbogen eng")
        XCTAssertEqual(CSVText.cell("+2,5 kg nächstes Mal"), "'+2,5 kg nächstes Mal")
        XCTAssertEqual(CSVText.cell("=1;2"), "\"'=1;2\"")
        XCTAssertEqual(CSVText.cell("-20"), "-20")
        XCTAssertEqual(CSVText.cell("82,5"), "82,5")
        XCTAssertEqual(CSVText.cell("a\r\nb"), "\"a\r\nb\"")
    }

    /// Erinnerungen erscheinen auch bei offener App, nur das Pausenende nicht: Das zeigt die App selbst.
    func testRemindersShowWhileTheAppIsOpen() {
        XCTAssertTrue(UNUserNotificationCenter.current().delegate is OpenAppReminders)
        XCTAssertTrue(OpenAppReminders.options(for: TechniqueReminders.drillID).contains(.banner))
        XCTAssertTrue(OpenAppReminders.options(for: RestAlert.id).isEmpty)
    }
}
