import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0038 (D209, Stufe 2 Nr. 15): der Satz über den Plan-Zahlen, je Ziel und im Schutzfall.
final class Z2PlanSentenceTests: XCTestCase {
    private func answers(_ goal: String, ed: String = "no", target: Double? = nil) -> OnboardingAnswers {
        let year = Calendar.current.component(.year, from: .now) - 30
        var values: [String: String] = [
            "goal": goal, "sex": "male", "birthYear": String(year), "height": "180", "weight": "90",
            "activity": "medium", "trainingDays": "4", "edHistory": ed
        ]
        if let target { values["target"] = String(target) }
        return OnboardingAnswers(values: values)
    }

    private func plan(_ goal: String, target: Double? = nil) -> GainPlan {
        if goal == "lose" { return GainPlan.make(from: answers(goal, target: target)) }
        // Wie `NewSurfaceWordingTests`: Aufbauen, Halten und Körperumbau laufen über den neuen Fragebogen.
        var input = answers(goal, target: goal == NewQuestionnaire.buildRaw ? 95 : nil)
        if goal == RecompGoal.raw { input.values["loseHealth"] = LoseHealthCheck.none }
        let normalized: OnboardingAnswers = NewQuestionnaire.planAnswers(input)
        return P8Questionnaire.adjust(GainPlan.make(from: normalized, now: Date(timeIntervalSince1970: 1_800_000_000)), answers: input)
    }

    private func table(_ language: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                subdirectory: nil, localization: language), language)
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
    }

    private func defaults(newSurface: Bool, stage2: Bool?) -> UserDefaults {
        let d = UserDefaults(suiteName: "z2plansentence-" + UUID().uuidString)!
        d.set(newSurface, forKey: NewSurface.defaultsKey)
        if let stage2 { d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey) }
        return d
    }

    // MARK: Satz je Ziel

    func testBuildKey() {
        let p = plan(NewQuestionnaire.buildRaw, target: 95)
        XCTAssertEqual(Z2PlanSentence.kind(plan: p), .build)
        XCTAssertEqual(Z2PlanSentence.key(plan: p), "s2.plan.sentence.build")
    }

    func testHoldKey() {
        let p = plan("maintain")
        XCTAssertEqual(Z2PlanSentence.kind(plan: p), .hold)
        XCTAssertEqual(Z2PlanSentence.key(plan: p), "s2.plan.sentence.hold")
    }

    func testRecompKey() {
        let p = plan(RecompGoal.raw)
        XCTAssertEqual(Z2PlanSentence.kind(plan: p), .recomp)
        XCTAssertEqual(Z2PlanSentence.key(plan: p), "s2.plan.sentence.recomp")
    }

    func testLoseKey() {
        let p = plan("lose", target: 80)
        XCTAssertTrue(p.isLosing)
        XCTAssertEqual(Z2PlanSentence.kind(plan: p), .lose)
        XCTAssertEqual(Z2PlanSentence.key(plan: p), "s2.plan.sentence.lose")
    }

    func testNoPlanNoSentence() {
        XCTAssertNil(Z2PlanSentence.kind(plan: nil))
        XCTAssertNil(Z2PlanSentence.key(plan: nil))
        XCTAssertNil(Z2PlanSentence.text(plan: nil))
    }

    func testTextContainsKcalAndProtein() {
        let p = plan(NewQuestionnaire.buildRaw, target: 95)
        let text = Z2PlanSentence.text(plan: p) ?? ""
        XCTAssertTrue(text.contains(p.kcalTarget.whole), text)
        XCTAssertTrue(text.contains(p.proteinTarget.whole), text)
    }

    // MARK: Schutzfall

    func testProtectionHasNoDirection() throws {
        var p = plan(NewQuestionnaire.buildRaw, target: 95)
        p.edCaution = true
        XCTAssertEqual(Z2PlanSentence.kind(plan: p), .neutral)
        XCTAssertEqual(Z2PlanSentence.key(plan: p), "s2.plan.sentence.neutral")
        var low = plan("maintain")
        low.lowBMI = true
        XCTAssertEqual(Z2PlanSentence.kind(plan: low), .neutral)
        for language in ["de", "en"] {
            let sentence = try XCTUnwrap(try table(language)["s2.plan.sentence.neutral"])
            for word in ["steigt", "sinkt", "zunehm", "abnehm", "Gewicht", "weight", "gain", "lose", "loss", "up", "down"] {
                XCTAssertFalse(sentence.localizedCaseInsensitiveContains(word), "\(language): \(sentence) enthält \(word)")
            }
        }
    }

    func testProtectionOverridesLoseAndRecomp() {
        var p = plan("lose", target: 80)
        p.edCaution = true
        XCTAssertEqual(Z2PlanSentence.kind(plan: p), .neutral)
        var r = plan(RecompGoal.raw)
        r.lowBMI = true
        XCTAssertEqual(Z2PlanSentence.kind(plan: r), .neutral)
    }

    // MARK: Texte

    func testNoPromisedOutcomeInAnySentence() throws {
        for language in ["de", "en"] {
            let t = try table(language)
            for key in Z2PlanSentence.allKeys {
                let s = try XCTUnwrap(t[key])
                for word in ["steigt", "sinkt", "goes up", "goes down"] {
                    XCTAssertFalse(s.localizedCaseInsensitiveContains(word), "\(language) \(key): \(s)")
                }
            }
        }
    }

    func testHoldAndRecompDoNotSayGain() throws {
        for language in ["de", "en"] {
            let t = try table(language)
            for key in ["s2.plan.sentence.hold", "s2.plan.sentence.recomp"] {
                let s = try XCTUnwrap(t[key])
                for word in ["zunehm", "gain"] {
                    XCTAssertFalse(s.localizedCaseInsensitiveContains(word), "\(language) \(key): \(s)")
                }
            }
        }
    }

    func testSentencesHaveBothPlaceholdersAndAtMostOneApprox() throws {
        for language in ["de", "en"] {
            let t = try table(language)
            for key in Z2PlanSentence.allKeys {
                let s = try XCTUnwrap(t[key], "\(language) \(key)")
                XCTAssertTrue(s.contains("%1$@") && s.contains("%2$@"), "\(language) \(key)")
                XCTAssertEqual(NewSurfaceWording.approxCount(s), 0, "\(language) \(key)")
            }
        }
    }

    // MARK: Schalter

    func testShownOnlyWithStage2AndNewSurface() {
        XCTAssertTrue(Z2PlanSentence.isShown(defaults: defaults(newSurface: true, stage2: true)))
        XCTAssertFalse(Z2PlanSentence.isShown(defaults: defaults(newSurface: true, stage2: false)))
        XCTAssertFalse(Z2PlanSentence.isShown(defaults: defaults(newSurface: false, stage2: true)))
    }
}
