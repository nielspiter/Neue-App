import XCTest
@testable import Wiederwert

/// WW-0101: Menü „Mehr“ im Stapel ohne Entschlüsseln je Neuzeichnen. Leistung mit 500 Teilen; keine Uhr beteiligt.
final class WW0101MenuPerformanceTests: XCTestCase {
    func testMenuBedingungOhneAuswertung() {
        XCTAssertFalse(AllCheck.menuShown(itemCount: 1, surfaceOn: true))
        XCTAssertTrue(AllCheck.menuShown(itemCount: 2, surfaceOn: true))
        XCTAssertFalse(AllCheck.menuShown(itemCount: 500, surfaceOn: false), "alte Oberfläche nie")
    }

    func testMenuBedingungSchnellBei500Teilen() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let items = (0..<500).map { _ in ClosetItem(analysis: analysis, photo: nil, strategy: .fair) }
        // 20 Neuzeichnen: die günstige Bedingung ist um Größenordnungen schneller als die volle Prüfung.
        let start = CFAbsoluteTimeGetCurrent()
        for _ in 0..<20 { _ = AllCheck.menuShown(itemCount: items.count, surfaceOn: true) }
        let cheap = CFAbsoluteTimeGetCurrent() - start
        XCTAssertLessThan(cheap, 0.01, "Bedingung darf nichts entschlüsseln")
        XCTAssertEqual(AllCheck.queue(items).count, 500, "volle Prüfung erst beim Öffnen")
    }

    func testLeererZustandText() throws {
        for lang in ["de", "en"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"), lang)
            let bundle = try XCTUnwrap(Bundle(path: path), lang)
            XCTAssertNotEqual(bundle.localizedString(forKey: "allcheck.empty", value: "__fehlt__", table: nil), "__fehlt__", lang)
        }
    }
}
