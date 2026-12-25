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
        for path in ["Sources/Views/Z2RangeViews.swift", "Sources/Views/Z2GoalRangeView.swift"] {
            XCTAssertTrue(try source(path).contains(".overlay(Rectangle().strokeBorder(style.balanceGood.color, lineWidth: 1.5))"), path)
        }
        // GP-0371 (D7): Wochenleiste als EIN durchlaufendes Band; seit GP-0374 waagerecht hinter den Säulen,
        // darum Kanten oben und unten in voller Farbe.
        let week = try source("Sources/Views/Z2ProgressRangeCards.swift")
        for side in ["top", "bottom"] {
            XCTAssertTrue(week.contains(".overlay(alignment: .\(side)) { Rectangle().fill(style.balanceGood.color).frame(height: 1.5) }"), side)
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
        // GP-0352: Platz 2 ist in „Plan zuerst“ aufgegangen; ein gespeicherter Wert bleibt lesbar.
        d.set("rank2", forKey: Z2PreviewFlags.profileVariantKey)
        XCTAssertEqual(Z2PreviewFlags.profileVariant(defaults: d), .rank1)
        d.set(Z2PreviewFlags.ProfileVariant.me.rawValue, forKey: Z2PreviewFlags.profileVariantKey)
        XCTAssertEqual(Z2PreviewFlags.profileVariant(defaults: d), .me)
        XCTAssertFalse(Z2PreviewFlags.profileGroups(defaults: d))
    }
}
