import XCTest
@testable import GainPlate

/// GP-0185 (GainPlate · Masterplan, Antwort auf F1): Gesundheitswert je Mahlzeit samt Hilfe-Artikel ausgebaut
/// (Masterplan E10: keine Noten fürs Essen).
final class Z2Gp0185NoMealScoreTests: XCTestCase {
    func testNoHelpArticleAndNoTexts() throws {
        XCTAssertNil(HelpCenter.Article(rawValue: "mealScore"))
        for lang in ["de", "en"] {
            let bundle = Bundle(for: PlanStore.self)
            let path = try XCTUnwrap(bundle.path(forResource: lang, ofType: "lproj"))
            let table = try XCTUnwrap(Bundle(path: path))
            for key in ["z2.mealscore.title", "z2.mealscore.value", "ns.help3.mealScore.title"] {
                XCTAssertEqual(table.localizedString(forKey: key, value: "__fehlt__", table: nil), "__fehlt__", "\(key) \(lang)")
            }
        }
    }
}
