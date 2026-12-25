import XCTest
@testable import GainPlate

/// GP-0168 (D314): Kaskade der neuen Oberfläche. Nur Liste und Vorschlag; geprüft wird, dass die Liste in sich stimmig ist
/// und keine Funktion wegfällt.
final class Z2Gp0168CascadeTests: XCTestCase {
    func testIDsAreUnique() {
        let ids = Z2Cascade.items.map(\.id)
        XCTAssertEqual(Set(ids).count, ids.count)
    }

    func testNoTierRemovesAFunction() {
        // Es gibt genau drei Stufen; eine Stufe „weg“ existiert nicht.
        XCTAssertEqual(Z2Cascade.Tier.allCases, [.always, .whenNeeded, .profileOnly])
        XCTAssertGreaterThanOrEqual(Z2Cascade.items.count, 50)
    }

    func testTodayCoreAfterProposal() {
        XCTAssertEqual(Z2Cascade.proposedAlways(on: .today), Z2Cascade.todayCore)
        XCTAssertEqual(Z2Cascade.todayCore, ["dailyGoal", "macros", "entries", "plus"])
    }

    func testHeaderStaysLikeModel() {
        for id in ["dateHeader", "streakChip", "weekStrip"] {
            XCTAssertEqual(Z2Cascade.item(id)?.isHeader, true, id)
            XCTAssertEqual(Z2Cascade.item(id)?.proposed, .always, id)
        }
    }

    func testRareFunctionsNeverAlwaysVisible() {
        XCTAssertEqual(Set(Z2Cascade.items.filter(\.isRare).map(\.id)), Set(Z2Cascade.rareIDs))
        for id in Z2Cascade.rareIDs {
            let item = Z2Cascade.item(id)
            XCTAssertNotNil(item, id)
            XCTAssertNotEqual(item?.proposed, .always, id)
        }
    }

    func testCoreIsAlwaysVisibleToday() {
        for id in Z2Cascade.todayCore {
            XCTAssertEqual(Z2Cascade.item(id)?.now, .always, id)
        }
    }

    func testChangesMatchReport() {
        // Drei Vorschläge im Bericht `docs/kaskade.md`; ändert sich die Zahl, Bericht mit anpassen.
        // GP-0186: Vorschlag 3 (Fastentag) ist mit GP-0172 umgesetzt; offen sind die Vorschläge 1 und 2.
        XCTAssertEqual(Z2Cascade.changes.map(\.id), ["ideasPausedLine", "emptyMealHeaders"])
        // Kein Vorschlag macht etwas sichtbarer als „erst wenn gebraucht“ auf Heute.
        XCTAssertFalse(Z2Cascade.changes.contains { $0.proposed == .always })
    }
}
