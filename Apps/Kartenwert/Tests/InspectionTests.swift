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
        XCTAssertEqual(CenteringGuides.text(56), "56:44")
        let guides = ScreenshotSupport.demoGuides
        XCTAssertEqual(guides.horizontal, 56)
        XCTAssertEqual(guides.vertical, 48)
        XCTAssertEqual(guides.worst, 56)
        XCTAssertEqual(CenteringGuides.Side.allCases.map { guides.value($0) }, [56, 44, 48, 52], "Links, rechts, oben, unten")
        XCTAssertEqual(CenteringGuides(left: 0.1, right: 0.1, top: 0.03, bottom: 0.07).worst, 30)
    }

    func testCenteringLimits() {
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

    /// Gezeigt wird zuerst die Ecke mit hellen Punkten; ohne Auffälligkeit oben links.
    func testFirstCornerToLookAt() {
        XCTAssertEqual(CornerPick.first(contrast: [10, 12, 80, 9]), 2)
        XCTAssertEqual(CornerPick.first(contrast: [78, 80, 75, 79]), 0, "Überall gleich hell heißt: Motiv, keine Spur")
        XCTAssertEqual(CornerPick.first(contrast: [5, 6, 30, 4]), 0)
        XCTAssertEqual(CornerPick.first(contrast: []), 0)
        XCTAssertEqual(CornerPick.first([UIImage()]), 0)
    }

    /// Auf eine Stelle gezeigt wird nur, wenn eine Ecke wirklich heraussticht: im Beispiel unten links.
    func testExampleCornerPointsToTheBrightSpot() throws {
        XCTAssertNil(CornerPick.standout(contrast: [5, 6, 30, 4]))
        let finding = try XCTUnwrap(CornerPick.finding(ScreenshotSupport.demoCorners.compactMap { UIImage(data: $0) }))
        XCTAssertEqual(finding.index, 2)
        XCTAssertLessThan(finding.spot.x, 0.3)
        XCTAssertGreaterThan(finding.spot.y, 0.65)
        XCTAssertLessThan(finding.spot.y, 0.85)
    }

    /// Das Foto füllt den Rahmen und liegt an seiner Kartenecke an.
    func testSpotLandsInsideTheFrame() {
        let image = CGSize(width: 200, height: 100), frame = CGSize(width: 100, height: 100)
        XCTAssertEqual(CornerLoupe.place(UnitPoint(x: 0.25, y: 0.5), corner: 2, image: image, frame: frame), CGPoint(x: 50, y: 50))
        XCTAssertEqual(CornerLoupe.place(UnitPoint(x: 0.75, y: 0.5), corner: 1, image: image, frame: frame), CGPoint(x: 50, y: 50))
    }

    /// Groß steht überall die Note; das Verhältnis nur nach eigener Messung.
    func testCenteringShowsNoteAndRatio() {
        XCTAssertEqual(InspectionScores.ratio(.centering, ScreenshotSupport.demoGuides), "56:44")
        XCTAssertNil(InspectionScores.ratio(.centering, nil))
        XCTAssertNil(InspectionScores.ratio(.corners, ScreenshotSupport.demoGuides))
    }

    func testCornersKeepAStripOfTable() {
        let quad = [CGPoint(x: 0, y: 100), CGPoint(x: 100, y: 100), CGPoint(x: 0, y: 0), CGPoint(x: 100, y: 0)]
        let outer = CardCutout.widened(quad)
        XCTAssertEqual(outer[0].x, -4, accuracy: 0.001)
        XCTAssertEqual(outer[0].y, 104, accuracy: 0.001)
        XCTAssertEqual(outer[3].x, 104, accuracy: 0.001)
        XCTAssertTrue(CardCutout.widened([]).isEmpty)
    }

    // MARK: Eigene Bilder statt Balken

    func testPaywallFanUsesOnlyOwnCards() {
        XCTAssertEqual(PieceFan.pictures((0..<5).map { Data(repeating: UInt8($0), count: 1) }).count, 4)
        XCTAssertTrue(PieceFan.pictures([]).isEmpty, "Ohne eigene Karten keine fremden als eigene ausgeben")
        XCTAssertEqual((0..<4).map { PieceFan.angle($0, of: 4) }, [-19.5, -6.5, 6.5, 19.5])
        XCTAssertEqual(PieceFan.angle(0, of: 1), 0)
    }

    func testPictureSizeShowsTheValue() {
        let shares = ValueShares.make(values: [96, 43, 34, 9, 8.8, 7, 4.2, 1], available: 353)
        XCTAssertEqual(shares.lead.map(\.index), [0, 1, 2])
        XCTAssertEqual(shares.rest.map(\.index), [3, 4, 5, 6], "Höchstens sieben Bilder")
        let widths = (shares.lead + shares.rest).map(\.width)
        XCTAssertEqual(widths, widths.sorted(by: >))
        let gaps = ValueShares.leadGap * 2 + ValueShares.groupGap + ValueShares.restGap * 3
        XCTAssertLessThanOrEqual(widths.reduce(0, +) + gaps, 353)
        // Viermal so viel wert: doppelt so breit, also viermal so viel Fläche.
        let pair = ValueShares.make(values: [100, 25], available: 353).lead
        XCTAssertEqual(pair[0].width / pair[1].width, 2, accuracy: 0.02)
        XCTAssertTrue(ValueShares.make(values: [], available: 353).lead.isEmpty)
    }

    func testMostValuableCardSitsInTheMiddle() {
        XCTAssertEqual(Valuation.fromMiddle([1, 2, 3, 4, 5]), [5, 3, 1, 2, 4])
        XCTAssertEqual(Valuation.fromMiddle([1]), [1])
        XCTAssertTrue(Valuation.fromMiddle([Int]()).isEmpty)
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

    /// Die Erklärung der Spanne steht direkt am Preis, nur wo es eine Spanne gibt, und nur einmal auf der Seite.
    func testRangeIsExplainedOnlyWhenShown() throws {
        func basis(_ quote: LiveQuote) -> Valuation.PriceBasis { .market(unit: quote.trend, quote: quote) }
        let ranged = basis(quote(96, low: 91, high: 102)), single = basis(quote(96))
        let note = try XCTUnwrap(PriceBlock.note(ranged, isWorn: false))
        XCTAssertTrue(note.contains(T("price.range.note")) && note.contains(T("price.range.condition")), note)
        let worn = try XCTUnwrap(PriceBlock.note(ranged, isWorn: true))
        XCTAssertTrue(worn.contains(T("price.range.note")) && worn.contains(T("live.caveat.condition")), worn)
        XCTAssertEqual(PriceBlock.note(single, isWorn: false), T("price.market.single"))
        XCTAssertNil(PriceBlock.note(.own(unit: 5, date: .now), isWorn: false), "Zum eigenen Preis keine fremde Erklärung")
        for basis in [ranged, single] {
            XCTAssertTrue(PriceNotes.lines(basis: basis, currency: "EUR", quantity: 1, languageCaveat: nil, alsoMarket: nil, tip: nil).isEmpty)
        }
    }

    /// Auf der Seite nur eine Zeile mit Stand; die Erklärung folgt erst nach Antippen. Sichtbare Spuren stehen immer auf der Seite.
    func testPriceLineStaysShort() {
        var dated = quote(96, low: 91, high: 102)
        dated.asOf = .now
        let line = PriceBlock.summary(dated, isWorn: false)
        XCTAssertTrue(line.contains(T("price.noCondition")) && line.contains(dateText(.now)), line)
        XCTAssertFalse(line.contains(T("price.range.note")), line)
        XCTAssertEqual(PriceBlock.summary(dated, isWorn: true), dated.stamp)
        XCTAssertNotEqual(quote(96).day, dated.day, "Ohne Stand der Quelle steht dort der Tag des Abrufs")
    }

    /// An den Enden der Skala stehen dieselben Zahlen wie in der Spanne.
    func testScaleEndsMatchTheRange() {
        for range in [91.2...102.0, 2.1...2.9, 1_100.0...1_250.0] {
            let ends = rangeEnds(range), text = rangeText(range)
            XCTAssertTrue(text.contains(ends.low) && text.contains(ends.high), "\(text): \(ends)")
            XCTAssertTrue(ends.low.allSatisfy { $0 != "€" } && ends.high.allSatisfy { $0 != "€" })
        }
    }

    /// Der Satz unter der Messung stimmt mit den vier Zahlen überein.
    func testMeasureSaysWhichBorderIsWider() {
        XCTAssertEqual(ScreenshotSupport.demoGuides.widerKeys, ["center.wide.left", "center.wide.bottom"])
        XCTAssertEqual(CenteringGuides.start.widerKeys, ["center.wide.sides", "center.wide.ends"])
        XCTAssertEqual(CenteringGuides(left: 0.03, right: 0.07, top: 0.07, bottom: 0.03).widerKeys, ["center.wide.right", "center.wide.top"])
        for key in ["left", "right", "sides", "top", "bottom", "ends"] { XCTAssertNotEqual(T("center.wide.\(key)"), "center.wide.\(key)") }
    }

    /// Der Messstrich steht dort, wo der Marktpreis in der Spanne liegt, und nie außerhalb der Linie.
    func testMarketPriceSitsInsideTheScale() {
        XCTAssertEqual(PriceScale.share(96, in: 91...102), 5.0 / 11, accuracy: 0.001)
        XCTAssertEqual(PriceScale.share(80, in: 91...102), 0)
        XCTAssertEqual(PriceScale.share(200, in: 91...102), 1)
        XCTAssertEqual(PriceScale.share(5, in: 5...5), 0.5)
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
