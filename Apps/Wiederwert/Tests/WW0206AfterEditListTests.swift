import XCTest
@testable import Wiederwert

/// WW-0206: „Nachher“ – je Börse Stand mit Herkunft, Wissen über den Stand dort und was zu tun ist.
final class WW0206AfterEditListTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_796_644_800)
    private func step(_ field: BoerseField, _ value: String) -> BoerseStep {
        BoerseStep(field: field, value: value, source: .boerseWord, copies: true)
    }

    func testZeilenJeBoerse() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let item = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        let old = [step(.title, "A"), step(.price, "15 €")]
        let new = [step(.title, "A"), step(.price, "12 €")]
        // Kleinanzeigen: übergeben mit Werten, dann online bestätigt; danach Preis geändert.
        item.recordHandedOver(.kleinanzeigen, now: now, values: BoerseChanges.snapshot(old))
        item.recordListed(.kleinanzeigen, listed: true, now: now)
        // willhaben: online aus älterer Zeit, ohne gemerkte Werte.
        item.listedBoersenRaw = BoerseListed.setting(item.listedBoersenRaw, .willhaben, listed: true)
        // Vinted: nur vorbereitet.
        item.setDraft(BoerseDraft(), on: .vinted, now: now)
        // eBay: übergeben mit Werten, unverändert.
        item.recordHandedOver(.ebay, now: now, values: BoerseChanges.snapshot(new))

        let rows = AfterEditList.rows(for: item, boersen: [.kleinanzeigen, .vinted, .ebay]) { _ in new }
        let byID = Dictionary(uniqueKeysWithValues: rows.map { ($0.boerse, $0) })
        XCTAssertEqual(rows.map(\.boerse), [.kleinanzeigen, .vinted, .ebay, .willhaben], "gewählte und schon genutzte")

        let ka = try XCTUnwrap(byID[.kleinanzeigen])
        XCTAssertEqual(ka.standText, T("stand.online.user"))
        XCTAssertEqual(ka.action, .applyChange)
        XCTAssertEqual(ka.fields, [.price])
        XCTAssertEqual(ka.detail, T("after.detail.changed", BoerseAssistant.fieldName(.price)))
        XCTAssertEqual(ka.actionTitle, T("after.action.apply"))

        XCTAssertEqual(byID[.willhaben]?.detail, T("after.detail.unknown"))
        XCTAssertEqual(byID[.willhaben]?.action, .applyChange, "unbekannt: alle Felder anbieten")
        XCTAssertEqual(byID[.willhaben]?.fields, [])

        XCTAssertEqual(byID[.vinted]?.action, .handOver)
        XCTAssertEqual(byID[.vinted]?.standText, T("stand.prepared"))

        XCTAssertEqual(byID[.ebay]?.action, AfterEditRow.Action.none)
        XCTAssertEqual(byID[.ebay]?.detail, T("after.detail.unchanged"))
    }

    func testEbayNurMitVerbindungUndMeldungDerBoerse() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let item = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        EbayPublisher.record(.published(listingID: "1", url: try XCTUnwrap(URL(string: "https://www.ebay.de/itm/1"))), on: item, now: now)
        let steps = [step(.price, "12 €")]
        // Ohne gemerkte Werte: unbekannt → Änderung übernehmen; mit Verbindung über eBay selbst.
        XCTAssertEqual(AfterEditList.rows(for: item, boersen: [.ebay]) { _ in steps }.first?.action, .applyChange)
        XCTAssertEqual(AfterEditList.rows(for: item, boersen: [.ebay], ebayConnected: true) { _ in steps }.first?.action,
                       .updateViaBoerse)
    }
}
