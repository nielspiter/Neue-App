import XCTest
@testable import GainPlate

/// GP-0325/GP-0326: Zeilen mit zwei Texten brechen bei größter Schrift um (Z2TwoPart); Sollbänder haben eine Kante in
/// voller Farbe (Fläche allein unter 3:1 gegen die Karte).
final class Z2Gp0325ReadabilityTests: XCTestCase {
    private func source(_ path: String) throws -> String {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    func testTwoPartRows() throws {
        for path in ["Sources/Views/Z2RangeViews.swift", "Sources/Views/Z2BalanceCard.swift", "Sources/Views/Z2ProgressCards.swift",
                     "Sources/Views/Z2RecalculateView.swift", "Sources/Views/Z2ProfilePlanCard.swift"] {
            XCTAssertTrue(try source(path).contains("Z2TwoPart("), path)
        }
    }

    func testBandsHaveEdge() throws {
        for path in ["Sources/Views/Z2RangeViews.swift", "Sources/Views/Z2ProgressRangeCards.swift", "Sources/Views/Z2GoalRangeView.swift"] {
            XCTAssertTrue(try source(path).contains(".overlay(Rectangle().strokeBorder(style.balanceGood.color, lineWidth: 1.5))"), path)
        }
    }
}

/// GP-0327: Profil in der Vorschau als Auswahl Bisher / Platz 1 / Platz 2.
final class Z2Gp0327ProfileVariantsTests: XCTestCase {
    private func defaults() -> UserDefaults {
        let suite = "gp327-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        return d
    }

    func testVariantChoice() {
        let d = defaults()
        XCTAssertEqual(Z2PreviewFlags.profileVariant(defaults: d), .standard)
        d.set(true, forKey: Z2PreviewFlags.profileGroupsKey)
        XCTAssertEqual(Z2PreviewFlags.profileVariant(defaults: d), .rank1, "früherer Schalter zählt als Platz 1")
        d.set(Z2PreviewFlags.ProfileVariant.rank2.rawValue, forKey: Z2PreviewFlags.profileVariantKey)
        XCTAssertEqual(Z2PreviewFlags.profileVariant(defaults: d), .rank2)
        XCTAssertFalse(Z2PreviewFlags.profileGroups(defaults: d))
    }

    func testRank2OrderAndGroups() {
        let all: [NewProfileRows.Row] = NewProfileRows.Row.allCases
        let rows = Z2ProfileFlat.rows(all, cardShown: true, protection: false, variant: .rank2)
        XCTAssertEqual(rows, [.goals, .angaben, .settings, .reminders, .health, .subscription, .data, .help, .legal],
                       "Ziel bleibt neben der Plan-Karte")
        XCTAssertFalse(Z2ProfileFlat.startsRank2Group(.goals, in: rows))
        XCTAssertFalse(Z2ProfileFlat.startsRank2Group(.angaben, in: rows))
        XCTAssertTrue(Z2ProfileFlat.startsRank2Group(.settings, in: rows))
        XCTAssertFalse(Z2ProfileFlat.startsRank2Group(.data, in: rows))
        XCTAssertTrue(Z2ProfileFlat.startsRank2Group(.help, in: rows))
        XCTAssertEqual(Z2ProfileFlat.rows(all, cardShown: true, protection: true, variant: .rank2).first, .help,
                       "Schutzfall: Hilfe vorn")
    }
}
