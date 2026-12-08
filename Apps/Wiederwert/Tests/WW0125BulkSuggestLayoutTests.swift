import XCTest
@testable import Wiederwert

/// WW-0125: Sammel-Vorschlag im Stil der neuen Oberfläche, bei größter Schrift untereinander.
final class WW0125BulkSuggestLayoutTests: XCTestCase {
    func testStilUndUmbruch() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/BulkSuggestCard.swift")
        let text = try String(contentsOf: url, encoding: .utf8)
        XCTAssertTrue(text.contains("LargeType.stacks(dynamicTypeSize)"), "bei größter Schrift untereinander")
        XCTAssertTrue(text.contains("SurfacePrimaryButtonStyle()"), "Hauptknopf der neuen Oberfläche")
        XCTAssertFalse(text.contains(".borderedProminent"), "kein fremder Systemstil")
        XCTAssertTrue(text.contains("TextButton(T(\"bulkSuggest.later\")"))
    }
}
