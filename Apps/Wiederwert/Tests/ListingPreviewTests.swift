import XCTest
import PhotoCore
@testable import Wiederwert

/// Paket WW-0006: Die Vorschau zeigt genau den Inhalt, der geteilt wird.
final class ListingPreviewTests: XCTestCase {
    private func demo() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    private func item() throws -> ClosetItem {
        let item = ClosetItem(analysis: try demo(), photo: Data([1, 2, 3]), strategy: .fair)
        item.askingPrice = 37
        item.priceOrigin = PriceOrigin.own.rawValue
        item.stage = .priced
        return item
    }

    func testPreviewFieldsEqualHandoverPayload() throws {
        let item = try item()
        for platform in ListingPlatform.allCases {
            let payload = try XCTUnwrap(Selling.handoverPayload(for: item, platform: platform, shipping: .unset))
            let preview = ListingPreview(payload: payload, priceText: "37 €")
            XCTAssertEqual(preview.platform, payload.platform)
            XCTAssertEqual(preview.title, payload.title)
            XCTAssertEqual(preview.text, payload.text)
            XCTAssertEqual(preview.photo, payload.photo)
            XCTAssertEqual(preview.gaps, payload.gaps)
            XCTAssertEqual(preview.shareText, payload.shareText)
            XCTAssertTrue(preview.matches(payload))
        }
    }

    func testPreviewFollowsOwnEditsLikeTheShare() throws {
        let item = try item()
        let edits = ["vinted.title": "Mein Titel", "vinted.text": "Mein Text"]
        let payload = try XCTUnwrap(Selling.handoverPayload(for: item, platform: .vinted, edits: edits, editsOwner: item.id, shipping: .unset))
        let preview = ListingPreview(payload: payload)
        XCTAssertEqual(preview.title, "Mein Titel")
        XCTAssertEqual(preview.text, "Mein Text")
    }

    func testPreviewDiffersFromOtherPayload() throws {
        let item = try item()
        let a = try XCTUnwrap(Selling.handoverPayload(for: item, platform: .vinted, shipping: .unset))
        let b = try XCTUnwrap(Selling.handoverPayload(for: item, platform: .vinted, edits: ["vinted.text": "anders"], editsOwner: item.id, shipping: .unset))
        XCTAssertFalse(ListingPreview(payload: a).matches(b))
    }

    func testPreviewOnlyWithSwitchOn() {
        XCTAssertTrue(ListingPreview.opens(surfaceOn: true, hasPayload: true))
        XCTAssertFalse(ListingPreview.opens(surfaceOn: false, hasPayload: true))
        XCTAssertFalse(ListingPreview.opens(surfaceOn: true, hasPayload: false))
    }
}

/// Paket WW-0015: Gebührenhinweis je Plattform, nur aus „Dir bleiben“ (`PriceStep.keepLine`).
final class ListingPreviewFeeTests: XCTestCase {
    func testFeeNoteEqualsKeepLineForEveryPlatform() throws {
        let decision = try XCTUnwrap(PriceStep.ownPrice("30"))
        for selection in [ShippingSelection(), ShippingSelection(size: .medium, included: true)] {
            for platform in ListingPlatform.allCases {
                let keep = try XCTUnwrap(PriceStep.keepLine(decision, platform: platform, selection: selection))
                let note = try XCTUnwrap(ListingPreview.feeNote(decision: decision, platform: platform, selection: selection))
                XCTAssertTrue(note.contains(keep.text), "\(platform): \(note)")
                XCTAssertTrue(note.contains(Marketplaces.feesAsOf), "Stand der Gebühren fehlt")
            }
        }
    }

    func testOpenPriceShowsNeutralSentenceWithoutAmount() throws {
        let orientation = PriceDecision(askingPrice: 30, origin: .orientation)
        for platform in ListingPlatform.allCases {
            for decision in [nil, orientation] {
                let note = try XCTUnwrap(ListingPreview.feeNote(decision: decision, platform: platform, selection: ShippingSelection()))
                XCTAssertEqual(note, T("check.proceeds.afterConfirm"))
                XCTAssertFalse(note.contains("30"))
            }
        }
    }

    func testNoPriceOrHiddenPriceShowsNothing() throws {
        let decision = try XCTUnwrap(PriceStep.ownPrice("30"))
        for platform in ListingPlatform.allCases {
            XCTAssertNil(ListingPreview.feeNote(decision: PriceStep.withoutPrice(), platform: platform, selection: ShippingSelection()))
            XCTAssertNil(ListingPreview.feeNote(decision: decision, platform: platform, selection: ShippingSelection(), showPrice: false))
        }
    }
}
