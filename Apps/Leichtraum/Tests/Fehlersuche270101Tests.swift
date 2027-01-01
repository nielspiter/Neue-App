import SwiftData
import UserNotifications
import XCTest
@testable import Leichtraum

/// Fehlersuche 1.1.2027.
@MainActor
final class Fehlersuche270101Tests: XCTestCase {
    /// Erinnerungen kommen auch bei offener App. Die Uhr meldet sich dort selbst und nicht doppelt.
    func testRemindersShowWhileTheAppIsOpen() {
        XCTAssertTrue(UNUserNotificationCenter.current().delegate is OpenAppReminders)
        XCTAssertEqual(OpenAppReminders.options(for: "core.trial"), [.banner, .list, .sound])
        XCTAssertEqual(OpenAppReminders.options(for: FocusTimerView.reminderID), [])
    }

    /// Gleicher Titel in zwei Zonen: Nur die Aufgabe der genannten Zone geht wieder auf.
    func testAfterPhotoReopensTheTaskOfItsOwnZone() {
        let tasks = [PlanTask(title: "Sortieren", zone: "Regal", isDone: true), PlanTask(title: "Sortieren", zone: "Boden", isDone: true)]
        let merged = Tally.merge(tasks, left: [PlanTask(title: "Sortieren", zone: "Boden")])
        XCTAssertEqual(merged.map(\.isDone), [true, false])
    }

    /// Um 23:55 Uhr war die Zeit um, geöffnet wird die App erst am Morgen: Der Block zählt für gestern.
    func testBlockCountsForTheDayItEnded() {
        let end = Date(timeIntervalSince1970: 1_798_757_700)
        let morning = end.addingTimeInterval(9 * 3600)
        XCTAssertEqual(TimerRun.day(end: end, isPaused: false, now: morning), end)
        // Vorzeitig fertig oder pausiert: jetzt.
        XCTAssertEqual(TimerRun.day(end: morning, isPaused: false, now: end), end)
        XCTAssertEqual(TimerRun.day(end: end, isPaused: true, now: morning), morning)
    }

    /// Ein Doppeltipp entschied auch das nächste, noch ungelesene Ding.
    func testSecondTapOfADoubleTapDoesNotDecideTheNextThing() {
        let turn = Date(timeIntervalSince1970: 1_000)
        XCTAssertTrue(DecisionView.isDoubleTap(since: turn, now: turn.addingTimeInterval(0.2)))
        XCTAssertFalse(DecisionView.isDoubleTap(since: turn, now: turn.addingTimeInterval(0.6)))
        XCTAssertFalse(DecisionView.isDoubleTap(since: .distantPast, now: turn))
    }

    /// In „Heute“ gelöscht, in „Räume“ noch offen: Die Seite des gelöschten Raums fällt weg.
    func testPagesOfADeletedRoomClose() throws {
        let setup = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Space.self, FocusSession.self, configurations: setup)
        let context = container.mainContext
        let gone = Space(plan: try Fixture.demo("DemoPlan", "de"), photo: nil)
        let stays = Space(plan: try Fixture.demo("DemoPlan", "de"), photo: nil)
        context.insert(gone)
        context.insert(stays)
        try context.save()
        let path: [SpacesRoute] = [.space(gone), .space(stays)]
        context.delete(gone)
        try context.save()
        XCTAssertTrue(gone.isGone)
        XCTAssertFalse(stays.isGone)
        XCTAssertEqual(SpacesRoute.kept(path, among: [stays.persistentModelID]).count, 1)
    }
}
