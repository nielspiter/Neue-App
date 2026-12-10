import XCTest
@testable import Wiederwert

/// WW-0230–0233 (zweite Ablauf-Prüfung, Bündel D): „für alle Börsen“ auch im Durchlauf, Postleitzahl als feste Angabe,
/// Orientierung auch bei fehlendem Preis, „Nach dem Übergeben“ nur mit Börsen mit Anzeige, Verkauf zurückgenommen.
final class WW0230FlowRoundThreeTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_796_644_800)

    private func item() throws -> ClosetItem {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        return ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
    }

    func testVerkaufZurueckgenommenOeffnetGeloeschteWieder() throws {
        let thing = try item()
        thing.setDraft(BoerseDraft(), on: .vinted, now: now)
        thing.recordHandedOver(.vinted, now: now, values: ["title": "Pullover"])
        let vinted = try XCTUnwrap(ListingPlatform(rawValue: "vinted"))
        thing.removedPlatformsRaw = SoldElsewhere.toggled(thing.removedPlatformsRaw, vinted)
        thing.recordRemoved(.vinted, now: now)
        XCTAssertEqual(thing.stand(on: .vinted).kind, .removed)
        thing.reopenRemovedAfterUnsell(now: now)
        XCTAssertEqual(thing.listing(on: .vinted)?.status, .prepared, "wieder übergeben, nicht mehr „gelöscht“")
        XCTAssertFalse(SoldElsewhere.platforms(thing.removedPlatformsRaw).contains(vinted))
        XCTAssertNotNil(thing.draft(on: .vinted), "Anzeige je Börse bleibt")
        // Ohne Anzeige je Börse (alter Weg) bleibt es, wie es war.
        thing.recordListed(.ebay, listed: true, now: now)
        thing.recordRemoved(.ebay, now: now)
        thing.reopenRemovedAfterUnsell(now: now)
        XCTAssertEqual(thing.listing(on: .ebay)?.status, .removed)
    }

    func testQuelltextUndTexte() throws {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        guard let views = try? String(contentsOf: app.appendingPathComponent("Sources/Views/PreviewFlowViews.swift"), encoding: .utf8),
              let sell = try? String(contentsOf: app.appendingPathComponent("Sources/Views/SellPlanView.swift"), encoding: .utf8)
        else { throw XCTSkip("Quelltext nicht lesbar") }
        XCTAssertTrue(views.contains("if editTargets.count > 1 {"), "„für alle Börsen“ auch im Durchlauf")
        XCTAssertTrue(views.contains("if field == .location, rememberAsDefault, !BoerseSetup.cleanZip(editText).isEmpty {"),
                      "leere Eingabe löscht nie die feste PLZ")
        XCTAssertTrue(views.contains("AfterEditList.rows(for: item, boersen: [], photos: item.photoFingerprint)"),
                      "nur Börsen mit Anzeige")
        // WW-0270: ab Werk liefert `orientationLine(of:recommend: false)` genau `Selling.orientationRangeText(of:)`.
        XCTAssertTrue(views.contains("if field == .price, showPrice, let orientation = PriceRecommendation.orientationLine(of: item, recommend: PriceRecommendation.isOn) {"))
        XCTAssertTrue(sell.contains("if SoldElsewhere.includesHandedOver { item.reopenRemovedAfterUnsell(now: .now) }"))
        XCTAssertNotEqual(T("ads.rememberZip"), "ads.rememberZip")
    }
}
