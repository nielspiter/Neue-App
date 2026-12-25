import XCTest
import SwiftUI
import UIKit
import SwiftData
import PhotoCore
@testable import Kartenwert

/// Karte unter der Lupe: Zentrierung, Nahansicht, Spanne der Quelle.
@MainActor
final class InspectionTests: XCTestCase {
    private var container: ModelContainer!

    override func setUp() async throws {
        try await super.setUp()
        container = try ModelContainer(for: CollectedCard.self, CollectedCoin.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func stored() throws -> CollectedCard {
        let card = CollectedCard(analysis: try XCTUnwrap(ScreenshotSupport.demoAnalysis), photo: nil)
        container.mainContext.insert(card)
        return card
    }

    private func quote(_ trend: Double, low: Double? = nil, high: Double? = nil) -> LiveQuote {
        LiveQuote(trend: trend, currency: "EUR", source: "Quelle A", fetchedAt: .now, low: low, high: high)
    }

    // MARK: Zentrierung

    func testCenteringRatio() {
        XCTAssertEqual(CenteringGuides.share(1, 1), 50)
        XCTAssertEqual(CenteringGuides.share(6, 4), 60)
        XCTAssertEqual(CenteringGuides.share(0, 0), 50, "Ohne Rand keine Behauptung")
        XCTAssertEqual(CenteringGuides.text(56), "56\u{00A0}:\u{00A0}44")
        let guides = ScreenshotSupport.demoGuides
        XCTAssertEqual(guides.horizontal, 56)
        XCTAssertEqual(guides.vertical, 48)
        XCTAssertEqual(guides.worst, 56)
        XCTAssertEqual(CenteringGuides(left: 0.1, right: 0.1, top: 0.03, bottom: 0.07).worst, 30)
    }

    func testCenteringMarkAndLimits() {
        XCTAssertEqual(CenteringGuides.offset(50), 0)
        XCTAssertEqual(CenteringGuides.offset(95), 1)
        XCTAssertEqual(CenteringGuides.offset(5), -1)
        var guides = CenteringGuides.start
        guides[.left] = -3
        guides[.bottom] = 9
        XCTAssertEqual(guides.left, CenteringGuides.limits.lowerBound)
        XCTAssertEqual(guides.bottom, CenteringGuides.limits.upperBound)
    }

    func testMeasuredCenteringIsStored() throws {
        let card = try stored()
        XCTAssertNil(card.centering)
        card.centering = ScreenshotSupport.demoGuides
        XCTAssertEqual(card.centering?.horizontal, 56)
        card.centering = nil
        XCTAssertNil(card.centeringData)
    }

    func testInspectionPartsMatchTheCondition() throws {
        let condition = try XCTUnwrap(ScreenshotSupport.demoAnalysis).condition
        XCTAssertEqual(InspectionPart.allCases.map(\.rawValue), condition.parts.map(\.key))
        for part in InspectionPart.allCases { XCTAssertNotEqual(part.title, "cond.\(part.rawValue)") }
    }

    // MARK: Nahansicht

    func testEdgeStripsShowAllFourSides() {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let image = UIGraphicsImageRenderer(size: CGSize(width: 630, height: 880), format: format).image { context in
            UIColor.gray.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 630, height: 880))
        }
        let strips = EdgeStrips.strips(image)
        XCTAssertEqual(strips.map(\.id), ["top", "bottom", "left", "right"])
        // Auch die langen Seiten liegen quer.
        for strip in strips { XCTAssertGreaterThan(strip.image.size.width, strip.image.size.height * 5, strip.id) }
        XCTAssertTrue(EdgeStrips.strips(UIImage()).isEmpty)
    }

    func testPaywallShowsOwnCardsOrANamedExample() {
        let own = PaywallCards.pictures((0..<5).map { Data(repeating: UInt8($0), count: 1) })
        XCTAssertEqual(own.images.count, 3)
        XCTAssertFalse(own.isExample)
        let example = PaywallCards.pictures([])
        XCTAssertEqual(example.images.count, 3)
        XCTAssertTrue(example.isExample)
    }

    // MARK: Spanne

    func testRangeOnlyFromTheSource() {
        XCTAssertNil(quote(96).range, "Ein einzelner Wert ist keine Spanne")
        XCTAssertNil(quote(96, low: 96, high: 96).range)
        XCTAssertNil(quote(96, low: 0, high: 102).range)
        XCTAssertEqual(quote(96, low: 91, high: 102).range, 91...102)
    }

    func testRangeTextDoesNotBreak() {
        let text = rangeText(91...102)
        XCTAssertFalse(text.contains(" "), "Nur geschützte Leerzeichen: \(text)")
        XCTAssertTrue(text.contains("91") && text.contains("102"))
        XCTAssertFalse(dateText(.now).contains(" "))
    }

    func testPriceBandPosition() {
        XCTAssertEqual(PriceBand.position(low: 90, high: 110, now: 100), 0.5, accuracy: 0.001)
        XCTAssertEqual(PriceBand.position(low: 90, high: 110, now: 300), 1)
        XCTAssertEqual(PriceBand.position(low: 90, high: 90, now: 90), 0.5)
    }

    func testAveragesOfTheDatabaseGiveTheRange() {
        let json = #"{"variants":{"normal":true,"reverse":true},"pricing":{"cardmarket":{"trend":2.5,"avg1":2.1,"avg7":2.4,"avg30":2.9,"trend-holo":9.9,"avg7-holo":8.0}}}"#
        let data = Data(json.utf8)
        let normal = LivePrices.parseTCGdex(data, finish: .normal)
        XCTAssertEqual(normal?.low, 2.1)
        XCTAssertEqual(normal?.high, 2.9)
        let reverse = LivePrices.parseTCGdex(data, finish: .reverse)
        XCTAssertEqual(reverse?.value, 9.9)
        XCTAssertNil(reverse?.low, "Ein Durchschnitt allein ist keine Spanne")
    }

    func testRangeIsStoredAndLeavesWithThePrice() throws {
        let card = try stored()
        card.apply(quote(96, low: 91, high: 102))
        XCTAssertEqual(card.liveQuote?.range, 91...102)
        card.apply(quote(97))
        XCTAssertNil(card.liveQuote?.range, "Alte Spanne gehört nicht zum neuen Preis")
        card.apply(quote(96, low: 91, high: 102))
        card.choose(CardCandidate(name: card.name, setName: "Anderes Set", number: "1/99", variant: ""))
        XCTAssertEqual(card.marketLow, 0)
        XCTAssertEqual(card.marketHigh, 0)
    }

    // MARK: Texte

    /// Löschen nennt das Stück beim Namen, in jeder Sprache.
    func testDeleteQuestionsNameThePiece() throws {
        for code in AppLang.codes {
            let bundle = try XCTUnwrap(Bundle(path: try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"))))
            for key in ["detail.delete.confirm", "coin.delete.confirm"] {
                XCTAssertTrue(bundle.localizedString(forKey: key, value: nil, table: nil).contains("%@"), "\(code) \(key)")
            }
        }
    }
}
