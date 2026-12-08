import XCTest
import UIKit
@testable import Wiederwert

/// WW-0121: Fotostapel hält nur verkleinerte Fotos; Vorschaubilder ohne Verkleinern im Hauptfaden, Schlüssel ohne Rechnen
/// über das ganze Foto.
final class WW0121PhotoStackMemoryTests: XCTestCase {
    private func bigJPEG(side: CGFloat = 3000, tint: CGFloat = 0.5) -> Data {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: side, height: side * 0.75), format: format).image { context in
            UIColor(red: tint, green: 0.3, blue: 0.6, alpha: 1).setFill()
            context.fill(CGRect(x: 0, y: 0, width: side, height: side))
        }.jpegData(compressionQuality: 0.9)!
    }

    func testOriginalWirdVerkleinert() throws {
        let original = bigJPEG()
        let ready = try XCTUnwrap(PhotoStack.prepared(original))
        let image = try XCTUnwrap(UIImage(data: ready.photo))
        XCTAssertLessThanOrEqual(max(image.size.width, image.size.height) * image.scale, ItemPhotos.longEdge + 1)
        XCTAssertNil(PhotoStack.prepared(Data([1, 2, 3])), "kaputte Datei: übersprungen")
    }

    func testGruppenAusKleinenFotosUndZeiten() throws {
        let photos = [bigJPEG(side: 400, tint: 0.1), bigJPEG(side: 400, tint: 0.1), bigJPEG(side: 400, tint: 0.9)]
        let start = Date(timeIntervalSince1970: 1_796_731_200)
        let dates: [Date?] = [start, start.addingTimeInterval(5), start.addingTimeInterval(600)]
        let groups = PhotoStack.groups(photos: photos, dates: dates)
        XCTAssertEqual(groups.map(\.indices), [[0, 1], [2]], "kurz hintereinander zusammen, großer Abstand neu")
    }

    func testSchluesselBilligUndUnterscheidend() {
        let a = bigJPEG(side: 600, tint: 0.2)
        let b = bigJPEG(side: 600, tint: 0.8)
        XCTAssertNotEqual(ThumbCache.key(a, pixels: 216), ThumbCache.key(b, pixels: 216))
        XCTAssertEqual(ThumbCache.key(a, pixels: 216), ThumbCache.key(a, pixels: 216))
        let big = bigJPEG(side: 4000)
        let start = CFAbsoluteTimeGetCurrent()
        for _ in 0..<1_000 { _ = ThumbCache.key(big, pixels: 216) }
        XCTAssertLessThan(CFAbsoluteTimeGetCurrent() - start, 0.5, "1000 Schlüssel für ein großes Foto bleiben billig")
    }

    func testLadenImHintergrund() async {
        ThumbCache.reset()
        let data = bigJPEG(side: 800)
        XCTAssertNil(ThumbCache.cached(for: data, points: 48), "vor dem Laden nichts im Speicher")
        let image = await ThumbCache.load(for: data, points: 48)
        XCTAssertNotNil(image)
        XCTAssertNotNil(ThumbCache.cached(for: data, points: 48), "danach gemerkt")
    }
}
