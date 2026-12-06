import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// GP-0088 (D258): Ziele bearbeiten als Karten in Stufe 2: Schalter nur über `SurfaceStyle.isStage2`, vier Karten ohne
/// Abnehmen/Definieren, „ca.“ höchstens einmal je Bildschirm (DE und EN), Speichern und Rückgängig über die eine Leiste.
@MainActor
final class Z2Gp0088GoalCardsTests: XCTestCase {
    private var containers: [ModelContainer] = []
    private let t0 = Date(timeIntervalSince1970: 1_800_000_000)

    private func context() throws -> ModelContext {
        let schema = Schema(GainPlateStore.modelTypes)
        let made = try ModelContainer(for: schema, configurations: [ModelConfiguration(UUID().uuidString, isStoredInMemoryOnly: true)])
        containers.append(made)
        return made.mainContext
    }

    private func defaults(newSurface: Bool = true, stage2: Bool?) -> UserDefaults {
        let d = UserDefaults(suiteName: "z2gp0088-" + UUID().uuidString)!
        d.set(newSurface, forKey: NewSurface.defaultsKey)
        if let stage2 { d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey) }
        return d
    }

    private func makePlan() -> GainPlan {
        let year = Calendar.current.component(.year, from: .now) - 25
        let plan = GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "gain", "sex": "male", "birthYear": String(year), "height": "180", "weight": "65", "target": "75"
        ]))
        return NutritionGoalEdit.apply(NutritionGoalEdit.applying(.kcal, plan.kcalTarget, to: NutritionGoalEdit.values(plan)), to: plan)
    }

    private func table(_ language: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                subdirectory: nil, localization: language), language)
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
    }

    // MARK: Schalter

    func testSwitchOnlyViaSurfaceStyle() {
        XCTAssertTrue(Z2GoalCards.isOn(defaults: defaults(stage2: true), fallback: false))
        XCTAssertFalse(Z2GoalCards.isOn(defaults: defaults(stage2: false), fallback: true))
        XCTAssertTrue(Z2GoalCards.isOn(defaults: defaults(stage2: nil), fallback: true))
        XCTAssertFalse(Z2GoalCards.isOn(defaults: defaults(stage2: nil), fallback: false))
        // Alte Oberfläche: nie.
        XCTAssertFalse(Z2GoalCards.isOn(defaults: defaults(newSurface: false, stage2: true), fallback: true))
    }

    // MARK: Karten

    func testFourCardsNoLoseNoDefine() {
        XCTAssertEqual(Z2GoalCards.fields.map(\.rawValue), ["kcal", "protein", "carbs", "fat"])
        XCTAssertEqual(Z2GoalCards.unit(.kcal), "kcal")
        for field in [NutritionGoalField.protein, .carbs, .fat] { XCTAssertEqual(Z2GoalCards.unit(field), "g") }
        // Kein Weg zu Abnehmen oder Definieren auf diesem Bildschirm.
        let keys: [String] = Z2GoalCards.fields.map(\.titleKey) + Z2GoalCards.footerKeys
        for key in keys {
            XCTAssertFalse(key.contains("lose") && !key.contains("close"), key)
            XCTAssertFalse(key.contains("define"), key)
        }
    }

    func testEditKeepsCalculationAdding() {
        let start = NutritionGoalEdit.Values(kcal: 2800, protein: 140, carbs: 380, fat: 80)
        let v = Z2GoalCards.edit(.protein, 180, in: start)
        XCTAssertEqual(v.protein, 180)
        XCTAssertEqual(v.kcal, 2800)
        XCTAssertEqual(v.carbs, 340)
        XCTAssertEqual(Z2GoalCards.parse("1 850 kcal"), 1850)
        XCTAssertNil(Z2GoalCards.parse(""))
    }

    func testHasChanges() {
        let plan = makePlan()
        XCTAssertFalse(Z2GoalCards.hasChanges(draft: nil, plan: plan))
        XCTAssertFalse(Z2GoalCards.hasChanges(draft: NutritionGoalEdit.values(plan), plan: plan))
        let changed = Z2GoalCards.edit(.kcal, plan.kcalTarget + 200, in: NutritionGoalEdit.values(plan))
        XCTAssertTrue(Z2GoalCards.hasChanges(draft: changed, plan: plan))
    }

    // MARK: „ca.“ höchstens einmal je Bildschirm (Regel P3)

    func testApproxOnceOnScreen() throws {
        for language in ["de", "en"] {
            let t = try table(language)
            // Alle Texte des Bildschirms „Tagesziele“ in Stufe 2: Kopf, Karten, Fuß, Speichern, Leiste, Nachbarzeilen.
            var keys: [String] = ["plan3.goal.targets", "plan3.goal.targets.row", "plan3.goal.targets.base", "protect.profile.footer",
                                  "ns.goals.save", "z2.goals.saved", "own4.tz.more", "plan3.page.goalHistory", "own4.tz.history.d",
                                  "plan3.goal.who", "plan3.goal.who.d", "prot4.lock.title", "prot4.lock.d", "prot4.lock.open"]
            keys += Z2GoalCards.fields.map(\.titleKey) + Z2GoalCards.footerKeys
            var texts: [String] = []
            for key in keys {
                let value: String = t[key] ?? ""
                XCTAssertFalse(value.isEmpty, "\(language): Schlüssel fehlt: \(key)")
                texts.append(value)
            }
            texts.append(String(format: t["own4.validFrom"] ?? "", "Mo., 7. Dez."))
            texts.append(String(format: t["z2.goals.less"] ?? "", "x"))
            texts.append(String(format: t["z2.goals.more"] ?? "", "x"))
            let count: Int = texts.reduce(0) { $0 + NewSurfaceWording.approxCount($1) }
            XCTAssertEqual(count, 1, "\(language): „ca.“ genau einmal")
            XCTAssertEqual(NewSurfaceWording.approxCount(t[Z2GoalCards.approxHintKey] ?? ""), 1, language)
        }
    }

    // MARK: Speichern und Rückgängig

    func testSaveWritesPlanAndUndoRestores() throws {
        let ctx = try context()
        let old = makePlan()
        var stored: GainPlan = old
        let bar = UndoBar()
        let draft = Z2GoalCards.edit(.kcal, old.kcalTarget + 200, in: NutritionGoalEdit.values(old))
        let next = Z2GoalCards.save(draft, old: old, apply: { stored = $0 },
                                    defaults: defaults(stage2: true), bar: bar, now: t0, fallback: false)
        XCTAssertEqual(stored.kcalTarget, draft.kcal)
        XCTAssertEqual(next.kcalTarget, draft.kcal)
        XCTAssertEqual(bar.pending?.kind, .changed)
        XCTAssertEqual(bar.pending?.text, T("z2.goals.saved"))

        bar.undo(in: ctx)
        XCTAssertNil(bar.pending)
        XCTAssertEqual(NutritionGoalEdit.values(stored), NutritionGoalEdit.values(old))
    }

    func testStage1ShowsNoBar() {
        let old = makePlan()
        var stored: GainPlan = old
        let bar = UndoBar()
        let draft = Z2GoalCards.edit(.fat, 95, in: NutritionGoalEdit.values(old))
        Z2GoalCards.save(draft, old: old, apply: { stored = $0 }, defaults: defaults(stage2: false), bar: bar,
                         now: t0, fallback: true)
        XCTAssertNil(bar.pending)
        XCTAssertEqual(stored.fatTarget, draft.fat)
    }
}
