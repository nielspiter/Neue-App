import PhotoCore
import SwiftUI
import UIKit
import XCTest
@testable import Wortlaut

/// Neue Gestaltung: Mikrofon gesperrt und Aufnahme ohne Spracherkennung.
@MainActor
final class BlockedPagesTests: XCTestCase {
    private var savedLanguage: String?

    override func setUp() async throws { savedLanguage = UserDefaults.standard.string(forKey: AppLanguageChoice.storageKey) }
    override func tearDown() async throws { UserDefaults.standard.set(savedLanguage, forKey: AppLanguageChoice.storageKey) }

    /// Die Schritte nennen die Knöpfe genau so, wie sie in der App heißen.
    func testStepsNameTheRealButtons() {
        for code in AppLanguageChoice.codes {
            UserDefaults.standard.set(code, forKey: AppLanguageChoice.storageKey)
            let steps = RecordView.audioOnlySteps
            XCTAssertEqual(steps.count, 3, code)
            XCTAssertEqual(StepLine.parts(steps[0]).filter { $0.isBold }.map { $0.text }, [T("rec.stop")], code)
            XCTAssertTrue(StepLine.parts(steps[1]).allSatisfy { !$0.isBold }, "Nur Text, kein Weg hinaus: \(code)")
            XCTAssertEqual(StepLine.parts(steps[2]).filter { $0.isBold }.map { $0.text }, [T("transcript.redo")], code)
            let back = T("mic.step.back", T("tab.record"))
            XCTAssertEqual(StepLine.parts(back).filter { $0.isBold }.map { $0.text }, [T("tab.record")], code)
            XCTAssertFalse(StepLine.plain(back).contains("*") || back.contains("%"), code)
        }
    }

    func testTheThreadRunsFromTheFirstToTheLastNumber() {
        let first = ThreadStep<EmptyView>.line(number: 1, count: 3, height: 80, center: 15)
        let middle = ThreadStep<EmptyView>.line(number: 2, count: 3, height: 80, center: 15)
        let last = ThreadStep<EmptyView>.line(number: 3, count: 3, height: 50, center: 15)
        XCTAssertEqual(first.top, 15); XCTAssertEqual(first.bottom, 80)
        XCTAssertEqual(middle.top, 0); XCTAssertEqual(middle.bottom, 80)
        XCTAssertEqual(last.top, 0); XCTAssertEqual(last.bottom, 15)
    }

    func testBarsStayInsideTheTrack() {
        XCTAssertEqual(LevelTrack.barHeight(0, height: 84), 4, "Stille ist als Punkt zu sehen")
        XCTAssertEqual(LevelTrack.barHeight(0.5, height: 84), 42, accuracy: 0.01)
        XCTAssertEqual(LevelTrack.barHeight(3, height: 84), 84)
    }

    func testTheAppSignIsThere() {
        XCTAssertNotNil(UIImage(named: "AppZeichen"))
    }
}
