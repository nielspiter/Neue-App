import XCTest
import SwiftData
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

    /// W-A2: Einstellpreis und Untergrenze kommen nur aus dem eigenen Preis, nie aus der groben Orientierung.
    func testHaggleFloorComesOnlyFromOwnPrice() throws {
        XCTAssertEqual(Selling.haggleFloor(ownPrice: 30), 25)
        XCTAssertEqual(Selling.haggleFloor(ownPrice: 10), 9)
        XCTAssertNil(Selling.haggleFloor(ownPrice: 0))
        XCTAssertNil(Selling.haggleFloor(ownPrice: 1))
        for price in stride(from: 2.0, through: 600, by: 1) {
            let floor = try XCTUnwrap(Selling.haggleFloor(ownPrice: price), "\(price)")
            XCTAssertLessThan(floor, price)
            XCTAssertGreaterThan(floor, 0)
        }
        XCTAssertNil(Selling.haggleText(ownPrice: nil))
        let text = try XCTUnwrap(Selling.haggleText(ownPrice: 30))
        XCTAssertTrue(text.contains(Money.format(30, currency: "EUR")))
        XCTAssertTrue(text.contains(Money.format(25, currency: "EUR")))
    }

    /// W-A: „Privatverkauf“ steht in jedem Inseratstext, auch wenn die Auswertung ihn weglässt; doppelt steht er nie.
    func testPrivateSaleIsInEveryListingText() throws {
        var analysis = try demo()
        analysis.listing.description = "Warmer Pullover mit Zopfmuster."
        for platform in ListingPlatform.allCases {
            let text = Selling.listing(analysis, for: platform, price: nil).text
            XCTAssertTrue(text.contains(T("listing.privateSale")), platform.rawValue)
        }
        analysis.listing.description = ""
        XCTAssertTrue(Selling.listing(analysis, for: .ebay, price: nil).text.hasPrefix(T("listing.privateSale")))
        XCTAssertEqual(Selling.withPrivateSale("Schöne Jacke. Privatverkauf, daher keine Rücknahme."), "Schöne Jacke. Privatverkauf, daher keine Rücknahme.")
        XCTAssertEqual(Selling.withPrivateSale("Nice jacket. Private sale."), "Nice jacket. Private sale.")
        XCTAssertEqual(Selling.withPrivateSale("Schöne Jacke."), "Schöne Jacke. " + T("listing.privateSale"))
    }

    /// Die Ladenhüter-Erinnerung gibt es nur auf Wunsch: ohne den Schalter im Profil ist sie aus.
    func testStaleReminderIsOffUntilTheSellerAsksForIt() throws {
        let name = "wiederwert.test.stale"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defaults.removePersistentDomain(forName: name)
        XCTAssertFalse(Selling.staleReminderWanted(defaults))
        defaults.set(true, forKey: Selling.staleReminderKey)
        XCTAssertTrue(Selling.staleReminderWanted(defaults))
        defaults.removePersistentDomain(forName: name)
    }

    /// W-A21: Bestand lesen, als Tabelle ausgeben und löschen braucht weder Abo noch Gratis-Teil. Diese Wege fassen
    /// den Zugang (`AccessGate`, `Purchases`) gar nicht an; gesperrt ist ohne Abo nur eine neue Auswertung (Kern: `canScan`).
    @MainActor
    func testStockIsReadableExportableAndDeletableWithoutAnyAccess() throws {
        let container = try ModelContainer(for: ClosetItem.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let first = ClosetItem(analysis: try demo(), photo: Data([1]), strategy: .fair)
        let second = ClosetItem(analysis: try demo(), photo: nil, strategy: .fair)
        second.stage = .done
        second.soldPrice = 20
        context.insert(first)
        context.insert(second)
        try context.save()
        // Lesen
        let stored = try context.fetch(FetchDescriptor<ClosetItem>())
        XCTAssertEqual(stored.count, 2)
        XCTAssertFalse(Selling.stack(stored).isEmpty)
        // Exportieren: eine Kopfzeile und je Teil eine Zeile, auch für Verkauftes.
        let csv = Selling.csv(stored, locale: Locale(identifier: "en_US"))
        XCTAssertEqual(csv.components(separatedBy: "\n").count, 3)
        XCTAssertTrue(csv.contains(Selling.safeTitle(of: first)))
        XCTAssertTrue(csv.contains("20.00"))
        // Löschen
        for item in stored { context.delete(item) }
        try context.save()
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<ClosetItem>()), 0)
    }

    /// W-A9: Das Original bleibt gespeichert; das freigestellte Bild kommt nur dazu und geht nur auf Wunsch in die Übergabe.
    func testOriginalPhotoStaysAndStudioPhotoIsOnlyAnOption() throws {
        let item = ClosetItem(analysis: try demo(), photo: Data([1, 2, 3]), strategy: .fair)
        XCTAssertEqual(item.handoverPhoto, Data([1, 2, 3]))
        item.studioPhoto = Data([7, 7])
        XCTAssertEqual(item.photo, Data([1, 2, 3]))
        XCTAssertEqual(item.handoverPhoto, Data([1, 2, 3]), "Ohne Wahl geht das Original in die Übergabe")
        item.useStudioPhoto = true
        XCTAssertEqual(item.handoverPhoto, Data([7, 7]))
        XCTAssertEqual(item.photo, Data([1, 2, 3]))
        XCTAssertEqual(Selling.handoverPayload(for: item, platform: .vinted)?.photo, Data([7, 7]))
        item.studioPhoto = nil
        XCTAssertEqual(item.handoverPhoto, Data([1, 2, 3]), "Ohne freigestelltes Bild immer das Original")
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

    func testBargainHistoryLineNamesOwnComparisonOrItsAbsence() {
        // Astra 4, Nr. 7: zweite Zeile je Eintrag ist „7 € über deinem Vergleich“ oder „Kein Vergleich hinterlegt“, nie ein Vorschlag.
        let estimate = PriceEstimate(low: 20, typical: 30, high: 40, currency: "EUR")
        let above = BargainCheck(title: "A", asking: 45, estimate: estimate, verdict: .pricey, offer: 38, date: .now, comparison: 38)
        XCTAssertEqual(BargainHistory.line(above), T("bargain.history.above", Money.format(7, currency: "EUR")))
        let below = BargainCheck(title: "B", asking: 30, estimate: estimate, verdict: .fair, offer: 25, date: .now, comparison: 35)
        XCTAssertEqual(BargainHistory.line(below), T("bargain.history.below", Money.format(5, currency: "EUR")))
        let same = BargainCheck(title: "C", asking: 30, estimate: estimate, verdict: .fair, offer: 25, date: .now, comparison: 30)
        XCTAssertEqual(BargainHistory.line(same), T("bargain.history.same"))
        // Ohne Vergleich: kein Urteil, auch wenn ein altes gespeichert ist, und keine Zahl.
        let none = BargainCheck(title: "D", asking: 50, estimate: estimate, verdict: .tooHigh, offer: 42, date: .now)
        XCTAssertEqual(BargainHistory.line(none), T("bargain.history.noCompare"))
        XCTAssertFalse(BargainHistory.line(none).contains("42"))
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
        XCTAssertTrue(text.contains(T("listing.f.brand", "Lindholm Strick")))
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
        XCTAssertTrue(own.contains(Money.format(25.5, currency: "EUR", cents: true)), "mit Cent, sonst geht die Rechnung nicht auf")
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
        XCTAssertFalse(text.contains(T("listing.f.brand", "Lindholm Strick")), "unsichere Marke nicht über den Sammel-Knopf")
        XCTAssertFalse(text.contains(T("listing.f.size", "M")))
        // Einzeln angetippt: dann ja.
        let single = Selling.bulkConfirm(analysis, alreadyConfirmed: ["brand"])
        XCTAssertTrue(Selling.listing(analysis, for: .vinted, price: nil, confirmed: single).text.contains(T("listing.f.brand", "Lindholm Strick")))
        XCTAssertFalse(Selling.bulkSummary(analysis).contains("Lindholm Strick"))
    }

    // MARK: Agent B: Verkaufen und Drumherum

    private func fixedCalendar() throws -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Vienna"))
        return calendar
    }

    private func item(_ title: String, category: String, stage: SaleStage = .valued) throws -> ClosetItem {
        var analysis = try demo()
        analysis.item.title = title
        analysis.item.category = category
        let item = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        item.stage = stage
        return item
    }

    /// Nr. 37: In der Nachricht steht nur ein Preis, den der Verkäufer selbst eingestellt hat; der Vorschlag allein reicht nicht.
    func testPriceDropMessageOnlyWithOwnPrice() {
        XCTAssertNil(Selling.priceDropMessage(title: "Wollpullover", price: nil))
        XCTAssertNil(Selling.priceDropMessage(title: "Wollpullover", price: 0))
        let message = try? XCTUnwrap(Selling.priceDropMessage(title: "Wollpullover", price: 25))
        XCTAssertEqual(message?.contains("Wollpullover"), true)
        XCTAssertEqual(message?.contains(Money.format(25, currency: "EUR")), true)
        XCTAssertEqual(Selling.priceDropMessage(title: " ", price: 25), T("plan.drop.message.noTitle", Money.format(25, currency: "EUR")))
        // Vorschlag: etwa 10 % weniger, nie unter dem unteren Ende der Orientierung.
        XCTAssertEqual(Selling.priceDropSuggestion(askingPrice: 50, floor: 20), 45)
        XCTAssertEqual(Selling.priceDropSuggestion(askingPrice: 30, floor: 30), 30)
        // Der Satz „Senke auf etwa …“ nennt nie einen Betrag, der nicht unter dem eigenen Preis liegt.
        XCTAssertEqual(Selling.priceDropTarget(askingPrice: 50, floor: 20), 45)
        XCTAssertNil(Selling.priceDropTarget(askingPrice: 30, floor: 30), "eigener Preis am unteren Ende: kein Betrag")
        XCTAssertNil(Selling.priceDropTarget(askingPrice: 15, floor: 22), "eigener Preis schon unter der Orientierung: kein höherer Betrag")
        XCTAssertNil(Selling.priceDropTarget(askingPrice: 0, floor: 22))
    }

    func testOrientationAccuracyCountsRangeAndDistanceToMiddle() throws {
        XCTAssertNil(Selling.orientationAccuracy(sales: []))
        XCTAssertNil(Selling.orientationAccuracy(sales: [(low: 20, high: 40, sold: 0)]), "ohne Erlös kein Vergleich")
        // Mitte 30 und 60: Abstände −2 und +30, im Schnitt +14. Nur der erste Verkauf liegt in der Spanne.
        let accuracy = try XCTUnwrap(Selling.orientationAccuracy(sales: [(low: 20, high: 40, sold: 28), (low: 40, high: 80, sold: 90)]))
        XCTAssertEqual(accuracy, OrientationAccuracy(total: 2, inRange: 1, averageDelta: 14))
        let text = Selling.accuracyText(accuracy)
        XCTAssertEqual(text.headline, T("accuracy.inRange", 1, 2))
        XCTAssertEqual(text.detail, T("accuracy.delta.above", Money.format(14, currency: "EUR")))
        // Ganze Euro und „etwa“, keine Scheingenauigkeit (Nr. 38).
        let below = Selling.accuracyText(OrientationAccuracy(total: 3, inRange: 3, averageDelta: -4.6))
        XCTAssertEqual(below.detail, T("accuracy.delta.below", Money.format(5, currency: "EUR")))
        XCTAssertEqual(Selling.accuracyText(OrientationAccuracy(total: 3, inRange: 3, averageDelta: 0.3)).detail, T("accuracy.delta.middle"))
        XCTAssertEqual(Selling.accuracyText(OrientationAccuracy(total: 1, inRange: 0, averageDelta: 6)).headline, T("accuracy.one.out"))
    }

    func testOrientationAccuracyUsesOnlySoldItemsWithPrice() throws {
        let open = try item("Sakko", category: "Sakko", stage: .listed)
        open.soldPrice = 99
        let sold = try item("Pullover", category: "Pullover", stage: .done)
        sold.soldPrice = 28
        let noPrice = try item("Schal", category: "Schal", stage: .done)
        XCTAssertNil(Selling.orientationAccuracy([open, noPrice]))
        // Beispiel-Spanne 22–40 €, Mitte 31.
        XCTAssertEqual(Selling.orientationAccuracy([open, sold, noPrice]), OrientationAccuracy(total: 1, inRange: 1, averageDelta: -3))
    }

    func testCumulativeEarningsAddUpOldestFirst() throws {
        let calendar = try fixedCalendar()
        let first = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 11, day: 20)))
        let second = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 11, day: 26)))
        let points = Selling.cumulativeEarnings(sales: [(second, 55), (first, 28), (second, 0)])
        XCTAssertEqual(points.map(\.total), [28, 83])
        XCTAssertEqual(points.map(\.date), [first, second])
        let sold = try item("Stiefel", category: "Stiefel", stage: .done)
        sold.soldPrice = 55
        sold.soldAt = second
        let open = try item("Sakko", category: "Sakko", stage: .listed)
        XCTAssertEqual(Selling.cumulativeEarnings([sold, open]).count, 1, "ein Verkauf: noch keine Kurve")
    }

    func testSeasonKeywordsMatchWholeWordsOnly() {
        XCTAssertTrue(Selling.seasonMatches(.autumn, text: "Wollmantel Kamel"))
        XCTAssertTrue(Selling.seasonMatches(.autumn, text: "Stiefeletten schwarz"))
        XCTAssertTrue(Selling.seasonMatches(.autumn, text: "Knit sweater"))
        XCTAssertTrue(Selling.seasonMatches(.summer, text: "Sommerkleid mit Blumen"))
        XCTAssertFalse(Selling.seasonMatches(.summer, text: "Kleidung Oberbekleidung"), "Kleidung ist kein Kleid")
        XCTAssertFalse(Selling.seasonMatches(.gifts, text: "Baggy Jeans"), "kurze Schlagwörter nur ganz oder am Wortende")
        XCTAssertTrue(Selling.seasonMatches(.gifts, text: "Leather handbag"))
        XCTAssertFalse(Selling.seasonMatches(.autumn, text: "Sakko aus Wollstoff"))
    }

    func testSeasonHintFollowsFixedDateAndOpenItems() throws {
        let calendar = try fixedCalendar()
        func day(_ month: Int) throws -> Date { try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: month, day: 15))) }
        let coat = try item("Wintermantel", category: "Mantel")
        let boots = try item("Schnürstiefel", category: "Stiefel", stage: .done)
        let dress = try item("Sommerkleid", category: "Kleid")
        let sneaker = try item("Weiße Sneaker", category: "Sneaker")
        let bag = try item("Handtasche", category: "Tasche")
        let all = [coat, boots, dress, sneaker, bag]
        let october = try XCTUnwrap(Selling.seasonHint(all, on: try day(10), calendar: calendar))
        XCTAssertEqual(october.season, .autumn)
        XCTAssertEqual(october.items.map(\.title), ["Wintermantel"], "verkaufte Teile zählen nicht")
        XCTAssertEqual(Selling.seasonText(october), T("season.hint.one"))
        XCTAssertEqual(Selling.seasonHint(all, on: try day(3), calendar: calendar)?.season, .spring)
        XCTAssertEqual(Selling.seasonHint(all, on: try day(5), calendar: calendar)?.items.map(\.title), ["Sommerkleid"])
        XCTAssertEqual(Selling.seasonHint(all, on: try day(12), calendar: calendar)?.season, .gifts)
        XCTAssertNil(Selling.seasonHint(all, on: try day(7), calendar: calendar), "im Juli kein Hinweis")
        XCTAssertNil(Selling.seasonHint([try item("Sakko", category: "Sakko")], on: try day(10), calendar: calendar))
        // November: Herbst und Geschenke gelten beide; bei Gleichstand gewinnt die erste Saison.
        XCTAssertEqual(Selling.seasonHint(all, on: try day(11), calendar: calendar)?.season, .autumn)
    }

    // MARK: Agent H: Belegregel, Stapel als Arbeitsliste, Übergabe am Teil (Astra 4, E1, E2, E9)

    /// Schuhe mit belegter Ledersohle, aber ohne belegtes Obermaterial.
    private func soleOnlyShoes() throws -> ResaleAnalysis {
        var analysis = try demo()
        analysis.item.title = "Braune Lederschuhe"
        analysis.item.brand = ""
        analysis.item.category = "Lederschuhe"
        analysis.item.material = "Ledersohle"
        analysis.materialBasis = "label"
        analysis.brandConfidence = "low"
        analysis.evidence = FactEvidence(kind: "Form, Schnürung und Ledersohle", brand: "", size: "", material: "Prägung auf der Sohle")
        analysis.listing.title = "Braune Lederschuhe aus echtem Leder"
        analysis.listing.description = "Braune Lederschuhe mit Ledersohle. Gepflegtes Leder, Absätze kaum abgelaufen. Privatverkauf."
        analysis.listing.hashtags = ["leder", "lederschuhe", "schnürschuhe"]
        analysis.searchQuery = "Lederschuhe braun"
        analysis.condition.flaws = ["Leichte Gehspuren an der Sohle"]
        return analysis
    }

    /// Fester Fall 1 (Astra 4, E2): Nur die Ledersohle ist belegt. Titel, Stapelzeile, Suchbegriff, Tabelle und
    /// Plattformtexte nennen das Teil nicht „Leder…“.
    func testSoleOnlyShoesAreNeverCalledLeatherShoes() throws {
        let analysis = try soleOnlyShoes()
        XCTAssertTrue(Selling.backing(analysis).materials.isEmpty, "eine Ledersohle belegt kein Leder für das ganze Teil")
        XCTAssertEqual(Selling.safeTitle(analysis), "Braune Schuhe")
        XCTAssertEqual(Selling.safeKind(analysis), "Schuhe")
        let item = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        XCTAssertEqual(item.title, "Braune Schuhe", "schon der gespeicherte Name folgt der Regel")
        XCTAssertEqual(Selling.safeTitle(of: item), "Braune Schuhe", "Stapelzeile")
        let query = Selling.soldSearchQuery(analysis)
        XCTAssertFalse(query.lowercased().contains("leder"), "Suchbegriff: \(query)")
        XCTAssertTrue(query.contains("Schuhe"))
        let csv = Selling.csv([item])
        XCTAssertFalse(csv.contains("Lederschuhe"), csv)
        XCTAssertTrue(csv.contains("Braune Schuhe"))
        for platform in ListingPlatform.allCases {
            let listing = Selling.listing(analysis, for: platform, price: nil)
            XCTAssertEqual(listing.title, "Braune Schuhe", platform.name)
            XCTAssertFalse(listing.text.contains("Lederschuhe"), listing.text)
            XCTAssertFalse(listing.text.contains("Gepflegtes Leder"), "Satz mit unbelegtem Material entfällt")
            XCTAssertFalse(listing.text.contains("#leder"), listing.text)
            XCTAssertTrue(listing.text.contains("Ledersohle"), "die belegte Sohle bleibt genannt")
            XCTAssertTrue(listing.text.contains("Leichte Gehspuren an der Sohle"), "der Mangel bleibt")
        }
        XCTAssertTrue(Selling.listing(analysis, for: .vinted, price: nil).text.contains("#schnürschuhe"))
        // Bestätigt der Verkäufer „Material: Ledersohle“, bleibt es eine Sohle: weiter keine Lederschuhe.
        XCTAssertEqual(Selling.safeTitle(analysis, confirmed: ["material"]), "Braune Schuhe")
    }

    /// Die reine Regel: Wortteile sauber kürzen, belegtes oder bestätigtes Material bleibt, unbelegte Marke entfällt.
    func testSafeTitleDropsOnlyUnbackedClaims() throws {
        let none = FactBacking()
        XCTAssertEqual(Selling.safeTitle("Lederjacke schwarz", backing: none), "Jacke schwarz")
        XCTAssertEqual(Selling.safeTitle("Jacke aus echtem Leder", backing: none), "Jacke")
        XCTAssertEqual(Selling.safeTitle("Pullover 100 % Wolle und Kaschmir", backing: none), "Pullover")
        XCTAssertEqual(Selling.safeTitle("Wildlederstiefel braun", backing: none), "Stiefel braun")
        XCTAssertEqual(Selling.safeTitle("Brown leather shoes", backing: none), "Brown shoes")
        XCTAssertEqual(Selling.safeTitle("Wool sweater", backing: none), "Sweater")
        XCTAssertEqual(Selling.safeTitle("Seidenbluse, Seide", backing: none), "Bluse")
        XCTAssertEqual(Selling.safeTitle("Merinowolle", backing: none, fallback: "Pullover"), "Pullover")
        XCTAssertEqual(Selling.safeTitle("Leder", backing: none), T("title.fallback"))
        // Kein Material: Wörter, die nur so klingen, bleiben.
        XCTAssertEqual(Selling.safeTitle("Hemd mit kleinen Streifen, Button-down", backing: none), "Hemd mit kleinen Streifen, Button-down")
        XCTAssertEqual(Selling.safeTitle("Strickpullover grün", backing: none), "Strickpullover grün")
        // Belegt: bleibt.
        let leather = FactBacking(materials: Selling.materialGroups(in: "Obermaterial Leder, Futter Textil"))
        XCTAssertEqual(leather.materials, ["leather"])
        XCTAssertEqual(Selling.safeTitle("Braune Lederschuhe", backing: leather), "Braune Lederschuhe")
        XCTAssertEqual(Selling.safeTitle("Lederjacke mit Wollkragen", backing: leather), "Lederjacke mit Kragen")
        XCTAssertTrue(Selling.materialGroups(in: "Futter: Seide").isEmpty)
        XCTAssertEqual(Selling.materialGroups(in: "80 % Wolle und 20 % Kaschmir"), ["wool", "cashmere"])
        // Marke und Größe: nur belegt oder bestätigt.
        XCTAssertEqual(Selling.safeTitle("Lindholm Strick Pullover Gr. M", brand: "Lindholm Strick", size: "M", backing: none), "Pullover")
        XCTAssertEqual(Selling.safeTitle("Lindholm Strick Pullover Gr. M", brand: "Lindholm Strick", size: "M",
                                         backing: FactBacking(materials: [], brand: true, size: true)), "Lindholm Strick Pullover Gr. M")

        // Am ausgewerteten Teil: „nur vom Aussehen“ reicht nicht; vom Verkäufer bestätigt reicht.
        var analysis = try demo()
        analysis.item.title = "Lederjacke schwarz"
        analysis.listing.title = "Lindholm Strick Lederjacke schwarz"
        analysis.item.material = "vermutlich Leder"
        analysis.materialBasis = "visual"
        analysis.evidence = FactEvidence(kind: "Form", brand: "Etikett im Nacken", size: "", material: "Glanz der Oberfläche")
        XCTAssertEqual(Selling.safeTitle(analysis), "Jacke schwarz")
        XCTAssertEqual(Selling.factsToConfirm(analysis).first { $0.id == "material" }?.isUnsure, true, "vom Aussehen: nie über den Sammel-Knopf")
        XCTAssertEqual(Selling.listing(analysis, for: .ebay, price: nil).title, "Lindholm Strick Jacke schwarz")
        XCTAssertEqual(Selling.safeTitle(analysis, confirmed: ["material"]), "Lederjacke schwarz")
        XCTAssertEqual(Selling.listing(analysis, for: .ebay, price: nil, confirmed: ["material"]).title, "Lindholm Strick Lederjacke schwarz")
        let item = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        XCTAssertEqual(Selling.safeTitle(of: item), "Jacke schwarz")
        item.confirmedFacts = ["material", "kind"]
        XCTAssertEqual(item.confirmedFacts, ["material", "kind"])
        XCTAssertEqual(Selling.safeTitle(of: item), "Lederjacke schwarz", "am Teil bestätigt: steht wieder im Namen")
        // Unsichere Marke: weder im Titel noch in der Tabelle.
        analysis.brandConfidence = "low"
        XCTAssertEqual(Selling.listing(analysis, for: .ebay, price: nil).title, "Jacke schwarz")
        XCTAssertEqual(Selling.safeBrand(analysis), "")
        XCTAssertEqual(Selling.safeBrand(analysis, confirmed: ["brand"]), "Lindholm Strick")
    }

    /// Fester Fall 2 (Astra 4, E2): Der Pullover mit „leichte Knötchen“ behält den Mangel in Inserat-Vorschau,
    /// Bestätigungszeile und Tabelle.
    func testFlawStaysInPreviewConfirmationLineAndExport() throws {
        let analysis = try demo()
        let flaw = try XCTUnwrap(analysis.condition.flaws.first)
        XCTAssertTrue(flaw.contains("Knötchen"))
        for platform in ListingPlatform.allCases {
            XCTAssertTrue(Selling.listing(analysis, for: platform, price: nil).text.contains(T("listing.f.flaws", flaw)), platform.name)
        }
        XCTAssertTrue(Selling.bulkSummary(analysis).contains(flaw), "Bestätigungszeile: \(Selling.bulkSummary(analysis))")
        XCTAssertTrue(Selling.bulkSummary(analysis).contains(analysis.condition.title))
        let item = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        let csv = Selling.csv([item])
        XCTAssertTrue(csv.contains(flaw), csv)
        XCTAssertTrue(csv.contains(T("csv.flaws")))
        XCTAssertEqual(Selling.flawsText(analysis), flaw)
        // Das Beispiel nennt kein belegtes Material: „#wolle“ fällt weg, der Rest bleibt.
        let vinted = Selling.listing(analysis, for: .vinted, price: nil).text
        XCTAssertFalse(vinted.contains("#wolle"))
        XCTAssertTrue(vinted.contains("#zopfmuster"))
        XCTAssertTrue(vinted.contains("leichte Knötchen an den Ärmeln"), "die Beschreibung bleibt unverändert")
    }

    /// Astra 4, E9: je Teil genau eine nächste Aufgabe.
    func testEachItemHasExactlyOneNextTask() {
        XCTAssertEqual(Selling.nextTask(stage: .valued, listingReadyAt: nil, factsConfirmed: false, priceOpen: false), .checkFacts)
        XCTAssertEqual(Selling.nextTask(stage: .valued, listingReadyAt: nil, factsConfirmed: false, priceOpen: true), .checkFacts)
        XCTAssertEqual(Selling.nextTask(stage: .priced, listingReadyAt: nil, factsConfirmed: true, priceOpen: true), .setPrice)
        XCTAssertEqual(Selling.nextTask(stage: .priced, listingReadyAt: .now, factsConfirmed: true, priceOpen: true), .setPrice)
        XCTAssertEqual(Selling.nextTask(stage: .valued, listingReadyAt: nil, factsConfirmed: true, priceOpen: false), .handOver)
        XCTAssertEqual(Selling.nextTask(stage: .priced, listingReadyAt: .now, factsConfirmed: true, priceOpen: false), .putOnline)
        XCTAssertEqual(Selling.nextTask(stage: .listed, listingReadyAt: .now, factsConfirmed: true, priceOpen: false), .enterSale)
        XCTAssertEqual(Selling.nextTask(stage: .sold, listingReadyAt: .now, factsConfirmed: true, priceOpen: false), .ship)
        XCTAssertNil(Selling.nextTask(stage: .done, listingReadyAt: .now, factsConfirmed: true, priceOpen: false))
        XCTAssertFalse(StackTask.enterSale.needsYou, "auf einen Käufer warten braucht gerade niemanden")
        for task in StackTask.allCases { XCTAssertFalse(task.title.hasPrefix("stack.task."), "Text fehlt: \(task)") }
    }

    /// Astra 4, E9 und E1: „Bewusst ohne Preis“ hängt nicht in „zu prüfen“, zählt in keiner Summe; nur bestätigte Preise
    /// werden summiert; Preisanzeige aus ist nicht dasselbe wie „ohne Preis“ und löscht nichts.
    func testWithoutPriceIsNotStuckAndOnlyConfirmedPricesAreSummed() throws {
        func ready(_ price: Double, _ origin: PriceOrigin) throws -> ClosetItem {
            let item = ClosetItem(analysis: try demo(), photo: nil, strategy: .fair)
            item.stage = .priced
            item.listingReadyAt = .now
            item.askingPrice = price
            item.priceOrigin = origin.rawValue
            return item
        }
        let own = try ready(30, .own), chosen = try ready(20, .chosen), last = try ready(10, .lastSale)
        let orientation = try ready(45, .orientation), noPrice = try ready(0, .none)
        let all = [own, chosen, last, orientation, noPrice]
        XCTAssertEqual(Selling.confirmedListingSum(all), 60, "own + chosen + lastSale; Orientierung nie, ohne Preis 0")
        XCTAssertEqual(Selling.summary(of: all).openValue, 60)
        XCTAssertEqual(Selling.stackStatus(of: noPrice), .ready, "ohne Preis: nicht in „zu prüfen“")
        XCTAssertFalse(Selling.priceUnconfirmed(noPrice))
        // W-13: ohne Preis übergeben heißt „In Wiederwert fertig, Preis bei der Plattform ergänzen“, nicht „Angaben prüfen“.
        XCTAssertEqual(Selling.nextTask(of: noPrice), .completeAtPlatform)
        XCTAssertNil(Selling.stackPrice(of: noPrice))
        XCTAssertEqual(Selling.stackStatus(of: orientation), .toCheck)
        XCTAssertEqual(Selling.nextTask(of: orientation), .setPrice)
        XCTAssertEqual(Selling.needingYou(all).first?.id, orientation.id, "das erste offene Teil ist das mit offenem Preis")
        XCTAssertEqual(Selling.nextOpen(all, after: orientation)?.id == orientation.id, false)

        // „Ohne Preis übergeben“: die ungeprüfte Orientierung wird verworfen, das Teil ist danach nicht mehr offen.
        Selling.handOverWithoutPrice(orientation)
        XCTAssertEqual(orientation.askingPrice, 0)
        XCTAssertEqual(orientation.priceOrigin, PriceOrigin.none.rawValue)
        XCTAssertEqual(Selling.stackStatus(of: orientation), .ready)
        XCTAssertEqual(Selling.confirmedListingSum(all), 60)
        // Ein selbst gesetzter Preis bleibt dabei stehen.
        Selling.handOverWithoutPrice(own)
        XCTAssertEqual(own.askingPrice, 30)
        XCTAssertEqual(own.priceOrigin, PriceOrigin.own.rawValue)
        // Eine alte Zahl mit Herkunft „ohne Preis“ zählt trotzdem 0.
        noPrice.askingPrice = 25
        XCTAssertNil(Selling.stackPrice(of: noPrice))
        XCTAssertEqual(Selling.confirmedListingSum(all), 60)

        // Preisanzeige aus: kein Preis im Inserat, nichts gelöscht, und ein offener Preis ist dann keine Aufgabe.
        let hidden = try ready(45, .orientation)
        XCTAssertNil(Selling.inseratPrice(of: own, showPrice: false))
        XCTAssertEqual(Selling.inseratPrice(of: own, showPrice: true), 30)
        XCTAssertNil(Selling.inseratPrice(of: hidden, showPrice: true), "Orientierung nie als Preis im Inserat")
        XCTAssertEqual(Selling.stackStatus(of: hidden, showPrice: false), .ready)
        // W-13: Auch dann steht kein Preis im Inserat; die Plattform verlangt ihn, also wird er benannt.
        XCTAssertEqual(Selling.nextTask(of: hidden, showPrice: false), .completeAtPlatform)
        XCTAssertEqual(Selling.stack([hidden], showPrice: false).map(\.status), [.ready])
        XCTAssertEqual(hidden.askingPrice, 45, "Ausblenden löscht keinen Preis")
        XCTAssertEqual(own.askingPrice, 30)
    }
}
