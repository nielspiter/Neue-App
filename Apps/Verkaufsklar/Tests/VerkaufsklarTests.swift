import XCTest
import SwiftData
import PhotoCore
@testable import Verkaufsklar

@MainActor
final class VerkaufsklarTests: XCTestCase {
    private lazy var container: ModelContainer = {
        // swiftlint:disable:next force_try
        try! ModelContainer(for: SaleItem.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }()

    private func demo() throws -> ListingAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoListing", withExtension: "json"))
        return try JSONDecoder().decode(ListingAnalysis.self, from: Data(contentsOf: url))
    }

    private func makeItem(_ analysis: ListingAnalysis? = nil) throws -> SaleItem {
        let item = SaleItem(analysis: try analysis ?? demo(), thumbnail: nil, photoCount: 2)
        container.mainContext.insert(item)
        return item
    }

    func testDemoDecodes() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(analysis.listings.count, 3)
        XCTAssertEqual(analysis.photoCheck.clampedScore, 78)
        XCTAssertEqual(analysis.listing(for: "ebay")?.conditionLabel, "Gebraucht")
        XCTAssertFalse(analysis.shipping.isPickupOnly)
    }

    func testDemoTitlesFitPlatformLimits() throws {
        for listing in try demo().listings {
            XCTAssertLessThanOrEqual(listing.title.count, Platforms.titleLimit(listing.marketplace), listing.marketplace)
        }
    }

    func testUnusableWhenNotSellable() throws {
        var analysis = try demo()
        analysis.isSellable = false
        XCTAssertFalse(analysis.isUsable)
        analysis = try demo()
        analysis.listings = []
        XCTAssertFalse(analysis.isUsable)
    }

    func testRecommendedPlatformComesFirst() throws {
        var analysis = try demo()
        XCTAssertEqual(Planner.orderedPlatforms(analysis), ["ebay", "kleinanzeigen", "vinted"])
        analysis.bestMarket = "vinted"
        XCTAssertEqual(Planner.orderedPlatforms(analysis).first, "vinted")
    }

    func testInitialPricesStayInsideEstimate() throws {
        var analysis = try demo()
        XCTAssertEqual(Planner.initialAskingPrice(analysis), 150)
        XCTAssertEqual(Planner.initialMinPrice(analysis), 120)
        analysis.askingPrice = 0
        analysis.minPrice = 999
        XCTAssertEqual(Planner.initialAskingPrice(analysis), analysis.price.listingPrice(for: .fair))
        XCTAssertLessThanOrEqual(Planner.initialMinPrice(analysis), Planner.initialAskingPrice(analysis))
    }

    func testPriceDropOnlyWhenSlow() throws {
        let item = try makeItem()
        item.stage = .listed
        item.posted = ["ebay"]
        item.listedAt = Calendar.current.date(byAdding: .day, value: -2, to: .now)
        XCTAssertNil(Planner.suggestedPriceDrop(item))
        item.listedAt = Calendar.current.date(byAdding: .day, value: -20, to: .now)
        let lower = try XCTUnwrap(Planner.suggestedPriceDrop(item))
        XCTAssertLessThan(lower, item.askingPrice)
        XCTAssertGreaterThanOrEqual(lower, item.minPrice)
        // Nach einer Senkung beginnt die Wartezeit neu.
        item.askingPrice = lower
        item.priceChangedAt = .now
        XCTAssertNil(Planner.suggestedPriceDrop(item))
    }

    func testPostedListKeepsPlatformOrder() throws {
        let item = try makeItem()
        item.posted = ["ebay", "vinted", "ebay", "unknown"]
        XCTAssertEqual(item.posted, ["vinted", "ebay"])
    }

    func testCleanupAfterSale() throws {
        let item = try makeItem()
        item.posted = ["kleinanzeigen", "ebay", "vinted"]
        item.stage = .sold
        item.soldOn = "ebay"
        XCTAssertEqual(item.leftToRemove, ["vinted", "kleinanzeigen"])
        item.removed = ["vinted"]
        let actions = Planner.actions(for: [item])
        XCTAssertEqual(actions.first?.kind, .remove("kleinanzeigen"))
        XCTAssertEqual(actions.last?.kind, .handOver)
    }

    func testActionsForReadyItemSuggestBestPlatform() throws {
        let item = try makeItem()
        XCTAssertEqual(Planner.actions(for: [item]).map(\.kind), [.post("ebay")])
    }

    func testEditedTextWins() throws {
        let item = try makeItem()
        XCTAssertTrue(item.text(for: "vinted").title.hasPrefix("Sony"))
        item.edits = ["vinted": EditedText(title: "Mein Titel", description: "Mein Text")]
        XCTAssertEqual(item.text(for: "vinted").title, "Mein Titel")
        XCTAssertNotEqual(item.text(for: "ebay").title, "Mein Titel")
    }

    func testSummaryCountsStages() throws {
        let ready = try makeItem()
        let sold = try makeItem()
        sold.stage = .done
        sold.soldPrice = 120
        let summary = Planner.summary(of: [ready, sold])
        XCTAssertEqual(summary.ready, 1)
        XCTAssertEqual(summary.sold, 1)
        XCTAssertEqual(summary.earned, 120)
        XCTAssertEqual(summary.openValue, ready.askingPrice)
    }

    func testTemplatesAreFilled() throws {
        let item = try makeItem()
        let text = Planner.fill("[ARTIKEL] für [PREIS], nicht unter [MINDESTPREIS]", item: item)
        XCTAssertFalse(text.contains("["))
        XCTAssertTrue(text.contains(item.title))
        XCTAssertFalse(Planner.fill("[ARTIKEL]", item: nil).contains("["))
    }

    func testGenericItemIsCapitalisedAtSentenceStart() {
        let start = Planner.fill("[ARTIKEL] ist da.", item: nil)
        XCTAssertEqual(start.first.map { String($0) }, start.first.map { String($0).uppercased() })
        let middle = Planner.fill("Ja, [ARTIKEL] ist da.", item: nil)
        XCTAssertEqual(middle, "Ja, " + T("reply.generic.item") + " ist da.")
    }

    func testPaceOrdersPrices() throws {
        let item = try makeItem()
        let analysis = try XCTUnwrap(item.analysis)
        let quick = Planner.askingPrice(analysis, pace: .quick)
        let fair = Planner.askingPrice(analysis, pace: .fair)
        let patient = Planner.askingPrice(analysis, pace: .patient)
        XCTAssertLessThanOrEqual(quick, fair)
        XCTAssertLessThanOrEqual(fair, patient)
        XCTAssertGreaterThanOrEqual(quick, analysis.price.normalized.low - 1)
    }

    func testClipboardTextHasAllParts() {
        let text = Planner.clipboardText(title: "Titel", description: "Text", price: 20, currency: "EUR", platform: "ebay")
        XCTAssertTrue(text.hasPrefix("Titel"))
        XCTAssertTrue(text.contains("Text"))
        XCTAssertTrue(text.contains("20"))
    }
}
