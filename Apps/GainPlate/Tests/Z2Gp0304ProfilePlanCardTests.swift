import XCTest
@testable import GainPlate

/// GP-0304: Plan-Karte oben im Profil, nur hinter Schalter und mit Sollbereich.
final class Z2Gp0304ProfilePlanCardTests: XCTestCase {
    func testOffByDefault() {
        let suite = "gp304-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        XCTAssertFalse(Z2ProfilePlanCard.isOn(defaults: d))
        d.set(true, forKey: Z2ProfilePlanCard.switchKey)
        XCTAssertFalse(Z2ProfilePlanCard.isOn(defaults: d), "ohne Sollbereich keine Karte")
    }

    func testGoalTitles() {
        XCTAssertEqual(Z2ProfilePlanCard.goalTitleKey(.gain), "gp300.goal.gain")
        XCTAssertEqual(Z2ProfilePlanCard.goalTitleKey(.hold), "gp300.goal.hold")
        XCTAssertEqual(Z2ProfilePlanCard.goalTitleKey(.lose), "gp300.goal.lose")
    }

    func testWiredAboveGroups() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let source = try String(contentsOf: root.appendingPathComponent("Sources/Views/NewProfileView.swift"), encoding: .utf8)
        let card = try XCTUnwrap(source.range(of: "Z2ProfilePlanCardView(protection:"))
        let groups = try XCTUnwrap(source.range(of: "ForEach(groups, id: \\.group.id)"))
        XCTAssertLessThan(card.lowerBound, groups.lowerBound)
    }
}
