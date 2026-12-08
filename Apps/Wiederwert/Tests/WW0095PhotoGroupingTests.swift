import XCTest
import UIKit
import ImageIO
@testable import Wiederwert

/// WW-0095: Fotostapel zu Artikeln sortieren. Reine Regel mit festen Zeitpunkten (nie `Date()`) und vorgegebenen
/// Abständen statt echter Bildmerkmale; dazu ein Lesetest der Aufnahmezeit.
final class WW0095PhotoGroupingTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_796_644_800)

    private func at(_ seconds: TimeInterval) -> Date { start.addingTimeInterval(seconds) }

    func testZeitTrenntArtikel() {
        // Pullover: 0, 8, 15 s; Jacke: 200, 210 s; Tasche: 600 s. Ohne Bildmerkmale.
        let dates = [at(0), at(8), at(15), at(200), at(210), at(600)]
        let groups = PhotoGrouping.groups(count: 6, dates: dates) { _, _ in nil }
        XCTAssertEqual(groups.map(\.indices), [[0, 1, 2], [3, 4], [5]])
        XCTAssertFalse(groups.contains { $0.uncertain })
    }

    func testAehnlichkeitEntscheidetBeiMittleremAbstand() {
        // 40 s Abstand: unklar nach Zeit; Merkmale: 0–1 ähnlich (0,3), 1–2 verschieden (1,2).
        let dates = [at(0), at(40), at(80)]
        let table: [[Float]] = [[0, 0.3, 1.2], [0.3, 0, 1.2], [1.2, 1.2, 0]]
        let groups = PhotoGrouping.groups(count: 3, dates: dates) { table[$0][$1] }
        XCTAssertEqual(groups.map(\.indices), [[0, 1], [2]])
        XCTAssertFalse(groups.contains { $0.uncertain })
    }

    func testKnappeEntscheidungIstUnsicher() {
        let dates = [at(0), at(40)]
        let groups = PhotoGrouping.groups(count: 2, dates: dates) { _, _ in PhotoGrouping.similar + 0.02 }
        XCTAssertEqual(groups.count, 2)
        XCTAssertTrue(groups[1].uncertain)
    }

    func testEtikettKurzDanachBleibtBeimTeilAberUnsicher() {
        // Etikett-Nahaufnahme 5 s nach dem Teil sieht ganz anders aus: gehört dazu, wird aber zum Prüfen markiert.
        let groups = PhotoGrouping.groups(count: 2, dates: [at(0), at(5)]) { _, _ in 1.4 }
        XCTAssertEqual(groups.map(\.indices), [[0, 1]])
        XCTAssertTrue(groups[0].uncertain)
    }

    func testOhneZeitNachReihenfolgeUndMerkmalen() {
        let table: [[Float]] = [[0, 0.2, 0.9], [0.2, 0, 0.9], [0.9, 0.9, 0]]
        let groups = PhotoGrouping.groups(count: 3, dates: [nil, nil, nil]) { table[$0][$1] }
        XCTAssertEqual(groups.map(\.indices), [[0, 1], [2]])
        let blind = PhotoGrouping.groups(count: 2, dates: [nil, nil]) { _, _ in nil }
        XCTAssertEqual(blind.map(\.indices), [[0], [1]])
        XCTAssertTrue(blind[1].uncertain, "weder Zeit noch Merkmale: eigener Artikel, unsicher")
    }

    func testSortiertNachZeitUndHoechstensZehnJeArtikel() {
        let shuffled = PhotoGrouping.groups(count: 3, dates: [at(10), at(0), at(5)]) { _, _ in nil }
        XCTAssertEqual(shuffled.map(\.indices), [[1, 2, 0]])
        let many = PhotoGrouping.groups(count: 12, dates: (0..<12).map { at(Double($0)) }) { _, _ in 0.1 }
        XCTAssertEqual(many.map(\.indices.count), [10, 2])
        XCTAssertEqual(PhotoGrouping.groups(count: 0, dates: []) { _, _ in nil }, [])
    }

    func testAufnahmezeitAusExif() throws {
        let image = UIGraphicsImageRenderer(size: CGSize(width: 8, height: 8)).image { _ in }
        let jpeg = try XCTUnwrap(image.jpegData(compressionQuality: 0.8))
        XCTAssertNil(PhotoGrouping.captureDate(of: jpeg), "ohne EXIF keine Zeit")
        let source = try XCTUnwrap(CGImageSourceCreateWithData(jpeg as CFData, nil))
        let out = NSMutableData()
        let dest = try XCTUnwrap(CGImageDestinationCreateWithData(out, "public.jpeg" as CFString, 1, nil))
        let props: [CFString: Any] = [kCGImagePropertyExifDictionary: [kCGImagePropertyExifDateTimeOriginal: "2026:12:07 12:00:05"]]
        CGImageDestinationAddImageFromSource(dest, source, 0, props as CFDictionary)
        XCTAssertTrue(CGImageDestinationFinalize(dest))
        XCTAssertEqual(PhotoGrouping.captureDate(of: out as Data), at(5))
    }
}
