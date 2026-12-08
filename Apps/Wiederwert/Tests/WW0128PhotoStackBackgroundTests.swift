import XCTest
@testable import Wiederwert

/// WW-0128: Warteschlange von „Fotos sortieren“ wird im Hintergrund gespeichert und geladen, entprellt.
final class WW0128PhotoStackBackgroundTests: XCTestCase {
    func testHinUndZurueckImHintergrund() async throws {
        let base = FileManager.default.temporaryDirectory.appendingPathComponent("WW0128-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: base) }
        let list = (0..<40).map { PhotoStack.Entry(id: UUID(), photos: [Data(repeating: UInt8($0), count: 50_000)], uncertain: false) }
        await PhotoStackStore.saveInBackground(list, base: base)
        let loaded = await PhotoStackStore.loadInBackground(base: base)
        XCTAssertEqual(loaded, list)
    }

    func testRootViewOhneHauptfadenSpeichern() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/RootView.swift")
        let text = try String(contentsOf: url, encoding: .utf8)
        XCTAssertFalse(text.contains("PhotoStackStore.save(new)"), "nicht mehr bei jeder Änderung im Hauptfaden")
        XCTAssertFalse(text.contains("photoStack = PhotoStackStore.load()"), "nicht mehr beim Start im Hauptfaden")
        XCTAssertTrue(text.contains("PhotoStackStore.saveInBackground(photoStack)"))
        XCTAssertGreaterThan(PhotoStackStore.saveDelay, 0)
        XCTAssertTrue(text.contains("guard photoStackLoaded, signature != photoStackSaved else { return }"), "nie vor dem Laden speichern (WW-0141: und nicht doppelt)")
    }

    func testKennungOhneFotoinhalt() {
        let a = PhotoStack.Entry(id: UUID(), photos: [Data([1])], uncertain: true)
        var b = a
        b.uncertain = false
        XCTAssertNotEqual(PhotoStackStore.signature([a]), PhotoStackStore.signature([b]), "Prüfstand ändert die Kennung")
        var c = a
        c.photos.append(Data([2]))
        XCTAssertNotEqual(PhotoStackStore.signature([a]), PhotoStackStore.signature([c]), "Fotozahl ändert die Kennung")
    }
}
