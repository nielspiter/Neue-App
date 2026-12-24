import XCTest
import SwiftData
import PhotoCore
@testable import Fundwert

final class FurnitureTests: XCTestCase {
    private func demo() throws -> FurnitureAppraisal {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoPiece", withExtension: "json"))
        return try JSONDecoder().decode(FurnitureAppraisal.self, from: Data(contentsOf: url))
    }

    func testDemoDecodes() throws {
        let a = try demo()
        XCTAssertTrue(a.isUsable)
        XCTAssertEqual(a.channels.count, 4)
        XCTAssertEqual(a.attribution, "in_the_style_of")
        XCTAssertFalse(a.value.dealerAsking.isZero)
    }

    func testDemoHasWoodWithCertainty() throws {
        let wood = try XCTUnwrap(try demo().wood)
        XCTAssertFalse(wood.name.isEmpty)
        XCTAssertEqual(wood.confidence, "medium")
        XCTAssertFalse(wood.reason.isEmpty)
    }

    func testBackupContainsPieces() throws {
        let container = try ModelContainer(for: Find.self, Piece.self, Heir.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        let piece = Piece(analysis: try demo(), photo: Data([1, 2, 3]), photoCount: 2)
        context.insert(piece)
        piece.width = 160
        piece.ownNote = "Vom Opa"
        let file = try Backup.decode(Backup.encode([], pieces: [piece]))
        XCTAssertEqual(file.pieces?.count, 1)
        XCTAssertEqual(file.pieces?.first?.width, 160)
        XCTAssertEqual(file.pieces?.first?.ownNote, "Vom Opa")
        XCTAssertEqual(file.pieces?.first?.id, piece.id)
    }

    func testUnusableWhenNoFurnitureOrBadPhoto() throws {
        var a = try demo()
        a.photoQuality = "unusable"
        XCTAssertFalse(a.isUsable)
        a = try demo()
        a.isFurniture = false
        XCTAssertFalse(a.isUsable)
    }

    /// Demo: Auffrischen kostet selbst gemacht 20 bis 45, bringt 400 statt 260: Empfehlung Auffrischen.
    func testRefreshRecommendedForDemo() throws {
        let a = try demo()
        let refresh = RestoreMath.outcome(a, plan: .refresh, diy: true, skill: .basic)
        XCTAssertEqual(refresh.costLow, 20)
        XCTAssertEqual(refresh.costHigh, 45)
        XCTAssertEqual(RestoreMath.recommendation(a, diy: true, skill: .basic), .refresh)
    }

    /// Schwere Arbeiten zählen ohne Erfahrung immer mit Werkstatt-Preis.
    func testHardTaskUsesWorkshopForAverageSkill() throws {
        let a = try demo()
        let hard = try XCTUnwrap(a.work.first { $0.skill == "hard" })
        XCTAssertEqual(RestoreMath.cost(of: hard, diy: true, skill: .basic).low, hard.proCostLow)
        XCTAssertEqual(RestoreMath.cost(of: hard, diy: true, skill: .experienced).low, hard.diyCostLow)
    }

    /// Wenn Arbeit mehr kostet als sie bringt, heißt die Empfehlung "so lassen".
    func testExpensiveWorkIsNotRecommended() throws {
        var a = try demo()
        a.work = a.work.map { var t = $0; t.proCostLow = 900; t.proCostHigh = 1200; return t }
        XCTAssertEqual(RestoreMath.recommendation(a, diy: false, skill: .noTools), .asIs)
    }

    /// Bei wertvoller Originaloberfläche nie "Herrichten" empfehlen.
    func testOriginalFinishBlocksRestore() throws {
        var a = try demo()
        a.keepOriginalFinish = true
        a.work = a.work.map { var t = $0; t.level = "restore"; return t }
        a.value.restored = PriceEstimate(low: 900, typical: 1200, high: 1500, currency: "EUR")
        XCTAssertNotEqual(RestoreMath.recommendation(a, diy: true, skill: .experienced), .restore)
    }

    func testOwnCostOverridesEstimate() throws {
        let a = try demo()
        let o = RestoreMath.outcome(a, plan: .restore, diy: false, skill: .noTools, ownCost: 300)
        XCTAssertEqual(o.costLow, 300)
        XCTAssertEqual(o.costHigh, 300)
    }

    /// Aus einem einzigen Foto wird nie "sicher".
    func testSinglePhotoCapsCertainty() {
        XCTAssertEqual(FurnitureCertainty.level("high", photoCount: 1), "medium")
        XCTAssertEqual(FurnitureCertainty.level("high", photoCount: 3), "high")
        XCTAssertEqual(FurnitureCertainty.level("quatsch", photoCount: 3), "low")
    }

    func testConditionChangeRescalesValueNow() throws {
        let a = try demo()
        let better = ConditionAdjust.apply(a, ownGrade: "good")
        XCTAssertEqual(better.value.asIs.typical, 260 / 0.8, accuracy: 0.01)
        XCTAssertEqual(better.value.refreshed, a.value.refreshed)
        XCTAssertEqual(ConditionAdjust.apply(a, ownGrade: "").value, a.value)
    }

    /// Designername erscheint in der Anzeige nur mit Beleg oder als eigene Angabe.
    func testMakerOnlyWithProof() throws {
        var a = try demo()
        a.piece.designer = "Berühmter Name"
        XCTAssertEqual(Selling.makerForListing(a, ownMaker: ""), "")
        a.attribution = "original"
        a.attributionConfidence = "high"
        XCTAssertEqual(Selling.makerForListing(a, ownMaker: ""), "Berühmter Name")
        XCTAssertEqual(Selling.makerForListing(a, ownMaker: "Eigener"), "Eigener")
    }

    func testListingContainsMeasurementsAndPrivateSale() throws {
        let a = try demo()
        let text = Selling.listingText(a, measurements: Measurements(width: 160, height: 78, depth: 45), ownMaker: "", ownNote: "")
        XCTAssertTrue(text.contains("160"))
        XCTAssertTrue(text.contains(T("mw.listing.private")))
        XCTAssertTrue(text.contains(T("mw.listing.transport.pickup_only")))
    }

    func testBestChannelFirstAndAuctionFee() throws {
        let a = try demo()
        XCTAssertEqual(Selling.orderedChannels(a).first?.channel, "kleinanzeigen")
        XCTAssertEqual(SaleChannel.find("auction")?.payout(100) ?? 0, 75, accuracy: 0.001)
        XCTAssertNotNil(SaleChannel.find("ebay")?.searchURL(for: "Teak Sideboard"))
    }

    func testAppraiserAdvisedForHighValue() throws {
        var a = try demo()
        XCTAssertFalse(Selling.needsAppraiser(a))
        a.value.restored = PriceEstimate(low: 800, typical: 1100, high: 1400, currency: "EUR")
        XCTAssertTrue(Selling.needsAppraiser(a))
    }

    func testRoundedCosts() {
        XCTAssertEqual(RestoreMath.rounded(23), 25)
        XCTAssertEqual(RestoreMath.rounded(224), 220)
        XCTAssertEqual(RestoreMath.rounded(1234), 1250)
    }
}
