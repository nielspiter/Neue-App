import XCTest
@testable import Wiederwert

/// WW-0117: Fotostapel verliert keinen Artikel bei Fehler oder Abbruch; Warteschlange bleibt nach Beenden erhalten.
final class WW0117PhotoStackQueueTests: XCTestCase {
    private func entries() -> [PhotoStack.Entry] {
        (0..<3).map { PhotoStack.Entry(id: UUID(), photos: [Data([UInt8($0)])], uncertain: $0 == 1) }
    }

    func testNurBrauchbaresErgebnisNimmtDenArtikelHeraus() {
        let list = entries()
        XCTAssertEqual(PhotoStack.afterResult(list, active: list[1].id, usable: false), list, "nicht erkannt: bleibt")
        XCTAssertEqual(PhotoStack.afterResult(list, active: nil, usable: true), list, "ohne laufenden Artikel nichts")
        XCTAssertEqual(PhotoStack.afterResult(list, active: list[1].id, usable: true).map(\.id), [list[0].id, list[2].id])
    }

    func testWarteschlangeUeberlebtNeustart() throws {
        let base = FileManager.default.temporaryDirectory.appendingPathComponent("WW0117-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: base) }
        let list = entries()
        PhotoStackStore.save(list, base: base)
        XCTAssertEqual(PhotoStackStore.load(base: base), list)
        PhotoStackStore.save([], base: base)
        XCTAssertFalse(FileManager.default.fileExists(atPath: PhotoStackStore.url(base: base).path), "leer: Datei weg")
        PhotoStackStore.save(list, base: base)
        PhotoStackStore.clear(base: base)
        XCTAssertEqual(PhotoStackStore.load(base: base), [])
    }

    func testStartNimmtNichtsMehrHeraus() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/RootView.swift")
        let root = try String(contentsOf: url, encoding: .utf8)
        let start = try XCTUnwrap(root.range(of: "PhotoStackSheet(entries: $photoStack"))  // WW-0165: mit `notice:`
        let block = root[start.upperBound...].prefix(900)
        XCTAssertFalse(block.contains("PhotoStack.removing"), "beim Start bleibt der Artikel in der Warteschlange")
        XCTAssertTrue(root.contains("PhotoStack.afterResult(photoStack, active: activePhotoEntry, usable: output.isUsable)"))
        let other = try String(contentsOf: url.deletingLastPathComponent().appendingPathComponent("OtherViews.swift"), encoding: .utf8)
        XCTAssertTrue(other.contains("PhotoStackStore.clearAll()"), "„Alle Daten löschen“ entfernt die Warteschlange (WW-0150: auch die offene)")
    }

    func testTexteZweisprachig() throws {
        for lang in ["de", "en"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"))
            XCTAssertNotEqual(Bundle(path: path)!.localizedString(forKey: "photoStack.remove", value: "__fehlt__", table: nil), "__fehlt__")
        }
    }
}
