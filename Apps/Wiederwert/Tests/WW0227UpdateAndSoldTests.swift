import XCTest
@testable import Wiederwert

/// WW-0227: „Änderung übernehmen“ (Vorschau) kopiert nur und endet mit „Bei <Börse> geändert“, das den neuen Stand merkt.
/// WW-0228: Nach einem Verkauf werden auch Börsen, an die nur übergeben wurde, zum Löschen vorgeschlagen.
final class WW0227UpdateAndSoldTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_796_644_800)

    private func item() throws -> ClosetItem {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        return ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
    }

    func testUebergebeneBoersenZumLoeschen() throws {
        let thing = try item()
        thing.setDraft(BoerseDraft(), on: .vinted, now: now)
        thing.recordHandedOver(.vinted, now: now, values: ["title": "Pullover"])
        XCTAssertEqual(SoldElsewhere.handedOverPlatforms(of: thing).map(\.rawValue), ["vinted"])
        let soldOn = try XCTUnwrap(ListingPlatform.allCases.first { $0.rawValue == "ebay" })
        XCTAssertTrue(SoldElsewhere.prefill(of: thing, soldOn: soldOn, includeHandedOver: true).map(\.rawValue).contains("vinted"))
        XCTAssertFalse(SoldElsewhere.prefill(of: thing, soldOn: soldOn, includeHandedOver: false).map(\.rawValue).contains("vinted"),
                       "ohne neuen Ablauf wie bisher")
        // Verkaufs-Börse im Blatt umgestellt (vorher Vinted, jetzt eBay): Vinted war nur übergeben und muss wieder dazu.
        let vinted = try XCTUnwrap(ListingPlatform(rawValue: "vinted"))
        let switched = SoldElsewhere.switched(online: [], from: vinted, to: soldOn,
                                              listed: SoldElsewhere.listedPlatforms(of: thing) + SoldElsewhere.handedOverPlatforms(of: thing))
        XCTAssertEqual(switched, [vinted], "nur übergebene Börse geht beim Umschalten nicht verloren")
        XCTAssertTrue(AfterEditCard.mustDelete(thing.stand(on: .vinted).kind))
        thing.soldPlatformRaw = soldOn.rawValue  // bei eBay verkauft
        XCTAssertFalse(AfterEditCard.stillOnlineAfterSale(thing, .vinted), "im Verkaufsblatt nicht als online bestätigt")
        thing.onlinePlatformsRaw = SoldElsewhere.toggled(thing.onlinePlatformsRaw, vinted)
        XCTAssertTrue(AfterEditCard.stillOnlineAfterSale(thing, .vinted), "als noch online bestätigt: Bitte zum Löschen")
        XCTAssertTrue(AfterEditCard.stillOnlineAfterSale(thing, .willhaben), "ohne Verkaufs-Plattform: vorsichtige Bitte bleibt")
        thing.recordRemoved(.vinted, now: now)
        XCTAssertEqual(thing.stand(on: .vinted).kind, .removed)
        XCTAssertFalse(AfterEditCard.mustDelete(.removed))
        XCTAssertFalse(AfterEditCard.mustDelete(.sold))
    }

    func testAenderungNurKopierenUndMerken() throws {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        guard let assist = try? String(contentsOf: app.appendingPathComponent("Sources/Views/BoerseAssistantView.swift"), encoding: .utf8)
        else { throw XCTSkip("Quelltext nicht lesbar") }
        XCTAssertTrue(assist.contains("if updateMode { updateButton(steps, next: next, style: style) } else { mainButton(action, style: style) }"))
        XCTAssertTrue(assist.contains("SurfacePrimaryButton(action: { copyNext(copy[next]) })"), "nur kopieren, kein Formular öffnen")
        XCTAssertTrue(assist.contains("SurfacePrimaryButton(action: { recordUpdated() })"))
        XCTAssertTrue(assist.contains("private var progressOwner: String { updateMode ? owner + \"|update\" : owner }"))
        XCTAssertTrue(assist.contains("lastCopied = updateMode ? nil : BoerseProgress.lastCopied(owner: progressOwner, now: .now)"),
                      "beim Ändern kein gemerkter Fortschritt")
        XCTAssertTrue(assist.contains("if boerse.id == .ebay, !updateMode { EbayConnectCard(item: item) }"))
        for key in ["assist.updated", "assist.updated.done", "after.sold.delete", "after.sold.deleted", "after.sold.deleted.done",
                    "assist.removedOnly", "after.sold.deleteMaybe"] {
            XCTAssertNotEqual(T(key), key, key)
        }
    }
}
