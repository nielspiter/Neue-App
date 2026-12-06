import XCTest
import PhotoCore
@testable import Wiederwert

/// DA-0011: Tests für `L10n.swift`, `Models.swift` und `PriceChoice.swift` (Logik ohne Oberfläche).
final class Z2CoverageModelsTests: XCTestCase {
    private func demo() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    private func digits(_ text: String) -> String { text.filter(\.isNumber) }

    // MARK: L10n

    func testUnknownKeyFallsBackToKey() {
        XCTAssertEqual(T("z2.unknown.key"), "z2.unknown.key")
    }

    func testTWithArgumentsFormatsKey() {
        // Ohne Eintrag dient der Schlüssel selbst als Formattext.
        XCTAssertEqual(T("z2.unknown.%d.%@", 5, "x"), "z2.unknown.5.x")
    }

    func testWholeAndOneDecimalFormatting() {
        XCTAssertEqual(digits(1234.4.whole), "1234")
        XCTAssertEqual(digits(2.6.whole), "3")
        XCTAssertEqual(digits(72.54.oneDecimal), "725")
        XCTAssertEqual(digits(3.0.oneDecimal), "30")
    }

    // MARK: Models: Zustand und Text

    func testConditionStarsForEveryGrade() {
        let expected: [(String, Int)] = [("new_with_tags", 5), ("very_good", 4), ("good", 3), ("fair", 2), ("poor", 1), ("unbekannt", 1), ("", 1)]
        for (grade, stars) in expected {
            XCTAssertEqual(Condition(grade: grade, flaws: [], summary: "").stars, stars, grade)
        }
    }

    func testConditionTitleUsesGradeOrFallsBackToGood() {
        XCTAssertEqual(Condition(grade: "poor", flaws: [], summary: "").title, T("condition.poor"))
        XCTAssertEqual(Condition(grade: "new_with_tags", flaws: [], summary: "").title, T("condition.new_with_tags"))
        XCTAssertEqual(Condition(grade: "quatsch", flaws: [], summary: "").title, T("condition.good"))
    }

    func testListingFullTextJoinsDescriptionAndHashtags() {
        let text = ListingText(title: "T", description: "Beschreibung", hashtags: ["vintage jacke", "y2k"])
        XCTAssertEqual(text.fullText, "Beschreibung\n\n#vintagejacke #y2k")
    }

    func testListingFullTextWithoutHashtagsOrDescription() {
        XCTAssertEqual(ListingText(title: "T", description: "Nur Text", hashtags: []).fullText, "Nur Text")
        XCTAssertEqual(ListingText(title: "T", description: "", hashtags: ["a"]).fullText, "#a")
        XCTAssertEqual(ListingText(title: "T", description: "", hashtags: []).fullText, "")
    }

    func testSaleStageOrderAndIsSold() {
        XCTAssertEqual(SaleStage.allCases.count, 5)
        XCTAssertLessThan(SaleStage.valued, .priced)
        XCTAssertLessThan(SaleStage.listed, .sold)
        XCTAssertFalse(SaleStage.valued.isSold)
        XCTAssertFalse(SaleStage.listed.isSold)
        XCTAssertTrue(SaleStage.sold.isSold)
        XCTAssertTrue(SaleStage.done.isSold)
    }

    func testPriceOriginConfirmationAndLabel() {
        XCTAssertFalse(PriceOrigin.orientation.isConfirmed)
        for origin in [PriceOrigin.own, .chosen, .lastSale, .none] { XCTAssertTrue(origin.isConfirmed, origin.rawValue) }
        XCTAssertEqual(PriceOrigin.own.label, T("result.ownPrice.origin.own"))
        XCTAssertEqual(PriceOrigin.none.label, T("result.ownPrice.origin.none"))
    }

    // MARK: Models: Antwort

    func testAnalysisUsesSnakeCaseKeysAndRoundTrips() throws {
        let analysis = try demo()
        let data = try JSONEncoder().encode(analysis)
        let json = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        XCTAssertNotNil(json["is_fashion_item"])
        XCTAssertNotNil(json["best_market"])
        XCTAssertNotNil(json["search_query"])
        XCTAssertNil(json["isFashionItem"])
        XCTAssertEqual(try JSONDecoder().decode(ResaleAnalysis.self, from: data), analysis)
    }

    func testNoFashionItemIsNotUsable() throws {
        var analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        analysis.isFashionItem = false
        XCTAssertFalse(analysis.isUsable)
    }

    func testAuthenticityCheckOnlyWhenLuxurySuspected() throws {
        var analysis = try demo()
        analysis.luxurySuspected = nil
        XCTAssertFalse(analysis.needsAuthenticityCheck)
        analysis.luxurySuspected = false
        XCTAssertFalse(analysis.needsAuthenticityCheck)
        analysis.luxurySuspected = true
        XCTAssertTrue(analysis.needsAuthenticityCheck)
    }

    // MARK: Models: ClosetItem

    func testClosetItemTakesTitleBrandMarketAndStrategy() throws {
        let analysis = try demo()
        let item = ClosetItem(analysis: analysis, photo: Data([1, 2]), strategy: .quick)
        XCTAssertEqual(item.title, Selling.safeTitle(analysis))
        XCTAssertEqual(item.brand, analysis.item.brand)
        XCTAssertEqual(item.marketplace, analysis.bestMarket)
        XCTAssertEqual(item.strategy, .quick)
        XCTAssertEqual(item.stage, .valued)
        XCTAssertEqual(item.analysis, analysis)
        XCTAssertEqual(item.photo, Data([1, 2]))
    }

    func testClosetItemStageAndStrategyFallBackOnInvalidRaw() throws {
        let item = ClosetItem(analysis: try demo(), photo: nil, strategy: .fair)
        item.stageRaw = 99
        XCTAssertEqual(item.stage, .valued)
        item.stage = .sold
        XCTAssertEqual(item.stageRaw, 3)
        item.strategyRaw = "unsinn"
        XCTAssertEqual(item.strategy, .fair)
        item.strategy = .patient
        XCTAssertEqual(item.strategyRaw, "patient")
    }

    func testClosetItemConfirmedFactsRoundTripSorted() throws {
        let item = ClosetItem(analysis: try demo(), photo: nil, strategy: .fair)
        XCTAssertTrue(item.confirmedFacts.isEmpty)
        item.confirmedFacts = ["material", "kind", "brand"]
        XCTAssertEqual(item.confirmedFactsRaw, "brand,kind,material")
        XCTAssertEqual(item.confirmedFacts, ["material", "kind", "brand"])
        item.confirmedFacts = []
        XCTAssertEqual(item.confirmedFactsRaw, "")
    }

    func testClosetItemHandoverPhotoChoice() throws {
        let item = ClosetItem(analysis: try demo(), photo: Data([1]), strategy: .fair)
        item.studioPhoto = Data([2])
        XCTAssertEqual(item.handoverPhoto, Data([1]), "Standard: das Original")
        item.useStudioPhoto = true
        XCTAssertEqual(item.handoverPhoto, Data([2]))
        item.studioPhoto = nil
        XCTAssertEqual(item.handoverPhoto, Data([1]), "ohne freigestelltes Bild bleibt das Original")
    }

    func testClosetItemOriginDefaultsToOwn() throws {
        let item = ClosetItem(analysis: try demo(), photo: nil, strategy: .fair)
        XCTAssertEqual(item.origin, .own, "leer = eingetippt")
        item.priceOrigin = "lastSale"
        XCTAssertEqual(item.origin, .lastSale)
        item.priceOrigin = "irgendwas"
        XCTAssertEqual(item.origin, .own)
    }

    // MARK: PriceChoice

    func testOwnPriceParsing() {
        XCTAssertEqual(PriceStep.ownPrice("30")?.askingPrice, 30)
        XCTAssertEqual(PriceStep.ownPrice("12,50")?.askingPrice, 12.5)
        XCTAssertEqual(PriceStep.ownPrice("30 €")?.askingPrice, 30)
        XCTAssertEqual(PriceStep.ownPrice("30")?.origin, .own)
        XCTAssertNil(PriceStep.ownPrice(""))
        XCTAssertNil(PriceStep.ownPrice("abc"))
        XCTAssertNil(PriceStep.ownPrice("0"))
    }

    func testLastSaleNeedsPositivePrice() {
        XCTAssertNil(PriceStep.lastSale(0))
        XCTAssertNil(PriceStep.lastSale(-5))
        let decision = PriceStep.lastSale(26)
        XCTAssertEqual(decision?.askingPrice, 26)
        XCTAssertEqual(decision?.origin, .lastSale)
        XCTAssertEqual(decision?.hasPrice, true)
    }

    func testOpenStateAndListingPrice() {
        XCTAssertTrue(PriceStep.isOpen(nil))
        let orientation = PriceDecision(askingPrice: 30, origin: .orientation)
        XCTAssertTrue(PriceStep.isOpen(orientation))
        XCTAssertFalse(orientation.hasPrice, "ungeprüfter Orientierungspreis zählt nicht als Preis")
        XCTAssertNil(PriceStep.listingPrice(orientation))
        let own = PriceDecision(askingPrice: 30, origin: .own)
        XCTAssertFalse(PriceStep.isOpen(own))
        XCTAssertEqual(PriceStep.listingPrice(own), 30)
        XCTAssertNil(PriceStep.listingPrice(own, showPrice: false))
        XCTAssertNil(PriceStep.listingPrice(nil))
    }

    func testHelperLineNamesHonestSentence() throws {
        let line = PriceStep.helperLine(try demo())
        XCTAssertTrue(line.contains(T("result.orientation.honest")))
    }

    func testKeepLineNeedsConfirmedPrice() {
        let selection = ShippingSelection()
        XCTAssertNil(PriceStep.keepLine(nil, platform: .vinted, selection: selection))
        XCTAssertNil(PriceStep.keepText(PriceStep.withoutPrice(), platform: .vinted, selection: selection))
        XCTAssertNil(PriceStep.keepLine(PriceDecision(askingPrice: 30, origin: .orientation), platform: .vinted, selection: selection))
        XCTAssertNil(PriceStep.calculation(nil, platform: .vinted, selection: selection))
    }

    func testKeepLinesCoverAllPlatformsAndMarkOpenShipping() throws {
        let decision = try XCTUnwrap(PriceStep.ownPrice("30"))
        let lines = PriceStep.keepLines(decision, selection: ShippingSelection())
        XCTAssertEqual(lines.map(\.platform), ListingPlatform.allCases)
        XCTAssertEqual(lines.map(\.id), ListingPlatform.allCases.map(\.rawValue))
        // Kleinanzeigen und eBay ohne Paketgröße: Betrag gilt vor Versandkosten.
        XCTAssertEqual(lines.first { $0.platform == .kleinanzeigen }?.beforeShipping, true)
        XCTAssertEqual(lines.first { $0.platform == .ebay }?.beforeShipping, true)
        XCTAssertTrue(PriceStep.keepLines(nil, selection: ShippingSelection()).isEmpty)
    }

    func testApplyClampsNegativeAndKeepsHigherStage() throws {
        let analysis = try demo()
        let item = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        PriceStep.apply(PriceDecision(askingPrice: -5, origin: .own), to: item)
        XCTAssertEqual(item.askingPrice, 0)
        XCTAssertEqual(item.stage, .valued)

        item.stage = .listed
        PriceStep.apply(PriceDecision(askingPrice: 40, origin: .own), to: item)
        XCTAssertEqual(item.stage, .listed, "ein online stehendes Teil fällt nicht zurück")
        XCTAssertEqual(item.askingPrice, 40)

        item.stage = .priced
        PriceStep.apply(PriceStep.withoutPrice(), to: item)
        XCTAssertEqual(item.stage, .valued, "ohne Preis ist „Preis festgelegt“ nicht mehr wahr")
        XCTAssertEqual(item.priceOrigin, "none")
    }

    func testHandoverTitleVariants() {
        XCTAssertEqual(PriceStep.handoverTitle(hasPrice: false, needsConfirm: false), T("result.cta.noPrice"))
        XCTAssertEqual(PriceStep.handoverTitle(hasPrice: false, needsConfirm: true), T("result.cta.noPrice"))
        XCTAssertEqual(PriceStep.handoverTitle(hasPrice: true, needsConfirm: true), T("result.cta.confirmShare"))
        XCTAssertEqual(PriceStep.handoverTitle(hasPrice: true, needsConfirm: false), T("result.cta.share"))
    }

    func testConfirmSummaryIsBulkSummary() throws {
        let analysis = try demo()
        XCTAssertEqual(PriceStep.confirmSummary(analysis), Selling.bulkSummary(analysis))
    }

    func testSizeQuestionRules() throws {
        var analysis = try demo()
        analysis.item.size = ""
        analysis.itemGroup = "jacket_coat"
        XCTAssertTrue(PriceStep.needsSizeQuestion(analysis))
        for group in ["bag", "small_accessory", "other"] {
            analysis.itemGroup = group
            XCTAssertFalse(PriceStep.needsSizeQuestion(analysis), group)
        }
        analysis.itemGroup = "jacket_coat"
        analysis.item.size = "  M "
        XCTAssertFalse(PriceStep.needsSizeQuestion(analysis), "Größe steht schon da")
    }

    func testSizeQuestionWithoutGroupUsesWordEndings() throws {
        var analysis = try demo()
        analysis.item.size = ""
        analysis.itemGroup = nil
        analysis.item.category = "Handtasche"
        analysis.item.title = "Lederhandtasche schwarz"
        XCTAssertFalse(PriceStep.needsSizeQuestion(analysis))
        analysis.item.category = "Mantel"
        analysis.item.title = "Wollmantel mit Schalkragen"
        XCTAssertTrue(PriceStep.needsSizeQuestion(analysis), "„Schalkragen“ ist kein Schal")
    }

    func testWithSizeCopiesSizeAndMarksUserEvidence() throws {
        var analysis = try demo()
        analysis.item.size = ""
        let updated = PriceStep.withSize(analysis, size: "  L ")
        XCTAssertEqual(updated.item.size, "L")
        XCTAssertEqual(updated.evidence?.size, T("evidence.user"))
        XCTAssertEqual(analysis.item.size, "", "das Original bleibt unverändert")
        XCTAssertEqual(PriceStep.withSize(analysis, size: "   "), analysis)
    }
}
