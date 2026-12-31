import XCTest
@testable import Wiederwert

/// Unterseiten eines Teils als Schritte im Pfad: Mit `navigationDestination(item:)` auf der geöffneten Seite blieben sie unter Last weiß.
@MainActor
final class ItemStepsTests: XCTestCase {
    private func item() throws -> ClosetItem {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        return ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
    }

    func testPlanAndPagesAreOneStepAboveTheItem() throws {
        let item = try self.item(), steps = ItemSteps()
        steps.open(.item(item))
        for page: ItemStep in [.plan(item, sell: false), .plan(item, sell: true), .page(item, .price), .page(item, .photos)] {
            steps.open(page)
            steps.open(page)
            XCTAssertEqual(steps.path, [.item(item), page], "Ein Doppeltipp öffnet nur eine Seite")
            steps.path.removeLast()
            XCTAssertEqual(steps.path, [.item(item)], "Zurück führt zum Teil")
        }
    }

    /// Die eigene Preisseite schreibt wie bisher: Betrag, Herkunft und Stand, ein Teil online bleibt online.
    func testTakePriceKeepsLaterStages() throws {
        let item = try self.item()
        item.stage = .valued
        item.takePrice(24, origin: .chosen)
        XCTAssertEqual(item.askingPrice, 24)
        XCTAssertEqual(item.origin, .chosen)
        XCTAssertEqual(item.stage, .priced)
        item.stage = .listed
        item.takePrice(20, origin: .chosen)
        XCTAssertEqual(item.stage, .listed)
    }
}
