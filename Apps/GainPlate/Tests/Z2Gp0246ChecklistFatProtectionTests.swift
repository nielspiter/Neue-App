import XCTest
@testable import GainPlate

/// GP-0246: Prüflisten nach Bewertung 18:15 – Circa-Hinweis auf Foto 3, Fett-Frage und Menge für B1.1, „darf nicht
/// zeigen“ für das Schutzfall-Ergebnis (B1.4). Die Zusagen werden am Beispiel des Fotolaufs (`DemoMeal.json`) geprüft.
final class Z2Gp0246ChecklistFatProtectionTests: XCTestCase {
    private func demoMeal() throws -> MealAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoMeal", withExtension: "json"))
        return try JSONDecoder().decode(MealAnalysis.self, from: Data(contentsOf: url))
    }

    func testDemoMealLeadsToTheFatQuestion() throws {
        XCTAssertEqual(PlateQuestion.pick(for: try demoMeal(), includingSmallPortions: true), .fat)
    }

    func testDemoMealUsesTheLongCircaHint() throws {
        let kcal = try demoMeal().total.kcal
        XCTAssertFalse(ApproxDisplay.isSmallShown(kcal), "Beispiel über 300 kcal → lange Fassung „one.hint“")
        XCTAssertTrue(Z2BelegChecklist.ergebnis.contains("one.hint.ns"))
    }

    func testProtectionResultShowsNoKcal() {
        let state = GateState(protection: true, littleAppetite: false)
        XCTAssertFalse(ProtectionGate.showsNumbers(.photoResult, state))
        XCTAssertEqual(Z2BelegChecklistTeilB.darfNichtZeigen["privat-schutz-foto-ergebnis-s2"], ["one.kcal"])
    }

    func testForbiddenKeysExistAndListsDoNotOverlap() throws {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        for lang in ["de", "en"] {
            let text = try String(contentsOf: app.appendingPathComponent("Resources/\(lang).lproj/Localizable.strings"),
                                  encoding: .utf8)
            for keys in Z2BelegChecklistTeilB.darfNichtZeigen.values {
                for key in keys { XCTAssertTrue(text.contains("\"\(key)\" = "), "\(key) (\(lang))") }
            }
        }
        let must = Set(Z2BelegChecklistTeilB.mussZeigen.keys)
        let mustNot = Set(Z2BelegChecklistTeilB.darfNichtZeigen.keys)
        XCTAssertTrue(must.isDisjoint(with: Z2BelegChecklistTeilB.ohneListe))
        XCTAssertTrue(mustNot.isDisjoint(with: Z2BelegChecklistTeilB.ohneListe))
    }
}
