import XCTest
import UIKit
@testable import Wiederwert

/// WW-0108: Vorschaubilder im Stapel einmal verkleinern und merken. Leistung mit 500 Teilen; keine Uhr beteiligt.
final class WW0108ThumbCacheTests: XCTestCase {
    override func setUp() {
        super.setUp()
        ThumbCache.reset()
    }

    /// Kleines, je Index verschiedenes JPEG.
    private func photo(_ index: Int, side: CGFloat = 16) -> Data {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let image = UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format).image { context in
            UIColor(red: CGFloat(index % 256) / 255, green: CGFloat((index / 256) % 256) / 255, blue: 0.5, alpha: 1).setFill()
            context.fill(CGRect(x: 0, y: 0, width: side, height: side))
            UIColor.white.setFill()
            context.fill(CGRect(x: 0, y: 0, width: CGFloat(index % 16) + 1, height: 1))
        }
        return image.jpegData(compressionQuality: 0.9)!
    }

    func testEinmalVerkleinertDannGemerkt() {
        let data = photo(1, side: 400)
        let first = ThumbCache.image(for: data, points: 72)
        XCTAssertNotNil(first)
        XCTAssertLessThanOrEqual(max(first!.size.width, first!.size.height) * first!.scale, ThumbCache.pixels(for: 72))
        for _ in 0..<20 { _ = ThumbCache.image(for: data, points: 72) }
        XCTAssertEqual(ThumbCache.decodes, 1, "Neuzeichnen entschlüsselt nicht neu")
        _ = ThumbCache.image(for: data, points: 44)
        XCTAssertEqual(ThumbCache.decodes, 2, "andere Größe: eigenes Bild")
    }

    func testGeaendertesFotoBekommtNeuesBild() {
        XCTAssertNotEqual(ThumbCache.key(photo(1), pixels: 216), ThumbCache.key(photo(2), pixels: 216))
        XCTAssertEqual(ThumbCache.key(photo(3), pixels: 216), ThumbCache.key(photo(3), pixels: 216))
    }

    func testFuenfhundertTeileZehnmalGezeichnet() {
        let photos = (0..<500).map { photo($0) }
        for _ in 0..<10 {
            for data in photos { _ = ThumbCache.image(for: data, points: 72) }
        }
        XCTAssertLessThanOrEqual(ThumbCache.decodes, 500, "jedes Foto höchstens einmal verkleinert")
    }

    func testKaputteDatenOhneAbsturz() {
        XCTAssertNil(ThumbCache.image(for: Data([1, 2, 3]), points: 72))
    }

    func testNurNeueOberflaeche() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/SellPlanView.swift")
        let text = try String(contentsOf: url, encoding: .utf8)
        XCTAssertTrue(text.contains("ThumbCache.cached(for: data, points: size) ?? loaded"), "WW-0121: nur nachsehen, Verkleinern im Hintergrund")
    }
}
