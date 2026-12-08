import XCTest
@testable import Wiederwert

/// WW-0150: Fotos sortieren: Fotogrenze, volle Liste, richtige Ansage, Löschen leert auch die offene Liste,
/// ältere Schreibaufträge überschreiben keine neueren.
final class WW0150PhotoStackFixesTests: XCTestCase {
    private func entries(_ count: Int, photos: Int = 1) -> [PhotoStack.Entry] {
        (0..<count).map { index in
            PhotoStack.Entry(id: UUID(), photos: (0..<photos).map { Data([UInt8(index % 255), UInt8($0)]) }, uncertain: false)
        }
    }

    func testFotogrenze() {
        let result = PhotoStack.appendedLimited(entries(10, photos: 10), entries(5, photos: 10))
        XCTAssertEqual(PhotoStack.photoCount(result.entries), PhotoStack.maxTotalPhotos)
        XCTAssertEqual(result.entries.count, 12)
        XCTAssertEqual(result.dropped, 3)
        XCTAssertTrue(PhotoStack.isFull(result.entries))
        XCTAssertFalse(PhotoStack.isFull(entries(3)))
        XCTAssertTrue(PhotoStack.isFull(entries(PhotoStack.maxEntries)))
    }

    func testAbtrennenHaeltArtikelgrenze() {
        var list = entries(PhotoStack.maxEntries)
        list[0].photos.append(Data([9]))
        XCTAssertEqual(PhotoStack.splitLast(list, at: 0), list)
    }

    func testAnsageNenntUebernommeneUndFehlende() {
        let text = PhotoStack.announcement(added: 2, failed: 0, dropped: 8)
        XCTAssertTrue(text.hasPrefix(PhotoStack.summary(found: 2, failed: 0)), text)
        XCTAssertTrue(text.contains(T("photoStack.full", 8)), text)
        XCTAssertEqual(PhotoStack.announcement(added: 3, failed: 0, dropped: 0), PhotoStack.summary(found: 3, failed: 0))
    }

    func testAeltererAuftragSchreibtNichtUeberNeueren() throws {
        let base = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: base) }
        let old = PhotoStackStore.ticket()
        let new = PhotoStackStore.ticket()
        let b = entries(2)
        XCTAssertTrue(PhotoStackStore.save(b, ticket: new, base: base))
        XCTAssertFalse(PhotoStackStore.save(entries(5), ticket: old, base: base))
        XCTAssertEqual(PhotoStackStore.load(base: base).map(\.id), b.map(\.id))
    }

    func testTexte() {
        XCTAssertNotEqual(T("photoStack.fullNow", 40, 120), "photoStack.fullNow")
        XCTAssertFalse(T("photoStack.full", 3).contains("noch einmal"), "rät nicht, dieselben Fotos erneut zu wählen")
    }

    func testOberflaeche() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let sheet = try String(contentsOf: root.appendingPathComponent("Sources/Views/PhotoStackSheet.swift"), encoding: .utf8)
        XCTAssertTrue(sheet.contains(".disabled(sorting || PhotoStack.isFull(entries))"))
        let rootView = try String(contentsOf: root.appendingPathComponent("Sources/Views/RootView.swift"), encoding: .utf8)
        XCTAssertTrue(rootView.contains("PhotoStackStore.clearedNotification"))
        XCTAssertTrue(rootView.contains("beginBackgroundTask"))
    }
}
