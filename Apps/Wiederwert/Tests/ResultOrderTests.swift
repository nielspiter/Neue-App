import XCTest
import PhotoCore
@testable import Wiederwert

/// Ergebnis nach Astra 4: eine bewusste Preiswahl, vorher kein Nettoerlös, Mangel in der Bestätigungszeile, Größe lokal ergänzt.
final class ResultOrderTests: XCTestCase {
    private func demo() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    /// „30 € als meinen Preis setzen“: Herkunft „chosen“, Betrag = Mitte der Orientierung, zählt als bestätigt.
    func testChooseOrientationSetsChosenAndMid() throws {
        let analysis = try demo()
        let mid = try XCTUnwrap(Selling.orientationPrice(analysis))
        let decision = try XCTUnwrap(PriceStep.chooseOrientation(analysis))
        XCTAssertEqual(decision.origin, .chosen)
        XCTAssertEqual(decision.askingPrice, mid)
        XCTAssertTrue(decision.hasPrice)
        XCTAssertFalse(PriceStep.isOpen(decision))
        XCTAssertEqual(PriceStep.listingPrice(decision), mid)

        let item = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        PriceStep.apply(decision, to: item)
        XCTAssertEqual(item.askingPrice, mid)
        XCTAssertEqual(item.priceOrigin, "chosen")
        XCTAssertEqual(item.stage, .priced)
        XCTAssertFalse(Selling.priceUnconfirmed(item), "bewusst gewählt hängt nicht als offen")
    }

    /// „Ohne Preis weiter“: Herkunft „none“, Betrag 0, kein Preis im Inserat, kein „Dir bleiben“.
    func testWithoutPriceSetsNoneAndZero() throws {
        let analysis = try demo()
        let decision = PriceStep.withoutPrice()
        XCTAssertEqual(decision.origin, PriceOrigin.none)
        XCTAssertEqual(decision.askingPrice, 0)
        XCTAssertFalse(decision.hasPrice)
        XCTAssertFalse(PriceStep.isOpen(decision), "bewusst ohne Preis ist eine Wahl, kein offener Zustand")
        XCTAssertNil(PriceStep.listingPrice(decision))
        XCTAssertTrue(PriceStep.keepLines(decision, selection: ShippingSelection()).isEmpty)

        let item = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        item.askingPrice = 30
        item.priceOrigin = PriceOrigin.own.rawValue
        item.stage = .priced
        PriceStep.apply(decision, to: item)
        XCTAssertEqual(item.askingPrice, 0)
        XCTAssertEqual(item.priceOrigin, "none")
        XCTAssertEqual(item.stage, .valued)
        XCTAssertFalse(Selling.priceUnconfirmed(item))
        XCTAssertFalse(Selling.listing(analysis, for: .vinted, price: PriceStep.listingPrice(decision)).text.contains("€"))
    }

    /// Vor der Wahl: kein Einzelpreis, kein Nettoerlös, nur die grobe Spanne mit „etwa“ und dem ehrlichen Satz.
    func testBeforeChoiceNoNetProceedsAndOnlyRange() throws {
        let analysis = try demo()
        XCTAssertTrue(PriceStep.isOpen(nil))
        XCTAssertNil(PriceStep.listingPrice(nil))
        for platform in ListingPlatform.allCases {
            XCTAssertNil(PriceStep.keepText(nil, platform: platform, selection: ShippingSelection()))
            XCTAssertNil(PriceStep.calculation(nil, platform: platform, selection: ShippingSelection()))
        }
        XCTAssertTrue(PriceStep.keepLines(nil, selection: ShippingSelection(size: .medium, included: true)).isEmpty)
        let helper = PriceStep.helperLine(analysis)
        let range = try XCTUnwrap(Selling.orientationRangeText(analysis))
        XCTAssertTrue(helper.hasPrefix(range), helper)
        XCTAssertTrue(helper.contains(T("result.orientation.honest")))
        XCTAssertFalse(helper.contains(T("proceeds.keep", "")), "kein „Dir bleiben“ vor der Wahl")
        let mid = try XCTUnwrap(Selling.orientationPrice(analysis))
        XCTAssertFalse(helper.contains(Money.format(mid)), "Mitte steht nicht als Einzelpreis in der Hilfszeile: \(helper)")
        // Entwurf vor der Wahl: ohne Preiszeile.
        XCTAssertFalse(Selling.listing(analysis, for: .vinted, price: PriceStep.listingPrice(nil)).text.contains("€"))
    }

    /// Altbestand mit ungeprüft übernommener Orientierung bleibt offen (Nr. 37): gleiche Wahl, kein Preis, kein Erlös.
    func testLegacyOrientationStaysOpen() throws {
        let legacy = PriceDecision(askingPrice: 30, origin: .orientation)
        XCTAssertTrue(PriceStep.isOpen(legacy))
        XCTAssertFalse(legacy.hasPrice)
        XCTAssertNil(PriceStep.listingPrice(legacy))
        XCTAssertTrue(PriceStep.keepLines(legacy, selection: ShippingSelection()).isEmpty)
    }

    /// Der Satz „etwa jedes dritte Teil“ ist ersetzt; die Testergebnisse stehen nur hinter „Wie verlässlich ist das?“ mit Stand.
    func testHonestSentenceHasNoHitRate() {
        for key in ["result.orientation.honest", "handover.price.body"] {
            let text = T(key)
            XCTAssertFalse(text.contains("dritte"), text)
            XCTAssertFalse(text.lowercased().contains("one in three"), text)
            XCTAssertFalse(text.contains("Test"), text)
        }
        XCTAssertTrue(T("result.reliable.body").contains("2026"), "Testergebnisse nur mit Stand")
    }

    /// „Dir bleiben“ nur mit gewähltem Preis; ohne Paketgröße „vor Versandkosten“; alle Plattformen mit demselben Preis.
    func testKeepLinesUseSamePriceAndMarkOpenShipping() throws {
        let decision = try XCTUnwrap(PriceStep.ownPrice("30"))
        XCTAssertEqual(decision.origin, .own)
        let open = PriceStep.keepLines(decision, selection: ShippingSelection())
        XCTAssertEqual(open.map(\.platform), ListingPlatform.allCases)
        // Vinted: Der Käufer zahlt das Porto immer an die Plattform. Kleinanzeigen und eBay: erst mit Paketgröße klar.
        XCTAssertEqual(open.first { $0.platform == .vinted }?.beforeShipping, false)
        for platform in [ListingPlatform.kleinanzeigen, .ebay] {
            let line = try XCTUnwrap(open.first { $0.platform == platform })
            XCTAssertTrue(line.beforeShipping)
            XCTAssertEqual(line.text, T("proceeds.keep.beforeShipping", Selling.exactMoney(30)))
            XCTAssertNil(PriceStep.calculation(decision, platform: platform, selection: ShippingSelection()), "keine fertige Rechnung ohne Porto")
        }
        // Paketgröße gewählt: fertige Summe, bei „Versand inklusive“ geht das Porto ab.
        let chosen = ShippingSelection(size: .medium, included: true)
        let line = try XCTUnwrap(PriceStep.keepLine(decision, platform: .kleinanzeigen, selection: chosen))
        XCTAssertFalse(line.beforeShipping)
        let net = Selling.proceeds(price: 30, platform: .kleinanzeigen, selection: chosen).net
        XCTAssertLessThan(net, 30)
        XCTAssertEqual(line.text, T("proceeds.keep", Selling.exactMoney(net)))
        XCTAssertNotNil(PriceStep.calculation(decision, platform: .kleinanzeigen, selection: chosen))
        // Abholung: kein Porto offen.
        XCTAssertEqual(PriceStep.keepLine(decision, platform: .ebay, selection: ShippingSelection(size: .pickup))?.beforeShipping, false)
        // Kein Preis aus einer leeren oder unsinnigen Eingabe.
        XCTAssertNil(PriceStep.ownPrice(""))
        XCTAssertNil(PriceStep.ownPrice("0"))
    }

    /// Die Bestätigungszeile über dem Knopf nennt den Mangel, nicht nur „Sehr gut“ (Pullover mit Knötchen).
    func testConfirmSummaryKeepsFlaw() throws {
        let analysis = try demo()
        let summary = PriceStep.confirmSummary(analysis)
        XCTAssertTrue(summary.contains(analysis.condition.title), summary)
        XCTAssertTrue(summary.contains("Knötchen"), summary)
    }

    /// Material fehlt: „Keine Materialangabe lesbar“, nicht „Kein Etikett gelesen“ (das Markenetikett wurde ja gelesen).
    func testMissingMaterialWording() {
        XCTAssertFalse(T("check.noMaterial").contains("Etikett gelesen"))
        XCTAssertFalse(T("check.noMaterial").lowercased().contains("no label read"))
    }

    /// Fester Knopf nennt, was folgt: ohne Preis ausdrücklich „Inserat ohne Preis teilen“ (der Tipp öffnet das Teilen-Menü).
    func testHandoverTitleNamesTheAction() {
        XCTAssertEqual(PriceStep.handoverTitle(hasPrice: false, needsConfirm: true), T("result.cta.noPrice"))
        XCTAssertEqual(PriceStep.handoverTitle(hasPrice: false, needsConfirm: false), T("result.cta.noPrice"))
        XCTAssertEqual(PriceStep.handoverTitle(hasPrice: true, needsConfirm: true), T("result.cta.confirmShare"))
        XCTAssertEqual(PriceStep.handoverTitle(hasPrice: true, needsConfirm: false), T("result.cta.share"))
    }

    /// Fehlende Größe: eine Rückfrage; die getippte Größe steht lokal in allen Entwürfen, als Ergänzung erkennbar.
    func testTypedSizeGoesIntoAllDraftsWithoutNewAnalysis() throws {
        let analysis = try demo()
        XCTAssertTrue(PriceStep.needsSizeQuestion(analysis), "Pullover ohne Größe")
        let sized = PriceStep.withSize(analysis, size: " M ")
        XCTAssertEqual(sized.item.size, "M")
        XCTAssertFalse(PriceStep.needsSizeQuestion(sized))
        XCTAssertEqual(sized.evidence?.size, T("evidence.user"))
        XCTAssertEqual(sized.evidence?.brand, analysis.evidence?.brand, "andere Fundstellen bleiben")
        XCTAssertEqual(sized.price, analysis.price, "keine neue Bewertung")
        for platform in ListingPlatform.allCases {
            XCTAssertTrue(Selling.listing(sized, for: platform, price: nil).text.contains(T("listing.f.size", "M")), platform.rawValue)
            XCTAssertFalse(Selling.listing(analysis, for: platform, price: nil).text.contains(T("listing.f.size", "M")))
        }
        XCTAssertEqual(PriceStep.withSize(analysis, size: "  "), analysis, "leere Eingabe ändert nichts")
        // Taschen und kleines Zubehör haben keine Größe: keine Frage.
        var bag = analysis
        bag.itemGroup = "bag"
        XCTAssertFalse(PriceStep.needsSizeQuestion(bag))
        var scarf = analysis
        scarf.item.category = "Schal"
        scarf.item.title = "Wollschal"
        XCTAssertFalse(PriceStep.needsSizeQuestion(scarf))
    }
}
