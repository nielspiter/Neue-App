import XCTest
@testable import GainPlate

/// GP-0330/GP-0331: Bilanz-Karte Formen E (Zonen) und F (Rechenzeile) in der Vorschau; ab Werk Form A.
final class Z2Gp0330BalanceFormsTests: XCTestCase {
    private func values(eaten: Double, goal: Double = 2_000, budget: Bool = false) -> Z2Balance.Values {
        Z2Balance.Values(goal: goal, eaten: eaten, protein: 0, carbs: 0, fat: 0, proteinGoal: nil, carbsGoal: nil,
                         fatGoal: nil, burned: nil, steps: nil, activities: [], isBudget: budget, hasEstimates: false)
    }

    func testZoneFollowsStateRule() {
        let zone = Z2Balance.targetZone(values(eaten: 0))
        XCTAssertEqual(zone?.low ?? 0, 1_900, accuracy: 0.01, "95 %")
        XCTAssertEqual(zone?.high ?? 0, 2_300, accuracy: 0.01, "115 % beim Aufbau")
        XCTAssertEqual(Z2Balance.targetZone(values(eaten: 0, budget: true))?.high ?? 0, 2_100, accuracy: 0.01, "105 %")
        XCTAssertNil(Z2Balance.targetZone(values(eaten: 0, goal: 0)))
    }

    func testToZone() {
        let toGo = Z2Balance.toZone(values(eaten: 900))
        XCTAssertEqual(toGo?.low ?? 0, 1_000, accuracy: 0.01)
        XCTAssertEqual(toGo?.high ?? 0, 1_400, accuracy: 0.01)
        XCTAssertNil(Z2Balance.toZone(values(eaten: 2_000)), "schon im Ziel")
        // Zone und Zustand passen zusammen.
        XCTAssertEqual(Z2Balance.state(eaten: 1_899, goal: 2_000, isBudget: false), .under)
        XCTAssertEqual(Z2Balance.state(eaten: 1_900, goal: 2_000, isBudget: false), .inTarget)
    }

    func testFormsSelectable() {
        XCTAssertEqual(Z2Balance.Variant(rawValue: "e"), .e)
        XCTAssertEqual(Z2Balance.Variant(rawValue: "f"), .f)
        XCTAssertEqual(Z2Balance.Variant.allCases.count, 6)
    }
}

/// GP-0332: Profil Platz 3 „Häufiges zuerst“ in der Vorschau-Auswahl.
final class Z2Gp0332ProfileRank3Tests: XCTestCase {
    func testRank3OrderAndTitles() {
        let all: [NewProfileRows.Row] = NewProfileRows.Row.allCases
        let rows = Z2ProfileFlat.rows(all, cardShown: true, protection: false, variant: .rank3)
        XCTAssertEqual(rows, [.goals, .reminders, .settings, .angaben, .health, .subscription, .data, .help, .legal])
        XCTAssertEqual(Z2ProfileFlat.rank3TitleKey(before: .goals, in: rows), "gp332.section.often")
        XCTAssertNil(Z2ProfileFlat.rank3TitleKey(before: .settings, in: rows))
        XCTAssertEqual(Z2ProfileFlat.rank3TitleKey(before: .angaben, in: rows), "gp332.section.rare")
        XCTAssertEqual(Z2ProfileFlat.rank3TitleKey(before: .legal, in: rows), "gp332.section.legal")
        XCTAssertEqual(Z2ProfileFlat.rows(all, cardShown: true, protection: true, variant: .rank3).first, .help,
                       "Schutzfall: Hilfe vorn")
    }

    func testVariantChoice() {
        let suite = "gp332-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        d.set(Z2PreviewFlags.ProfileVariant.rank3.rawValue, forKey: Z2PreviewFlags.profileVariantKey)
        XCTAssertEqual(Z2PreviewFlags.profileVariant(defaults: d), .rank3)
        XCTAssertTrue(Z2ProfileFlat.isOn(defaults: d) == Z2ProfileOrder.isOn(defaults: d), "Platz 3 bringt die neue Reihenfolge mit")
    }
}
