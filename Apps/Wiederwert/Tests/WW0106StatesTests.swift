import XCTest
@testable import Wiederwert

/// WW-0106: benannte Zustände – Fotos laden/Fehler, „Preise anpassen“ mit Bestätigung und Rückgängig, Assistent ohne
/// Auswertung, gesperrter Hauptknopf. Fester Zeitpunkt, nie `Date()`.
final class WW0106StatesTests: XCTestCase {
    /// 7.12.2026, 12:00 UTC.
    private let now = Date(timeIntervalSince1970: 1_796_644_800)

    private func item(price: Double, stage: SaleStage, origin: PriceOrigin = .own) throws -> ClosetItem {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let item = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        item.askingPrice = price
        item.stage = stage
        item.priceOrigin = origin.rawValue
        return item
    }

    func testFotosFehlerZaehlen() {
        XCTAssertEqual(ItemPhotos.failedCount(requested: 3, loaded: 1), 2)
        XCTAssertEqual(ItemPhotos.failedCount(requested: 2, loaded: 2), 0)
        XCTAssertNil(QuietNotice.photosFailed(0), "alles geladen: kein Hinweis")
        let notice = try? XCTUnwrap(QuietNotice.photosFailed(2))
        XCTAssertEqual(notice?.action, .dismiss)
        XCTAssertTrue(notice?.body.contains("2") ?? false)
    }

    func testPreiseAnpassenBestaetigenUndRueckgaengig() throws {
        let a = try item(price: 30, stage: .priced)
        let b = try item(price: 40, stage: .listed, origin: .chosen)
        let c = try item(price: 50, stage: .priced)
        let all = [a, b, c]
        let selected: Set<UUID> = [a.id, b.id]
        XCTAssertEqual(BulkPrice.pending(in: all, selected: selected, percent: -10, suggestions: [:], useSuggestions: false), 2)
        XCTAssertEqual(BulkPrice.pending(in: all, selected: selected, percent: nil, suggestions: [:], useSuggestions: false), 0,
                       "ohne Änderung nichts zu bestätigen")

        let before = BulkPrice.snapshot(all, selected: selected)
        BulkPrice.apply(to: all, selected: selected, percent: -10, suggestions: [:], useSuggestions: false)
        XCTAssertNotEqual(a.askingPrice, 30)
        XCTAssertEqual(b.origin, .own)
        BulkPrice.undo(before, in: all)
        XCTAssertEqual(a.askingPrice, 30)
        XCTAssertEqual(b.askingPrice, 40)
        XCTAssertEqual(b.origin, .chosen, "Herkunft kommt mit zurück")
        XCTAssertEqual(c.askingPrice, 50, "nicht gewählt: unberührt")
    }

    func testAssistentOhneAuswertung() {
        let notice = QuietNotice.assistantNoFacts(boerse: "Vinted")
        XCTAssertEqual(notice.action, .dismiss)
        XCTAssertTrue(notice.body.contains("Vinted"))
        XCTAssertFalse(notice.actionTitle.isEmpty, "Weg zurück")
    }

    func testHauptknopfGesperrtSiehtAndersAus() {
        let style = SurfaceStyle.current
        let on = SurfacePrimaryButtonStyle.colors(enabled: true, style: style)
        let off = SurfacePrimaryButtonStyle.colors(enabled: false, style: style)
        XCTAssertEqual(on.fill, style.primaryButtonFill)
        XCTAssertNotEqual(off.fill, on.fill)
        XCTAssertEqual(off.text, style.secondaryText)
    }

    func testTexteZweisprachig() throws {
        let keys = ["bulkPrice.confirm", "bulkPrice.confirm.yes", "bulkPrice.undo", "bulkPrice.undone", "photos.loading",
                    "photos.failed.title", "photos.failed.body", "photos.failed.ok", "boerse.assist.noFacts.title",
                    "boerse.assist.noFacts.body", "boerse.assist.noFacts.back"]
        for lang in ["de", "en"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"))
            let bundle = try XCTUnwrap(Bundle(path: path))
            for key in keys {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: "__fehlt__", table: nil), "__fehlt__", "\(key) \(lang)")
            }
        }
    }
}
