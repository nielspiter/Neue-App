import XCTest
@testable import Wiederwert

/// WW-0124: Fotos sortieren – unsichere Gruppen sichtbar prüfbar, Ergebnis angesagt.
final class WW0124PhotoStackCheckTests: XCTestCase {
    func testErgebnisSatz() {
        XCTAssertTrue(PhotoStack.summary(found: 3, failed: 0).contains("3"))
        let both = PhotoStack.summary(found: 3, failed: 2)
        XCTAssertTrue(both.contains("3") && both.contains("2"), both)
        XCTAssertNotEqual(PhotoStack.summary(found: 3, failed: 0), both)
    }

    func testSichtbareKnoepfe() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/PhotoStackSheet.swift")
        let text = try String(contentsOf: url, encoding: .utf8)
        let check = try XCTUnwrap(text.range(of: "WW-0124/0127: Prüfen, Zusammenlegen und Entfernen sichtbar"))
        let block = text[check.upperBound...].prefix(800)
        XCTAssertTrue(block.contains("photoStack.ok") && block.contains("photoStack.split"))
        XCTAssertTrue(text.contains("Announce.say(PhotoStack.announcement(added: added, failed: failed, dropped: result.dropped))"), "WW-0150: Ansage mit übernommener Zahl")
    }

    func testTexteZweisprachig() throws {
        for lang in ["de", "en"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"))
            for key in ["photoStack.summary", "photoStack.summary.failed"] {
                XCTAssertNotEqual(Bundle(path: path)!.localizedString(forKey: key, value: "__fehlt__", table: nil), "__fehlt__", key)
            }
        }
    }
}
