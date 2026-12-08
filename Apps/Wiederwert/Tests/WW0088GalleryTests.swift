import XCTest
@testable import Wiederwert

/// WW-0088: Galerie mit Mehrfachwahl, bis 10 Fotos je Teil. Reine Regeln (ohne Galerie und ohne Uhr).
final class WW0088GalleryTests: XCTestCase {
    private func photos(_ n: Int, start: UInt8 = 1) -> [Data] { (0..<n).map { Data([start + UInt8($0)]) } }

    func testHoechstensZehn() {
        XCTAssertEqual(ItemPhotos.remaining(photos(3)), 7)
        XCTAssertEqual(ItemPhotos.remaining(photos(12)), 0)
        let added = ItemPhotos.adding(photos(9, start: 50), to: photos(4), handover: nil)
        XCTAssertEqual(added.count, 10)
        XCTAssertEqual(added.first, Data([1]), "Hauptfoto bleibt vorn")
    }

    func testAeltereTeileBehaltenUebergabefoto() {
        let added = ItemPhotos.adding(photos(2, start: 50), to: [], handover: Data([9]))
        XCTAssertEqual(added, [Data([9]), Data([50]), Data([51])])
        XCTAssertEqual(ItemPhotos.adding([Data()], to: [], handover: nil), [], "leere Daten zählen nicht")
    }

    func testEntfernenUndHauptfoto() {
        let list = photos(3)
        XCTAssertEqual(ItemPhotos.removing(at: 1, from: list), [Data([1]), Data([3])])
        XCTAssertEqual(ItemPhotos.removing(at: 0, from: [Data([1])]), [Data([1])], "letztes Foto bleibt")
        XCTAssertEqual(ItemPhotos.removing(at: 7, from: list), list)
        XCTAssertEqual(ItemPhotos.toFront(2, in: list), [Data([3]), Data([1]), Data([2])])
        XCTAssertEqual(ItemPhotos.toFront(0, in: list), list)
    }

    func testGespeichertUndFuerDieBoerse() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let item = ClosetItem(analysis: analysis, photo: Data([9]), strategy: .fair)
        item.scanPhotos = ItemPhotos.adding(photos(2, start: 50), to: item.scanPhotos, handover: item.handoverPhoto)
        XCTAssertEqual(item.boersePhotos(), [Data([9]), Data([50]), Data([51])], "Assistent legt alle ab, Hauptfoto zuerst")
    }

    func testTexteZweisprachig() throws {
        for lang in ["de", "en"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"), lang)
            let bundle = try XCTUnwrap(Bundle(path: path), lang)
            for key in ["photos.card.title", "photos.add", "photos.note", "photos.toFront", "photos.remove", "photos.a11y"] {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: "__fehlt__", table: nil), "__fehlt__", "\(key) \(lang)")
            }
        }
    }
}
