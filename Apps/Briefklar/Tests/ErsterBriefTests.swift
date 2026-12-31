import SwiftUI
import XCTest
import PhotoCore
@testable import Briefklar

/// Neue Gestaltung: leerer Start und „kein Brief erkannt“.
@MainActor
final class ErsterBriefTests: XCTestCase {
    func testTheShotWithoutALetterIsNotUsable() throws {
        let data = try XCTUnwrap(AppRecipe.noLetter(BriefklarApp.demoData()))
        let analysis = try JSONDecoder().decode(LetterAnalysis.self, from: data)
        XCTAssertFalse(analysis.isUsable)
        XCTAssertTrue(analysis.note.isEmpty)
        XCTAssertNil(AppRecipe.noLetter(nil))
    }

    func testTheShotNeedsItsOwnArgument() throws {
        let name = "ErsterBriefTests"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        defaults.set(true, forKey: "shotNoLetter")
        XCTAssertNil(AppRecipe.demoResult(defaults: defaults), "allein bewirkt es nichts")
        defaults.set(true, forKey: "shotScan")
        let data = try XCTUnwrap(AppRecipe.demoResult(defaults: defaults))
        XCTAssertFalse(try JSONDecoder().decode(LetterAnalysis.self, from: data).isUsable)
    }

    func testTextsExistInEveryLanguage() {
        let keys = ["first.q.what", "first.q.when", "first.q.do", "result.none.yours", "result.none.good"]
        for language in AppLang.options.map(\.id) {
            let bundle = BundleCache.shared.bundle(for: language)
            for key in keys {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: nil, table: nil), key, "\(language) \(key)")
            }
        }
        XCTAssertEqual(FragenBlatt.questions.count, 3)
        XCTAssertEqual(KeinBriefPage.steps.count, 3)
    }

    func testTheCornersStayInsideTheirFrame() {
        let frame = CGRect(x: 0, y: 0, width: 160, height: 230)
        let box = CameraCorners().path(in: frame).boundingRect
        XCTAssertEqual(box.minX, frame.minX, accuracy: 0.01)
        XCTAssertEqual(box.maxX, frame.maxX, accuracy: 0.01)
        XCTAssertEqual(box.minY, frame.minY, accuracy: 0.01)
        XCTAssertEqual(box.maxY, frame.maxY, accuracy: 0.01)
        XCTAssertFalse(CameraCorners().path(in: CGRect(x: 0, y: 0, width: 10, height: 10)).isEmpty)
    }
}
