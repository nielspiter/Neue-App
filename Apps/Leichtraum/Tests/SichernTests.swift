import SwiftData
import XCTest
import PhotoCore
@testable import Leichtraum

/// Daten gregorianisch, Sichern mit Meldung, Zurücknehmen und Umbenennen.
@MainActor
final class SichernTests: XCTestCase {
    private var container: ModelContainer!

    override func setUp() async throws {
        container = try ModelContainer(for: Space.self, FocusSession.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func room(_ name: String, _ tasks: [PlanTask]) throws -> Space {
        let space = Space(plan: try Fixture.demo("DemoPlan", "de"), photo: nil)
        container.mainContext.insert(space)
        space.name = name
        space.zones = [Zone(name: "A"), Zone(name: "B")]
        space.tasks = tasks
        return space
    }

    func testDatesStayGregorianInSaudiArabia() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        let date = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 30, hour: 12)))
        let saudi = Locale(identifier: "de_SA")
        for text in [DayText.short(date, locale: saudi), DayText.long(date, locale: saudi), DayText.weekday(date, locale: saudi)] {
            XCTAssertTrue(text.contains("30") && text.contains("Dez"), text)
        }
    }

    func testFailedSaveIsReported() {
        struct Full: Error {}
        XCTAssertFalse(container.mainContext.keep { throw Full() })
        XCTAssertTrue(container.mainContext.keep())
    }

    /// Raum löschen: Die Seite ist da schon zu, also sagt es die App.
    func testFailedDeleteIsTold() {
        struct Full: Error {}
        SaveNotice.shared.isShown = false
        XCTAssertTrue(container.mainContext.keepOrTell())
        XCTAssertFalse(SaveNotice.shared.isShown)
        XCTAssertFalse(container.mainContext.keepOrTell { throw Full() })
        XCTAssertTrue(SaveNotice.shared.isShown)
        SaveNotice.shared.isShown = false
    }

    func testStruckTaskComesBackToItsPlace() throws {
        let space = try room("R", [PlanTask(title: "1", zone: "A", isDone: true), PlanTask(title: "2", zone: "B"), PlanTask(title: "3", zone: "A")])
        let struck = try XCTUnwrap(space.strike(taskID: "2|B"))
        XCTAssertEqual(space.struckZones, ["B"])
        space.putBack(struck)
        XCTAssertEqual(space.tasks.map(\.title), ["1", "2", "3"])
        XCTAssertTrue(space.struckZones.isEmpty)
        // Zweimal zurücknehmen verdoppelt nichts.
        space.putBack(struck)
        XCTAssertEqual(space.tasks.count, 3)
    }

    func testZoneNameInUseIsToldAndChangesNothing() throws {
        let space = try room("R", [PlanTask(title: "1", zone: "A"), PlanTask(title: "2", zone: "B")])
        XCTAssertEqual(space.renameZone("A", to: " B "), .taken)
        XCTAssertEqual(space.zones.map(\.name), ["A", "B"])
        XCTAssertEqual(space.tasks.map(\.zone), ["A", "B"])
        XCTAssertEqual(space.renameZone("A", to: "  "), .unchanged)
        XCTAssertEqual(space.renameZone("A", to: "Regal"), .done)
        XCTAssertEqual(space.zones.map(\.name), ["Regal", "B"])
        XCTAssertEqual(space.tasks.map(\.zone), ["Regal", "B"])
    }

    func testRenamedRoomKeepsItsBlocks() throws {
        let space = try room("Schrank", [])
        let block = FocusSession(minutes: 5, spaceName: "Schrank", taskTitle: "1")
        container.mainContext.insert(block)
        space.rename("  Flurschrank ", sessions: [block], others: [space])
        XCTAssertEqual(space.name, "Flurschrank")
        XCTAssertEqual(block.spaceName, "Flurschrank")
        space.rename("   ", sessions: [block], others: [space])
        XCTAssertEqual(space.name, "Flurschrank")
    }
}
