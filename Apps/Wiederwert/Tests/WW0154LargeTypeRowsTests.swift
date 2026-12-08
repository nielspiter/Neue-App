import XCTest
import SwiftUI
@testable import Wiederwert

/// WW-0154 (Messlatte A19): Bei größter Schrift stehen Feld und Knopf untereinander, Knopf-Texte ohne Zeilengrenze.
final class WW0154LargeTypeRowsTests: XCTestCase {
    private func source(_ name: String) throws -> String {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/" + name)
        return try String(contentsOf: url, encoding: .utf8)
    }

    func testRegel() {
        XCTAssertTrue(LargeType.stacks(.accessibility5, surfaceOn: true))
        XCTAssertFalse(LargeType.stacks(.accessibility5, surfaceOn: false), "alte Oberfläche unverändert")
        XCTAssertFalse(LargeType.stacks(.xxxLarge, surfaceOn: true))
    }

    func testStellenNutzenDenHelfer() throws {
        let rows: [String: Int] = ["StackItemEditCard.swift": 2, "PurchasePriceRow.swift": 1, "StackView.swift": 2,
                                   "ListingCheckCard.swift": 1, "ItemResultView.swift": 2, "OtherViews.swift": 1]
        for (name, count) in rows {
            let text = try source(name)
            XCTAssertGreaterThanOrEqual(text.components(separatedBy: "LargeTypeRow").count - 1, count, name)
        }
        XCTAssertTrue(try source("StackView.swift").contains(".largeTypeLineLimit(3, minimumScale: 0.8)"))
        XCTAssertTrue(try source("ItemResultView.swift").contains(".largeTypeLineLimit(1, minimumScale: 0.7)"))
        XCTAssertTrue(try source("ItemResultView.swift").contains("Label(T(\"result.studio\"), systemImage: \"wand.and.stars\")\n                        .font(theme.font(.footnote))\n                        .largeTypeLineLimit(1)"), "„Freistellen“ läuft nicht hinaus")
        XCTAssertTrue(try source("OtherViews.swift").contains(".accessibilityElement(children: .combine)"))
    }
}
