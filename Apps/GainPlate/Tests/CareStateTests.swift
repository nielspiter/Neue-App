import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// G-32 (Fassung 2; in Fassung 1 G-31): ein Schutz-Zustand für alle Flächen, mit Vorrangregel. Schutzfall, Pause,
/// wenig Appetit und Zielsperre können zugleich gelten; die strengere Regel gewinnt. Dazu G-26/G-34: ein Wortlaut für
/// Datenwege und die Kaufzustände in Bezahlseite und Hilfe.
final class CareStateTests: XCTestCase {
    private var container: ModelContainer?

    private func plan(weight: String, ed: String, appetite: String? = nil) -> GainPlan {
        let year = Calendar.current.component(.year, from: .now) - 25
        var values = ["goal": "gain", "sex": "male", "birthYear": String(year), "height": "180",
                      "weight": weight, "target": "75", "edHistory": ed]
        if let appetite { values["appetite"] = appetite }
        return GainPlan.make(from: OnboardingAnswers(values: values))
    }

    // MARK: Vorrangregel

    func testStrictestRuleWinsInEveryCombination() {
        XCTAssertEqual(CareStatus.allCombinations.count, 16)
        for status in CareStatus.allCombinations {
            let label = "\(status)"
            for surface in CareSurface.allCases {
                // Restwerte und Ziel: nur der Schutzfall nimmt sie weg; keine andere Angabe hebt ihn auf.
                XCTAssertEqual(CareRules.showsTargets(on: surface, status: status), !status.protection, label)
                // Druck (Serien, Ziel-Abzeichen): weg, sobald Schutzfall ODER Pause gilt.
                XCTAssertEqual(CareRules.allowsPressure(on: surface, status: status),
                               !status.protection && !status.paused, label)
            }
            // Ziel ändert sich nie von selbst bei Sperre, Pause oder Schutzfall.
            XCTAssertEqual(CareRules.allowsAutomaticGoalChange(status),
                           !status.goalLocked && !status.paused && !status.protection, label)
            // Tonlage: ruhig vor sanft vor gewohnt.
            let tone = CareRules.tone(status.strictest)
            if status.protection || status.paused {
                XCTAssertEqual(tone, .calm, label)
            } else if status.littleAppetite {
                XCTAssertEqual(tone, .gentle, label)
            } else {
                XCTAssertEqual(tone, .standard, label)
            }
            // Abzeichen: im Schutzfall nur neutrale, in der Pause keine für Folgen und Ziele.
            for id in Recipe.badges.map(\.id) {
                let allowed = CareRules.allowsBadge(id, state: status.strictest)
                if status.protection {
                    XCTAssertEqual(allowed, CareRules.neutralBadges.contains(id), "\(label) \(id)")
                } else if status.paused {
                    XCTAssertEqual(allowed, !CareRules.pressureBadges.contains(id), "\(label) \(id)")
                } else {
                    XCTAssertTrue(allowed, "\(label) \(id)")
                }
            }
        }
    }

    func testStatusFromPlanAndSettings() {
        let suite = "care-test-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let hard = plan(weight: "70", ed: "no", appetite: "hard")
        XCTAssertEqual(CareStatus.current(plan: hard, defaults: defaults).strictest, .littleAppetite)
        // Pause und Sperre aus den Einstellungen des Wochen-Abgleichs; wenig Appetit bleibt daneben bestehen.
        let settings = WeeklyCheckSettings(adjustsTarget: false, pausedUntil: Date().addingTimeInterval(3 * 86_400))
        defaults.set(settings.encoded, forKey: WeeklyCheckSettings.storageKey)
        let status = CareStatus.current(plan: hard, defaults: defaults)
        XCTAssertTrue(status.paused)
        XCTAssertTrue(status.goalLocked)
        XCTAssertTrue(status.littleAppetite)
        XCTAssertEqual(status.strictest, .pause)
        // Schutzfall dazu: Pause und Sperre heben ihn nicht auf.
        let ed = CareStatus.current(plan: plan(weight: "70", ed: "yes", appetite: "hard"), defaults: defaults)
        XCTAssertTrue(ed.protection && ed.paused && ed.goalLocked && ed.littleAppetite)
        XCTAssertEqual(ed.strictest, .protection)
        XCTAssertEqual(CareState(plan: plan(weight: "70", ed: "no")), .normal)
    }

    // MARK: Jede Fläche im Schutzfall

    func testEverySurfaceFollowsTheProtectionCase() {
        let ed = plan(weight: "70", ed: "yes")
        let lowBMI = plan(weight: "50", ed: "no")
        for protected in [ed, lowBMI] {
            let state = CareState(plan: protected)
            XCTAssertEqual(state, .protection)
            for surface in CareSurface.allCases {
                XCTAssertFalse(CareRules.showsTargets(on: surface, state: state), surface.rawValue)
                XCTAssertFalse(CareRules.allowsPressure(on: surface, state: state), surface.rawValue)
            }
            // App: keine Serie, kein „Noch offen“, keine Bilanz.
            XCTAssertFalse(Protection.showsStreak(plan: protected))
            XCTAssertFalse(Protection.showsRemainingToggle(plan: protected))
            XCTAssertFalse(Protection.showsBalancePage(plan: protected))
            // Widget und Sperrbildschirm: nur „gegessen“.
            XCTAssertTrue(CareRules.widgetCalm(state: state))
            // Uhr: kein Ziel, keine Restzahl.
            let meal = Meal(name: "Brot", kcal: 500, protein: 20, origin: .own)
            let watch = WatchDaySnapshot.make(todayMeals: [meal], favorites: [], weights: [], plan: protected)
            XCTAssertTrue(watch.calm)
            XCTAssertEqual(watch.kcalTarget, 0)
            XCTAssertEqual(watch.remaining, 0)
            // Siri: nur, was gegessen ist, ohne Ziel und ohne „erreicht“.
            let values = GainWidgetValues(target: 2850, eaten: 900, low: 900, high: 900, hasEstimates: false,
                                          protein: 40, proteinTarget: 140)
            let answer = CareRules.siriAnswer(values: values, state: state)
            XCTAssertTrue(answer.contains("900"), answer)
            for target in ["2850", "2,850", "2.850"] { XCTAssertFalse(answer.contains(target), answer) }
            XCTAssertEqual(answer, T("care9.siri.calm", T("care9.siri.exact", 900.0.whole)))
            // Mitteilungen: ruhig, ohne Zahl und ohne „fehlt“.
            for reminder in Protection.Reminder.allCases {
                let key = CareRules.reminderKey(reminder, state: state)
                XCTAssertTrue(key.hasSuffix(".calm"), key)
                XCTAssertEqual(key, Protection.reminderKey(reminder, plan: protected))
            }
            // Abzeichen: keine Serien, kein Kalorien-, Eiweiß- oder Gewichtsabzeichen.
            for id in ["streak_3", "streak_7", "streak_30", "kcal_goal", "protein_goal", "gained_1", "goal_reached", "weight_logged"] {
                XCTAssertFalse(CareRules.allowsBadge(id, state: state), id)
            }
        }
        // Schnellaktion „Gewicht eintragen“: bei Essstörung nicht.
        XCTAssertFalse(QuickActions.kinds(plan: ed).contains(.weight))
    }

    func testSiriAnswerOutsideProtectionKeepsRangesHonest() {
        let estimated = GainWidgetValues(target: 2850, eaten: 1500, low: 1200, high: 1800, hasEstimates: true,
                                         protein: 60, proteinTarget: 140)
        let normal = CareRules.siriAnswer(values: estimated, state: .normal)
        // Eine Zahl mit „etwa“ statt einer Spanne (Entscheidung Niels 2.12.2026): 1.500 gerundet auf 50.
        XCTAssertEqual(normal, T("care9.siri.open", T("one.siri", 1500.0.whole), 2850.0.whole))
        XCTAssertEqual(CareRules.siriAnswer(values: nil, state: .normal), T("care9.siri.empty"))
        XCTAssertNotEqual(T("care9.rem.dinner.gentle"), "care9.rem.dinner.gentle")
        XCTAssertEqual(CareRules.reminderKey(.dinner, state: .littleAppetite), "care9.rem.dinner.gentle")
        XCTAssertEqual(CareRules.reminderKey(.lunch, state: .pause), "rem.lunch.calm")
    }

    /// Abzeichen werden über `Achievements` vergeben: im Schutzfall keine Serie und kein Ziel-Abzeichen, auch wenn die
    /// Bedingung erfüllt ist.
    @MainActor
    func testAchievementsFollowTheProtectionCase() throws {
        let made = try ModelContainer(for: Meal.self, WeightEntry.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        container = made
        let context = made.mainContext
        let calendar = Calendar.current
        for offset in 0..<10 {
            let day = calendar.date(byAdding: .day, value: -offset, to: .now)!
            context.insert(Meal(date: day, name: "Teller \(offset)", kcal: 4_000, protein: 200, origin: .own))
        }
        context.insert(WeightEntry(kg: 70))
        try context.save()
        let key = "care-badges-\(UUID().uuidString)"
        defer { UserDefaults.standard.removeObject(forKey: key) }
        let badges = BadgeStore(badges: Recipe.badges, storageKey: key)
        Achievements.evaluate(context: context, badges: badges, plan: plan(weight: "70", ed: "yes"))
        // Karte 4.1 V3/V4: im Schutzfall entstehen gar keine neuen Abzeichen (gesammelte bleiben gespeichert).
        for id in ["meals_10", "streak_3", "streak_7", "kcal_goal", "protein_goal", "weight_logged"] {
            XCTAssertFalse(badges.isUnlocked(id), id)
        }
        let normalKey = key + "-normal"
        defer { UserDefaults.standard.removeObject(forKey: normalKey) }
        let normalBadges = BadgeStore(badges: Recipe.badges, storageKey: normalKey)
        Achievements.evaluate(context: context, badges: normalBadges, plan: plan(weight: "70", ed: "no"))
        XCTAssertTrue(normalBadges.isUnlocked("streak_7"))
        XCTAssertTrue(normalBadges.isUnlocked("kcal_goal"))
    }

    // MARK: Datenwege und Kaufzustände (G-26, G-34)

    func testOneWordingForDataPaths() {
        let sentence = GainPrivacy.sentence
        XCTAssertNotEqual(sentence, "priv9.sentence")
        for key in GainPrivacy.keysWithSentence {
            XCTAssertTrue(T(key).contains(sentence), "\(key) weicht vom Wortlaut ab")
        }
        for key in GainPrivacy.keysWithFull {
            XCTAssertTrue(T(key).contains(GainPrivacy.full), key)
            XCTAssertTrue(T(key).contains(GainPrivacy.steps), key)
        }
        // Keine pauschale Behauptung mehr in den Texten vor dem ersten Foto.
        for key in ["gp375.consent.back.d", "gp375.consent.not.d", "gp375.consent.why.diary", "gp375.camera.short", "kern.capture.private", "q.welcome.foot", "text.consent.short"] {
            let text = T(key).lowercased()
            for phrase in ["bleiben auf dem iphone", "bleibt auf dem iphone", "remain on your iphone", "stays on your iphone"] {
                XCTAssertFalse(text.contains(phrase), "\(key): \(phrase)")
            }
        }
    }

    func testPurchaseStatesAreNamed() {
        // Bezahlmodell 30.11.2026: keine Gratis-Schätzungen außerhalb des Tests; der Hinweis nennt, was gratis bleibt.
        let free = Recipe.paywall().freeNote ?? ""
        XCTAssertFalse(free.isEmpty)
        XCTAssertEqual(free, T("gp376.pay.free", PremiumGate.trialDailyCap, PremiumGate.dailyCap))
        XCTAssertEqual(Recipe.config.subscriptions.trialDays, 14)
        XCTAssertTrue(HelpCenter.Article.allCases.contains(.subscription))
        XCTAssertFalse(HelpCenter.Article.subscription.body.hasPrefix("help3."))
        XCTAssertFalse(HelpCenter.search(HelpCenter.Article.subscription.title).isEmpty)
    }

    // MARK: Datengrundlage von Summen

    func testSumsNameTheirDataBasis() {
        let format: (Double) -> String = { "\($0.whole) g" }
        let partial = NutrientTotal(key: "fiber", value: 6, knownEntries: 2, totalEntries: 4, knownKcal: 600, totalKcal: 1200)
        XCTAssertEqual(partial.basisText(format), T("basis9.partial", format(6), 2, 4))
        let complete = NutrientTotal(key: "fiber", value: 9, knownEntries: 3, totalEntries: 3, knownKcal: 900, totalKcal: 900)
        XCTAssertEqual(complete.basisText(format), T("basis9.complete", format(9), 3))
        let unknown = NutrientTotal(key: "fiber", value: 0, knownEntries: 0, totalEntries: 2, knownKcal: 0, totalKcal: 800)
        XCTAssertEqual(unknown.basisText(format), T("basis9.none", 2))
        XCTAssertFalse(unknown.basisText(format).contains("0 g"), "unbekannt ist nicht null")
    }
}
