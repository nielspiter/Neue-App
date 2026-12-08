import XCTest
@testable import Wiederwert

/// WW-0092: „Alle prüfen“. Reine Regeln mit festen Zeitpunkten (nie `Date()`).
final class WW0092AllCheckTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_796_644_800)

    private func item(created offset: TimeInterval, stage: SaleStage = .valued, confirmed: Set<String> = []) throws -> ClosetItem {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let item = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        item.createdAt = now.addingTimeInterval(offset)
        item.stage = stage
        item.confirmedFacts = confirmed
        return item
    }

    func testOffeneAngabenOhneHinweise() throws {
        let fresh = try item(created: 0)
        let open = AllCheck.openFacts(of: fresh).map(\.id)
        XCTAssertFalse(open.isEmpty)
        XCTAssertFalse(open.contains("material"), "Hinweis ohne Wert zählt nicht")
        let done = try item(created: 0, confirmed: Set(open))
        XCTAssertTrue(AllCheck.openFacts(of: done).isEmpty)
    }

    func testReihenfolgeAeltesteZuerstOhneVerkaufte() throws {
        let newer = try item(created: 100)
        let older = try item(created: 0)
        let sold = try item(created: -50, stage: .sold)
        let all = try item(created: 10)
        all.confirmedFacts = Set(AllCheck.openFacts(of: all).map(\.id))
        XCTAssertEqual(AllCheck.queue([newer, older, sold, all]).map(\.id), [older.id, newer.id])
        XCTAssertTrue(AllCheck.offered([newer, older], surfaceOn: true))
        XCTAssertFalse(AllCheck.offered([newer], surfaceOn: true), "erst ab zwei Teilen")
        XCTAssertFalse(AllCheck.offered([newer, older], surfaceOn: false), "alte Oberfläche nie")
    }

    func testUnsichereNurMitEigenemTipp() {
        let facts = [CheckedFact(id: "kind", label: "Art", value: "Pullover"),
                     CheckedFact(id: "brand", label: "Marke", value: "Gucci", isUnsure: true)]
        XCTAssertEqual(AllCheck.preselected(facts), ["kind"])
    }

    func testBestaetigenErgaenzt() throws {
        let one = try item(created: 0, confirmed: ["kind"])
        AllCheck.confirm(["brand"], on: one)
        XCTAssertEqual(one.confirmedFacts, ["kind", "brand"])
    }

    func testTexteZweisprachig() throws {
        for lang in ["de", "en"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"), lang)
            let bundle = try XCTUnwrap(Bundle(path: path), lang)
            for key in ["allcheck.title", "allcheck.progress", "allcheck.confirm", "allcheck.skip", "allcheck.done.many"] {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: "__fehlt__", table: nil), "__fehlt__", "\(key) \(lang)")
            }
        }
    }
}
