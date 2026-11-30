import XCTest
import PhotoCore
@testable import Wiederwert

final class WiederwertTests: XCTestCase {
    private func demo() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    func testDemoDecodes() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(analysis.markets.count, 3)
        XCTAssertEqual(analysis.condition.stars, 4)
        XCTAssertFalse(analysis.listing.title.isEmpty)
    }

    func testNewRecipeFieldsAreOptionalAndDecoded() throws {
        let old = try demo()
        XCTAssertNil(old.tagsAttached)
        XCTAssertFalse(old.needsAuthenticityCheck)
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(old)) as? [String: Any])
        json["luxury_suspected"] = true
        json["tags_attached"] = true
        json["close_up"] = true
        json["material_basis"] = "visual"
        json["brand_clues"] = ["Staubbeutel mit Logo"]
        let new = try JSONDecoder().decode(ResaleAnalysis.self, from: JSONSerialization.data(withJSONObject: json))
        XCTAssertTrue(new.needsAuthenticityCheck)
        XCTAssertEqual(new.tagsAttached, true)
        XCTAssertEqual(new.closeUp, true)
        XCTAssertNil(old.closeUp)
        XCTAssertEqual(new.materialBasis, "visual")
        XCTAssertEqual(new.brandClues ?? [], ["Staubbeutel mit Logo"])
    }

    func testRecommendedMarketComesFirst() throws {
        var analysis = try demo()
        analysis.bestMarket = "kleinanzeigen"
        let ordered = Selling.orderedMarkets(analysis).map(\.marketplace)
        XCTAssertEqual(ordered, ["kleinanzeigen", "vinted", "ebay"])
    }

    func testEstimateFallsBackToGeneralPrice() throws {
        let analysis = try demo()
        XCTAssertEqual(Selling.estimate(for: analysis, marketplace: "kleinanzeigen").typical, 25)
        XCTAssertEqual(Selling.estimate(for: analysis, marketplace: "unbekannt").typical, 30)
    }

    func testUnusableWithoutPriceOrItem() throws {
        var analysis = try demo()
        analysis.isFashionItem = false
        XCTAssertFalse(analysis.isUsable)
    }

    func testCurrencySymbolAndLinks() {
        XCTAssertEqual(Selling.symbol(for: "EUR"), "€")
        XCTAssertEqual(Selling.symbol(for: "CHF"), "CHF")
        XCTAssertNotNil(Selling.sellURL(for: "vinted"))
        XCTAssertNil(Selling.sellURL(for: "unbekannt"))
    }

    func testVerdictThresholds() throws {
        var analysis = try demo()
        analysis.price = PriceEstimate(low: 20, typical: 30, high: 40)
        XCTAssertEqual(SellVerdict.judge(analysis), .worthIt)
        analysis.price = PriceEstimate(low: 5, typical: 8, high: 10)
        XCTAssertEqual(SellVerdict.judge(analysis), .bundle)
        analysis.price = PriceEstimate(low: 1, typical: 3, high: 4)
        XCTAssertEqual(SellVerdict.judge(analysis), .donate)
    }

    func testOftenFakedBrands() {
        XCTAssertTrue(Selling.isOftenFaked(brand: "Louis Vuitton"))
        XCTAssertTrue(Selling.isOftenFaked(brand: "", title: "Moncler Daunenjacke"))
        XCTAssertFalse(Selling.isOftenFaked(brand: "Esprit", title: "Esprit Pullover"))
    }

    func testConfidenceDropsWithoutBrand() throws {
        var analysis = try demo()
        analysis.brandConfidence = "high"
        analysis.note = ""
        analysis.item.brand = "Levi's"
        analysis.price = PriceEstimate(low: 24, typical: 30, high: 38, currency: "EUR")
        XCTAssertEqual(Selling.confidence(of: analysis), .high)
        analysis.item.brand = ""
        XCTAssertNotEqual(Selling.confidence(of: analysis), .high)
    }

    func testNeverVerySureWithWideRangeOrLuxuryDoubt() throws {
        var analysis = try demo()
        analysis.brandConfidence = "high"
        analysis.note = ""
        analysis.item.brand = "Levi's"
        analysis.price = PriceEstimate(low: 15, typical: 30, high: 45, currency: "EUR")
        XCTAssertNotEqual(Selling.confidence(of: analysis), .high)
        analysis.price = PriceEstimate(low: 24, typical: 30, high: 38, currency: "EUR")
        analysis.luxurySuspected = true
        XCTAssertNotEqual(Selling.confidence(of: analysis), .high)
    }

    func testListingWithoutPriceHasNoPriceAndNoInventedFacts() throws {
        var analysis = try demo()
        analysis.item.brand = ""
        analysis.item.material = ""
        analysis.listing.description = "Schöne Jacke."
        let text = Selling.listing(analysis, for: .kleinanzeigen, price: nil).text
        XCTAssertFalse(text.contains(T("listing.f.price", "")))
        XCTAssertFalse(text.contains("€"))
        XCTAssertFalse(text.contains(T("listing.f.brand", "")))
        XCTAssertFalse(text.contains(T("listing.f.material", "")))
        XCTAssertFalse(text.contains("#"), "Kleinanzeigen ohne Hashtags")
        let facts = Selling.factsToConfirm(analysis).map(\.value)
        XCTAssertTrue(facts.contains(T("check.noBrand")))
        XCTAssertTrue(facts.contains(T("check.noMaterial")))
        XCTAssertEqual(Selling.factsToConfirm(analysis).first?.id, "kind", "Art des Teils wird zuerst bestätigt")
        XCTAssertEqual(facts.first, "Strickpullover")
    }

    func testListingWithPriceUsesSamePriceAndVintedHashtags() throws {
        var analysis = try demo()
        analysis.listing.hashtags = ["levis", "jeans"]
        let text = Selling.listing(analysis, for: .vinted, price: 28).text
        XCTAssertTrue(text.contains(T("listing.f.price", Money.format(28, currency: analysis.price.normalized.currency))))
        XCTAssertTrue(text.contains("#levis"))
    }

    func testTitleIsShortenedAtWordBoundary() {
        let long = "Levi's 501 Original Fit Jeans Dunkelblau Herren W32 L34 sehr guter Zustand kaum getragen"
        let short = Selling.shorten(long, to: 60)
        XCTAssertLessThanOrEqual(short.count, 60)
        XCTAssertFalse(short.hasSuffix(" "))
        XCTAssertTrue(long.hasPrefix(short))
        XCTAssertEqual(Selling.shorten("Kurz", to: 60), "Kurz")
    }

    func testStackStatusFollowsStageAndReadyDate() {
        XCTAssertEqual(Selling.stackStatus(stage: .valued, listingReadyAt: nil), .toCheck)
        XCTAssertEqual(Selling.stackStatus(stage: .priced, listingReadyAt: .now), .ready)
        XCTAssertEqual(Selling.stackStatus(stage: .listed, listingReadyAt: nil), .online)
        XCTAssertEqual(Selling.stackStatus(stage: .sold, listingReadyAt: .now), .sold)
        XCTAssertEqual(Selling.stackStatus(stage: .done, listingReadyAt: nil), .sold)
    }

    func testListingPriceMatchesSellPlan() throws {
        let analysis = try demo()
        let price = Selling.listingPrice(analysis, marketplace: "vinted", strategy: .fair)
        XCTAssertEqual(price, Selling.estimate(for: analysis, marketplace: "vinted").listingPrice(for: .fair))
        XCTAssertGreaterThan(price, 0)
    }

    func testPlatformPreselectionPrefersLastUsed() {
        XCTAssertEqual(Selling.preselectedPlatform(lastUsed: "ebay", recommended: "vinted"), .ebay)
        XCTAssertEqual(Selling.preselectedPlatform(lastUsed: "", recommended: "kleinanzeigen"), .kleinanzeigen)
        XCTAssertEqual(Selling.preselectedPlatform(lastUsed: "", recommended: "unbekannt"), .vinted)
    }

    func testShippingLineOnlyWhenChosen() throws {
        let analysis = try demo()
        let none = Selling.listing(analysis, for: .kleinanzeigen, price: nil).text
        let both = Selling.listing(analysis, for: .kleinanzeigen, price: nil, shipping: .both).text
        XCTAssertFalse(none.contains(T("listing.f.shipping.both")))
        XCTAssertTrue(both.contains(T("listing.f.shipping.both")))
    }

    func testAcceptFromIsNeverAboveListingPrice() throws {
        let analysis = try demo()
        for strategy in PriceStrategy.allCases {
            XCTAssertLessThanOrEqual(Selling.acceptFrom(analysis, marketplace: "vinted", strategy: strategy),
                                     Selling.listingPrice(analysis, marketplace: "vinted", strategy: strategy))
        }
    }

    func testStaleSuggestionAfterTwoWeeksNeverBelowQuickPrice() {
        let listed = Calendar.current.date(byAdding: .day, value: -15, to: .now)
        XCTAssertNil(Selling.staleSuggestion(stage: .listed, listedAt: .now, askingPrice: 40, quickPrice: 20))
        XCTAssertEqual(Selling.staleSuggestion(stage: .listed, listedAt: listed, askingPrice: 40, quickPrice: 20), 35)
        XCTAssertNil(Selling.staleSuggestion(stage: .listed, listedAt: listed, askingPrice: 20, quickPrice: 20))
        XCTAssertNil(Selling.staleSuggestion(stage: .sold, listedAt: listed, askingPrice: 40, quickPrice: 20))
    }

    func testOwnEditsWinOverDraft() {
        let draft = (title: "Entwurf", text: "Text")
        let edited = Selling.applying(["vinted.title": "Mein Titel"], to: draft, platform: .vinted)
        XCTAssertEqual(edited.title, "Mein Titel")
        XCTAssertEqual(edited.text, "Text")
        XCTAssertEqual(Selling.applying(["vinted.title": "X"], to: draft, platform: .ebay).title, "Entwurf")
    }

    func testWeekReviewCountsOnlyLastSevenDays() {
        let now = Date()
        let old = now.addingTimeInterval(-10 * 24 * 3600), recent = now.addingTimeInterval(-2 * 24 * 3600)
        let review = Selling.week(entries: [(old, old, old, 50), (recent, recent, recent, 20), (recent, nil, nil, 0)], now: now)
        XCTAssertEqual(review, WeekReview(added: 2, listed: 1, sold: 1, earned: 20))
    }

    func testBargainVerdictOnlyAgainstAComparisonPrice() {
        // Ohne belegten Vergleichspreis kein Urteil (Eichung Runde 3: die Tabelle trifft einzelne Teile selten).
        XCTAssertNil(Selling.bargainVerdict(asking: 30, comparison: nil))
        XCTAssertNil(Selling.resaleMargin(asking: 30, comparison: nil))
        XCTAssertEqual(Selling.bargainVerdict(asking: 24, comparison: 30), .great)
        XCTAssertEqual(Selling.bargainVerdict(asking: 30, comparison: 30), .fair)
        XCTAssertEqual(Selling.bargainVerdict(asking: 35, comparison: 30), .pricey)
        XCTAssertEqual(Selling.bargainVerdict(asking: 60, comparison: 30), .tooHigh)
        // Gegenangebot: reine Rechnung, nie über dem verlangten Preis, mit Vergleichspreis nie darüber.
        XCTAssertLessThanOrEqual(Selling.counterOffer(asking: 40, comparison: nil), 40)
        XCTAssertLessThan(Selling.counterOffer(asking: 40, comparison: nil), 40)
        XCTAssertLessThanOrEqual(Selling.counterOffer(asking: 60, comparison: 30), 30)
        XCTAssertEqual(Selling.resaleMargin(asking: 18, comparison: 30), 12)
    }

    func testBargainHistoryIsLocalAndNewestFirst() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "bargain-test"))
        defaults.removePersistentDomain(forName: "bargain-test")
        let estimate = PriceEstimate(low: 20, typical: 30, high: 40, currency: "EUR")
        Selling.saveBargain(BargainCheck(title: "A", asking: 25, estimate: estimate, verdict: .fair, offer: 22, date: .now, comparison: 30), defaults)
        Selling.saveBargain(BargainCheck(title: "B", asking: 50, estimate: estimate, verdict: nil, offer: 42, date: .now), defaults)
        XCTAssertEqual(Selling.loadBargains(defaults).map(\.title), ["B", "A"])
    }

    func testPlatformSellLinksAreHttps() {
        for platform in ListingPlatform.allCases { XCTAssertEqual(platform.sellURL.scheme, "https") }
    }

    func testConcretePriceReasonWinsOverGenericLine() throws {
        var analysis = try demo()
        analysis.priceReason = nil
        let generic = Selling.priceReason(of: analysis)
        analysis.priceReason = "Levi's 501 sind gefragt."
        XCTAssertEqual(Selling.priceReason(of: analysis), "Levi's 501 sind gefragt.")
        analysis.priceReason = "  "
        XCTAssertEqual(Selling.priceReason(of: analysis), generic)
    }

    func testMonthlyEarningsCoverSixMonthsOldestFirst() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Vienna"))
        let now = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 11, day: 28)))
        let october = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 10, day: 5)))
        let months = Selling.monthly(sales: [(now, 30), (october, 20), (now, 10)], now: now, calendar: calendar)
        XCTAssertEqual(months.count, 6)
        XCTAssertEqual(months.last?.earned, 40)
        XCTAssertEqual(months.last?.sold, 2)
        XCTAssertEqual(months[4].earned, 20)
        XCTAssertEqual(months.first?.earned, 0)
    }

    func testBargainDeltaNamesDistanceToComparison() {
        XCTAssertTrue(Selling.bargainDelta(asking: 45, comparison: 40).contains("5"))
        XCTAssertEqual(Selling.bargainDelta(asking: 30, comparison: 30), T("bargain.delta.same"))
    }

    func testSoldSearchUsesOnlyBackedFactsAndProvenModel() throws {
        var analysis = try demo()
        analysis.knownModel = "Levi's 501"
        analysis.evidence = FactEvidence(kind: "Form", brand: "Etikett", size: "", material: "", model: "")
        XCTAssertFalse(Selling.soldSearchQuery(analysis).contains("501"), "Modell ohne Fundstelle bleibt weg")
        analysis.evidence?.model = "Ledersiegel hinten"
        XCTAssertTrue(Selling.soldSearchQuery(analysis).contains("501"))
    }

    func testParsePriceAcceptsCommaAndRejectsZero() {
        XCTAssertEqual(Selling.parsePrice("24,50"), 24.5)
        XCTAssertEqual(Selling.parsePrice("30 €"), 30)
        XCTAssertNil(Selling.parsePrice("0"))
        XCTAssertNil(Selling.parsePrice(""))
    }


    func testEvidenceHintShownOrNotVisible() throws {
        var analysis = try demo()
        analysis.evidence = nil
        XCTAssertNil(Selling.factsToConfirm(analysis).first?.hint, "Ältere Antworten ohne Hinweise zeigen nichts")
        analysis.evidence = FactEvidence(kind: "Form und Zopfmuster", brand: "", size: "", material: "")
        let facts = Selling.factsToConfirm(analysis)
        XCTAssertEqual(facts.first?.hint, T("evidence.from", "Form und Zopfmuster"))
    }

    func testSingleFlawIsNamedInReason() throws {
        var analysis = try demo()
        analysis.priceReason = nil
        analysis.condition.flaws = ["Fleck am Ärmel"]
        XCTAssertTrue(Selling.priceReason(of: analysis).contains("Fleck am Ärmel"))
    }

    func testPlatformProceedsUseCoreMarketplace() {
        for platform in ListingPlatform.allCases {
            XCTAssertEqual(platform.marketplace.id, platform.rawValue)
            XCTAssertEqual(platform.marketplace.proceeds(price: 30).net, 30, accuracy: 0.01, "keine Verkäufergebühr in DE")
        }
    }

    func testUnbackedFactsStayOutOfListing() throws {
        var analysis = try demo()
        analysis.item.size = "M"
        analysis.item.material = "Wolle"
        analysis.evidence = FactEvidence(kind: "Form", brand: "Etikett im Nacken", size: "", material: "")
        let text = Selling.listing(analysis, for: .vinted, price: nil).text
        XCTAssertTrue(text.contains(T("listing.f.brand", "Carraig Donn")))
        XCTAssertFalse(text.contains(T("listing.f.size", "M")))
        XCTAssertFalse(text.contains(T("listing.f.material", "Wolle")))
        analysis.evidence = nil
        XCTAssertTrue(Selling.listing(analysis, for: .vinted, price: nil).text.contains(T("listing.f.material", "Wolle")))
    }

    func testPriceSourceNoteFollowsResult() throws {
        var analysis = try demo()
        analysis.priceSource = "table"
        XCTAssertEqual(Selling.priceSourceNote(of: analysis), T("result.source.table"))
        analysis.priceSource = "model"
        XCTAssertEqual(Selling.priceSourceNote(of: analysis), T("result.source.model"))
        analysis.priceSource = nil
        XCTAssertEqual(Selling.priceSourceNote(of: analysis), T("result.source.model"))
    }

    func testProceedsCalculationNamesShipping() {
        let line = Selling.proceedsCalculation(Marketplaces.vinted.proceeds(price: 30), platform: "Vinted")
        XCTAssertTrue(line.contains(T("proceeds.shipping.buyer")))
        XCTAssertTrue(line.contains(Marketplaces.feesAsOf))
        let own = Selling.proceedsCalculation(Marketplaces.vinted.proceeds(price: 30, sellerShipping: 4.5), platform: "Vinted")
        XCTAssertTrue(own.contains(Money.format(25.5, currency: "EUR")))
    }

    /// Messlatte Nr. 37, fester Fall „Preis unklar / nicht bestätigt“: nichts Unsicheres erscheint als sicher.
    func testUnconfirmedOrUnclearPriceNeverLooksSure() {
        XCTAssertNil(Selling.priceText(0, confirmed: false), "Wert unklar: kein Preis")
        XCTAssertEqual(Selling.priceText(30, confirmed: false), T("price.approx", Money.format(30, currency: "EUR")))
        XCTAssertEqual(Selling.priceText(30, confirmed: true), Money.format(30, currency: "EUR"))
        XCTAssertEqual(Selling.sumText([(30, true), (20, false)]), T("price.approx", Money.format(50, currency: "EUR")))
        XCTAssertEqual(Selling.sumText([(30, true), (0, false)]), Money.format(30, currency: "EUR"), "unklare Teile zählen nicht mit")
        XCTAssertNil(Selling.sumText([(0, false)]))
    }

    func testPriceTakenFromOrientationStaysApproximate() throws {
        let item = ClosetItem(analysis: try demo(), photo: nil, strategy: .fair)
        item.askingPrice = 30
        item.priceOrigin = PriceOrigin.orientation.rawValue
        XCTAssertNil(Selling.stackPrice(of: item), "aus Orientierung übernommen: keine einzelne Zahl (Nr. 38)")
        item.priceOrigin = PriceOrigin.own.rawValue
        XCTAssertEqual(Selling.stackPrice(of: item)?.confirmed, true)
        item.priceOrigin = ""
        XCTAssertEqual(Selling.stackPrice(of: item)?.confirmed, true, "ältere Teile: eingetippt")
        XCTAssertNotNil(Selling.orientationPrice(try demo()))
    }

    /// Nr. 37 und 38: Ein Teil mit unbestätigtem Preis zählt zu „Angaben prüfen“, heißt „Preis bestätigen“, zeigt nur
    /// die Spanne mit „etwa“, zählt in keiner Summe und steht in der Tabelle ohne Preis.
    func testUnconfirmedPriceStaysOpenEverywhere() throws {
        let item = ClosetItem(analysis: try demo(), photo: nil, strategy: .fair)
        item.stage = .priced
        item.listingReadyAt = .now
        item.askingPrice = 45
        item.priceOrigin = PriceOrigin.orientation.rawValue
        XCTAssertEqual(Selling.stackStatus(of: item), .toCheck)
        XCTAssertEqual(Selling.stackTitle(of: item), T("stack.status.ready.priceOpen"))
        XCTAssertNil(Selling.stackPrice(of: item))
        XCTAssertNil(Selling.sumText([Selling.stackPrice(of: item)].compactMap { $0 }))
        XCTAssertEqual(Selling.stack([item]).map(\.status), [.toCheck])
        let range = try XCTUnwrap(Selling.orientationRangeText(of: item))
        XCTAssertTrue(range.contains("–"), "Spanne statt Einzelzahl: \(range)")
        // Runde 10: Hinweis und Rückfrage nennen die Spanne, nicht den übernommenen Preis.
        for text in [T("check.price.orientation", range), T("handover.price.title", range)] {
            XCTAssertFalse(text.contains(Money.format(45)), text)
            XCTAssertTrue(text.contains(range), text)
        }
        XCTAssertFalse(Selling.csv([item]).contains("45.00"), "Tabelle ohne unbestätigten Preis")
        // Bestätigt: wieder „Inserat fertig“ mit einer Zahl.
        item.priceOrigin = PriceOrigin.own.rawValue
        XCTAssertEqual(Selling.stackStatus(of: item), .ready)
        XCTAssertEqual(Selling.stackTitle(of: item), StackStatus.ready.title)
        XCTAssertEqual(Selling.stackPrice(of: item)?.price, 45)
        XCTAssertTrue(Selling.csv([item]).contains("45.00"))
    }

    /// Urteil 3, Punkt 1: Der Sammel-Knopf bestätigt nur sichere Angaben; unsichere kommen nur einzeln angetippt ins Inserat.
    func testBulkConfirmNeverTakesUnsureFactsIntoListing() throws {
        var analysis = try demo()
        analysis.item.size = "M"
        analysis.item.material = ""
        analysis.brandConfidence = "low"
        analysis.evidence = FactEvidence(kind: "Form", brand: "Etikett im Nacken", size: "", material: "")
        let facts = Selling.factsToConfirm(analysis)
        XCTAssertEqual(facts.first { $0.id == "brand" }?.isUnsure, true, "Marke unsicher")
        XCTAssertEqual(facts.first { $0.id == "size" }?.isUnsure, true, "Größe ohne Fundstelle")
        XCTAssertEqual(facts.first { $0.id == "material" }?.isInfo, true, "kein Material: nur Hinweis")
        let bulk = Selling.bulkConfirm(analysis, alreadyConfirmed: [])
        XCTAssertFalse(bulk.contains("brand"))
        XCTAssertFalse(bulk.contains("size"))
        XCTAssertTrue(bulk.contains("kind"))
        XCTAssertTrue(bulk.contains("condition"))
        let text = Selling.listing(analysis, for: .vinted, price: nil, confirmed: bulk).text
        XCTAssertFalse(text.contains(T("listing.f.brand", "Carraig Donn")), "unsichere Marke nicht über den Sammel-Knopf")
        XCTAssertFalse(text.contains(T("listing.f.size", "M")))
        // Einzeln angetippt: dann ja.
        let single = Selling.bulkConfirm(analysis, alreadyConfirmed: ["brand"])
        XCTAssertTrue(Selling.listing(analysis, for: .vinted, price: nil, confirmed: single).text.contains(T("listing.f.brand", "Carraig Donn")))
        XCTAssertFalse(Selling.bulkSummary(analysis).contains("Carraig Donn"))
    }
}
