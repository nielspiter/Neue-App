import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0245: Mitte öffnet in Stufe 2 die Kamera (Foto = 3 Tipper, gemessen nach GP-0266), die übrigen Wege stehen neben dem Auslöser (Strichcode) und hinter „Mehr“.
final class Z2Gp0245MiddleCameraTests: XCTestCase {
    func testMiddleOpensCameraOnlyInStage2WhenEstimateMayStart() {
        XCTAssertEqual(Z2MiddleCamera.middleAction(stage2: true, start: .allowed), .camera)
        XCTAssertEqual(Z2MiddleCamera.middleAction(stage2: true, start: .premiumNeeded), .sheet)
        XCTAssertEqual(Z2MiddleCamera.middleAction(stage2: true, start: .dailyCapReached), .sheet)
        XCTAssertEqual(Z2MiddleCamera.middleAction(stage2: false, start: .allowed), .sheet)
    }

    func testRowHasThePlusSheetWaysWithoutPhotoInOrder() {
        let all = NewEntryChoice.visible(exerciseOffered: true, weightOffered: true)
        XCTAssertEqual(Z2MiddleCamera.rowChoices(visible: all), [.barcode, .search, .saved])
        XCTAssertFalse(Z2MiddleCamera.rowChoices(visible: all).contains(.photo))
        // Nur, was sichtbar ist (z. B. ohne Gemerkte, falls ein Schutz es ausblendet).
        XCTAssertEqual(Z2MiddleCamera.rowChoices(visible: [.photo, .search]), [.search])
    }

    func testEntriesUseStage2WordingSymbolsAndReportTheChoice() {
        var picked: [NewEntryChoice] = []
        let entries = Z2MiddleCamera.entries(visible: NewEntryChoice.allCases) { picked.append($0) }
        XCTAssertEqual(entries.count, 2)
        XCTAssertEqual(entries.map(\.title), [T("gp375.camera.barcode"), T("s2.np45.choice.saved")])
        XCTAssertEqual(entries.map(\.systemImage), ["barcode.viewfinder", "bookmark"])
        entries.forEach { $0.action() }
        XCTAssertEqual(picked, [.barcode, .saved])
    }

    /// GP-0376: Die Suche steht als eigene Zeile unter dem Auslöser und darum nicht noch einmal hinter „Mehr“.
    func testSearchHasItsOwnLineUnderTheShutter() throws {
        var picked: [NewEntryChoice] = []
        let search = try XCTUnwrap(Z2MiddleCamera.searchEntry(visible: NewEntryChoice.allCases) { picked.append($0) })
        XCTAssertEqual(search.title, T("gp376.camera.search"))
        search.action()
        XCTAssertEqual(picked, [.search])
        XCTAssertNil(Z2MiddleCamera.searchEntry(visible: [.photo, .barcode]) { _ in })
    }

    func testRootViewWiresMiddleAndRow() throws {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let root = try String(contentsOf: app.appendingPathComponent("Sources/Views/RootView.swift"), encoding: .utf8)
        XCTAssertTrue(root.contains("onScan: { middleTapped() }"))
        XCTAssertTrue(root.contains("config.alternateEntries = Z2MiddleCamera.entries(visible: visibleEntryChoices) { choice in"))
        XCTAssertTrue(root.contains("if let choice = cameraRowChoice"))
    }
}
