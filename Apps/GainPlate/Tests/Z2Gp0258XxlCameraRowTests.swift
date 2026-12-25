import SwiftUI
import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0258, seit GP-0375 anders gelöst: Die Wege ohne Foto passen in jeder Schriftgröße an die Kamera (Strichcode neben dem
/// Auslöser, die Suche als Zeile darunter, Gemerktes hinter „Mehr“) und stehen weiter im Plus-Blatt.
final class Z2Gp0258XxlCameraRowTests: XCTestCase {
    func testEntriesAreTheSameInEveryTypeSize() throws {
        XCTAssertEqual(Z2MiddleCamera.entries(visible: NewEntryChoice.allCases) { _ in }.count, 2)
        // Rund um den Teller steht nur ein Weg mit Wort im Bild; er gehört zum ersten Eintrag.
        XCTAssertEqual(Z2MiddleCamera.rowChoices(visible: NewEntryChoice.allCases).first, .barcode)
        XCTAssertEqual(Recipe.scanConfig(remainingKcal: 800, remainingProtein: 40).captureStyle, .framed(circle: true))
    }

    func testWaysStayReachableInThePlusSheet() {
        // Dieselben Wege bleiben auch im Plus-Blatt (keine neue Seite, kein neuer Text).
        let all = NewEntryChoice.visible(exerciseOffered: true, weightOffered: true)
        let tiles = Z2PlusSheet.tiles(from: all)
        for choice in Z2MiddleCamera.rowChoices(visible: all) {
            XCTAssertTrue(tiles.contains(choice), "\(choice)")
        }
    }
}
