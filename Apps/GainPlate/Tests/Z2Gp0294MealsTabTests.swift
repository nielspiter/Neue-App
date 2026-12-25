import XCTest
@testable import GainPlate

/// GP-0294 (Soll-Video 9.12.2026, Paket 4): Reiter „Mahlzeiten“ als vierter Reiter (Foto-Knopf in der Mitte) mit eigenem
/// Nutzen: frühere Mahlzeiten suchen und mit einem Tipp wieder eintragen.
final class Z2Gp0294MealsTabTests: XCTestCase {

    private let base = Date(timeIntervalSince1970: 1_765_000_000)

    private func meal(_ name: String, hoursAgo: Double) -> Meal {
        Meal(date: base.addingTimeInterval(-hoursAgo * 3_600), name: name, kcal: 500, protein: 30, origin: .own)
    }

    func testPhotoButtonSitsInTheMiddleWithFourTabs() {
        let tabs = NewSurface.visibleTabs(on: true, mealsTab: true)
        XCTAssertEqual(tabs.count, 4)
        // Der Kern setzt den Knopf nach `tabs.count / 2` Reitern: zwei links, zwei rechts.
        XCTAssertEqual(Array(tabs.prefix(tabs.count / 2)), ["today", "meals"])
        XCTAssertEqual(Array(tabs.suffix(from: tabs.count / 2)), ["progress", "profile"])
    }

    func testRecentIsNewestFirstAndEachDishOnce() {
        let meals = [meal("Haferbrei", hoursAgo: 30), meal("Nudeln", hoursAgo: 5), meal("haferbrei ", hoursAgo: 2),
                     meal("", hoursAgo: 1)]
        let recent = Z2MealsTab.recent(meals)
        XCTAssertEqual(recent.map(\.name), ["haferbrei ", "Nudeln"], "jüngster Eintrag zählt, ohne Namen nicht")
        XCTAssertEqual(Z2MealsTab.count(of: "Haferbrei", in: meals), 2)
    }

    func testSearchIgnoresCaseAndAccents() {
        let meals = [meal("Crème brûlée", hoursAgo: 3), meal("Nudeln", hoursAgo: 4)]
        XCTAssertEqual(Z2MealsTab.recent(meals, query: "creme").map(\.name), ["Crème brûlée"])
        XCTAssertEqual(Z2MealsTab.recent(meals, query: "  ").count, 2)
        XCTAssertTrue(Z2MealsTab.recent(meals, query: "pizza").isEmpty)
    }

    func testRecentIsLimited() {
        let meals = (0..<50).map { meal("Gericht \($0)", hoursAgo: Double($0)) }
        XCTAssertEqual(Z2MealsTab.recent(meals).count, Z2MealsTab.recentLimit)
    }

    func testTextsExist() {
        for key in ["gp294.tab", "gp294.add", "gp294.search", "gp294.saved", "gp294.recent", "gp294.logAgain",
                    "gp294.logged", "gp294.empty", "gp294.noMatch"] {
            XCTAssertNotEqual(T(key), key, key)
        }
    }
}
