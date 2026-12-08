import XCTest
@testable import Wiederwert

/// WW-0113: Sammel-Vorschlag „Preise anpassen“ im Stapel. Fester Zeitpunkt, nie `Date()`; Abstände in ganzen Tagen.
final class WW0113BulkSuggestTests: XCTestCase {
    /// 8.12.2026, 12:00 UTC.
    private let now = Date(timeIntervalSince1970: 1_796_731_200)

    private func freshDefaults() -> UserDefaults {
        let name = "WW0113Tests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    func testAbZweiLadenhuetern() {
        XCTAssertFalse(BulkSuggest.shows(staleCount: 1, surfaceOn: true, showPrice: true, dismissedAt: nil, now: now),
                       "einer hat seinen eigenen Hinweis")
        XCTAssertTrue(BulkSuggest.shows(staleCount: 2, surfaceOn: true, showPrice: true, dismissedAt: nil, now: now))
        XCTAssertFalse(BulkSuggest.shows(staleCount: 5, surfaceOn: false, showPrice: true, dismissedAt: nil, now: now), "alte Oberfläche nie")
        XCTAssertFalse(BulkSuggest.shows(staleCount: 5, surfaceOn: true, showPrice: false, dismissedAt: nil, now: now),
                       "Preis-Orientierung aus: kein Preisvorschlag")
    }

    func testNichtJetztVierzehnTage() {
        let defaults = freshDefaults()
        XCTAssertNil(BulkSuggest.dismissedAt(defaults: defaults))
        BulkSuggest.dismiss(now: now, defaults: defaults)
        let at = BulkSuggest.dismissedAt(defaults: defaults)
        XCTAssertEqual(at, now)
        XCTAssertFalse(BulkSuggest.shows(staleCount: 3, surfaceOn: true, showPrice: true, dismissedAt: at,
                                         now: now.addingTimeInterval(13 * 86_400)))
        XCTAssertTrue(BulkSuggest.shows(staleCount: 3, surfaceOn: true, showPrice: true, dismissedAt: at,
                                        now: now.addingTimeInterval(14 * 86_400)))
    }

    func testBlattWaehltDieLadenhueterVor() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let items = (0..<3).map { index -> ClosetItem in
            let item = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
            item.askingPrice = 40
            item.stage = .listed
            item.listedAt = now.addingTimeInterval(-Double(index == 2 ? 3 : 20) * 86_400)
            return item
        }
        let suggestions = BulkPrice.suggestions(items, now: now)
        XCTAssertEqual(Set(suggestions.keys), [items[0].id, items[1].id], "dieselben Teile wie im Vorschlag")
    }

    func testTexteZweisprachig() throws {
        for lang in ["de", "en"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"))
            let bundle = try XCTUnwrap(Bundle(path: path))
            for key in ["bulkSuggest.title", "bulkSuggest.body", "bulkSuggest.open", "bulkSuggest.later"] {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: "__fehlt__", table: nil), "__fehlt__", "\(key) \(lang)")
            }
        }
    }
}
