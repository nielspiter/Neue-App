import XCTest
@testable import Wiederwert

/// WW-0144 (Messlatte A13): Quelle und Stand der Preis-Orientierung sichtbar; geschätzt und belegt getrennt.
final class WW0144PriceSourceTests: XCTestCase {
    /// 8.12.2026, 12:00 UTC.
    private let now = Date(timeIntervalSince1970: 1_796_731_200)
    private let utc = TimeZone(identifier: "UTC")!

    func testNurGeschaetzt() {
        let line = PriceStep.sourceLine(date: now, ownSales: 0, locale: Locale(identifier: "de_DE"), timeZone: utc)
        XCTAssertTrue(line.contains("2026"), line)
        XCTAssertTrue(line.contains("8"), line)
        XCTAssertFalse(line.contains("(0)"), line)
    }

    func testMitEigenenVerkaeufen() {
        let line = PriceStep.sourceLine(date: now, ownSales: 2, locale: Locale(identifier: "de_DE"), timeZone: utc)
        XCTAssertTrue(line.contains("(2)"), line)
    }

    func testTexteUndOberflaeche() throws {
        for lang in ["de", "en"] {
            let bundle = try XCTUnwrap(Bundle(path: try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"))))
            for key in ["price.source.estimate", "price.source.own"] {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: "__fehlt__", table: nil), "__fehlt__", key)
            }
        }
        let de = try XCTUnwrap(Bundle(path: try XCTUnwrap(Bundle.main.path(forResource: "de", ofType: "lproj"))))
        let estimate = de.localizedString(forKey: "price.source.estimate", value: nil, table: nil)
        XCTAssertTrue(estimate.contains("Geschätzt") && estimate.contains("Stand"), "Kennzeichnung „geschätzt“ und Datum")
        let file = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/ItemResultView.swift")
        let source = try String(contentsOf: file, encoding: .utf8)
        XCTAssertTrue(source.contains("PriceStep.sourceLine(date: savedItem?.createdAt ?? openedAt, ownSales: own.count,"))
    }
}
