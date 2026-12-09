import XCTest
@testable import Wiederwert

/// WW-0198: Anzeige je Sache und Börse – eigene Werte, Stand „geprüft“, gemeinsame Änderungen wirken weiter.
final class WW0198BoerseDraftsTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_796_644_800)

    private func item() throws -> ClosetItem {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let item = ClosetItem(analysis: analysis, photo: Data([1]), strategy: .fair)
        item.askingPrice = 30
        item.priceOrigin = PriceOrigin.own.rawValue
        item.stage = .priced
        return item
    }

    private let base = BoerseSetup(chosen: [.kleinanzeigen, .vinted], zip: "10115", ships: true, negotiable: true)
    private let shared = BoerseDefaults(shippingRaw: ShippingChoice.both.rawValue, carrier: "", zip: "10115", negotiable: true,
                                        signature: "")

    private func proposal(_ item: ClosetItem, _ boerse: Boerse, _ preferences: BoerseDefaults) -> [BoerseStep] {
        BoerseDrafts.proposal(for: item, boerse: boerse, setup: base, preferences: preferences, showPrice: true,
                              confirmed: item.confirmedFacts, newSurface: true)
    }

    func testFesteAngabenDerBoerseFliessenEin() throws {
        let item = try item()
        var own = shared
        own.zip = "80331"
        own.negotiable = false
        let steps = proposal(item, .kleinanzeigen, own)
        XCTAssertFalse(steps.isEmpty)
        XCTAssertEqual(steps.first { $0.field == .location }?.value.contains("80331"), true, "PLZ dieser Börse")
        XCTAssertNotEqual(steps.first { $0.field == .priceKind }?.value, "VB", "keine Verhandlungsbasis bei dieser Börse")
    }

    func testEigenerWertNurFuerDieseBoerse() throws {
        let item = try item()
        let ka = proposal(item, .kleinanzeigen, shared)
        let titleOrDescription: BoerseField = ka.contains { $0.field == .title } ? .title : .description
        let draft = BoerseDrafts.overriding(nil, field: titleOrDescription, value: "Eigener Text nur hier", proposal: ka)
        item.setDraft(draft, on: .kleinanzeigen, now: now)
        let shown = BoerseDrafts.applying(ka, draft: item.draft(on: .kleinanzeigen))
        XCTAssertEqual(shown.first { $0.field == titleOrDescription }?.value, "Eigener Text nur hier")
        XCTAssertEqual(item.stand(on: .kleinanzeigen).kind, .prepared, "Eintrag entsteht als „vorbereitet“")
        let vinted = proposal(item, .vinted, shared)
        XCTAssertEqual(BoerseDrafts.applying(vinted, draft: item.draft(on: .vinted)), vinted, "andere Börse unberührt")
        // Zurück auf den Vorschlag: eigener Wert entfällt.
        let original = try XCTUnwrap(ka.first { $0.field == titleOrDescription }?.value)
        let back = BoerseDrafts.overriding(draft, field: titleOrDescription, value: original, proposal: ka)
        XCTAssertTrue(back.overrides.isEmpty)
    }

    func testGemeinsameAenderungWirktAufNichtGeaenderteFelder() throws {
        let item = try item()
        let before = proposal(item, .vinted, shared)
        let draft = BoerseDrafts.overriding(nil, field: .description, value: "Nur bei Vinted", proposal: before)
        item.askingPrice = 25  // gemeinsame Angabe ändert sich
        let after = BoerseDrafts.applying(proposal(item, .vinted, shared), draft: draft)
        XCTAssertNotEqual(after.first { $0.field == .price }?.value, before.first { $0.field == .price }?.value, "Preis zieht mit")
        XCTAssertEqual(after.first { $0.field == .description }?.value, "Nur bei Vinted", "eigener Wert bleibt")
    }

    func testGeprueftGiltNurBisZurNaechstenAenderung() throws {
        let item = try item()
        let steps = proposal(item, .vinted, shared)
        let checked = BoerseDrafts.checking(nil, steps: steps, now: now)
        XCTAssertTrue(BoerseDrafts.isChecked(steps, draft: checked))
        item.askingPrice = 20
        XCTAssertFalse(BoerseDrafts.isChecked(proposal(item, .vinted, shared), draft: checked), "nach Preisänderung neu prüfen")
        XCTAssertFalse(BoerseDrafts.isChecked(steps, draft: nil))
    }

    func testAltdatenOhneAnzeigeBleibenLesbar() throws {
        let json = #"[{"boerse":"vinted","status":"listed"}]"#
        let decoded = try XCTUnwrap(BoerseListings.decode(Data(json.utf8)))
        XCTAssertNil(decoded.first?.draft)
        let item = try item()
        item.listings = decoded
        item.setDraft(BoerseDraft(overrides: ["title": "X"]), on: .vinted, now: now)
        XCTAssertEqual(item.stand(on: .vinted).kind, .online, "vorhandener Stand bleibt")
        XCTAssertEqual(item.draft(on: .vinted)?.overrides["title"], "X")
    }
}
