import XCTest
import PhotoCore
@testable import GainPlate

/// Paket P8 des Neuaufbaus: Texte der neuen Oberfläche für alle drei Ziele.
final class NewSurfaceWordingTests: XCTestCase {
    private let start: Date = Date(timeIntervalSince1970: 1_800_000_000)

    private func plan(goal: String) -> GainPlan {
        var values: [String: String] = [
            "goal": goal, "sex": "male", "birthYear": "1990", "height": "180", "weight": "70",
            "activity": "medium", "trainingDays": "4", "edHistory": "no"
        ]
        if goal == NewQuestionnaire.buildRaw { values["target"] = "75" }
        if goal == RecompGoal.raw { values["loseHealth"] = LoseHealthCheck.none }
        let input = OnboardingAnswers(values: values)
        let normalized: OnboardingAnswers = NewQuestionnaire.planAnswers(input)
        return P8Questionnaire.adjust(GainPlan.make(from: normalized, now: start), answers: input)
    }

    private func strings(_ language: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                subdirectory: nil, localization: language), language)
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
    }

    // MARK: Ziele

    func testGoalKinds() {
        XCTAssertEqual(NewSurfaceWording.goalKind(plan: plan(goal: NewQuestionnaire.buildRaw)), .build)
        XCTAssertEqual(NewSurfaceWording.goalKind(plan: plan(goal: "maintain")), .maintain)
        XCTAssertEqual(NewSurfaceWording.goalKind(plan: plan(goal: RecompGoal.raw)), .recomp)
    }

    func testFillUpIdeasOnlyWhenBuilding() {
        XCTAssertTrue(NewSurfaceWording.showsFillUpIdeas(plan: plan(goal: NewQuestionnaire.buildRaw)))
        XCTAssertFalse(NewSurfaceWording.showsFillUpIdeas(plan: plan(goal: "maintain")))
        XCTAssertFalse(NewSurfaceWording.showsFillUpIdeas(plan: plan(goal: RecompGoal.raw)))
        XCTAssertFalse(NewSurfaceWording.showsFillUpIdeas(plan: nil))
        XCTAssertFalse(NewSurfaceWording.showsBuildPhaseLabel(plan: plan(goal: "maintain")))
        XCTAssertTrue(NewSurfaceWording.showsBuildPhaseLabel(plan: plan(goal: NewQuestionnaire.buildRaw)))
    }

    func testEatMoreNudgesOnNewSurfaceOnlyForBuilding() {
        let build: GainPlan = plan(goal: NewQuestionnaire.buildRaw)
        let recomp: GainPlan = plan(goal: RecompGoal.raw)
        XCTAssertTrue(NewSurfaceWording.allowsEatMoreNudges(plan: build, newSurface: true))
        XCTAssertFalse(NewSurfaceWording.allowsEatMoreNudges(plan: plan(goal: "maintain"), newSurface: true))
        XCTAssertFalse(NewSurfaceWording.allowsEatMoreNudges(plan: recomp, newSurface: true))
        // Alte Oberfläche: unverändert die bisherige Regel.
        XCTAssertEqual(NewSurfaceWording.allowsEatMoreNudges(plan: recomp, newSurface: false),
                       Protection.allowsEatMoreNudges(plan: recomp))
        XCTAssertEqual(NewSurfaceWording.allowsEatMoreNudges(plan: build, newSurface: false),
                       Protection.allowsEatMoreNudges(plan: build))
    }

    func testLeftLabelNeverSaysToGoForMaintainAndRecomp() {
        XCTAssertEqual(NewSurfaceWording.leftKey(plan: plan(goal: NewQuestionnaire.buildRaw), budget: false), "nt8.left.build")
        XCTAssertEqual(NewSurfaceWording.leftKey(plan: plan(goal: "maintain"), budget: false), "nt3.left.budget")
        XCTAssertEqual(NewSurfaceWording.leftKey(plan: plan(goal: RecompGoal.raw), budget: true), "nt3.left.budget")
    }

    func testPlanSourceHasNoSurplusForMaintainAndRecomp() throws {
        XCTAssertEqual(NewSurfaceWording.planSourceKey(plan: plan(goal: NewQuestionnaire.buildRaw)), "plan.source")
        XCTAssertEqual(NewSurfaceWording.planSourceKey(plan: plan(goal: "maintain")), "nt8.plan.source.hold")
        XCTAssertEqual(NewSurfaceWording.planSourceKey(plan: plan(goal: RecompGoal.raw)), "nt8.plan.source.hold")
        let de = try strings("de")
        let text: String = try XCTUnwrap(de["nt8.plan.source.hold"])
        XCTAssertFalse(text.contains("plus Überschuss"))
    }

    // MARK: Schlüssel

    func testKeySwitchingOnlyOnNewSurface() {
        for base in NewSurfaceWording.switched {
            XCTAssertEqual(NewSurfaceWording.key(base, on: false), base)
            XCTAssertEqual(NewSurfaceWording.key(base, on: true), base + ".ns")
        }
        XCTAssertEqual(NewSurfaceWording.key("nt3.goal", on: true), "nt3.goal")
    }

    private var ownKeys: [String] {
        NewSurfaceWording.switched.map { $0 + ".ns" } + ["one.hint.small.ns", "nt8.eaten.est", "nt8.left.build", "nt8.plan.source.hold"]
    }

    func testNewKeysExistInGermanAndEnglish() throws {
        var keys: [String] = ownKeys
        keys += NewSurfaceWording.todayKeys + NewSurfaceWording.entrySheetKeys + NewSurfaceWording.resultKeys
        keys += NewSurfaceWording.resultHintKeys + NewSurfaceWording.planRevealKeys
        for language in ["de", "en"] {
            let table = try strings(language)
            for key in keys {
                XCTAssertFalse((table[key] ?? "").isEmpty, "\(language): \(key)")
            }
        }
    }

    func testNewKeysHaveNoLoseWords() throws {
        for language in ["de", "en"] {
            let table = try strings(language)
            for key in ownKeys {
                XCTAssertEqual(NoLoseAdvertisingTests.loseHits(table[key] ?? ""), [], "\(language): \(key)")
            }
        }
    }

    func testNewKeysAreNotGainOnlyWording() throws {
        let hold: [String] = ["one.today.note.ns", "nt8.plan.source.hold", "one.hint.ns", "one.text.hint.ns"]
        for language in ["de", "en"] {
            let table = try strings(language)
            for key in hold {
                let text: String = (table[key] ?? "").lowercased()
                for word in ["bis zum ziel", "aufbau", "überschuss ", "shake", "to go for your goal", "surplus for"] {
                    XCTAssertFalse(text.contains(word), "\(language): \(key): \(word)")
                }
            }
        }
    }

    // MARK: „ca.“ höchstens einmal je Bildschirm

    func testApproxCounter() {
        XCTAssertEqual(NewSurfaceWording.approxCount("ca. 5 kcal"), 1)
        XCTAssertEqual(NewSurfaceWording.approxCount("approx. 5, Circa-Werte"), 2)
        XCTAssertEqual(NewSurfaceWording.approxCount("Kalorien"), 0)
    }

    func testApproxAtMostOncePerScreen() throws {
        for language in ["de", "en"] {
            let table = try strings(language)
            let count: ([String]) -> Int = { keys in
                keys.reduce(0) { $0 + NewSurfaceWording.approxCount(table[$1] ?? "") }
            }
            XCTAssertLessThanOrEqual(count(NewSurfaceWording.todayKeys), 1, "\(language): Heute")
            XCTAssertEqual(count(NewSurfaceWording.entrySheetKeys), 0, "\(language): Eintragen")
            XCTAssertLessThanOrEqual(count(NewSurfaceWording.resultKeys), 1, "\(language): Ergebnis")
            for hint in NewSurfaceWording.resultHintKeys {
                XCTAssertLessThanOrEqual(count(["one.kcal", hint, "nt3.tile.only"]), 1, "\(language): \(hint)")
            }
            XCTAssertLessThanOrEqual(count(NewSurfaceWording.planRevealKeys), 1, "\(language): Plan")
        }
    }

    func testTodayNoteSaysApproximate() throws {
        let de = try strings("de")["one.today.note.ns"] ?? ""
        let en = try strings("en")["one.today.note.ns"] ?? ""
        XCTAssertTrue(de.contains("ungefähr"), de)
        XCTAssertTrue(en.contains("approximate"), en)
        XCTAssertEqual(NewSurfaceWording.approxCount(de), 0)
    }

    // Prüfliste P16: Zielgewicht und Tempo nur beim Aufbauen (neue Oberfläche).
    func testGoalAndPaceOnlyWhenBuilding() {
        XCTAssertTrue(NewSurfaceWording.showsGoalAndPace(plan: nil, newSurface: true))
        XCTAssertTrue(NewSurfaceWording.showsGoalAndPace(plan: nil, newSurface: false))
        XCTAssertTrue(NewSurfaceWording.showsGoalAndPace(plan: plan(goal: NewQuestionnaire.buildRaw), newSurface: true))
        XCTAssertFalse(NewSurfaceWording.showsGoalAndPace(plan: plan(goal: "maintain"), newSurface: true))
        XCTAssertFalse(NewSurfaceWording.showsGoalAndPace(plan: plan(goal: RecompGoal.raw), newSurface: true))
        XCTAssertTrue(NewSurfaceWording.showsGoalAndPace(plan: plan(goal: "maintain"), newSurface: false))
    }

    // GP-0025 (D200): Stufe 2 – Blatt „Eintragen“ ohne „ca.“, keine losen Werbewörter, Stufe-1-Schlüssel unberührt.
    func testStage2EntrySheetKeys() throws {
        let keys: [String] = NewSurfaceWording.entrySheetKeys.dropFirst().map { Stage2Wording.key($0, on: true) }
        XCTAssertEqual(keys.count, NewEntryChoice.allCases.count * 2)
        for language in ["de", "en"] {
            let table = try strings(language)
            for key in keys {
                XCTAssertTrue(key.hasPrefix("s2."), key)
                XCTAssertFalse((table[key] ?? "").isEmpty, "\(language): \(key)")
                XCTAssertEqual(NewSurfaceWording.approxCount(table[key] ?? ""), 0, "\(language): \(key)")
                XCTAssertEqual(NoLoseAdvertisingTests.loseHits(table[key] ?? ""), [], "\(language): \(key)")
            }
        }
        XCTAssertEqual(NewSurfaceWording.key("one.hint", on: true), "one.hint.ns")
    }
}
