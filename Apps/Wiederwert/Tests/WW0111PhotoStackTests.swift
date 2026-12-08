import XCTest
import UIKit
@testable import Wiederwert

/// WW-0111: Fotostapel aus der Galerie zu Artikeln sortieren. Reine Regeln; keine Uhr beteiligt.
final class WW0111PhotoStackTests: XCTestCase {
    private func data(_ byte: UInt8) -> Data { Data([byte]) }

    private func entries() -> [PhotoStack.Entry] {
        let photos = (0..<6).map { data(UInt8($0)) }
        let groups = [PhotoGrouping.Group(indices: [0, 1, 2], uncertain: false),
                      PhotoGrouping.Group(indices: [3], uncertain: true),
                      PhotoGrouping.Group(indices: [4, 5, 9], uncertain: false)]
        return PhotoStack.entries(photos: photos, groups: groups)
    }

    func testGruppenWerdenArtikel() {
        let list = entries()
        XCTAssertEqual(list.count, 3)
        XCTAssertEqual(list[0].photos, [data(0), data(1), data(2)])
        XCTAssertTrue(list[1].uncertain)
        XCTAssertEqual(list[2].photos, [data(4), data(5)], "unbekannte Stelle wird übersprungen")
        XCTAssertTrue(PhotoStack.entries(photos: [], groups: [PhotoGrouping.Group(indices: [0], uncertain: false)]).isEmpty)
    }

    func testZusammenlegenUndTrennen() {
        let list = entries()
        let merged = PhotoStack.mergedWithNext(list, at: 0)
        XCTAssertEqual(merged.count, 2)
        XCTAssertEqual(merged[0].photos.count, 4)
        XCTAssertFalse(merged[0].uncertain, "geprüft")
        XCTAssertEqual(PhotoStack.mergedWithNext(list, at: 2), list, "letzter Eintrag: nichts zum Zusammenlegen")

        let split = PhotoStack.splitLast(list, at: 0)
        XCTAssertEqual(split.count, 4)
        XCTAssertEqual(split[0].photos, [data(0), data(1)])
        XCTAssertEqual(split[1].photos, [data(2)])
        XCTAssertEqual(PhotoStack.splitLast(list, at: 1), list, "ein Foto: nichts abzutrennen")
        XCTAssertFalse(PhotoStack.confirmed(list, at: 1)[1].uncertain)
    }

    func testZusammenlegenHaeltDieHoechstzahl() {
        let big = PhotoStack.Entry(id: UUID(), photos: (0..<9).map { data(UInt8($0)) }, uncertain: false)
        let next = PhotoStack.Entry(id: UUID(), photos: (10..<13).map { data(UInt8($0)) }, uncertain: false)
        let merged = PhotoStack.mergedWithNext([big, next], at: 0)
        XCTAssertEqual(merged[0].photos.count, PhotoGrouping.maxPerItem)
        XCTAssertEqual(merged[1].photos.count, 2, "Rest bleibt im folgenden Artikel")
    }

    func testWarteschlangeUndAuswertungsFotos() throws {
        let list = entries()
        XCTAssertEqual(PhotoStack.removing(list[1].id, from: list).map(\.id), [list[0].id, list[2].id])
        XCTAssertEqual(PhotoStack.failedCount(requested: 5, loaded: 3), 2)
        XCTAssertEqual(PhotoStack.failedCount(requested: 2, loaded: 3), 0)

        let jpeg = UIGraphicsImageRenderer(size: CGSize(width: 8, height: 8)).image { context in
            UIColor.gray.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
        }.jpegData(compressionQuality: 0.9)!
        let entry = PhotoStack.Entry(id: UUID(), photos: Array(repeating: jpeg, count: 6), uncertain: false)
        XCTAssertEqual(PhotoStack.scanImages(entry).count, PhotoStack.maxScanPhotos, "der Kern wertet höchstens vier aus")
    }

    func testKeinNeuerNetzweg() throws {
        let views = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources")
        for name in ["PhotoStack.swift", "Views/PhotoStackSheet.swift"] {
            let text = try String(contentsOf: views.appendingPathComponent(name), encoding: .utf8)
            for forbidden in ["URLSession", "URLRequest", ".analyze("] {
                XCTAssertFalse(text.contains(forbidden), "\(name): \(forbidden)")
            }
        }
        let root = try String(contentsOf: views.appendingPathComponent("Views/RootView.swift"), encoding: .utf8)
        XCTAssertTrue(root.contains("presetImages: scanPreset"), "Auswertung über den normalen Ablauf")
        XCTAssertTrue(root.contains("onPhotoStack: NewSurface.isOn"), "nur neue Oberfläche")
    }

    func testTexteZweisprachig() throws {
        let keys = ["photoStack.menu", "photoStack.title", "photoStack.lead", "photoStack.pick", "photoStack.pickAgain",
                    "photoStack.sorting", "photoStack.failed", "photoStack.privacy", "photoStack.found", "photoStack.note",
                    "photoStack.item", "photoStack.check", "photoStack.analyze", "photoStack.merge", "photoStack.split", "photoStack.ok"]
        for lang in ["de", "en"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"))
            let bundle = try XCTUnwrap(Bundle(path: path))
            for key in keys {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: "__fehlt__", table: nil), "__fehlt__", "\(key) \(lang)")
            }
        }
    }
}
