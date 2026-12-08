import XCTest
@testable import Wiederwert

/// WW-0158 (Messlatte A18): Die Ausfüll-Liste ist keine Seite im Fragebogen mehr, sondern steht einmal beim ersten
/// Ergebnis; „regelmäßig“ und „Profi“ bekommen sie nicht (sichtbare Wirkung der Antwort).
final class WW0158OnboardingFillListTests: XCTestCase {
    func testKeineInfoSeiteImFragebogen() {
        XCTAssertFalse(AppRecipe.newStartQuestions.map(\.id).contains("fills"))
        XCTAssertFalse(AppRecipe.questions.map(\.id).contains("fills"))
    }

    func testWirkungDerErfahrung() {
        XCTAssertTrue(FillList.showsAtResult(experience: .beginner, alreadyShown: false, surfaceOn: true))
        XCTAssertTrue(FillList.showsAtResult(experience: .sometimes, alreadyShown: false, surfaceOn: true))
        XCTAssertTrue(FillList.showsAtResult(experience: nil, alreadyShown: false, surfaceOn: true))
        XCTAssertFalse(FillList.showsAtResult(experience: .regular, alreadyShown: false, surfaceOn: true))
        XCTAssertFalse(FillList.showsAtResult(experience: .pro, alreadyShown: false, surfaceOn: true))
        XCTAssertFalse(FillList.showsAtResult(experience: .beginner, alreadyShown: true, surfaceOn: true), "nur einmal")
        XCTAssertFalse(FillList.showsAtResult(experience: .beginner, alreadyShown: false, surfaceOn: false), "alte Oberfläche")
    }

    func testKommentarPasstZurRegel() throws {
        let file = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Recipe.swift")
        let source = try String(contentsOf: file, encoding: .utf8)
        XCTAssertFalse(source.contains("höchstens drei Seiten, dann direkt"))
    }
}
