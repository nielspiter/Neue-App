import PhotoCore
import XCTest
@testable import Leichtraum

/// Neue Gestaltung (`LookVariant.bold`): unbrauchbares Foto und abgelaufene Uhr.
final class NeueGestaltungTests: XCTestCase {
    func testNewLookOnlyInTestBuilds() {
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic)
    }

    private func advice(_ problem: String, summary: String = "", isSpace: Bool = false, isAfter: Bool = false) -> PhotoAdvice {
        PhotoAdvice.make(problem: problem, summary: summary, isSpace: isSpace, isAfter: isAfter)
    }

    func testTheReasonIsTheTitle() {
        XCTAssertEqual(advice("too_dark", summary: "Zu dunkel.").title, T("retry.dark.title"))
        XCTAssertEqual(advice("too_dark", summary: "Zu dunkel.").steps.first, T("retry.dark.fix"))
        XCTAssertEqual(advice("none").title, T("result.none.title"))
        // Ein erkannter Raum ohne Aufgaben heißt nicht „Kein Raum erkannt“.
        let empty = advice("none", summary: "Ein leerer Flur.", isSpace: true)
        XCTAssertEqual(empty.title, T("retry.noPlan.title"))
        XCTAssertFalse(empty.steps.contains("Ein leerer Flur."))
    }

    func testTheSentenceOfTheAIHelpsWhenNoRoomIsVisible() {
        XCTAssertEqual(advice("no_room", summary: "Zeig den Schrank.").steps.first, "Zeig den Schrank.")
        XCTAssertEqual(advice("no_room").steps.first, T("retry.noRoom.fix"))
    }

    func testAtMostThreeStepsAndNoneTwice() {
        for problem in ["too_dark", "too_close", "blurry", "no_room", "none", "neu"] {
            for isAfter in [false, true] {
                let steps = advice(problem, isAfter: isAfter).steps
                XCTAssertTrue((2...3).contains(steps.count), problem)
                XCTAssertEqual(Set(steps).count, steps.count, problem)
            }
        }
        XCTAssertFalse(advice("too_close").steps.contains(T("scan.tip.1")))
        XCTAssertTrue(advice("blurry", isAfter: true).steps.contains(T("scan.after.tip.1")))
    }

    func testZoneVanishesOnlyWithItsLastTask() throws {
        let plan = try Fixture.demo("DemoPlan", "de")
        let floor = plan.tasks.filter { $0.zone == plan.tasks[0].zone }
        XCTAssertEqual(floor.count, 2)
        XCTAssertFalse(TimeUp.vanishes(floor[0], zones: plan.zones, tasks: plan.tasks))
        var tasks = plan.tasks
        tasks[0].isDone = true
        XCTAssertTrue(TimeUp.vanishes(floor[1], zones: plan.zones, tasks: tasks))
        // Lage unbekannt: Im Foto verschwindet nichts.
        XCTAssertFalse(TimeUp.vanishes(floor[1], zones: plan.zones.map { Zone(name: $0.name) }, tasks: tasks))
    }
}
