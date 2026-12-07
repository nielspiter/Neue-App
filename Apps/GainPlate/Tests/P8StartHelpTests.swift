import XCTest
import PhotoCore
@testable import GainPlate

/// Paket P8 (Nr. 42–46): Grundlagen nach dem Fragebogen, Health-Angebot, Fragebogen-Feinheiten, Vorlagen für die
/// Ernährungsform und die Hilfe mit etwa 30 Artikeln.
final class P8StartHelpTests: XCTestCase {
    // MARK: Hilfsmittel

    private func plan(goal: String = "muscle", weight: String = "70", height: String = "180", ed: String = "no",
                      extra: [String: String] = [:]) -> GainPlan {
        let year = Calendar.current.component(.year, from: .now) - 30
        var values: [String: String] = ["goal": goal, "sex": "male", "birthYear": String(year), "height": height,
                                        "weight": weight, "target": goal == "lose" ? "80" : "78", "edHistory": ed,
                                        "activity": "medium", "trainingDays": "4", "trainingExperience": "some"]
        for (key, value) in extra { values[key] = value }
        return GainPlan.make(from: OnboardingAnswers(values: values))
    }

    private var protectedPlan: GainPlan { plan(ed: "yes") }

    private static func table(_ language: String) -> [String: String] {
        guard let url = Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                        subdirectory: nil, localization: language),
              let dict = NSDictionary(contentsOf: url) as? [String: String] else { return [:] }
        return dict
    }

    // MARK: Nr. 45 Vorlagen

    func testPresetSplitsSumToHundredPercent() {
        XCTAssertEqual(DietPreset.allCases.count, 4)
        for preset in DietPreset.allCases {
            XCTAssertEqual(preset.split.carbs + preset.split.fat, 100, preset.rawValue)
            XCTAssertTrue((0...1).contains(preset.carbShare), preset.rawValue)
            XCTAssertEqual(preset.share(limitedTo: 1), preset.carbShare, accuracy: 0.0001, preset.rawValue)
        }
        XCTAssertEqual(Set(DietPreset.allCases.map(\.carbShare)).count, 4, "Jede Vorlage hat eine eigene Aufteilung")
        // Reihenfolge der Kohlenhydrat-Anteile: Keto < weniger KH < ausgewogen < weniger Fett.
        XCTAssertLessThan(DietPreset.keto.carbShare, DietPreset.lowerCarb.carbShare)
        XCTAssertLessThan(DietPreset.lowerCarb.carbShare, DietPreset.balanced.carbShare)
        XCTAssertLessThan(DietPreset.balanced.carbShare, DietPreset.lowFat.carbShare)
    }

    func testPresetKeepsFatFloorAndIsRecognised() {
        let weight = 80.0
        let kcal = 2000.0
        let protein = 2.2
        let maxShare = ProgramRules.maxCarbShare(kcal: kcal, proteinPerKg: protein, weightKg: weight)
        for preset in DietPreset.allCases {
            let share = preset.share(limitedTo: maxShare)
            XCTAssertLessThanOrEqual(share, maxShare + 0.01, preset.rawValue)
            let macros = ProgramRules.macros(kcal: kcal, proteinPerKg: protein, carbShare: share, weightKg: weight)
            XCTAssertGreaterThanOrEqual(macros.fat, (ProgramRules.minFatPerKg * weight).rounded() - 1, preset.rawValue)
        }
        // Ohne Kappung wird jede Vorlage nach dem Setzen wiedererkannt; eine eigene Aufteilung hat keine Marke.
        for preset in DietPreset.allCases {
            XCTAssertEqual(DietPreset.matching(share: preset.carbShare, maxShare: 1), preset)
        }
        XCTAssertNil(DietPreset.matching(share: 0.47, maxShare: 1))
        XCTAssertTrue(DietPreset.lowFat.isLimited(by: 0.5))
        XCTAssertFalse(DietPreset.keto.isLimited(by: 0.5))
    }

    func testPresetsNeverInProtection() {
        XCTAssertTrue(DietPreset.isOffered(plan: plan()))
        XCTAssertFalse(DietPreset.isOffered(plan: protectedPlan))
        XCTAssertTrue(DietPreset.offered(plan: protectedPlan, currentKg: 70).isEmpty)
    }

    /// Anforderung 3.12.2026: beschreibende Namen, keine Gesundheitsaussagen, beim Abnehmen unter BMI 22 kein Keto.
    func testVeryLowCarbPresetNotOfferedWhenLosingBelowBMI22() {
        XCTAssertTrue(DietPreset.offered(plan: plan(), currentKg: 70).contains(.keto))
        var losing: GainPlan = plan()
        losing.currentPhase = .lose
        // 70 kg bei 180 cm: BMI 21,6.
        XCTAssertFalse(DietPreset.offered(plan: losing, currentKg: 70).contains(.keto))
        // 90 kg bei 180 cm: BMI 27,8; wenn Vorlagen angeboten werden, dann alle vier.
        if DietPreset.isOffered(plan: losing) {
            XCTAssertEqual(DietPreset.offered(plan: losing, currentKg: 90), DietPreset.allCases)
            XCTAssertTrue(DietPreset.offered(plan: losing, currentKg: 70).contains(.lowerCarb))
        }
    }

    func testPresetTextsMakeNoHealthClaims() {
        for language in ["de", "en"] {
            let table = Self.table(language)
            for preset in DietPreset.allCases {
                let text = (table["p8.preset.\(preset.rawValue).d"] ?? "").lowercased()
                XCTAssertFalse(text.isEmpty, preset.rawValue)
                for word in ["arzt", "ärztin", "doctor", "gesund", "health", "krank", "medic", "abnehm", "lose weight"] {
                    XCTAssertFalse(text.contains(word), "\(language) \(preset.rawValue): \(word)")
                }
            }
        }
    }

    // MARK: Nr. 46 Hilfe

    func testHelpHasAboutThirtyArticles() {
        XCTAssertGreaterThanOrEqual(HelpCenter.Article.allCases.count, 30)
        XCTAssertEqual(Set(P8Help.articles).count, P8Help.articles.count)
        for article in P8Help.articles {
            XCTAssertTrue(HelpCenter.Article.allCases.contains(article), article.rawValue)
        }
        // Ein Nutzer zum Aufbauen sieht ohne Abnehmen-Angebot mindestens 28 Artikel, aber keinen zum Abnehmen.
        let visible = HelpCenter.visibleArticles(plan: plan(), loseOffered: false)
        XCTAssertGreaterThanOrEqual(visible.count, 28)
        XCTAssertFalse(visible.contains(.goalLose))
        XCTAssertFalse(visible.contains(.loseSafety))
        XCTAssertTrue(visible.contains(.goalGain))
        XCTAssertTrue(visible.contains(.goalMaintain))
    }

    func testLoseArticlesOnlyWhenOfferedOrLosing() {
        XCTAssertTrue(HelpCenter.visibleArticles(plan: plan(), loseOffered: true).contains(.goalLose))
        let losing = plan(goal: "lose", weight: "90", height: "180")
        XCTAssertTrue(losing.isLosing, "Testplan nimmt ab")
        XCTAssertTrue(HelpCenter.visibleArticles(plan: losing, loseOffered: false).contains(.goalLose))
        XCTAssertTrue(HelpCenter.visibleArticles(plan: losing, loseOffered: false).contains(.loseSafety))
        // Ohne Plan und ohne Angebot nie.
        XCTAssertFalse(HelpCenter.visibleArticles(plan: nil, loseOffered: false).contains(.goalLose))
    }

    func testProtectionHidesNumberAndEatMoreArticles() {
        let visible = HelpCenter.visibleArticles(plan: protectedPlan, loseOffered: true)
        for article in P8Help.hiddenInProtection {
            XCTAssertFalse(visible.contains(article), article.rawValue)
        }
        // Ruhige, allgemeine Artikel bleiben.
        XCTAssertTrue(visible.contains(.protection))
        XCTAssertTrue(visible.contains(.missedDays))
        XCTAssertTrue(visible.contains(.backup))
    }

    func testHelpSearchFindsNewArticlesAndRespectsVisibility() {
        let gain = plan()
        let all = HelpCenter.search("", plan: gain, loseOffered: false)
        XCTAssertEqual(all, HelpCenter.visibleArticles(plan: gain, loseOffered: false))
        for article in [HelpCenter.Article.protein, .weightTrend, .health, .eatingOut] {
            XCTAssertTrue(HelpCenter.search(article.title, plan: gain, loseOffered: false).contains(article), article.rawValue)
        }
        // Ein unsichtbarer Artikel wird auch über die Suche nicht gefunden.
        XCTAssertFalse(HelpCenter.search(HelpCenter.Article.goalLose.title, plan: gain, loseOffered: false).contains(.goalLose))
        XCTAssertFalse(HelpCenter.search(HelpCenter.Article.appetite.title, plan: protectedPlan, loseOffered: false)
            .contains(.appetite))
    }

    func testEveryArticleExistsInGermanAndEnglish() {
        let de = Self.table("de")
        let en = Self.table("en")
        XCTAssertFalse(de.isEmpty)
        XCTAssertFalse(en.isEmpty)
        for article in HelpCenter.Article.allCases {
            // GP-0093: die Artikel der Stufe 2 liegen unter `ns.help3.<id>` (eigener Test in Z2Gp0093HelpArticlesTests).
            let prefix: String = P8Help.articles.contains(article) ? "p8.help." : (Z2Help.articles.contains(article) ? "ns.help3." : "help3.")
            for part in ["title", "body", "where"] {
                let key = "\(prefix)\(article.rawValue).\(part)"
                XCTAssertFalse((de[key] ?? "").isEmpty, "de: \(key)")
                XCTAssertFalse((en[key] ?? "").isEmpty, "en: \(key)")
            }
            XCTAssertFalse(article.title.isEmpty, article.rawValue)
            XCTAssertFalse(article.title.hasPrefix("p8."), article.rawValue)
            XCTAssertFalse(article.body.hasPrefix("p8."), article.rawValue)
            XCTAssertFalse(article.whereToFind.hasPrefix("p8."), article.rawValue)
        }
        // Grundlagen und Health-Angebot ebenfalls in beiden Sprachen.
        var keys: [String] = ["p8.basics.goal.gain", "p8.basics.goal.maintain", "p8.basics.goal.define", "p8.basics.goal.lose",
                              "p8.health.title", "p8.health.body", "p8.health.done", "p8.health.none"]
        for lesson in BasicsLesson.allCases where lesson != .goal {
            keys += ["p8.basics.\(lesson.rawValue).title", "p8.basics.\(lesson.rawValue).body"]
        }
        for key in keys {
            XCTAssertFalse((de[key] ?? "").isEmpty, "de: \(key)")
            XCTAssertFalse((en[key] ?? "").isEmpty, "en: \(key)")
        }
    }

    func testNewTextsMakeNoPromises() {
        let pattern = #"\b(garantiert|heilt|guaranteed|cures?)\b"#
        let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive])
        for language in ["de", "en"] {
            for (key, value) in Self.table(language) where key.hasPrefix("p8.") {
                let range = NSRange(value.startIndex..., in: value)
                XCTAssertEqual(regex?.numberOfMatches(in: value, range: range), 0, "\(language): \(key)")
            }
        }
    }

    // MARK: Nr. 43 Fragebogen

    func testQuestionnaireWithoutNewAnswersKeepsPlan() {
        let base = plan()
        XCTAssertEqual(P8Questionnaire.adjust(base, answers: OnboardingAnswers()), base)
        let strength = OnboardingAnswers(values: ["trainingDays": "4", "trainingType": "strength", "proteinPreference": "standard"])
        XCTAssertEqual(P8Questionnaire.adjust(base, answers: strength), base)
    }

    func testEnduranceMovesFatIntoCarbsAtSameCalories() {
        let base = plan()
        let answers = OnboardingAnswers(values: ["trainingDays": "4", "trainingType": "endurance"])
        let adjusted = P8Questionnaire.adjust(base, answers: answers)
        XCTAssertEqual(adjusted.kcalTarget, base.kcalTarget)
        XCTAssertEqual(adjusted.proteinTarget, base.proteinTarget)
        XCTAssertEqual(adjusted.fatTarget, (base.kcalTarget * 0.25 / 9).rounded())
        XCTAssertLessThan(adjusted.fatTarget, base.fatTarget)
        XCTAssertGreaterThan(adjusted.carbsTarget, base.carbsTarget)
        // Ohne Training zählt die Antwort nicht.
        let none = OnboardingAnswers(values: ["trainingDays": "0", "trainingType": "endurance"])
        XCTAssertEqual(P8Questionnaire.adjust(base, answers: none), base)
    }

    func testProteinPreferenceChangesProteinByPointTwoPerKg() {
        let base = plan()
        let more = P8Questionnaire.adjust(base, answers: OnboardingAnswers(values: ["proteinPreference": "more"]))
        let less = P8Questionnaire.adjust(base, answers: OnboardingAnswers(values: ["proteinPreference": "less"]))
        XCTAssertEqual(more.proteinTarget - base.proteinTarget, 0.2 * 70, accuracy: 1)
        XCTAssertEqual(base.proteinTarget - less.proteinTarget, 0.2 * 70, accuracy: 1)
        for adjusted in [more, less] {
            XCTAssertEqual(adjusted.kcalTarget, base.kcalTarget)
            XCTAssertEqual(adjusted.fatTarget, base.fatTarget)
            let energy = adjusted.proteinTarget * 4 + adjusted.fatTarget * 9 + adjusted.carbsTarget * 4
            XCTAssertEqual(energy, adjusted.kcalTarget, accuracy: 10)
        }
        XCTAssertGreaterThan(less.carbsTarget, more.carbsTarget)
    }

    func testProteinStaysInProgramRange() {
        let experienced = plan(extra: ["trainingExperience": "experienced"])
        let much = P8Questionnaire.adjust(experienced, answers: OnboardingAnswers(values: ["proteinPreference": "more"]))
        let perKg = much.proteinTarget / P8Questionnaire.proteinReferenceKg(much)
        XCTAssertLessThanOrEqual(perKg, ProgramRules.proteinRange.upperBound + 0.01)
        XCTAssertGreaterThanOrEqual(perKg, ProgramRules.proteinRange.lowerBound - 0.01)
    }

    // MARK: Nr. 42, 44 Grundlagen und Health

    func testStartStepsOrder() {
        XCTAssertEqual(P8Start.step(basicsSeen: false, healthAsked: false, healthOffered: true), .basics)
        XCTAssertEqual(P8Start.step(basicsSeen: true, healthAsked: false, healthOffered: true), .health)
        XCTAssertEqual(P8Start.step(basicsSeen: true, healthAsked: false, healthOffered: false), .plan)
        XCTAssertEqual(P8Start.step(basicsSeen: true, healthAsked: true, healthOffered: true), .plan)
        // Bildschirmfotos: wie bisher gleich der Plan, außer eine neue Seite ist verlangt.
        XCTAssertEqual(P8Start.step(basicsSeen: false, healthAsked: false, healthOffered: true, screenshotRun: true), .plan)
        XCTAssertEqual(P8Start.step(basicsSeen: true, healthAsked: true, healthOffered: false, screenshotRun: true,
                                    shot: "lessons"), .basics)
        XCTAssertEqual(P8Start.step(basicsSeen: true, healthAsked: true, healthOffered: false, screenshotRun: true,
                                    shot: "health"), .health)
    }

    func testHealthOfferOnlyWithoutProtectionAndWithoutConnection() {
        XCTAssertTrue(P8Start.offersHealth(plan: plan(), available: true, anyOn: false))
        XCTAssertFalse(P8Start.offersHealth(plan: plan(), available: false, anyOn: false))
        XCTAssertFalse(P8Start.offersHealth(plan: plan(), available: true, anyOn: true))
        XCTAssertFalse(P8Start.offersHealth(plan: protectedPlan, available: true, anyOn: false))
    }

    func testLessonPagesFollowGoalAndProtection() {
        XCTAssertEqual(BasicsLesson.pages(plan: plan()), [.energy, .protein, .trend, .estimate, .goal])
        XCTAssertEqual(BasicsLesson.pages(plan: protectedPlan), [.estimate, .calm])
        XCTAssertEqual(BasicsLesson.goalText(plan: plan()), .gain)
        XCTAssertEqual(BasicsLesson.goalText(plan: plan(goal: "maintain")), .maintain)
        XCTAssertEqual(BasicsLesson.goalText(plan: plan(goal: "lose", weight: "90")), .lose)
        // Zahlen nur mit Quelle.
        XCTAssertNotNil(BasicsLesson.energy.source)
        XCTAssertNotNil(BasicsLesson.protein.source)
        XCTAssertNil(BasicsLesson.calm.source)
    }

    func testStartKeysAreLocalOnly() {
        for key in P8Start.allKeys {
            XCTAssertFalse(BackupSettings.includes(key), key)
        }
    }
}
