import XCTest
import SwiftUI
@testable import Wiederwert

/// WW-0055: „Bewegung reduzieren“ auf der neuen Oberfläche.
final class WW0055QuietMotionTests: XCTestCase {
    func testReduceMotionOnNewSurfaceGivesNoAnimation() {
        XCTAssertNil(WWMotion.animation(reduceMotion: true, surfaceOn: true))
        XCTAssertNil(WWMotion.animation(.default, reduceMotion: true, surfaceOn: true))
    }

    func testWithoutReduceMotionAnimationStays() {
        XCTAssertNotNil(WWMotion.animation(reduceMotion: false, surfaceOn: true))
        XCTAssertNotNil(WWMotion.animation(.default, reduceMotion: false, surfaceOn: true))
    }

    func testOldSurfaceIsUnchanged() {
        XCTAssertNotNil(WWMotion.animation(reduceMotion: true, surfaceOn: false))
        XCTAssertNotNil(WWMotion.animation(reduceMotion: false, surfaceOn: false))
    }

    @MainActor
    func testChangeAlwaysRunsBody() {
        var ran = 0
        WWMotion.change(reduceMotion: true, surfaceOn: true) { ran += 1 }
        WWMotion.change(reduceMotion: false, surfaceOn: true) { ran += 1 }
        XCTAssertEqual(ran, 2)
    }

    /// Auf dem neuen Weg gibt es keine eigenen Animationen mehr: alles läuft über `WWMotion`.
    func testNewSurfaceFilesHaveNoOwnAnimations() throws {
        let sources = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views")
        let strict = ["ListingPreviewSheet.swift", "AfterSharePage.swift", "StackFilterBar.swift"]
        let noWith = ["StackView.swift", "SellPlanView.swift", "ItemResultView.swift"]
        for name in strict + noWith {
            let text = try String(contentsOf: sources.appendingPathComponent(name), encoding: .utf8)
            let code = text.components(separatedBy: .newlines).filter { !$0.trimmingCharacters(in: .whitespaces).hasPrefix("//") }
            XCTAssertFalse(code.contains { $0.contains("withAnimation") }, "\(name): withAnimation")
            if strict.contains(name) {
                XCTAssertFalse(code.contains { $0.contains(".animation(") || $0.contains(".transition(") }, "\(name): animation/transition")
            }
        }
    }
}
