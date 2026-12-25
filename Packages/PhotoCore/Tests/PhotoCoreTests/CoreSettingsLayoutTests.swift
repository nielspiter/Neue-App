import XCTest
@testable import PhotoCore

/// Profil: Reihenfolge und Überschriften je App. Vorgabe wie bisher, Pflicht-Blöcke bleiben immer drin.
final class CoreSettingsLayoutTests: XCTestCase {
    private typealias Block = CoreSettingsLayout.Block

    func testDefaultIsTodaysOrderWithStandardTitles() {
        let layout = CoreSettingsLayout()
        XCTAssertEqual(layout.resolvedOrder, [.subscription, .app, .privacy, .health, .help, .legal])
        XCTAssertEqual(layout.title(for: .privacy, standard: "Datenschutz"), "Datenschutz")
    }

    func testOwnOrderIsKeptAndMissingBlocksAreAppended() {
        let layout = CoreSettingsLayout(order: [.app, .subscription, .privacy, .help])
        XCTAssertEqual(layout.resolvedOrder, [.app, .subscription, .privacy, .help, .health, .legal])
    }

    func testNoBlockCanBeDroppedOrDoubled() {
        for order in [[], [.legal], [.help, .help, .app, .help], Block.allCases.reversed()] as [[Block]] {
            let resolved = CoreSettingsLayout(order: order).resolvedOrder
            XCTAssertEqual(Set(resolved), Set(Block.allCases), "\(order)")
            XCTAssertEqual(resolved.count, Block.allCases.count, "\(order)")
        }
    }

    func testOwnTitlesEmptyMeansNoHeaderAndAppBlockKeepsItsOwn() {
        let layout = CoreSettingsLayout(titles: [.help: "Hilfe und Rechtliches", .legal: "  ", .app: "egal"])
        XCTAssertEqual(layout.title(for: .help, standard: "Hilfe"), "Hilfe und Rechtliches")
        XCTAssertNil(layout.title(for: .legal, standard: "Rechtliches"))
        XCTAssertEqual(layout.title(for: .subscription, standard: "Abo"), "Abo")
        XCTAssertEqual(layout.title(for: .app, standard: ""), "")
    }
}
