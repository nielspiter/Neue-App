import XCTest
import PhotoCore
@testable import GainPlate

/// Paket Körperumbau (Entscheidung des Inhabers 4.12.2026): viertes Ziel, rechnet genau wie Halten (Tempo 0, Tagesziel
/// beim Erhalt, kein verstecktes Minus), Schutz wie beim Halten, immer angeboten (kein Abnehmen), Texte ohne Versprechen.
final class RecompGoalTests: XCTestCase {
    private func answers(_ goal: String, weight: Double = 90, height: Double = 180, ed: String = "no",
                         experience: String? = nil, health: String? = nil) -> OnboardingAnswers {
        let year = Calendar.current.component(.year, from: .now) - 30
        var values: [String: String] = [
            "goal": goal, "sex": "male", "birthYear": String(year), "height": String(height),
            "weight": String(weight), "edHistory": ed, "activity": "medium", "trainingDays": "4"
        ]
        if let experience { values["trainingExperience"] = experience }
        if let health { values["loseHealth"] = health }
        return OnboardingAnswers(values: values)
    }

    private let start = Date(timeIntervalSince1970: 1_790_000_000)

    // MARK: Rechnung wie Halten

    func testRecompComputesKcalExactlyLikeMaintain() {
        for experience in [nil, "none", "new", "some", "experienced"] as [String?] {
            let hold = GainPlan.make(from: answers("maintain", experience: experience), now: start)
            let recomp = GainPlan.make(from: answers(RecompGoal.raw, experience: experience), now: start)
            XCTAssertEqual(recomp.kcalTarget, hold.kcalTarget, "kcal wie Halten (\(experience ?? "-"))")
            XCTAssertEqual(recomp.fatTarget, hold.fatTarget)
            XCTAssertEqual(recomp.targetWeight, hold.targetWeight)
            XCTAssertEqual(recomp.goal, .maintain)
            XCTAssertEqual(recomp.currentPhase, .maintain)
            XCTAssertEqual(recomp.phase, hold.phase, "gespeicherte Phase bleibt „maintain“")
            XCTAssertEqual(recomp.maintainStartKcal, hold.maintainStartKcal)
            XCTAssertTrue(recomp.isMaintaining)
            XCTAssertTrue(recomp.isRecomp)
            XCTAssertFalse(hold.isRecomp)
            XCTAssertEqual(recomp.goalFocus, "recomp")
        }
    }

    func testWeeklyRateIsZeroAndNoHiddenDeficit() {
        let hold = GainPlan.make(from: answers("maintain"), now: start)
        let recomp = GainPlan.make(from: answers(RecompGoal.raw), now: start)
        XCTAssertEqual(recomp.checkedPacePerWeek, 0)
        XCTAssertEqual(recomp.checkedPacePerWeek, hold.checkedPacePerWeek)
        XCTAssertEqual(recomp.weeklyGainKg, hold.weeklyGainKg)
        XCTAssertEqual(recomp.displayPace, hold.displayPace)
        let maintenance: Double = GoalModes.maintenanceKcal(plan: recomp, currentKg: recomp.startWeight)
        XCTAssertFalse(EffectProtection.targetBelowExpenditure(kcal: recomp.kcalTarget, maintenanceKcal: maintenance),
                       "kein verstecktes Minus")
        XCTAssertFalse(EffectProtection.actsLikeLosing(plan: recomp, maintenanceKcal: maintenance))
        XCTAssertEqual(GoalModes.status(recomp), GoalModes.status(hold), "Wochen-Abgleich sieht dasselbe")
    }

    func testProteinUsesTheExistingHigherLevelOnly() {
        // Keine neue Zahl: die höhere Stufe kommt aus der Trainingserfahrung.
        XCTAssertEqual(RecompGoal.proteinPerKg, TrainingExperience.effect(.experienced, goal: .maintain).proteinPerKg)
        let hold = GainPlan.make(from: answers("maintain"), now: start)
        let recomp = GainPlan.make(from: answers(RecompGoal.raw, health: LoseHealthCheck.none), now: start)
        XCTAssertEqual(recomp.proteinTarget, (90 * RecompGoal.proteinPerKg).rounded())
        XCTAssertGreaterThanOrEqual(recomp.proteinTarget, hold.proteinTarget)
        XCTAssertGreaterThanOrEqual(recomp.carbsTarget, 0)
        // Schon die höhere Stufe gewählt: nichts ändert sich am Eiweiß.
        let experienced = GainPlan.make(from: answers("maintain", experience: "experienced"), now: start)
        let recompExperienced = GainPlan.make(from: answers(RecompGoal.raw, experience: "experienced",
                                                            health: LoseHealthCheck.none), now: start)
        XCTAssertEqual(recompExperienced.proteinTarget, experienced.proteinTarget)
    }

    func testStartingInTheAppMatchesStartMaintaining() {
        let gain = GainPlan.make(from: answers("both"), now: start)
        let maintenance = 2800.0
        let hold = GoalModes.startMaintaining(gain, maintenanceKcal: maintenance, now: start)
        let recomp = RecompGoal.start(gain, maintenanceKcal: maintenance, now: start)
        XCTAssertEqual(recomp.kcalTarget, hold.kcalTarget)
        XCTAssertEqual(recomp.kcalTarget, maintenance)
        XCTAssertEqual(recomp.currentPhase, .maintain)
        XCTAssertEqual(recomp.gainKcalTarget, hold.gainKcalTarget)
        XCTAssertEqual(recomp.maintainStartKcal, hold.maintainStartKcal)
        XCTAssertTrue(recomp.isRecomp)
        XCTAssertGreaterThanOrEqual(recomp.proteinTarget, hold.proteinTarget)
        // Von Halten zu Körperumbau: kcal bleiben.
        let switched = RecompGoal.start(hold, maintenanceKcal: maintenance + 300, now: start)
        XCTAssertEqual(switched.kcalTarget, hold.kcalTarget)
        // Zurück: „Nur halten“, „Wieder aufbauen“ und „Halten“ aus Aufbau löschen den Merker.
        XCTAssertFalse(RecompGoal.end(recomp).isRecomp)
        XCTAssertEqual(RecompGoal.end(recomp).kcalTarget, recomp.kcalTarget)
        let resumed = GoalModes.resumeGaining(recomp, now: start)
        XCTAssertEqual(resumed.currentPhase, .gain)
        XCTAssertNil(resumed.goalFocus)
        XCTAssertFalse(GoalModes.startMaintaining(resumed, maintenanceKcal: maintenance, now: start).isRecomp)
    }

    // MARK: Eiweiß nur unter Bedingungen (Prüfer, Messlatte Nr. 38)

    func testProteinValueIsTheCitedUpperEndOfTheRange() {
        // ISSN 2017 (Jäger et al.): 1,4–2,0 g/kg/Tag; Morton 2018: 95-%-KI 1,03–2,20 g/kg/Tag.
        XCTAssertEqual(RecompGoal.proteinPerKg, 2.0)
        XCTAssertEqual(TrainingExperience.effect(.experienced, goal: .maintain).proteinPerKg, 2.0)
        XCTAssertGreaterThanOrEqual(RecompGoal.proteinPerKg, 1.03)
        XCTAssertLessThanOrEqual(RecompGoal.proteinPerKg, 2.20)
        XCTAssertEqual(RecompGoal.raiseBelowBMI, 30, "WHO: BMI ≥ 30 = Adipositas")
        XCTAssertTrue(RecompGoal.proteinSources.contains("10.1186/s12970-017-0177-8"))
        XCTAssertTrue(RecompGoal.proteinSources.contains("10.1136/bjsports-2017-097608"))
    }

    func testRaisesOnlyWithHealthNoneBelowBMI30AndWithoutProtection() {
        // 90 kg bei 180 cm: BMI 27,8.
        XCTAssertTrue(RecompGoal.raisesProtein(weightKg: 90, heightCm: 180, protected: false,
                                               healthAnswer: LoseHealthCheck.none))
        XCTAssertFalse(RecompGoal.raisesProtein(weightKg: 90, heightCm: 180, protected: false,
                                                healthAnswer: LoseHealthCheck.applies))
        XCTAssertFalse(RecompGoal.raisesProtein(weightKg: 90, heightCm: 180, protected: false, healthAnswer: nil))
        XCTAssertFalse(RecompGoal.raisesProtein(weightKg: 90, heightCm: 180, protected: false, healthAnswer: ""))
        XCTAssertFalse(RecompGoal.raisesProtein(weightKg: 90, heightCm: 180, protected: true,
                                                healthAnswer: LoseHealthCheck.none))
        // Ab BMI 30 nicht (98 kg: BMI 30,2); knapp darunter ja (97 kg: BMI 29,9).
        XCTAssertFalse(RecompGoal.raisesProtein(weightKg: 98, heightCm: 180, protected: false,
                                                healthAnswer: LoseHealthCheck.none))
        XCTAssertFalse(RecompGoal.raisesProtein(weightKg: 110, heightCm: 180, protected: false,
                                                healthAnswer: LoseHealthCheck.none))
        XCTAssertTrue(RecompGoal.raisesProtein(weightKg: 97, heightCm: 180, protected: false,
                                               healthAnswer: LoseHealthCheck.none))
    }

    func testQuestionnaireRaisesProteinOnlyUnderAllConditions() {
        let raised = GainPlan.make(from: answers(RecompGoal.raw, health: LoseHealthCheck.none), now: start)
        XCTAssertEqual(raised.proteinTarget, (90 * 2.0).rounded(), "genau 2,0 g/kg × Gewicht, gerundet")
        let hold = GainPlan.make(from: answers("maintain"), now: start)
        for health in [LoseHealthCheck.applies, nil] as [String?] {
            let plan = GainPlan.make(from: answers(RecompGoal.raw, health: health), now: start)
            XCTAssertEqual(plan.proteinTarget, hold.proteinTarget, "ohne „Nichts davon“ wie Halten (\(health ?? "-"))")
            XCTAssertEqual(plan.carbsTarget, hold.carbsTarget)
        }
        // BMI 30 und mehr: wie Halten (110 kg bei 180 cm: BMI 34).
        let heavyHold = GainPlan.make(from: answers("maintain", weight: 110), now: start)
        let heavy = GainPlan.make(from: answers(RecompGoal.raw, weight: 110, health: LoseHealthCheck.none), now: start)
        XCTAssertEqual(heavy.proteinTarget, heavyHold.proteinTarget)
        // Schutzfall: wie Halten.
        let edHold = GainPlan.make(from: answers("maintain", ed: "yes"), now: start)
        let ed = GainPlan.make(from: answers(RecompGoal.raw, ed: "yes", health: LoseHealthCheck.none), now: start)
        XCTAssertEqual(ed.proteinTarget, edHold.proteinTarget)
        // Die Gesundheitsfrage steht im Fragebogen bei jedem Ziel (Nachprüfung 28.12., K3; vorher nur beim Körperumbau).
        let question: OnboardingQuestion? = Recipe.questions.first { $0.id == "loseHealth" }
        XCTAssertNotNil(question)
        XCTAssertEqual(question?.isVisible(OnboardingAnswers(values: ["goal": RecompGoal.raw])), true)
        XCTAssertEqual(question?.isVisible(OnboardingAnswers(values: ["goal": "maintain"])), true)
        XCTAssertEqual(question?.isVisible(OnboardingAnswers(values: ["goal": "both"])), true)
    }

    func testAppStartRaisesProteinOnlyUnderAllConditions() {
        let gain = GainPlan.make(from: answers("both"), now: start)
        let maintenance = 2800.0
        let hold = GoalModes.startMaintaining(gain, maintenanceKcal: maintenance, now: start)
        let raised = RecompGoal.start(gain, maintenanceKcal: maintenance, now: start, healthAnswer: LoseHealthCheck.none)
        XCTAssertEqual(raised.proteinTarget,
                       max(hold.proteinTarget, (hold.referenceWeightKg * 2.0).rounded()))
        XCTAssertGreaterThan(raised.proteinTarget, hold.proteinTarget)
        for health in [LoseHealthCheck.applies, nil] as [String?] {
            let kept = RecompGoal.start(gain, maintenanceKcal: maintenance, now: start, healthAnswer: health)
            XCTAssertEqual(kept.proteinTarget, hold.proteinTarget)
            XCTAssertEqual(kept.carbsTarget, hold.carbsTarget)
            XCTAssertTrue(kept.isRecomp)
        }
        let heavyGain = GainPlan.make(from: answers("both", weight: 110), now: start)
        let heavyHold = GoalModes.startMaintaining(heavyGain, maintenanceKcal: maintenance, now: start)
        let heavy = RecompGoal.start(heavyGain, maintenanceKcal: maintenance, now: start,
                                     healthAnswer: LoseHealthCheck.none)
        XCTAssertEqual(heavy.proteinTarget, heavyHold.proteinTarget, "ab BMI 30 nicht erhöht")
        XCTAssertFalse(RecompGoal.raisesProtein(plan: heavyHold, healthAnswer: LoseHealthCheck.none))
    }

    // MARK: Schutz wie Halten

    func testProtectionIsIdenticalToMaintain() {
        for ed in ["no", "yes", "skip"] {
            for weight in [90.0, 55.0] {
                let hold = GainPlan.make(from: answers("maintain", weight: weight, ed: ed), now: start)
                let recomp = GainPlan.make(from: answers(RecompGoal.raw, weight: weight, ed: ed), now: start)
                XCTAssertEqual(Protection(plan: recomp), Protection(plan: hold))
                XCTAssertEqual(Protection.allowsGoalSuggestion(plan: recomp), Protection.allowsGoalSuggestion(plan: hold))
                XCTAssertEqual(Protection.allowsMaintainPhase(plan: recomp), Protection.allowsMaintainPhase(plan: hold))
                XCTAssertEqual(Protection.allowsDefinePhase(plan: recomp, released: true),
                               Protection.allowsDefinePhase(plan: hold, released: true))
                XCTAssertEqual(Protection.allowsLosePhase(plan: recomp, healthFlag: false),
                               Protection.allowsLosePhase(plan: hold, healthFlag: false))
                XCTAssertEqual(Protection.allowsEatMoreNudges(plan: recomp), Protection.allowsEatMoreNudges(plan: hold))
                XCTAssertEqual(Protection.showsMeasureProgress(plan: recomp), Protection.showsMeasureProgress(plan: hold))
                XCTAssertEqual(Protection.phaseWording(plan: recomp), Protection.phaseWording(plan: hold))
                XCTAssertEqual(EffectProtection.setsKcalByHand(recomp), EffectProtection.setsKcalByHand(hold))
                XCTAssertEqual(EffectProtection.brakes(plan: recomp, perWeek: -0.6, spanDays: 21, currentKg: weight),
                               EffectProtection.brakes(plan: hold, perWeek: -0.6, spanDays: 21, currentKg: weight))
                XCTAssertEqual(EffectProtection.lowestKcal(plan: recomp, currentKg: weight),
                               EffectProtection.lowestKcal(plan: hold, currentKg: weight))
                XCTAssertEqual(TargetWeightGuard.validated(recomp, currentKg: weight).plan.targetWeight,
                               TargetWeightGuard.validated(hold, currentKg: weight).plan.targetWeight)
                XCTAssertEqual(TargetWeightGuard.validated(recomp, currentKg: weight).reason,
                               TargetWeightGuard.validated(hold, currentKg: weight).reason)
                XCTAssertEqual(GateState(status: CareStatus.current(plan: recomp), fewNumbersChosen: false),
                               GateState(status: CareStatus.current(plan: hold), fewNumbersChosen: false))
                XCTAssertEqual(recomp.kcalTarget, hold.kcalTarget)
                if Protection(plan: hold).isActive {
                    // Im Schutzfall sieht und rechnet alles wie Halten, auch das Eiweiß; keine Betonung der Maße.
                    XCTAssertEqual(recomp.proteinTarget, hold.proteinTarget)
                    XCTAssertEqual(recomp.carbsTarget, hold.carbsTarget)
                    XCTAssertFalse(RecompGoal.isActive(recomp))
                    XCTAssertNil(RecompGoal.phaseLabel(plan: recomp, on: .now))
                    XCTAssertFalse(RecompGoal.offered(plan: recomp))
                    var withoutFocus = recomp
                    withoutFocus.goalFocus = nil
                    XCTAssertEqual(withoutFocus, hold, "Schutzfall: Plan bis auf den Merker gleich wie Halten")
                } else {
                    XCTAssertTrue(RecompGoal.isActive(recomp))
                }
            }
        }
    }

    func testProtectionLeavesTheAppStartUnchanged() {
        var protected = GainPlan.make(from: answers("both"), now: start)
        protected.edCaution = true
        XCTAssertEqual(RecompGoal.start(protected, maintenanceKcal: 2500, now: start), protected,
                       "wie Halten: im Schutzfall nicht aus dem Aufbau startbar")
    }

    // MARK: Angebot

    func testOfferedEvenWhenLosingIsNotReleased() {
        let ids: [String] = Recipe.goalOptions.map(\.id)
        XCTAssertTrue(ids.contains(RecompGoal.raw))
        XCTAssertTrue(ids.contains("maintain"))
        // Abnehmen hängt an der Freigabe, Körperumbau nicht.
        XCTAssertEqual(ids.contains("lose"), LoseRules.offered)
        XCTAssertTrue(RecompGoal.offered(plan: nil))
        XCTAssertTrue(RecompGoal.offered(plan: GainPlan.make(from: answers("both"), now: start)))
        XCTAssertTrue(RecompGoal.offered(plan: GainPlan.make(from: answers("maintain"), now: start)))
    }

    // MARK: Sicherung

    func testStoredValuesStayBackwardCompatible() throws {
        let recomp = GainPlan.make(from: answers(RecompGoal.raw), now: start)
        let data = try JSONEncoder().encode(recomp)
        let back = try JSONDecoder().decode(GainPlan.self, from: data)
        XCTAssertEqual(back, recomp)
        XCTAssertTrue(back.isRecomp)
        // Ältere Sicherung ohne Merker: liest sich als Halten.
        var object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        object.removeValue(forKey: "goalFocus")
        let old = try JSONDecoder().decode(GainPlan.self, from: JSONSerialization.data(withJSONObject: object))
        XCTAssertTrue(old.isMaintaining)
        XCTAssertFalse(old.isRecomp)
        // Zielverlauf nennt den Wechsel als eigene Phase.
        let hold = GainPlan.make(from: answers("maintain"), now: start)
        var focused = hold
        focused.goalFocus = RecompGoal.raw
        XCTAssertEqual(GoalHistory.kind(old: hold, new: focused), .phase)
        XCTAssertEqual(GoalRecord(date: start, kind: .phase, plan: focused, before: hold).focus, RecompGoal.raw)
    }

    // MARK: Texte

    func testTextsExistInBothLanguagesAndPromiseNothing() throws {
        let bundle = Bundle(for: PlanStore.self)
        // Keine Versprechen zu Körper oder Gesundheit (Messlatte: ehrlich, keine Erfolgsaussage).
        let promise = try NSRegularExpression(pattern: [
            "fett\\w*\\s+(verlier|abbau|verbrenn)", "muskel\\w*\\s+(aufbau|gewinn|zuleg)", "garant", "verspr",
            "gesund", "straff", "definiert", "abnehm", "erfolg",
            "(lose|burn|losing|burning)\\s+fat", "fat\\s+loss", "(build|gain|building|gaining)\\s+muscle",
            "guarantee", "promise", "health", "toned", "success", "lose weight"
        ].joined(separator: "|"), options: [.caseInsensitive])
        for lang in ["de", "en"] {
            let path = try XCTUnwrap(bundle.path(forResource: lang, ofType: "lproj"), lang)
            let table = try XCTUnwrap(Bundle(path: path), lang)
            for key in RecompGoal.textKeys {
                let value = table.localizedString(forKey: key, value: "__fehlt__", table: nil)
                XCTAssertNotEqual(value, "__fehlt__", "\(lang): \(key)")
                XCTAssertFalse(value.isEmpty, "\(lang): \(key)")
                let range = NSRange(value.startIndex..., in: value)
                XCTAssertNil(promise.firstMatch(in: value, range: range), "\(lang): \(key) verspricht etwas: \(value)")
                XCTAssertTrue(EstimateWordingTests.promiseHits(value).isEmpty, "\(lang): \(key)")
                XCTAssertTrue(EstimateWordingTests.hits(value).isEmpty, "\(lang): \(key)")
            }
        }
        // Die Zeile zum Ziel wie vom Inhaber festgelegt.
        let dePath: String = try XCTUnwrap(bundle.path(forResource: "de", ofType: "lproj"))
        let de: Bundle = try XCTUnwrap(Bundle(path: dePath))
        XCTAssertEqual(de.localizedString(forKey: "recomp.line", value: nil, table: nil),
                       "Körperumbau: Gewicht halten, Fokus auf Krafttraining und Eiweiß")
        let enPath: String = try XCTUnwrap(bundle.path(forResource: "en", ofType: "lproj"))
        let en: Bundle = try XCTUnwrap(Bundle(path: enPath))
        XCTAssertEqual(en.localizedString(forKey: "recomp.line", value: nil, table: nil),
                       "Body recomposition: keep your weight, focus on strength training and protein")
    }
}
