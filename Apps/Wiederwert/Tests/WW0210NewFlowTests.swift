import XCTest
import PhotoCore
@testable import Wiederwert

/// WW-0210: Neue Ansichten hinter `NewFlow` (ab Werk aus); Startseite zeigt nur Zahlen aus eigenen Angaben.
final class WW0210NewFlowTests: XCTestCase {
    private let suite = "WW0210NewFlowTests"

    func testAbWerkAus() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        XCTAssertFalse(NewFlow.enabled(defaults: defaults, surfaceOn: true), "ab Werk aus, auch mit neuer Oberfläche")
        defaults.set("YES", forKey: NewFlow.defaultsKey)  // so kommt das Startargument an
        XCTAssertTrue(NewFlow.enabled(defaults: defaults, surfaceOn: true))
        XCTAssertFalse(NewFlow.enabled(defaults: defaults, surfaceOn: false), "nur mit neuer Oberfläche")
        defaults.removePersistentDomain(forName: suite)
    }

    func testZahlenMitWertNurAusEigenenAngaben() {
        var overview = StandOverview()
        overview.online = .init(count: 3, value: 120, fromBoerse: 0)
        overview.sold = .init(count: 5, value: 185, fromBoerse: 1)
        let tiles = StartNumbers.tiles(overview, currency: "EUR", showValues: true)
        XCTAssertEqual(tiles.map(\.id), ["prepared", "handedOver", "online", "sold"])
        XCTAssertEqual(tiles.map(\.count), ["0", "0", "3", "5"])
        XCTAssertNil(tiles[0].value, "ohne Wert keine Zahl")
        XCTAssertEqual(tiles[2].value, Money.format(120, currency: "EUR"))
        XCTAssertTrue(StartNumbers.tiles(overview, currency: "EUR", showValues: false).allSatisfy { $0.value == nil },
                      "Preise ausgeblendet: keine Werte")
        for tile in tiles { XCTAssertNotEqual(tile.label, "flow.stand.\(tile.id)", "Text fehlt") }
    }

    func testSchritteMitTextUndKnopf() {
        let counts = FlowCounts(pendingPhotos: 12, items: 6, unassigned: 2, toCheck: 0, toHandOver: 0)
        XCTAssertEqual(StartNumbers.detail(.collect, counts: counts), T("flow.step.collect.pending", 12))
        XCTAssertEqual(StartNumbers.detail(.assign, counts: counts), T("flow.step.assign.open", 2))
        XCTAssertEqual(StartNumbers.detail(.check, counts: counts), T("flow.step.check.detail"))
        for step in FlowStep.allCases {
            XCTAssertFalse(StartNumbers.title(step).hasPrefix("flow."), "\(step) Titel")
            XCTAssertFalse(StartNumbers.action(step).hasPrefix("flow."), "\(step) Knopf")
        }
        XCTAssertFalse(T("flow.step.photos.detail").contains("%"), "keine Mediathek-Zahl")
    }

    func testAnsichtenNurHinterDemSchalter() throws {
        let views = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views")
        guard let stack = try? String(contentsOf: views.appendingPathComponent("StackView.swift"), encoding: .utf8),
              let profile = try? String(contentsOf: views.appendingPathComponent("OtherViews.swift"), encoding: .utf8)
        else { throw XCTSkip("Quelltext nicht lesbar") }
        XCTAssertTrue(stack.contains("if NewFlow.isOn {\n                        StartOverviewCard("))
        XCTAssertTrue(profile.contains("if NewFlow.isOn { BoersenProfileSection() }"))
        XCTAssertFalse(T("flow.stand.prepared").lowercased().contains("empfohlen"))
    }
}
