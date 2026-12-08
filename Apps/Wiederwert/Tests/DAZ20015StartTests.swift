import XCTest
import PhotoCore
@testable import Wiederwert

/// DA-Z2-0015: Erfahrung, Geld-Ziel und Ausfüll-Liste im Fragebogen der neuen Oberfläche.
final class DAZ20015StartTests: XCTestCase {
    private func defaults() -> UserDefaults {
        let name = "DAZ20015-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: name)!
        d.removePersistentDomain(forName: name)
        return d
    }

    func testExperienceReadsOnlyKnownAnswers() {
        XCTAssertNil(SellerExperience.from(OnboardingAnswers()))
        XCTAssertEqual(SellerExperience.from(OnboardingAnswers(values: ["experience": "pro"])), .pro)
        XCTAssertNil(SellerExperience.from(OnboardingAnswers(values: ["experience": "gender"])))
        XCTAssertEqual(SellerExperience.allCases.count, 4)
    }

    func testMonthGoalSetsExistingSavingsGoal() {
        let d = defaults()
        MonthGoal.apply(OnboardingAnswers(values: ["monthgoal": "250"]), defaults: d)
        XCTAssertEqual(d.double(forKey: Achievements.goalKey), 250)
    }

    func testNoGoalKeepsSavingsGoal() {
        let d = defaults()
        d.set(150.0, forKey: Achievements.goalKey)
        for value in ["none", "77", "abc"] {
            MonthGoal.apply(OnboardingAnswers(values: ["monthgoal": value]), defaults: d)
        }
        MonthGoal.apply(OnboardingAnswers(), defaults: d)
        XCTAssertEqual(d.double(forKey: Achievements.goalKey), 150)
        XCTAssertNil(MonthGoal.amount(OnboardingAnswers(values: ["monthgoal": "none"])))
    }

    func testFillListMatchesBelegregel() {
        let sources = Dictionary(uniqueKeysWithValues: FillList.entries.map { ($0.key, $0.source) })
        XCTAssertEqual(sources["title"], .photo)
        XCTAssertEqual(sources["description"], .photo)
        for key in ["brand", "size", "condition"] { XCTAssertEqual(sources[key], .confirm, key) }
        XCTAssertEqual(FillList.bullets.count, FillList.entries.count + 1)
        XCTAssertTrue(FillList.bullets.contains(T("q.fills.line", T("q.fills.brand.row"), T("q.fills.confirm"))))
    }

    func testTextsExistAndPromiseNothing() {
        let keys = ["q.exp.title", "q.exp.sub", "q.exp.beginner", "q.exp.sometimes", "q.exp.regular", "q.exp.pro",
                    "q.month.title", "q.month.sub", "q.month.none", "q.fills.title", "q.fills.photo", "q.fills.confirm", "q.fills.note"]
        for key in keys {
            let text = T(key).lowercased()
            XCTAssertNotEqual(T(key), key, "Text fehlt: \(key)")
            for word in ["garant", "guarantee", "verdien", "!"] { XCTAssertFalse(text.contains(word), "\(key): \(word)") }
        }
        XCTAssertTrue(T("q.month.amount", 50).contains("50"))
    }

    func testNoGenderQuestion() {
        let ids = (AppRecipe.questions + AppRecipe.newStartQuestions).map(\.id)
        XCTAssertFalse(ids.contains { $0.lowercased().contains("gender") || $0.lowercased().contains("sex") })
    }

    /// Schalter aus (Tests laufen so): Fragebogen wie bisher, keine neuen Seiten.
    func testSwitchOffKeepsOldQuestions() throws {
        try XCTSkipIf(NewSurface.isOn, "Schalter an")
        XCTAssertEqual(AppRecipe.questions.map(\.id), ["welcome", "markets", "goal"])
        XCTAssertTrue(AppRecipe.newStartQuestions.isEmpty)
    }

    /// Neue Seiten stehen vor der letzten Frage, die ohne Knopf weiterführt.
    func testNewPagesComeBeforeLastQuestion() {
        let ids = AppRecipe.questions.map(\.id)
        XCTAssertEqual(ids.last, "goal")
        if NewSurface.isOn {
            XCTAssertEqual(ids, ["welcome", "markets", "experience", "monthgoal", "goal"], "WW-0158: Ausfüll-Liste beim ersten Ergebnis")
        }
    }
}
