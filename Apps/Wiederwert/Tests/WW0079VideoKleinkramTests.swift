import XCTest
@testable import Wiederwert

/// WW-0079: Kleinpunkte aus Niels' Test-Video vom 7.12. (nur neue Oberfläche, alte unverändert). Reine Regeln, ohne
/// Bildschirm; wo ein Monat zählt, fester Monat statt `Date()`.
final class WW0079VideoKleinkramTests: XCTestCase {
    private func analysis() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    private func text(_ key: String, _ lang: String) throws -> String {
        let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"), lang)
        let bundle = try XCTUnwrap(Bundle(path: path), lang)
        let value = bundle.localizedString(forKey: key, value: "__fehlt__", table: nil)
        XCTAssertNotEqual(value, "__fehlt__", "\(key) fehlt in \(lang)")
        return value
    }

    // MARK: 1. „Zeit für Geschenke“ ausblenden

    func testGeschenkeKarteNurInDerAltenOberflaeche() {
        XCTAssertTrue(SaleSeason.gifts.isActive(month: 12), "Dezember: Geschenke-Zeit (fester Monat)")
        XCTAssertFalse(SaleSeason.gifts.showsCard(surfaceOn: true))
        XCTAssertTrue(SaleSeason.gifts.showsCard(surfaceOn: false), "alte Oberfläche unverändert")
        for season in [SaleSeason.autumn, .spring, .summer] {
            XCTAssertTrue(season.showsCard(surfaceOn: true), "\(season) bleibt")
        }
    }

    // MARK: 2. Zahlen selbst als Filter

    func testZahlenSindDieFilter() {
        XCTAssertEqual(StackFilter.heroFilters, [.toCheck, .ready, .online, .sold])
        XCTAssertFalse(StackFilter.heroFilters.contains(.all), "„Alle“ = dieselbe Zahl noch einmal")
        XCTAssertEqual(StackFilter.online.tapped(current: .all), .online)
        XCTAssertEqual(StackFilter.online.tapped(current: .online), .all, "noch einmal: wieder alle")
        XCTAssertEqual(StackFilter.sold.tapped(current: .online), .sold)
    }

    // MARK: 3., 4., 5. Texte

    func testNeueTexteInBeidenSprachen() throws {
        for lang in ["de", "en"] {
            for key in ["stack.filter.empty.again", "stack.filter.hint.again", "price.step.none.new", "result.cta.passOn",
                        "result.price.preselected", "boerse.setup.zip.why"] {
                XCTAssertFalse(try text(key, lang).isEmpty)
            }
        }
        XCTAssertEqual(try text("result.cta.passOn", "de"), "Inserat weitergeben")
        XCTAssertFalse(try text("price.step.none.new", "de").contains("Ohne Preis weiter"))
    }

    func testKnopfHeisstInserateWeitergebenNurNeu() {
        XCTAssertEqual(PriceStep.handoverTitle(hasPrice: false, needsConfirm: true, surfaceOn: true), T("result.cta.passOn"))
        XCTAssertEqual(PriceStep.handoverTitle(hasPrice: true, needsConfirm: false, surfaceOn: true), T("result.cta.passOn"))
        XCTAssertEqual(PriceStep.handoverTitle(hasPrice: false, needsConfirm: false), T("result.cta.noPrice"), "alt unverändert")
        XCTAssertEqual(PriceStep.handoverTitle(hasPrice: true, needsConfirm: false), T("result.cta.share"))
    }

    // MARK: 6. Paketgröße vorauswählen

    func testPaketgroesseVorausgewaehlt() {
        let empty = ShippingSelection()
        XCTAssertEqual(ResultPreselect.parcel(current: empty, suggestion: .medium, surfaceOn: true).size, .medium)
        XCTAssertEqual(ResultPreselect.parcel(current: empty, suggestion: .medium, surfaceOn: false).size, .unset, "alt unverändert")
        XCTAssertEqual(ResultPreselect.parcel(current: empty, suggestion: .unset, surfaceOn: true).size, .unset, "ohne Vorschlag nichts")
        var chosen = ShippingSelection()
        chosen.size = .small
        XCTAssertEqual(ResultPreselect.parcel(current: chosen, suggestion: .parcel, surfaceOn: true).size, .small,
                       "eigene Wahl bleibt")
    }

    // MARK: Nachtrag: Preis vorgewählt, Knopf führt zum Assistenten

    func testPreisVorgewaehlt() throws {
        let demo = try analysis()
        XCTAssertTrue(demo.isUsable)
        let picked = try XCTUnwrap(ResultPreselect.price(decision: nil, analysis: demo, showPrice: true, surfaceOn: true))
        XCTAssertEqual(picked, PriceStep.chooseOrientation(demo))
        XCTAssertTrue(picked.hasPrice)
        XCTAssertNil(ResultPreselect.price(decision: nil, analysis: demo, showPrice: true, surfaceOn: false), "alt unverändert")
        XCTAssertNil(ResultPreselect.price(decision: nil, analysis: demo, showPrice: false, surfaceOn: true), "Preise aus")
        let own = PriceDecision(askingPrice: 12, origin: .own)
        XCTAssertEqual(ResultPreselect.price(decision: own, analysis: demo, showPrice: true, surfaceOn: true), own,
                       "eigene Wahl bleibt")
        // Mit Preis führt der Knopf nicht erst zum Preis-Schritt.
        XCTAssertFalse(PriceStep.leadsToPriceFirst(surfaceOn: true, showPrice: true, decision: picked,
                                                   listingPrice: PriceStep.listingPrice(picked), seen: false))
    }

    func testKnopfFuehrtZuDenBoersen() {
        XCTAssertEqual(ResultPreselect.target(surfaceOn: true, chosen: [.kleinanzeigen, .ebay], usable: true), .boersen)
        XCTAssertEqual(ResultPreselect.target(surfaceOn: true, chosen: [], usable: true), .preview, "keine Börse gewählt")
        XCTAssertEqual(ResultPreselect.target(surfaceOn: true, chosen: [.vinted], usable: false), .preview, "nicht erkannt")
        XCTAssertEqual(ResultPreselect.target(surfaceOn: false, chosen: [.vinted], usable: true), .preview, "alt unverändert")
    }

    // MARK: 8. Postleitzahl nur, wo eine Börse sie braucht

    func testPostleitzahlNurMitOrtImFormular() {
        XCTAssertEqual(BoerseSetup.zipNeededBy([.vinted, .ebay]).map(\.id), [], "Vinted und eBay: keine Frage")
        XCTAssertEqual(BoerseSetup.zipNeededBy([.ebay, .kleinanzeigen]).map(\.id), [.kleinanzeigen])
        XCTAssertEqual(BoerseSetup.zipNeededBy([.tutti, .ricardo, .willhaben]).map(\.id), [.willhaben, .tutti])
        XCTAssertEqual(BoerseSetup.zipNeededBy([]).map(\.id), [])
    }
}
