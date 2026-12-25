import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0156 (D308): Gesundheitswert je Mahlzeit (DA-Z2-0016) in den Sammeltests: Schutzfall wie D300 (`Z2Gp0147…`),
/// Vorlesetexte wie D302 (`Z2Gp0149…`), dazu der Hilfe-Artikel „Wie entsteht der Gesundheitswert?“.
/// Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)` (D237); jeder Test stellt zuerst fest, dass die Einstellungen Stufe 2 ergeben.
final class Z2Gp0156MealScoreCollectionTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func defaults(stage2: Bool = true, newSurface: Bool = true) -> UserDefaults {
        let d = UserDefaults(suiteName: "z2gp0156-" + UUID().uuidString)!
        d.set(newSurface, forKey: NewSurface.defaultsKey)
        d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    private func plan(ed: Bool = false, lowBMI: Bool = false) -> GainPlan {
        let calendar = Calendar(identifier: .gregorian)
        let year = calendar.component(.year, from: now) - 30
        let input = OnboardingAnswers(values: [
            "goal": NewQuestionnaire.buildRaw, "sex": "male", "birthYear": String(year), "height": "180", "weight": "70",
            "activity": "medium", "trainingDays": "4", "edHistory": "no", "target": "75"
        ])
        var p = P8Questionnaire.adjust(GainPlan.make(from: NewQuestionnaire.planAnswers(input), now: now), answers: input)
        p.edCaution = ed
        p.lowBMI = lowBMI
        return p
    }

    private var protectedPlans: [(name: String, plan: GainPlan)] {
        [("ed", plan(ed: true)), ("lowBMI", plan(lowBMI: true)), ("both", plan(ed: true, lowBMI: true))]
    }

    private func text(_ key: String, _ lang: String) throws -> String {
        let bundle = Bundle(for: PlanStore.self)
        let path = try XCTUnwrap(bundle.path(forResource: lang, ofType: "lproj"), lang)
        let table = try XCTUnwrap(Bundle(path: path), lang)
        let value = table.localizedString(forKey: key, value: "__fehlt__", table: nil)
        XCTAssertNotEqual(value, "__fehlt__", "\(key) fehlt in \(lang)")
        return value
    }

    func testSetupReallyIsStage2AndProtected() {
        XCTAssertTrue(SurfaceStyle.isStage2(defaults: defaults()))
        XCTAssertFalse(SurfaceStyle.isStage2(defaults: defaults(stage2: false)))
        for (name, p) in protectedPlans { XCTAssertTrue(Protection(plan: p).isActive, name) }
        XCTAssertFalse(Protection(plan: plan()).isActive)
    }

    // MARK: Schutzfall (D300)

    func testNoScoreInAnyProtectedState() {
        let d = defaults()
        for output in [GatedOutput.photoResult, .entryValues] {
            for state in GateState.allCombinations where state.protection {
                XCTAssertFalse(Z2MealScore.isAvailable(output, gate: state, defaults: d), "\(output) \(state.refreshKey)")
            }
            for (name, p) in protectedPlans {
                let gate = GateState.current(plan: p, defaults: d, now: now)
                XCTAssertTrue(gate.protection, name)
                XCTAssertFalse(Z2MealScore.isAvailable(output, gate: gate, defaults: d), "\(output) \(name)")
            }
            // Gegenprobe ohne Schutz und mit Zahlen, damit der Test nicht leer bestanden wird.
            XCTAssertTrue(Z2MealScore.isAvailable(output, gate: GateState.current(plan: plan(), defaults: d, now: now), defaults: d))
        }
    }

    func testNoScoreInFewNumbersView() {
        let d = defaults()
        d.set(true, forKey: ProtectionDefaults.fewNumbersKey)
        let gate = GateState.current(plan: plan(), defaults: d, now: now)
        XCTAssertTrue(gate.numberFree)
        XCTAssertFalse(Z2MealScore.isAvailable(.entryValues, gate: gate, defaults: d))
        XCTAssertFalse(Z2Help.isVisible(.mealScore, plan: plan(), defaults: d))
    }

    // MARK: Hilfe-Artikel

    func testHelpArticleOnlyWhereTheScoreExists() {
        XCTAssertTrue(Z2Help.articles.contains(.mealScore))
        XCTAssertTrue(Z2Help.isVisible(.mealScore, plan: plan(), defaults: defaults()))
        XCTAssertFalse(Z2Help.isVisible(.mealScore, plan: plan(), defaults: defaults(stage2: false)), "Stufe 1")
        XCTAssertFalse(Z2Help.isVisible(.mealScore, plan: plan(), defaults: defaults(newSurface: false)), "alte Oberfläche")
        for (name, p) in protectedPlans {
            XCTAssertFalse(Z2Help.isVisible(.mealScore, plan: p, defaults: defaults()), name)
        }
        XCTAssertNotEqual(Z2Help.symbol(.mealScore), "questionmark.circle")
    }

    func testHelpArticleIsShortAndHonestInBothLanguages() throws {
        for lang in ["de", "en"] {
            for part in ["title", "body", "where"] {
                XCTAssertFalse(try text(Z2Help.key(.mealScore, part), lang).isEmpty, "\(lang) \(part)")
            }
            let body = try text(Z2Help.key(.mealScore, "body"), lang)
            XCTAssertLessThanOrEqual(Z2CoverageHelpLengthTests.sentenceCount(body), 4, lang)
            // Die Zahlen stimmen mit der Regel überein.
            XCTAssertTrue(body.contains("\(Z2MealScore.lowest)") && body.contains("\(Z2MealScore.highest)"), lang)
            XCTAssertTrue(body.contains("\(Z2MealScore.start)"), lang)
            let lower = body.lowercased()
            for word in ["garantiert", "guaranteed", "ca.", "gesund essen", "perfekt", "perfect", "schlecht", "bad", "≈"] {
                XCTAssertFalse(lower.contains(word), "\(lang): \(word)")
            }
        }
        let de = try text(Z2Help.key(.mealScore, "body"), "de")
        for part in ["grobe Orientierung", "Die Menge zählt nicht", "ärztliche Beratung"] {
            XCTAssertTrue(de.contains(part), part)
        }
    }

    func testHelpWhereLineNamesTheRealButton() throws {
        for lang in ["de", "en"] {
            let line = try text(Z2Help.key(.mealScore, "where"), lang)
            XCTAssertTrue(line.contains(try text("z2.mealscore.how", lang)), lang)
            XCTAssertFalse(line.lowercased().contains("plus"), lang)
        }
    }

    // MARK: Vorlesetexte (D302)

    func testSpokenScoreCarriesTheValueWithoutApproxSigns() throws {
        for lang in ["de", "en"] {
            let spoken = String(format: try text("z2.mealscore.a11y", lang), 7)
            XCTAssertTrue(spoken.contains("7") && spoken.contains("10"), lang)
            XCTAssertFalse(spoken.contains("≈") || spoken.contains("ca."), lang)
            XCTAssertFalse(try text("z2.mealscore.how.hint", lang).isEmpty, lang)
        }
    }
}
