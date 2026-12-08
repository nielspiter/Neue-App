import XCTest
@testable import Wiederwert

/// WW-0140: „Entfernen“ in „Fotos sortieren“ lässt sich zurücknehmen, an dieselbe Stelle.
final class WW0140PhotoStackUndoTests: XCTestCase {
    private func entries(_ count: Int) -> [PhotoStack.Entry] {
        (0..<count).map { PhotoStack.Entry(id: UUID(), photos: [Data([UInt8($0)])], uncertain: false) }
    }

    func testEntfernenUndZuruecklegen() throws {
        let list = entries(3)
        let result = PhotoStack.removingWithUndo(list[1].id, from: list)
        XCTAssertEqual(result.entries.map(\.id), [list[0].id, list[2].id])
        let removed = try XCTUnwrap(result.removed)
        XCTAssertEqual(removed.index, 1)
        XCTAssertEqual(PhotoStack.restoring(removed, into: result.entries).map(\.id), list.map(\.id))
    }

    func testNieDoppeltUndAmEndeWennKuerzer() throws {
        let list = entries(3)
        let removed = try XCTUnwrap(PhotoStack.removingWithUndo(list[2].id, from: list).removed)
        XCTAssertEqual(PhotoStack.restoring(removed, into: list).count, 3)
        let shorter = [list[0]]
        XCTAssertEqual(PhotoStack.restoring(removed, into: shorter).last?.id, list[2].id)
        XCTAssertNil(PhotoStack.removingWithUndo(UUID(), from: list).removed)
    }

    func testOberflaecheBietetRueckgaengig() throws {
        let file = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/PhotoStackSheet.swift")
        let source = try String(contentsOf: file, encoding: .utf8)
        XCTAssertTrue(source.contains("T(\"photoStack.undo\")"))
        XCTAssertFalse(source.contains("change(PhotoStack.removing("), "Entfernen muss über remove(_:) mit Rückgängig laufen")
        for lang in ["de", "en"] {
            let bundle = try XCTUnwrap(Bundle(path: try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"))))
            for key in ["photoStack.removed", "photoStack.undo", "photoStack.restored"] {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: "__fehlt__", table: nil), "__fehlt__", key)
            }
        }
    }
}
