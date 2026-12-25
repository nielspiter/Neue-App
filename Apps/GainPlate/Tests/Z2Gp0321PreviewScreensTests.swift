import XCTest
@testable import GainPlate

/// GP-0321 bis GP-0323: Bildschirme nach Platz 1 als Vorschau-Punkte (ab Werk aus).
final class Z2Gp0321PreviewScreensTests: XCTestCase {
    private func defaults() -> UserDefaults {
        let suite = "gp321-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        return d
    }

    func testAllOffByDefault() {
        let d = defaults()
        XCTAssertFalse(Z2PreviewFlags.home(defaults: d))
        XCTAssertFalse(Z2PreviewFlags.meals(defaults: d))
        XCTAssertFalse(Z2PreviewFlags.profileGroups(defaults: d))
        XCTAssertFalse(Z2PreviewFlags.weightStrip(defaults: d))
    }

    func testCapsule() {
        let range = Z2TargetRange.Range(goal: .gain, need: 2_500, low: 2_630, high: 2_880, raisedByFloor: false)
        XCTAssertEqual(Z2PreviewFlags.capsuleKcal(eaten: 900, in: range), 1_730, "bis zur unteren Grenze")
        XCTAssertEqual(Z2PreviewFlags.capsuleKcal(eaten: 2_700, in: range), 180, "im Bereich: bis zur oberen")
        XCTAssertNil(Z2PreviewFlags.capsuleKcal(eaten: 3_000, in: range))
    }

    func testMealShare() {
        XCTAssertEqual(Z2PreviewFlags.mealShare(kcal: 480, room: 960), 0.5)
        XCTAssertEqual(Z2PreviewFlags.mealShare(kcal: 1_200, room: 960), 1)
        XCTAssertNil(Z2PreviewFlags.mealShare(kcal: 480, room: nil))
        XCTAssertNil(Z2PreviewFlags.mealShare(kcal: 480, room: 0))
    }

    func testProfileGroupTitles() {
        let rows: [NewProfileRows.Row] = [.angaben, .reminders, .health, .settings, .subscription, .data, .help, .legal]
        XCTAssertEqual(Z2ProfileFlat.titleKey(before: .angaben, in: rows), "gp323.section.about")
        XCTAssertEqual(Z2ProfileFlat.titleKey(before: .reminders, in: rows), "gp323.section.app")
        XCTAssertNil(Z2ProfileFlat.titleKey(before: .settings, in: rows))
        XCTAssertEqual(Z2ProfileFlat.titleKey(before: .data, in: rows), "gp323.section.data")
        XCTAssertEqual(Z2ProfileFlat.titleKey(before: .help, in: rows), "gp323.section.help")
        XCTAssertNil(Z2ProfileFlat.titleKey(before: .legal, in: rows))
        // Schutzfall: Hilfe vorn, danach wieder eigene Titel.
        let protected: [NewProfileRows.Row] = [.help, .angaben, .reminders, .legal]
        XCTAssertEqual(Z2ProfileFlat.titleKey(before: .help, in: protected), "gp323.section.help")
        XCTAssertEqual(Z2ProfileFlat.titleKey(before: .legal, in: protected), "gp323.section.help")
    }
}

/// GP-0324: Gewichtsstrecke als Vorschau-Punkt; die Diagramm-Formen aus GP-0297 hängen am Aussehen „Tiefgrün“.
final class Z2Gp0324ProgressPreviewTests: XCTestCase {
    func testWiring() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let progress = try String(contentsOf: root.appendingPathComponent("Sources/Views/NewProgressView.swift"), encoding: .utf8)
        XCTAssertTrue(progress.contains("if Z2PreviewFlags.weightStrip() {"))
        XCTAssertTrue(progress.contains("if Z2Look.current() == .deepGreen { Z2EnergyChangesCard(changes: energy) }"))
        let history = try String(contentsOf: root.appendingPathComponent("Sources/Views/Z2WeightHistoryView.swift"), encoding: .utf8)
        XCTAssertTrue(history.contains("let deep: Bool = Z2Look.current() == .deepGreen"))
        let page = try String(contentsOf: root.appendingPathComponent("Sources/Views/Z2PreviewPage.swift"), encoding: .utf8)
        for key in ["gp324.home", "gp324.meals", "gp324.profile", "gp324.progress"] {
            XCTAssertTrue(page.contains("T(\"\(key)\")"), key)
        }
    }
}
