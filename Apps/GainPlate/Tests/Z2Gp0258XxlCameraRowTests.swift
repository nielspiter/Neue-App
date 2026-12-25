import SwiftUI
import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0258: Ab den Bedienungshilfen-Größen keine Reihe unter dem Auslöser; die Wege bleiben im Plus-Blatt.
final class Z2Gp0258XxlCameraRowTests: XCTestCase {
    func testRowOnlyBelowAccessibilitySizes() {
        for size in [DynamicTypeSize.xSmall, .large, .xLarge, .xxLarge, .xxxLarge] {
            XCTAssertTrue(Z2MiddleCamera.showsRow(typeSize: size), "\(size)")
        }
        for size in [DynamicTypeSize.accessibility1, .accessibility3, .accessibility5] {
            XCTAssertFalse(Z2MiddleCamera.showsRow(typeSize: size), "\(size)")
        }
    }

    func testEntriesEmptyAtAccessibilitySizesAndUnchangedOtherwise() {
        let all = NewEntryChoice.allCases
        XCTAssertTrue(Z2MiddleCamera.entries(visible: all, typeSize: .accessibility5) { _ in }.isEmpty)
        XCTAssertEqual(Z2MiddleCamera.entries(visible: all, typeSize: .xxxLarge) { _ in }.count, 3)
        // Standard ohne Angabe: normale Schrift, Reihe wie bisher.
        XCTAssertEqual(Z2MiddleCamera.entries(visible: all) { _ in }.count, 3)
    }

    func testWaysStayReachableInThePlusSheet() {
        // Ohne Reihe bleiben dieselben Wege im Plus-Blatt (keine neue Seite, kein neuer Text).
        let all = NewEntryChoice.visible(exerciseOffered: true, weightOffered: true)
        let tiles = Z2PlusSheet.tiles(from: all)
        for choice in Z2MiddleCamera.rowChoices(visible: all) {
            XCTAssertTrue(tiles.contains(choice), "\(choice)")
        }
    }

    func testRootViewPassesTheTypeSize() throws {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let root = try String(contentsOf: app.appendingPathComponent("Sources/Views/RootView.swift"), encoding: .utf8)
        XCTAssertTrue(root.contains("@Environment(\\.dynamicTypeSize) private var typeSize"))
        XCTAssertTrue(root.contains("Z2MiddleCamera.entries(visible: visibleEntryChoices, typeSize: typeSize)"))
    }
}
