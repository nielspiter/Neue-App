import XCTest
@testable import Wiederwert

/// WW-0131: Knopfreihen in selten besuchten Ansichten im Stil der neuen Oberfläche, bei größter Schrift untereinander.
final class WW0131ButtonRowsTests: XCTestCase {
    private func source(_ name: String) throws -> String {
        try String(contentsOf: URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/\(name)"), encoding: .utf8)
    }

    func testKeinSystemStilMehr() throws {
        for name in ["SignatureCard.swift", "AllCheckSheet.swift", "BoerseBoardSheet.swift", "EbayConnectCard.swift"] {
            let text = try source(name)
            XCTAssertFalse(text.contains(".buttonStyle(.borderedProminent)"), name)
            XCTAssertFalse(text.contains(".buttonStyle(.bordered)"), name)
        }
    }

    func testUmbruchBeiGroessterSchrift() throws {
        XCTAssertTrue(try source("SignatureCard.swift").contains("LargeType.buttonRow(dynamicTypeSize)"))
        XCTAssertTrue(try source("AllCheckSheet.swift").contains("LargeType.buttonRow(dynamicTypeSize)"))
        XCTAssertFalse(try source("AllCheckSheet.swift").contains("Color(uiColor: .systemBackground)"), "Leiste im Seitengrund")
    }
}
