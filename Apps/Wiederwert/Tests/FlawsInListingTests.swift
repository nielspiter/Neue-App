import XCTest
import PhotoCore
@testable import Wiederwert

/// Paket WW-0014: Bestätigte Mängel stehen sicher im Inserat-Text, auf jeder Plattform, auch nach eigenen Textänderungen.
/// „Bestätigt“ heißt am Teil: `ClosetItem.confirmedFacts` enthält "condition" (Zustand samt Mängeln, `Selling.factsToConfirm`).
final class FlawsInListingTests: XCTestCase {
    private func demo(flaws: [String] = ["Leichte Knötchen an den Ärmeln", "Kleiner Fleck am Kragen"]) throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        var analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        analysis.condition.flaws = flaws
        return analysis
    }

    private func item(confirmed: Set<String>) throws -> ClosetItem {
        let item = ClosetItem(analysis: try demo(), photo: Data([1, 2, 3]), strategy: .fair)
        item.askingPrice = 37
        item.priceOrigin = PriceOrigin.own.rawValue
        item.stage = .priced
        item.confirmedFacts = confirmed
        return item
    }

    /// Der Mangel gehört zur Angabe „Zustand“: Sie ist die bestätigte Angabe, in der die Mängel stehen.
    func testFlawsAreCarriedByTheConditionFact() throws {
        let analysis = try demo()
        let condition = try XCTUnwrap(Selling.factsToConfirm(analysis).first { $0.id == "condition" })
        for flaw in analysis.condition.flaws { XCTAssertTrue(condition.value.contains(flaw)) }
    }

    /// Jede Plattform, ohne eigene Änderung: jeder Mangel steht im Text.
    func testEveryConfirmedFlawIsInTextOnEveryPlatform() throws {
        let item = try item(confirmed: ["condition", "kind"])
        let flaws = try XCTUnwrap(item.analysis).condition.flaws
        XCTAssertEqual(flaws.count, 2)
        for platform in ListingPlatform.allCases {
            for on in [true, false] {
                let payload = try XCTUnwrap(Selling.handoverPayload(for: item, platform: platform, shipping: .unset, newSurface: on))
                for flaw in flaws { XCTAssertTrue(payload.text.contains(flaw), "\(platform.name) \(on): \(flaw) fehlt in \(payload.text)") }
            }
        }
    }

    /// Eigene Änderung ohne die Mängel: mit neuer Oberfläche kommt genau eine Zeile „Mängel: …“ dazu, auf jeder Plattform.
    func testFlawLineIsAddedWhenEditDropsThem() throws {
        let item = try item(confirmed: ["condition"])
        let flaws = try XCTUnwrap(item.analysis).condition.flaws
        for platform in ListingPlatform.allCases {
            let edits = ["\(platform.rawValue).text": "Mein eigener Text."]
            let payload = try XCTUnwrap(Selling.handoverPayload(for: item, platform: platform, edits: edits, editsOwner: item.id,
                                                                shipping: .unset, newSurface: true))
            XCTAssertEqual(payload.text, "Mein eigener Text.\n" + T("listing.f.flaws", flaws.joined(separator: ", ")), platform.name)
            // Alte Oberfläche: eigener Text bleibt unverändert.
            let old = try XCTUnwrap(Selling.handoverPayload(for: item, platform: platform, edits: edits, editsOwner: item.id,
                                                            shipping: .unset, newSurface: false))
            XCTAssertEqual(old.text, "Mein eigener Text.", platform.name)
        }
    }

    /// Nur Fehlendes wird ergänzt; steht schon ein Mangel im eigenen Text, wiederholt sich nichts.
    func testOnlyMissingFlawsAreAdded() throws {
        let analysis = try demo()
        let text = Selling.ensuringFlaws(in: "Hat leichte Knötchen an den Ärmeln.", analysis: analysis, confirmed: ["condition"], newSurface: true)
        XCTAssertEqual(text, "Hat leichte Knötchen an den Ärmeln.\n" + T("listing.f.flaws", "Kleiner Fleck am Kragen"))
        XCTAssertEqual(Selling.ensuringFlaws(in: text, analysis: analysis, confirmed: ["condition"], newSurface: true), text, "zweites Mal: nichts neu")
        XCTAssertEqual(Selling.ensuringFlaws(in: "", analysis: analysis, confirmed: ["condition"], newSurface: true),
                       T("listing.f.flaws", analysis.condition.flaws.joined(separator: ", ")))
    }

    /// Unbestätigtes kommt nie dazu; ohne Mangel entsteht keine Zeile.
    func testUnconfirmedOrNoFlawsAddNothing() throws {
        let analysis = try demo()
        XCTAssertEqual(Selling.ensuringFlaws(in: "Eigener Text", analysis: analysis, confirmed: ["kind", "brand"], newSurface: true), "Eigener Text")
        XCTAssertEqual(Selling.ensuringFlaws(in: "Eigener Text", analysis: analysis, confirmed: [], newSurface: true), "Eigener Text")
        XCTAssertEqual(Selling.ensuringFlaws(in: "Eigener Text", analysis: nil, confirmed: ["condition"], newSurface: true), "Eigener Text")
        let clean = try demo(flaws: ["", "  "])
        XCTAssertEqual(Selling.ensuringFlaws(in: "Eigener Text", analysis: clean, confirmed: ["condition"], newSurface: true), "Eigener Text")
        XCTAssertEqual(Selling.ensuringFlaws(in: "Eigener Text", analysis: analysis, confirmed: ["condition"], newSurface: false), "Eigener Text")
    }
}
