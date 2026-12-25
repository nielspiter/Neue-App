import XCTest
@testable import PhotoCore

/// Mehrere Wege ohne Foto in der Kamera (GainPlate G-23): additiv, Standard leer, bisheriger Einzel-Weg unverändert.
final class AlternateEntriesTests: XCTestCase {
    func testDefaultIsEmptyAndSingleEntryUnchanged() {
        let config = ScanFlowConfig(title: "t", tips: [], analyzingSteps: [])
        XCTAssertTrue(config.alternateEntries.isEmpty)
        XCTAssertNil(config.alternateEntry)
        let single = AlternateEntry(title: "Anders eintragen") {}
        XCTAssertNil(single.systemImage)
        XCTAssertEqual(ScanFlowConfig(title: "t", tips: [], analyzingSteps: [], alternateEntry: single).alternateEntry?.title, "Anders eintragen")
    }

    func testEntriesKeepOrderTitleSymbolAndAction() {
        var tapped: [String] = []
        let entries = [
            AlternateEntry(title: "Strichcode", systemImage: "barcode.viewfinder") { tapped.append("code") },
            AlternateEntry(title: "Suchen", systemImage: "magnifyingglass") { tapped.append("search") },
            AlternateEntry(title: "Gemerkte", systemImage: nil) { tapped.append("saved") },
        ]
        let config = ScanFlowConfig(title: "t", tips: [], analyzingSteps: [], alternateEntries: entries)
        XCTAssertEqual(config.alternateEntries.map(\.title), ["Strichcode", "Suchen", "Gemerkte"])
        XCTAssertEqual(config.alternateEntries.map(\.systemImage), ["barcode.viewfinder", "magnifyingglass", nil])
        config.alternateEntries.forEach { $0.action() }
        XCTAssertEqual(tapped, ["code", "search", "saved"])
    }

    func testBothKindsCanBeSetTogether() {
        let config = ScanFlowConfig(
            title: "t", tips: [], analyzingSteps: [],
            alternateEntry: AlternateEntry(title: "Von Hand") {},
            alternateEntries: [AlternateEntry(title: "Suchen", systemImage: "magnifyingglass") {}]
        )
        XCTAssertEqual(config.alternateEntry?.title, "Von Hand")
        XCTAssertEqual(config.alternateEntries.count, 1)
    }
}
