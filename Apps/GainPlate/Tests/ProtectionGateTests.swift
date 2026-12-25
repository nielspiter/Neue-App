import XCTest
import PhotoCore
@testable import GainPlate

/// Navigationskarte Fassung 4.1, Teil F Schritt 0 und F5: die zentrale Schutzprüfung „darf zeigen / darf auslösen?“,
/// geprüft als Zustandsmatrix aus E 5 (normal, wenig Appetit, zahlenarm, Schutzfall und alle Verbindungen),
/// dazu die eine Quelldatei der Bildschirm-IDs, Direktlinks und Voreinstellungen V4.
final class ProtectionGateTests: XCTestCase {
    private func plan(ed: String = "no", weight: String = "66", appetite: String = "easy") -> GainPlan {
        GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "both", "sex": "male", "birthYear": "1995", "height": "182", "weight": weight, "target": "74",
            "activity": "medium", "trainingDays": "4", "appetite": appetite, "edHistory": ed
        ]))
    }

    // MARK: Matrix der vier Zustände

    func testNormalShowsEverythingExceptOpenFunctionsAndStreaks() {
        for output in GatedOutput.allCases {
            let display: GateDisplay = ProtectionGate.display(output, .normal)
            if output == .openFunction || output == .streaks {
                XCTAssertEqual(display, .hidden, output.rawValue)
            } else {
                XCTAssertEqual(display, .full, output.rawValue)
            }
        }
    }

    func testProtectionHidesOrRemovesNumbersEverywhere() {
        let state: GateState = .protectionCase
        for output in GatedOutput.allCases {
            let display: GateDisplay = ProtectionGate.display(output, state)
            if output == .help {
                XCTAssertEqual(display, .full, "Hilfe bleibt immer erreichbar")
            } else if ProtectionGate.hiddenInProtection.contains(output) || output == .openFunction || output == .streaks {
                XCTAssertEqual(display, .hidden, output.rawValue)
            } else {
                XCTAssertEqual(display, .noNumbers, output.rawValue)
                XCTAssertFalse(display.showsNumbers, output.rawValue)
            }
        }
        // Ausdrücklich aus V3: Abgleich, Verbrauch, Bilanz, Prognose, Abzeichen, Körperfotos, Wiege-Mitteilung.
        for output in [GatedOutput.weeklyCheck, .expenditure, .balance, .forecast, .badges, .bodyPhotos, .notifyWeigh,
                       .ideas, .upgradePlate, .highFilter, .nutrients] {
            XCTAssertFalse(ProtectionGate.shows(output, state), output.rawValue)
        }
        // Heute, Widgets, Uhr, Siri und Direktlinks bleiben, aber ohne Zahlen.
        for output in [GatedOutput.todayDayCard, .homeWidget, .lockWidget, .watch, .siri, .planHeader, .foodHistory] {
            XCTAssertTrue(ProtectionGate.shows(output, state), output.rawValue)
            XCTAssertFalse(ProtectionGate.showsNumbers(output, state), output.rawValue)
        }
    }

    func testFewNumbersKeepsPagesButWithoutNumbers() {
        let state: GateState = .fewNumbersOnly
        XCTAssertTrue(state.numberFree)
        for output in GatedOutput.allCases where output != .openFunction && output != .streaks && output != .help {
            let display: GateDisplay = ProtectionGate.display(output, state)
            XCTAssertTrue(display.isShown, "zahlenarm blendet keine Seite aus: \(output.rawValue)")
            if ProtectionGate.numberNeutral.contains(output) {
                XCTAssertEqual(display, .full, output.rawValue)
            } else {
                XCTAssertEqual(display, .noNumbers, output.rawValue)
            }
        }
        // Zahlenarm ist eine Wahl: man darf sie beenden und freiwillige Teile einschalten.
        XCTAssertTrue(ProtectionGate.mayTrigger(.endFewNumbers, state))
        XCTAssertTrue(ProtectionGate.mayTrigger(.enableBalance, state))
    }

    func testLittleAppetiteIsGentleButNotLocked() {
        let state: GateState = .littleAppetiteOnly
        for output in GatedOutput.allCases where output != .openFunction && output != .streaks {
            let display: GateDisplay = ProtectionGate.display(output, state)
            let expected: GateDisplay = ProtectionGate.gentleWithLittleAppetite.contains(output) ? .gentle : .full
            XCTAssertEqual(display, expected, output.rawValue)
            XCTAssertTrue(display.showsNumbers, "wenig Appetit sperrt keine Zahlen: \(output.rawValue)")
        }
        XCTAssertTrue(ProtectionGate.tolerableFirst(state))
        XCTAssertFalse(ProtectionGate.allowsDrinkPrompts(state))
        for action in GateAction.allCases {
            XCTAssertTrue(ProtectionGate.mayTrigger(action, state), action.rawValue)
        }
    }

    // MARK: Verbindungen (E 5)

    func testCombinationsTakeTheStricterRule() {
        XCTAssertEqual(GateState.allCombinations.count, 8)
        XCTAssertEqual(Set(GateState.allCombinations).count, 8)
        for state in GateState.allCombinations {
            for output in GatedOutput.allCases {
                let display: GateDisplay = ProtectionGate.display(output, state)
                // Schutzfall gewinnt immer: dasselbe Ergebnis wie der reine Schutzfall.
                if state.protection {
                    XCTAssertEqual(display, ProtectionGate.display(output, .protectionCase), "\(state) \(output)")
                }
                // Zahlenarm (gewählt oder fest) zeigt nie Zahlen, außer bei zahlen-neutralen Ausgaben und der Hilfe.
                if state.numberFree, display.isShown, output != .help, !ProtectionGate.numberNeutral.contains(output) {
                    XCTAssertFalse(display.showsNumbers, "\(state) \(output)")
                }
                // Was der Normalfall ausblendet, blendet jede Verbindung aus.
                if !ProtectionGate.shows(output, .normal) {
                    XCTAssertFalse(display.isShown, "\(state) \(output)")
                }
            }
        }
    }

    func testLittleAppetitePlusFewNumbers() {
        let state = GateState(littleAppetite: true, fewNumbersChosen: true)
        // Verträgliches zuerst bleibt, Zahlen bleiben weg.
        XCTAssertTrue(ProtectionGate.tolerableFirst(state))
        XCTAssertEqual(ProtectionGate.display(.todayDayCard, state), .noNumbers)
        XCTAssertEqual(ProtectionGate.display(.photoResult, state), .noNumbers)
        XCTAssertEqual(ProtectionGate.display(.siri, state), .noNumbers)
        XCTAssertTrue(ProtectionGate.mayTrigger(.enableBalance, state))
    }

    func testProtectionPlusLittleAppetiteHasNoTolerableHint() {
        let state = GateState(protection: true, littleAppetite: true)
        XCTAssertFalse(ProtectionGate.tolerableFirst(state))
        XCTAssertEqual(ProtectionGate.display(.ideas, state), .hidden)
    }

    // MARK: Auslösen

    func testProtectionBlocksTriggering() {
        let state: GateState = .protectionCase
        for action in [GateAction.acceptGoalSuggestion, .paceAboveLimit, .enableBalance, .enableBadges, .enableBodyPhotos,
                       .enableBeforeAfter, .enableWaterGoal, .enableStepGoal, .upgradePlate, .highFilter, .endFewNumbers] {
            XCTAssertFalse(ProtectionGate.mayTrigger(action, state), action.rawValue)
        }
        // Schritte in der Verbrauchsrechnung (121) und Definieren (Punkt 9): entschieden, im Schutzfall nie.
        for state in GateState.allCombinations {
            XCTAssertEqual(ProtectionGate.mayTrigger(.stepsInExpenditure, state), !state.protection)
            XCTAssertEqual(ProtectionGate.mayTrigger(.startDefine, state), !state.protection)
            XCTAssertEqual(ProtectionGate.shows(.defineMode, state), !state.protection)
        }
        for action in GateAction.allCases {
            XCTAssertTrue(ProtectionGate.mayTrigger(action, .normal), action.rawValue)
        }
    }

    func testPauseAndLockBlockOnlyTheirActions() {
        let paused = GateState(paused: true)
        XCTAssertFalse(ProtectionGate.mayTrigger(.acceptGoalSuggestion, paused))
        XCTAssertTrue(ProtectionGate.mayTrigger(.changeGoal, paused))
        let locked = GateState(goalLocked: true)
        XCTAssertFalse(ProtectionGate.mayTrigger(.acceptGoalSuggestion, locked))
        XCTAssertFalse(ProtectionGate.mayTrigger(.changeGoal, locked))
        XCTAssertTrue(ProtectionGate.mayTrigger(.enableBalance, locked))
    }

    // MARK: Gespeicherte Wahl gegen Schutzfall (Migration, Import)

    func testStoredChoicesAreOverriddenOnlyByProtection() {
        // Aus einer Sicherung „an“ übernommen: im Schutzfall wirkt es nicht, die Wahl bleibt aber gespeichert.
        XCTAssertFalse(ProtectionGate.balanceOn(stored: true, .protectionCase))
        XCTAssertFalse(ProtectionGate.badgesOn(stored: true, .protectionCase))
        XCTAssertFalse(ProtectionGate.weighReminderActive(stored: true, .protectionCase))
        XCTAssertTrue(ProtectionGate.balanceOn(stored: true, .normal))
        XCTAssertTrue(ProtectionGate.badgesOn(stored: true, .fewNumbersOnly))
        XCTAssertTrue(ProtectionGate.weighReminderActive(stored: true, .normal))
        XCTAssertFalse(ProtectionGate.balanceOn(stored: false, .normal))
        // Sperrbildschirm mit Zahlen nur nach Wahl und nie zahlenarm.
        XCTAssertFalse(ProtectionGate.lockScreenNumbers(stored: false, .normal))
        XCTAssertTrue(ProtectionGate.lockScreenNumbers(stored: true, .normal))
        XCTAssertFalse(ProtectionGate.lockScreenNumbers(stored: true, .fewNumbersOnly))
        XCTAssertFalse(ProtectionGate.lockScreenNumbers(stored: true, .protectionCase))
    }

    func testV4DefaultsAndMigration() {
        XCTAssertFalse(ProtectionDefaults.fewNumbers)
        XCTAssertFalse(ProtectionDefaults.balance)
        XCTAssertFalse(ProtectionDefaults.lockNumbers)
        XCTAssertFalse(ProtectionDefaults.mealReminders)
        XCTAssertFalse(ProtectionDefaults.weightReminder)
        XCTAssertFalse(ProtectionDefaults.waterGoal)
        XCTAssertFalse(ProtectionDefaults.stepGoal)
        XCTAssertFalse(ProtectionDefaults.checkNotifications)
        XCTAssertFalse(ProtectionDefaults.badgeNotifications)
        let suite = "ProtectionGateTests.\(UUID().uuidString)"
        guard let defaults = UserDefaults(suiteName: suite) else { return XCTFail("keine Ablage") }
        defer { defaults.removePersistentDomain(forName: suite) }
        // Nie gespeichert: Werkseinstellung.
        XCTAssertFalse(ProtectionDefaults.bool(ProtectionDefaults.balanceKey, default: ProtectionDefaults.balance,
                                               defaults: defaults))
        // Schon gewählt: bleibt (Migration).
        defaults.set(true, forKey: ProtectionDefaults.balanceKey)
        XCTAssertTrue(ProtectionDefaults.bool(ProtectionDefaults.balanceKey, default: ProtectionDefaults.balance,
                                              defaults: defaults))
        // Zahlenarm aus der Ablage fließt in den aktuellen Zustand.
        defaults.set(true, forKey: ProtectionDefaults.fewNumbersKey)
        XCTAssertTrue(GateState.current(plan: plan(), defaults: defaults).numberFree)
        XCTAssertTrue(GateState.current(plan: plan(ed: "yes"), defaults: defaults).protection)
    }

    func testEndingProtectionClearsBothFlags() {
        let protected = plan(ed: "yes", weight: "50")
        XCTAssertTrue(Protection(plan: protected).isActive)
        let ended = ProtectionGate.endingProtection(protected)
        XCTAssertFalse(Protection(plan: ended).isActive)
        XCTAssertEqual(ended.targetWeight, protected.targetWeight, "sonst ändert sich nichts")
    }

    // MARK: Eine Quelldatei (Schritt 0)

    func testRegistryIsUniqueAndHidesOpenFunctions() {
        let screenIDs = ScreenID.allCases.map(\.rawValue)
        XCTAssertEqual(Set(screenIDs).count, screenIDs.count)
        let ids = FunctionRoute.all.map(\.id)
        XCTAssertEqual(Set(ids).count, ids.count)
        for route in FunctionRoute.all {
            XCTAssertFalse(FunctionRoute.isOpen(route.id), "offene Funktion als Zeile: \(route.id)")
            XCTAssertNotEqual(route.status, .open, route.id)
            XCTAssertTrue(route.screen.isVisible, route.key)
        }
        // Entscheidung 30.11.2026: keine Funktion mehr „Entscheidung offen“ außer den Wegen d und dem Rezeptlink.
        XCTAssertFalse(FunctionRoute.isOpen("153"))
        XCTAssertTrue(FunctionRoute.isDecidedWithoutControl("153"), "Serien: im Kalender, ohne eigenen Schalter")
        XCTAssertTrue(FunctionRoute.isDecidedWithoutControl("119"))
        XCTAssertTrue(FunctionRoute.isLater("155"))
        XCTAssertFalse(FunctionRoute.all.contains { $0.id == "155" }, "später: keine Zeile")
        for id in ["121", "122"] {
            XCTAssertFalse(FunctionRoute.isOpen(id), id)
            XCTAssertTrue(FunctionRoute.all.contains { $0.id == id }, "sichtbarer Schalter: \(id)")
        }
        XCTAssertTrue(ScreenID.profileName.isVisible)
        XCTAssertTrue(ScreenID.logSettings.isVisible)
        // Jede Seite hat eine Bildschirm-ID, und eine ID führt zurück zur Seite.
        for page in SettingsPage.allCases where page != .program && page != .trackedMeasures {
            XCTAssertEqual(SettingsPage.page(for: page.screen), page, page.rawValue)
        }
    }

    func testSearchFollowsTheGate() {
        let normal = SettingsAudience()
        let protected = SettingsAudience(protection: true)
        XCTAssertTrue(SettingsIndex.search("zahlenarm", for: normal).contains { $0.key == "fewNumbers" }
                      || SettingsIndex.search("Fewer numbers", for: normal).contains { $0.key == "fewNumbers" })
        XCTAssertFalse(SettingsIndex.routes(in: .reminders, for: protected).contains { $0.key == "remWeight" })
        XCTAssertTrue(SettingsIndex.routes(in: .reminders, for: normal).contains { $0.key == "remWeight" })
        XCTAssertFalse(SettingsIndex.routes(in: .subscription, for: protected).contains { $0.key == "subscription" })
        XCTAssertTrue(SettingsIndex.routes(in: .weight, for: protected).contains { $0.key == "weighIn" })
    }

    // MARK: Direktlinks

    func testDeepLinksAreCheckedByTheGate() {
        func link(_ id: String) -> URL { URL(string: "\(GainWidget.Link.scheme)://open/\(id)")! }
        XCTAssertEqual(DeepLink.resolve(link("FS-ABG"), gate: .normal), .open(.weeklyCheck))
        XCTAssertEqual(DeepLink.resolve(link("FS-VB"), gate: .normal), .open(.energy))
        XCTAssertEqual(DeepLink.resolve(link("FS-VB"), gate: .protectionCase), .todayNeutral)
        XCTAssertEqual(DeepLink.resolve(link("FS-ABZ"), gate: .protectionCase), .todayNeutral)
        XCTAssertEqual(DeepLink.resolve(link("FS-NAE"), gate: .protectionCase), .todayNeutral)
        XCTAssertEqual(DeepLink.resolve(link("FS-NAE"), gate: .fewNumbersOnly), .open(.nutrients))
        // Profilname (Nr. 34) ist seit der Entscheidung vom 30.11.2026 gebaut und damit erreichbar.
        XCTAssertEqual(DeepLink.resolve(link("AD-NAME"), gate: .normal), .open(.profileName))
        XCTAssertEqual(DeepLink.resolve(link("GIBT-ES-NICHT"), gate: .normal), .todayNeutral)
        XCTAssertEqual(DeepLink.resolve(link("AD-ES"), gate: .protectionCase), .open(.edHelp), "Hilfe immer")
        for screen in ScreenID.allCases where screen.isVisible {
            guard let url = DeepLink.url(for: screen) else { return XCTFail(screen.rawValue) }
            XCTAssertEqual(DeepLink.resolve(url, gate: .normal), .open(screen), screen.rawValue)
        }
    }

    // MARK: Kopf „Mein Ziel“ (eine Hauptaktion je Zustand)

    func testPlanHeadStateHasOneActionInPriorityOrder() {
        XCTAssertEqual(PlanHeadState.make(protection: true, paused: true, locked: true, maintaining: true), .protection)
        XCTAssertEqual(PlanHeadState.make(protection: false, paused: true, locked: true, maintaining: true), .paused)
        XCTAssertEqual(PlanHeadState.make(protection: false, paused: false, locked: true, maintaining: true), .locked)
        XCTAssertEqual(PlanHeadState.make(protection: false, paused: false, locked: false, maintaining: true), .maintaining)
        XCTAssertEqual(PlanHeadState.make(protection: false, paused: false, locked: false, maintaining: false), .gaining)
        let keys: [String] = [PlanHeadState.gaining, .paused, .locked, .protection].map(\.actionKey)
        XCTAssertEqual(Set(keys).count, 4)
        for key in keys { XCTAssertNotEqual(T(key), key, key) }
    }

    // MARK: Ausgaben ohne Zahlen

    func testSiriWithoutNumbersCountsMealsOnly() {
        let values = GainWidgetValues(target: 2850, eaten: 900, low: 900, high: 900, hasEstimates: false,
                                      protein: 40, proteinTarget: 140)
        let none = CareRules.siriAnswer(values: values, state: .normal, display: .noNumbers, mealCount: 0)
        XCTAssertEqual(none, T("prot4.siri.none"))
        let two = CareRules.siriAnswer(values: values, state: .normal, display: .noNumbers, mealCount: 2)
        XCTAssertEqual(two, T("prot4.siri.meals", 2))
        for number in ["900", "2850", "2,850", "2.850"] { XCTAssertFalse(two.contains(number), two) }
        let gentle = CareRules.siriAnswer(values: values, state: .normal, display: .gentle)
        XCTAssertFalse(gentle.contains("2850"), gentle)
    }

    func testProgressDirectionInWords() {
        XCTAssertEqual(ProgressHeadline.directionWords(nil), T("prot4.prog.dir.unknown"))
        XCTAssertEqual(ProgressHeadline.directionWords(0.3), T("prot4.prog.dir.up"))
        XCTAssertEqual(ProgressHeadline.directionWords(-0.2), T("prot4.prog.dir.down"))
        XCTAssertEqual(ProgressHeadline.directionWords(0.01), T("prot4.prog.dir.flat"))
        XCTAssertEqual(ProgressArea.groups(for: .protectionCase), [.body, .everyday, .review, .journey])
        XCTAssertEqual(ProgressArea.groups(for: .fewNumbersOnly), ProgressArea.groups)
    }

    func testWeighInBasisDaysNameTheReason() {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        let start: Date = cal.date(from: DateComponents(year: 2026, month: 3, day: 2, hour: 9)) ?? .now
        let end: Date = cal.date(byAdding: .day, value: 2, to: start) ?? start
        let incompleteKey: String = DayCompleteness.dayKey(start, calendar: cal)
        let rows = WeighInBasis.days(mealDates: [start, end], incompleteDays: [incompleteKey],
                                     period: (start: start, end: end), calendar: cal)
        XCTAssertEqual(rows.map(\.status), [.counted, .notLogged, .incomplete], "neueste zuerst")
        // Ohne Abgleich: das Fenster bis heute, damit auch außerhalb der Abgleich-Woche ein Nachweis da ist.
        let period = WeighInBasis.period(check: nil, now: end, calendar: cal)
        XCTAssertEqual(period.end, end)
        XCTAssertLessThan(period.start, end)
    }
}
