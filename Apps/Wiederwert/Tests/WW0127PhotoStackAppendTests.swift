import XCTest
@testable import Wiederwert

/// WW-0127: Eine neue Galerie-Wahl ersetzt die gespeicherte Liste nie still; Entfernen und Zusammenlegen sichtbar.
final class WW0127PhotoStackAppendTests: XCTestCase {
    private func entry(_ byte: UInt8, uncertain: Bool = false) -> PhotoStack.Entry {
        PhotoStack.Entry(id: UUID(), photos: [Data([byte])], uncertain: uncertain)
    }

    func testNeueFotosKommenHintenDazu() {
        let old = [entry(1), entry(2)]
        let new = [entry(3)]
        XCTAssertEqual(PhotoStack.appended(old, new).map(\.id), old.map(\.id) + new.map(\.id))
        XCTAssertEqual(PhotoStack.appended([], new), new)
    }

    func testOberflaecheErsetztNicht() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/PhotoStackSheet.swift")
        let text = try String(contentsOf: url, encoding: .utf8)
        XCTAssertTrue(text.contains("PhotoStack.appendedLimited(entries, PhotoStack.entries(photos: photos, groups: groups))"), "WW-0139: anhängen bis zur Obergrenze")
        XCTAssertFalse(text.contains("entries = PhotoStack.entries(photos: photos, groups: groups)"), "kein stilles Ersetzen")
        XCTAssertTrue(text.contains("T(\"photoStack.removeShort\")"), "Entfernen sichtbar")
        XCTAssertTrue(text.contains("T(\"photoStack.mergeShort\")"), "Zusammenlegen sichtbar")
    }

    func testTexte() throws {
        for lang in ["de", "en"] {
            let bundle = try XCTUnwrap(Bundle(path: try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"))))
            for key in ["photoStack.mergeShort", "photoStack.removeShort", "photoStack.pickAgain"] {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: "__fehlt__", table: nil), "__fehlt__", key)
            }
        }
    }
}
