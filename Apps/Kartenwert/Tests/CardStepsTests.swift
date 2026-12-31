import XCTest
import SwiftData
@testable import Kartenwert

/// Unterseiten als Schritte im Pfad: Mit `navigationDestination(item:)` auf der geöffneten Kartenseite blieb die Nahansicht unter Last weiß.
@MainActor
final class CardStepsTests: XCTestCase {
    private func card() throws -> CollectedCard {
        CollectedCard(analysis: try XCTUnwrap(ScreenshotSupport.demoAnalysis), photo: nil)
    }

    func testCloserLookIsOneStepAboveTheCard() throws {
        let card = try self.card(), steps = CardSteps()
        steps.open(.pieces(.unpriced))
        steps.open(.card(card))
        steps.open(.inspect(card, .corners))
        steps.open(.inspect(card, .corners))
        XCTAssertEqual(steps.path, [.pieces(.unpriced), .card(card), .inspect(card, .corners)], "Ein Doppeltipp öffnet nur eine Seite")
        steps.back()
        XCTAssertEqual(steps.path.last, .card(card))
        steps.open(.inspect(card, .corners))
        XCTAssertEqual(steps.path.count, 3, "Nach dem Zurück geht dieselbe Nahansicht wieder auf")
    }

    /// „Angaben ändern“ in der Nahansicht: erst zurück zur Karte, dann öffnet sie ihr Blatt.
    func testMenuClosesTheCloserLookFirst() async throws {
        let card = try self.card(), steps = CardSteps()
        steps.path = [.card(card), .inspect(card, .surface)]
        let wish = CardSteps.Wish(card: card.id, action: .edit)
        steps.closeAndAsk(wish)
        XCTAssertEqual(steps.path, [.card(card)])
        XCTAssertNil(steps.wish)
        try await Task.sleep(nanoseconds: 900_000_000)
        XCTAssertEqual(steps.wish, wish)
    }
}
