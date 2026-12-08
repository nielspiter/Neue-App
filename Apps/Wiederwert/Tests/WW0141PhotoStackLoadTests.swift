import XCTest
@testable import Wiederwert

/// WW-0141: Laden am Start verliert nichts; beim Verlassen wird sofort gesichert.
final class WW0141PhotoStackLoadTests: XCTestCase {
    private func entries(_ count: Int) -> [PhotoStack.Entry] {
        (0..<count).map { PhotoStack.Entry(id: UUID(), photos: [Data([UInt8($0)])], uncertain: false) }
    }

    func testZusammenfuehren() {
        let stored = entries(2), early = entries(1)
        XCTAssertEqual(PhotoStack.mergedAfterLoad(stored: stored, current: early).map(\.id), (stored + early).map(\.id))
        XCTAssertEqual(PhotoStack.mergedAfterLoad(stored: stored, current: stored + early).map(\.id), (stored + early).map(\.id))
        XCTAssertEqual(PhotoStack.mergedAfterLoad(stored: [], current: early).map(\.id), early.map(\.id))
        // WW-0156: nichts still verwerfen; weitere Auswahl sperrt dann `isFull`.
        XCTAssertEqual(PhotoStack.mergedAfterLoad(stored: entries(PhotoStack.maxEntries), current: early).count, PhotoStack.maxEntries + 1)
    }

    func testRundgangSpeicher() throws {
        let base = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: base) }
        let list = entries(3)
        PhotoStackStore.save(list, base: base)
        XCTAssertEqual(PhotoStackStore.load(base: base).map(\.id), list.map(\.id))
    }

    func testStartUndHintergrund() throws {
        let file = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/RootView.swift")
        let source = try String(contentsOf: file, encoding: .utf8)
        XCTAssertTrue(source.contains("PhotoStack.mergedAfterLoad(stored: loaded, current: photoStack)"))
        XCTAssertFalse(source.contains("if photoStack.isEmpty { photoStack = loaded }"))
        XCTAssertTrue(source.contains("phase == .background, photoStackLoaded"))
        // Nach dem Laden wird dieselbe Liste nicht gleich wieder geschrieben.
        XCTAssertTrue(source.contains("photoStackSaved = PhotoStackStore.signature(loaded)"))
        XCTAssertTrue(source.contains("guard photoStackLoaded, signature != photoStackSaved"))
    }
}
