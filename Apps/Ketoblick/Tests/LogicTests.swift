import XCTest
import PhotoCore
@testable import Ketoblick

/// Rechenregeln aus der Nachprüfung vom 28.12.2026 (N2 bis N9, K1 bis K9). Ohne Oberfläche und ohne Speicher.
final class LogicTests: XCTestCase {
    // MARK: Bausteine

    private func item(_ name: String = "Essen", grams: Double = 100, net: Double, label: String? = "none", portion: String? = "seen",
                      carbs: Double? = nil, polyols: Double? = nil, erythritol: Double? = nil, fiber: Double = 0, protein: Double = 0,
                      fat: Double = 0, kcal: Double = 0) -> KetoItem {
        var item = KetoItem(name: name, grams: grams, netCarbs: net, fiber: fiber, protein: protein, fat: fat, kcal: kcal, mainCarbSource: true)
        item.label = label
        item.portionFrom = portion
        item.labelCarbs = carbs
        item.sugarAlcohols = polyols
        item.erythritol = erythritol
        return item
    }

    private func dish(_ items: [KetoItem], confidence: String = "high", question: String = "", fromLabel: Bool = false, kind: String = "available",
                      swaps: [KetoSwap] = []) -> KetoAnalysis {
        let net = items.reduce(0.0) { $0 + $1.netCarbs }
        return KetoAnalysis(isFood: true, mealName: "Gericht", items: items,
                            total: KetoMacros(netCarbs: net, fiber: 0, protein: 0, fat: 0, kcal: 0), swaps: swaps, hiddenCarbs: [],
                            hiddenQuestion: question, fromLabel: fromLabel, ketoRating: "keto", confidence: confidence, note: "", labelKind: kind)
    }

    private func meal(_ date: Date = .now, _ net: Double, _ confidence: String = "manual", _ calendar: Calendar = .current) -> KetoMeal {
        KetoMeal(date: date, name: "x", macros: KetoMacros(netCarbs: net, fiber: 0, protein: 0, fat: 0, kcal: 0), confidence: confidence, calendar: calendar)
    }

    private func calendar(_ zone: String) throws -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: zone))
        return calendar
    }

    private func plan(_ changes: [String: String] = [:], keeping previous: KetoPlan? = nil, now: Date = .now) -> KetoPlan {
        var values = ["goal": "lose", "style": "strict", "sex": "female", "birthYear": "1985", "height": "168", "weight": "80",
                      "activity": "medium", "sglt2": "no", "insulin": "no", "pressure": "no", "kidney": "no", "pregnant": "no", "edHistory": "no"]
        for (key, value) in changes { values[key] = value }
        return KetoPlan.make(from: OnboardingAnswers(values: values), now: now, keeping: previous)
    }

    // MARK: N2 Beschreiben führt nie in die Kamera

    func testDescribedMealNeverReachesTheCamera() {
        var session = EntrySession()
        session.describe("Auflauf")
        XCTAssertEqual(session.text, "Auflauf")
        session.isWaiting = true
        session.describeAgain(problem: "Kein Netz")
        XCTAssertNil(session.text, "Zurück im Blatt wird nichts mehr mit dem alten Satz ausgewertet")
        XCTAssertEqual(session.draft, "Auflauf")
        XCTAssertEqual(session.problem, "Kein Netz")
        XCTAssertTrue(session.reopensSheet)
        XCTAssertFalse(session.isWaiting)
        session.startPhoto()
        XCTAssertNil(session.text, "Ein neues Foto geht ohne den Satz in die Anfrage")
        XCTAssertFalse(session.reopensSheet)
        session.describeAgain(problem: "Kein Netz")
        XCTAssertFalse(session.reopensSheet, "Nach einem Foto öffnet sich kein Blatt")
        XCTAssertNil(session.problem)
    }

    // MARK: N3 Etikett und Menge

    func testUnreadableLabelNeverFits() {
        let hidden = dish([item(net: 3, label: "unreadable")], confidence: "low").checked()
        XCTAssertTrue(hidden.isUnreadable, "Eigene Seite, zählt nicht")
        let check = KetoCheck(hidden, limit: 20)
        XCTAssertEqual(check.verdict, .open)
        XCTAssertEqual(check.openPoint, .label(0))
        XCTAssertFalse(check.canLog)
        XCTAssertEqual(check.total.netCarbs, 0, accuracy: 0.001, "Eine geratene Zahl zählt nicht mit")
    }

    func testLabelWithoutPrintedValueIsNotRead() {
        // „vom Etikett gelesen“, aber kein gedruckter Wert: 3 g geschätzt.
        let claimed = dish([item(net: 3, label: "read")], fromLabel: true).checked()
        XCTAssertEqual(claimed.items[0].label, "unreadable")
        XCTAssertFalse(claimed.fromLabel)
        // Ältere Antwort ohne die neuen Felder.
        XCTAssertTrue(dish([item(net: 3, label: nil, portion: nil)], fromLabel: true).checked().isUnreadable)
        // Echte 0 g (Olivenöl) bleiben gelesen.
        XCTAssertTrue(dish([item(net: 0, label: "read", carbs: 0)], fromLabel: true).checked().fromLabel)
        // Ohne Menge lässt sich nichts umrechnen.
        XCTAssertTrue(dish([item(grams: 0, net: 3, label: "read", carbs: 3)], fromLabel: true).checked().isUnreadable)
    }

    func testDoubtfulLabelNumberAsksFirst() {
        let label = dish([item(net: 14, label: "read", portion: "package", carbs: 14)], confidence: "low", fromLabel: true).checked()
        var check = KetoCheck(label, limit: 20)
        XCTAssertEqual(check.verdict, .open, "Früher: 13 bis 15 g, „Das passt rein“")
        XCTAssertEqual(check.openPoint, .number(0))
        XCTAssertEqual(check.certainty, "low")
        check.confirmedNumbers = [0]
        XCTAssertEqual(check.verdict, .fits)
        XCTAssertEqual(check.certainty, "label")
        XCTAssertEqual(check.range.high, 15)
    }

    func testGuessedPortionIsNeverSure() {
        // Nüsse: 30 g geraten, 100 g gegessen.
        let nuts = dish([item("Nüsse", grams: 30, net: 6, label: "read", portion: "guess", carbs: 6)], fromLabel: true).checked()
        var check = KetoCheck(nuts, limit: 15)
        XCTAssertEqual(check.verdict, .open)
        XCTAssertEqual(check.openPoint, .grams(0))
        XCTAssertNotEqual(check.certainty, "label", "Im Tagebuch bleibt das „≈“")
        check.analysis = check.analysis.with(grams: 100, at: 0)
        XCTAssertNil(check.openPoint)
        XCTAssertEqual(check.total.netCarbs, 20, accuracy: 0.001)
        XCTAssertEqual(check.verdict, .tight)
        // Fehlt die Angabe zur Herkunft der Menge, gilt sie beim Etikett als geraten.
        XCTAssertEqual(KetoCheck(dish([item(net: 6, label: "read", portion: nil, carbs: 6)], fromLabel: true).checked(), limit: 15).openPoint, .grams(0))
    }

    /// K10: 2,6 statt 26 g gelesen, bei 23 g Maltit. Früher „0 g, vom Etikett“ und „Das passt rein“.
    func testContradictoryLabelIsNeverZero() {
        let cases = [
            dish([item("Schokolade", grams: 50, net: 0, label: "read", portion: "package", carbs: 2.6, polyols: 23)], fromLabel: true),
            dish([item("Bar", grams: 50, net: 0, label: "read", portion: "package", carbs: 5, fiber: 12)], fromLabel: true, kind: "total"),
            dish([item("Erythrit-Keks", grams: 50, net: 0, label: "read", portion: "package", carbs: 3, erythritol: 20)], fromLabel: true)
        ]
        for answer in cases {
            let result = answer.checked()
            XCTAssertEqual(result.items[0].label, "conflict")
            XCTAssertFalse(result.fromLabel)
            XCTAssertTrue(result.isContradictory, "Eigene Seite „Bitte prüfen“")
            XCTAssertFalse(result.isUnreadable)
            XCTAssertFalse(result.isUsable, "Zählt nicht als Auswertung")
            XCTAssertNotNil(result.items[0].labelValues(kind: result.kind), "Beide Werte bleiben für die Anzeige da")
            let check = KetoCheck(result, limit: 20)
            XCTAssertEqual(check.openPoint, .conflict(0))
            XCTAssertEqual(check.verdict, .open)
            XCTAssertFalse(check.canLog)
            XCTAssertTrue(check.hasNoTotal)
        }
        // Neben einem Teller: erst prüfen, dann zählt der Rest.
        let mixed = dish([item("Salat", net: 4), item("Schokolade", grams: 50, net: 0, label: "read", carbs: 2.6, polyols: 23)]).checked()
        XCTAssertTrue(mixed.isUsable)
        var check = KetoCheck(mixed, limit: 20)
        XCTAssertEqual(check.openPoint, .conflict(1))
        XCTAssertFalse(check.canLog || check.hasNoTotal)
        check.excluded = [1]
        XCTAssertEqual(check.verdict, .fits)
        // Stimmige Etiketten bleiben gelesen, auch am Rand der Rundung.
        XCTAssertEqual(dish([item(net: 0, label: "read", carbs: 23, polyols: 23.4)]).checked().items[0].label, "read")
        XCTAssertEqual(dish([item(net: 0, label: "read", carbs: 5, fiber: 12)]).checked().items[0].label, "read", "Europa: Ballaststoffe stehen extra")
    }

    /// K10: Ein fehlender Wert kommt als „gelesen, 0“.
    func testZeroThatTheEnergyContradictsAsksFirst() {
        let chocolate = dish([item("Schokolade", net: 0, label: "read", portion: "package", carbs: 0, protein: 7, fat: 30, kcal: 540)], fromLabel: true).checked()
        var check = KetoCheck(chocolate, limit: 20)
        XCTAssertEqual(check.openPoint, .number(0))
        XCTAssertEqual(check.verdict, .open)
        XCTAssertFalse(check.canLog, "0 g lässt sich nicht nebenbei eintragen")
        XCTAssertTrue(check.hasNoTotal)
        check.confirmedNumbers = [0]
        XCTAssertEqual(check.verdict, .fits)
        XCTAssertTrue(check.canLog)
        let oil = dish([item("Olivenöl", grams: 10, net: 0, label: "read", portion: "stated", carbs: 0, fat: 10, kcal: 90)], fromLabel: true).checked()
        XCTAssertEqual(KetoCheck(oil, limit: 20).verdict, .fits, "Echte 0 g fragen nicht nach")
        let steak = dish([item("Steak", grams: 200, net: 0, label: "read", portion: "stated", carbs: 0, protein: 42, fat: 20, kcal: 350)], fromLabel: true).checked()
        XCTAssertEqual(KetoCheck(steak, limit: 20).verdict, .fits)
    }

    /// K14: Essen ohne Bestandteile ist keine Angabe.
    func testNoItemsIsNoValue() {
        let empty = dish([]).checked()
        XCTAssertTrue(empty.isEmpty)
        XCTAssertFalse(empty.isUsable || empty.isUnreadable || empty.isContradictory)
        for limit in [20, nil] as [Double?] {
            let check = KetoCheck(empty, limit: limit)
            XCTAssertEqual(check.verdict, .open)
            XCTAssertEqual(check.openPoint, .nothing)
            XCTAssertFalse(check.canLog)
        }
        // Alles abgewählt: ebenso.
        var check = KetoCheck(dish([item("Brot", net: 30)]).checked(), limit: 20)
        check.excluded = [0]
        XCTAssertEqual(check.verdict, .open)
        XCTAssertFalse(check.canLog)
        XCTAssertTrue(check.hasNoTotal)
    }

    func testPlateAndPackageAreJudgedOnTheirOwn() {
        let mixed = dish([item("Salat", net: 4), item("Riegel", grams: 40, net: 3, label: "unreadable")]).checked()
        var check = KetoCheck(mixed, limit: 20)
        XCTAssertFalse(mixed.isUnreadable)
        XCTAssertEqual(check.openPoint, .label(1))
        XCTAssertEqual(check.verdict, .open)
        check.excluded = [1]
        XCTAssertEqual(check.verdict, .fits)
        XCTAssertEqual(check.total.netCarbs, 4, accuracy: 0.001)
        // Teller und gelesene Packung zusammen: Das Ganze bleibt eine Schätzung.
        let read = dish([item("Salat", net: 4), item("Riegel", grams: 40, net: 3, label: "read", portion: "package", carbs: 3)]).checked()
        XCTAssertEqual(KetoCheck(read, limit: 20).certainty, "high")
    }

    func testRoughEstimateAsksForTheDish() {
        var check = KetoCheck(dish([item("Auflauf", net: 5)], confidence: "low").checked(), limit: 30)
        XCTAssertEqual(check.openPoint, .dish)
        XCTAssertEqual(check.verdict, .open)
        check.confirmedDish = true
        XCTAssertEqual(check.verdict, .fits)
        XCTAssertEqual(check.certainty, "low", "Die Spanne bleibt breit")
    }

    func testChangingTheAmountAlsoChangesTheSwap() {
        let swap = KetoSwap(item: "Reis", swapTo: "Blumenkohlreis", newNetCarbs: 4, reason: "")
        let analysis = dish([item("Reis", grams: 100, net: 28, portion: "guess")], swaps: [swap]).with(grams: 200, at: 0)
        XCTAssertEqual(analysis.items[0].netCarbs, 56, accuracy: 0.001)
        XCTAssertEqual(analysis.swaps[0].newNetCarbs, 8, accuracy: 0.001)
    }

    // MARK: N4 Zuckeralkohole

    func testSugarAlcoholRule() {
        func net(_ carbs: Double, _ polyols: Double, _ erythritol: Double = 0) -> Double {
            LabelValues(kind: .available, carbs: carbs, sugarAlcohols: polyols, erythritol: erythritol).net
        }
        XCTAssertEqual(net(22, 19, 19), 3, accuracy: 0.001, "Nur Erythrit: ganz")
        XCTAssertEqual(net(26, 23), 14.5, accuracy: 0.001, "Maltit: zur Hälfte, früher 3 g")
        XCTAssertEqual(net(20, 18, 10), 6, accuracy: 0.001, "Gemischt")
        XCTAssertEqual(net(12, 5), 9.5, accuracy: 0.001, "Nur „Polyole“: zur Hälfte")
        XCTAssertEqual(LabelValues(kind: .total, carbs: 20, fiber: 5, allulose: 10).net, 5, accuracy: 0.001)
        XCTAssertEqual(LabelValues(kind: .available, carbs: 20, fiber: 5, allulose: 10).net, 20, accuracy: 0.001)
    }

    func testAppRecalculatesOldAnswersFromTheService() {
        // Der Vermittler mit der alten Regel meldet 3 g für die zuckerfreie Schokolade.
        let old = dish([item("Schokolade", grams: 50, net: 3, label: "read", portion: "package", carbs: 26, polyols: 23)], fromLabel: true).checked()
        XCTAssertEqual(old.items[0].netCarbs, 14.5, accuracy: 0.001)
        XCTAssertNotEqual(KetoCheck(old, limit: 14).verdict, .fits)
        XCTAssertTrue(old.items[0].labelValues(kind: .available)?.isReduced ?? false, "Der Rechenweg wird gezeigt")
    }

    // MARK: N5 Offene Nachfrage

    func testOpenQuestionNeverFits() {
        let wings = dish([item("Hähnchenflügel", net: 9)], question: "War die Soße gesüßt?").checked()
        var check = KetoCheck(wings, limit: 20)
        XCTAssertNil(check.extra, "Nichts vorgewählt")
        XCTAssertEqual(check.openPoint, .hidden)
        XCTAssertEqual(check.verdict, .open, "Früher: „Das passt rein“")
        check.extra = 0
        XCTAssertEqual(check.verdict, .fits)
        check.extra = 20
        XCTAssertEqual(check.verdict, .tight)
    }

    func testOpenQuestionDoesNotHideTooMuch() {
        let swap = KetoSwap(item: "Pasta", swapTo: "Zucchininudeln", newNetCarbs: 5, reason: "")
        let pasta = dish([item("Pasta", net: 60), item("Soße", net: 4)], question: "War die Soße gesüßt?", swaps: [swap]).checked()
        let check = KetoCheck(pasta, limit: 20)
        XCTAssertEqual(check.verdict, .over)
        let fix = check.fix
        XCTAssertEqual(fix, KetoCheck.Fix(applied: [0], excluded: [], portion: 1))
        XCTAssertEqual(fix.map { check.doing($0).verdict }, .open, "Der Schritt verspricht nichts, solange die Frage offen ist")
    }

    /// Zufällige Ergebnisse: Ein sicheres Urteil gibt es nie mit offener Frage und nie über der Grenze.
    func testNoSureVerdictWithAnOpenPoint() {
        var seed: UInt64 = 7
        func roll(_ count: Int) -> Int {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            return Int((seed >> 33) % UInt64(count))
        }
        var sure = 0
        for _ in 0..<4000 {
            let items = (0...roll(3)).map { index in
                item("T\(index)", grams: Double(roll(200)), net: Double(roll(25)), label: ["none", "read", "unreadable", nil][roll(4)],
                     portion: ["seen", "package", "stated", "guess", nil][roll(5)], carbs: roll(3) == 0 ? nil : Double(roll(30)))
            }
            let analysis = dish(items, confidence: ["low", "medium", "high"][roll(3)], question: roll(2) == 0 ? "" : "Soße?", fromLabel: roll(3) == 0)
            var check = KetoCheck(analysis.checked(), limit: 20)
            check.extra = [nil, 0, 5][roll(3)]
            check.confirmedDish = roll(2) == 0
            check.confirmedNumbers = roll(2) == 0 ? [] : [0, 1, 2, 3]
            if check.verdict == .fits || check.verdict == .likely {
                sure += 1
                XCTAssertNil(check.openPoint)
                XCTAssertTrue(check.total.netCarbs <= 20.5)
            }
            if check.certainty == "label" { XCTAssertTrue(check.eatenItems.allSatisfy { $0.label == "read" }) }
        }
        XCTAssertTrue(sure > 100, "Der Test sieht auch klare Fälle")
    }

    /// 30 feste Fälle: Urteil, Spanne und Rest widersprechen sich nie.
    func testVerdictRangeAndRestNeverContradict() {
        let limit = 30.0
        var seen: Set<KetoCheck.Verdict> = []
        for (index, net) in [2.0, 9, 12, 18, 29, 31, 40, 44, 55, 70].enumerated() {
            for before in [0.0, 8, 20] {
                let confidence = ["high", "medium", "low"][index % 3]
                let eaten = before > 0 ? [meal(.now, before)] : []
                var check = KetoCheck(dish([item(net: net)], confidence: confidence).checked(), eaten: eaten, limit: limit)
                check.confirmedDish = true
                let verdict = check.verdict
                seen.insert(verdict)
                let day = check.before + check.total.netCarbs
                let rest: Double = limit - day
                let name = "\(net) nach \(before)"
                XCTAssertNil(check.openPoint, name)
                XCTAssertTrue(check.range.low <= check.total.netCarbs && check.total.netCarbs <= check.range.high, name)
                switch verdict {
                case .fits:
                    XCTAssertTrue(check.dayHigh <= limit + 0.5 && rest >= -0.5, name)
                case .likely:
                    XCTAssertTrue(check.dayHigh > limit + 0.5 && rest >= -0.5, name)
                case .tight, .over:
                    XCTAssertTrue(check.dayHigh > limit && rest < -0.5 && check.isOver, name)
                case .open, .diary:
                    XCTFail(name)
                }
            }
        }
        XCTAssertEqual(seen, [.fits, .likely, .tight, .over], "Alle vier Urteile kommen vor")
    }

    // MARK: N6 bis N8 Schutz

    func testMedicationQuestionsLeadToCautions() {
        XCTAssertFalse(plan().hasCaution)
        for answer in ["yes", "unsure"] {
            let sglt2 = plan(["sglt2": answer])
            XCTAssertTrue(sglt2.sglt2Caution && sglt2.hasCaution)
            XCTAssertFalse(sglt2.insulinCaution || sglt2.pressureCaution, "Auch ohne Diabetes")
            let kidney = plan(["kidney": answer])
            XCTAssertTrue(kidney.kidneyCaution)
            XCTAssertNil(kidney.shownProtein, "Kein Eiweiß-Richtwert bei Nierenkrankheit")
        }
        XCTAssertNotNil(plan().shownProtein)
    }

    func testPregnancyHasNoLimitAndNoVerdict() {
        let pregnant = plan(["pregnant": "yes"])
        XCTAssertNil(pregnant.limit)
        XCTAssertFalse(pregnant.showsRewards)
        let check = KetoCheck(dish([item(net: 175)]).checked(), limit: pregnant.limit, allowsLess: pregnant.allowsLess)
        XCTAssertEqual(check.verdict, .diary, "175 g sind nie „mehr als geplant“")
        XCTAssertFalse(check.isOver)
        XCTAssertNil(check.fix)
        // Auch im Verlauf kein Urteil, und keine Etappe.
        let now = Date.now
        let meals = (1...6).map { meal(now.addingTimeInterval(-86_400 * Double($0)), 175) }
        let open = BudgetHistory(always: nil)
        XCTAssertEqual(KetoStats.weekResult(meals, limits: open, now: now).finished, 0)
        XCTAssertEqual(KetoStats.greenDays(meals, limits: open, now: now), 0)
        XCTAssertEqual(KetoStats.greenStreak(meals, limits: open, now: now), 0)
        XCTAssertFalse(KetoStats.days(meals, limits: open, now: now).contains { $0.isJudged })
    }

    func testNoAdviceToEatLessWithACaution() {
        for caution in [["edHistory": "yes"], ["insulin": "yes"], ["pressure": "yes"], ["sglt2": "yes"], ["weight": "48"], ["kidney": "yes"]] {
            let own = plan(caution)
            XCTAssertFalse(own.allowsLess, "\(caution)")
            // Ohne Schutz-Hinweis hieße der Rat „Reis weglassen“ oder „halbe Portion“.
            let rice = dish([item("Reis", net: 24), item("Huhn", net: 1)]).checked()
            XCTAssertNil(KetoCheck(rice, limit: 20, allowsLess: own.allowsLess).fix)
            XCTAssertNotNil(KetoCheck(rice, limit: 20).fix)
        }
        XCTAssertFalse(plan(["edHistory": "yes"]).showsRewards, "Keine Serien und Abzeichen")
    }

    /// K11 und M1: Mit SGLT2-Hemmern und Insulin kein Defizit, keine Serien, kein Ansporn. Blutdruckmittel allein: nur der Hinweis.
    func testRiskyMedicationSwitchesOffDeficitAndRewards() {
        let plain = plan()
        XCTAssertTrue(plain.hasDeficit && plain.showsRewards)
        for answer in ["yes", "unsure"] {
            for question in ["insulin", "sglt2"] {
                let own = plan([question: answer])
                XCTAssertFalse(own.hasDeficit, "\(question) \(answer)")
                XCTAssertEqual(own.kcalTarget, plain.kcalTarget + 400, accuracy: 10.001, "\(question) \(answer): Bedarf ohne Abzug")
                XCTAssertFalse(own.showsRewards, "\(question) \(answer)")
                XCTAssertTrue(own.hasCaution, "Die Warnung bleibt")
                XCTAssertNil(own.limit)
            }
            let pressure = plan(["pressure": answer])
            XCTAssertTrue(pressure.hasDeficit && pressure.showsRewards)
            XCTAssertEqual(pressure.kcalTarget, plain.kcalTarget)
            XCTAssertEqual(pressure.limit, 20)
            XCTAssertTrue(pressure.hasCaution && !pressure.allowsLess, "Hinweis bleibt, kein Rat zum Weglassen")
        }
        XCTAssertTrue(plan(["kidney": "yes"]).showsRewards, "Nieren: nur kein Eiweiß-Richtwert")
    }

    // MARK: M1 Strengste Grenze bei SGLT2-Hemmern und Insulin

    /// Jede Kombination der Antworten an jedem Ort, an dem eine Grenze, ein Urteil oder ein Tausch stehen könnte.
    /// Ein Widget hat die App nicht; die festen Mitteilungstexte prüft `NachpruefungTests`.
    func testEveryCombinationOfMedicationAtEveryPlace() {
        let now = Date.now
        let meals = (1...6).map { meal(now.addingTimeInterval(-86_400 * Double($0)), $0.isMultiple(of: 2) ? 10 : 60) }
        let swap = KetoSwap(item: "Brot", swapTo: "Salat", newNetCarbs: 1, reason: "")
        var seen = 0
        // `nil` = Frage nie gestellt; „meds“ = alte Sammelfrage.
        let answers: [String?] = ["no", "yes", "unsure", nil]
        for sglt2 in answers { for insulin in answers + ["other"] { for pressure in answers { for old in ["no", "yes", "unsure", nil] as [String?] {
            for pregnant in ["no", "yes"] { for style in ["strict", "lowcarb"] { for agreed in [nil, 120] as [Double?] { for own in [nil, 15] as [Double?] {
                var values = ["goal": "lose", "style": style, "sex": "female", "birthYear": "1985", "height": "168", "weight": "80",
                              "activity": "medium", "kidney": "no", "pregnant": pregnant, "edHistory": "no"]
                values["sglt2"] = sglt2
                values["insulin"] = insulin
                values["pressure"] = pressure
                values["meds"] = old
                var plan = KetoPlan.make(from: OnboardingAnswers(values: values))
                plan.practiceLimit = agreed
                if let own {
                    plan.netCarbBudget = own
                    plan.ownBudget = true
                }
                // Nach erneutem Fragebogen gilt dasselbe.
                for plan in [plan, KetoPlan.make(from: OnboardingAnswers(values: values), keeping: plan)] {
                    seen += 1
                    let place = "sglt2 \(sglt2 ?? "-"), insulin \(insulin ?? "-"), pressure \(pressure ?? "-"), meds \(old ?? "-"), \(pregnant), \(style)"
                    // Erwartung, unabhängig vom Plan formuliert.
                    let takesInsulin = insulin.map { $0 != "no" && $0 != "other" }
                    let isAsked = (insulin != nil && pressure != nil) || old == "no"
                    let isDiary = sglt2 != "no" || !isAsked || pregnant == "yes" || (takesInsulin == true && agreed == nil)
                    let expected: Double? = isDiary ? nil : takesInsulin == true ? agreed : own ?? (style == "strict" ? 20 : 100)
                    XCTAssertEqual(plan.limit, expected, place)
                    let isRisky = sglt2 != "no" || !isAsked || takesInsulin == true

                    // Ergebnis: ein kleiner Salat und ein Brot.
                    for net in [3.0, 60] {
                        let answer = dish([item("Brot", net: net)], swaps: [swap]).checked(allowsSwaps: plan.allowsSwaps)
                        let check = KetoCheck(answer, limit: plan.limit, allowsLess: plan.allowsLess)
                        if isDiary {
                            XCTAssertEqual(check.verdict, .diary, place)
                            XCTAssertFalse(check.isOver, place)
                            XCTAssertNil(check.fix, place)
                        }
                        if isDiary || isRisky { XCTAssertTrue(answer.swaps.isEmpty, "Kein Tausch: \(place)") } else { XCTAssertEqual(answer.swaps.count, 1, place) }
                    }
                    // Tagebuch: „Heute“ und Verlauf.
                    for net in [0.0, 12, 90] {
                        let key = DayHeadline.key(net: net, limit: plan.limit, isEmpty: net == 0)
                        if isDiary { XCTAssertEqual(key, net == 0 ? "box.empty" : "box.diary", place) }
                    }
                    let history = BudgetHistory(always: plan.limit)
                    XCTAssertEqual(KetoStats.days(meals, limits: history, now: now).contains { $0.isJudged }, !isDiary, place)
                    if isDiary {
                        XCTAssertEqual(KetoStats.weekResult(meals, limits: history, now: now).finished, 0, place)
                        XCTAssertEqual(KetoStats.greenDays(meals, limits: history, now: now), 0, place)
                    }
                    if isRisky || isDiary {
                        XCTAssertFalse(plan.showsRewards, "Serien, Abzeichen, Lob: \(place)")
                        XCTAssertFalse(plan.hasDeficit, place)
                        XCTAssertNil(plan.shownFat, place)
                        XCTAssertNil(plan.shownProtein, place)
                    } else {
                        XCTAssertTrue(plan.showsRewards && plan.hasDeficit, "Blutdruckmittel allein: \(place)")
                    }
                    // Anfrage an die KI.
                    let sent = KetoPlan.requestContext(plan: plan, remaining: 12)
                    XCTAssertEqual(sent["remaining_net_carbs"] == nil, isDiary, place)
                    XCTAssertEqual(sent["style"] == nil, isDiary || isRisky, place)
                    XCTAssertFalse(sent.keys.contains { ["sglt2", "insulin", "pressure", "meds"].contains($0) }, place)
                    // Hinweis unter der Dose.
                    if isRisky || insulin == "other" || pressure == "yes" || pressure == "unsure" { XCTAssertTrue(plan.hasCaution && !plan.allowsLess, place) }
                    XCTAssertEqual(plan.otherDiabetesCaution, insulin == "other", place)
                    // M3: Dosis-Satz bei Insulin, „weiß nicht“ und offener Frage.
                    if takesInsulin == true || !isAsked { XCTAssertTrue(plan.showsDoseWarning, place) }
                    if takesInsulin == false, sglt2 != nil, isAsked { XCTAssertFalse(plan.showsDoseWarning, place) }
                    // K22: Karte auf „Heute“ und im Plan (nur mit `hasCaution`), Tabelle in jeder Zeile.
                    if plan.showsDoseWarning { XCTAssertTrue(plan.hasCaution, place) }
                    let rows = KetoExport.csv(meals: Array(meals.prefix(2)), plan: plan, doseText: "KEINE DOSIS").split(separator: "\n")
                    XCTAssertEqual(rows.dropFirst().filter { $0.hasSuffix(";\"KEINE DOSIS\"") }.count, plan.showsDoseWarning ? 2 : 0, place)
                    XCTAssertEqual(rows[0].hasSuffix(";note"), plan.showsDoseWarning, place)
                    // K23: Eine offene Seite „Etappen“ schließt sich ohne Belohnungen.
                    XCTAssertEqual(HistoryPage.open([.journey], showsRewards: plan.showsRewards), isDiary || isRisky ? [] : [.journey], place)
                    XCTAssertEqual(HistoryPage.open([.month], showsRewards: plan.showsRewards), [.month], place)
                    // M2: Bezahlseite und Analyse-Schritte versprechen nur, was es gibt.
                    let page = PaywallText(plan: plan)
                    let promises = !isDiary && !isRisky
                    XCTAssertEqual(page.showsSwapExample, promises, place)
                    for key in ["paywall.title", "paywall.what", "paywall.example.fits", "paywall.example.less", "paywall.example.a11y"] {
                        XCTAssertEqual(page.all.contains(key), promises, "\(key): \(place)")
                    }
                    XCTAssertEqual(ScanSteps.keys(plan: plan).contains("scan.step.4"), promises, place)
                }
            } } } }
        } } } }
        XCTAssertEqual(seen, 320 * 16 * 2)
        // Export: nur, was gegessen wurde. Er kennt weder Grenze noch Urteil.
        let head = KetoExport.csv(meals: meals).split(separator: "\n")[0]
        for word in ["limit", "budget", "level", "fits", "swap"] { XCTAssertFalse(head.contains(word), word) }
    }

    func testOldCollectiveAnswerIsAskedAgain() throws {
        // So liegt ein Plan aus der alten Fassung auf dem iPhone: ohne die neuen Felder.
        var json = try XCTUnwrap(try JSONSerialization.jsonObject(with: JSONEncoder().encode(plan(["style": "strict"]))) as? [String: Any])
        json["insulin"] = nil
        json["pressure"] = nil
        json["medsCaution"] = true
        let old = try JSONDecoder().decode(KetoPlan.self, from: JSONSerialization.data(withJSONObject: json))
        XCTAssertTrue(old.needsMedsAnswers && old.hasCaution)
        XCTAssertNil(old.limit)
        XCTAssertFalse(old.showsRewards || old.allowsSwaps || old.hasDeficit)
        // Nur Blutdruck: alles wie bei anderen, auch das Defizit zählt genau einmal.
        let only = ["sglt2": "no", "insulin": "no", "pressure": "yes"]
        for stored in [[:], ["weight": "80", "height": "168", "sex": "female", "birthYear": "1985", "goal": "lose", "style": "strict",
                             "activity": "medium", "meds": "yes"]] as [[String: String]] {
            let answered = old.answering(only, stored: OnboardingAnswers(values: stored))
            XCTAssertFalse(answered.needsMedsAnswers)
            XCTAssertEqual(answered.limit, 20)
            XCTAssertEqual(answered.kcalTarget, plan().kcalTarget, accuracy: 20)
            XCTAssertEqual(answered.startDate, old.startDate)
        }
        let insulin = old.answering(["sglt2": "no", "insulin": "unsure", "pressure": "no"], stored: OnboardingAnswers())
        XCTAssertNil(insulin.limit)
        XCTAssertTrue(insulin.allowsLimit)
        // Mit „Nein“ auf die Sammelfrage fehlt nichts; ohne die SGLT2-Frage schon.
        json["medsCaution"] = false
        XCTAssertFalse(try JSONDecoder().decode(KetoPlan.self, from: JSONSerialization.data(withJSONObject: json)).needsMedsAnswers)
        json["sglt2"] = nil
        XCTAssertNil(try JSONDecoder().decode(KetoPlan.self, from: JSONSerialization.data(withJSONObject: json)).limit)
    }

    func testLimitWithInsulinOnlyFromThePractice() {
        var own = plan(["insulin": "yes"])
        XCTAssertNil(own.limit)
        own.practiceLimit = 130
        XCTAssertEqual(own.limit, 130)
        XCTAssertEqual(plan(["insulin": "yes"], keeping: own).limit, 130, "Bleibt nach erneutem Fragebogen")
        XCTAssertEqual(plan(keeping: own).limit, 20, "Ohne Insulin gilt der Wert nicht weiter")
        XCTAssertNil(plan(["insulin": "yes", "sglt2": "unsure"], keeping: own).limit, "SGLT2-Hemmer gehen vor")
        XCTAssertEqual(KetoPlan.practiceValue("130"), 130)
        XCTAssertEqual(KetoPlan.practiceValue("129,6 g"), 130)
        for text in ["", "0", "19", "401", "viel"] { XCTAssertNil(KetoPlan.practiceValue(text), text) }
    }

    /// Nach der letzten Schutzfrage kommt gleich der Plan: Er zeigt die Dose mit Zahl oder das Tagebuch ohne Grenze, auch ohne Angaben zum Körper.
    func testPlanIsADiaryExactlyWhenProtectionNeedsIt() {
        let cases: [([String: String], Bool)] = [
            ([:], false), (["sglt2": "yes"], true), (["sglt2": "unsure"], true), (["insulin": "yes"], true), (["insulin": "unsure"], true),
            (["insulin": "other"], false), (["pressure": "yes"], false), (["pregnant": "yes"], true), (["pregnant": "yes", "sex": "male"], true)
        ]
        for (changes, isDiary) in cases {
            var values = ["style": "strict", "sglt2": "no", "insulin": "no", "pressure": "no", "pregnant": "no"]
            for (key, value) in changes { values[key] = value }
            XCTAssertEqual(KetoPlan.make(from: OnboardingAnswers(values: values)).limit == nil, isDiary, "\(changes)")
        }
        for region in ["DE", "US", "CA", "GB", "ES", "??"] { XCTAssertTrue(MedNames.sglt2(region: region).contains("Jardiance"), region) }
        XCTAssertTrue(MedNames.sglt2(region: "US").contains("Farxiga") && MedNames.sglt2(region: "DE").contains("Forxiga"))
        // K20: Kombi-Mittel in jedem Land.
        for region in ["DE", "AT", "FR", "IT", "ES", "PT", "NL", "PL", "GB", "US", "CA", "??"] {
            let names = MedNames.combined(region: region)
            XCTAssertTrue(names.contains("Xigduo") && names.contains("Synjardy"), region)
        }
        // K25: In der Schweiz heißt Synjardy „Jardiance Met“.
        XCTAssertEqual(MedNames.combined(region: "CH"), "Xigduo, Jardiance Met")
        XCTAssertTrue(MedNames.combined(region: "PL").contains("Diaflix Combo"))
        // K24: Spritzen mit Insulin und GLP-1 zugleich.
        for region in ["DE", "AT", "CH", "FR", "IT", "ES", "PT", "NL", "PL", "GB", "US", "CA", "??"] {
            let first = ["US", "CA"].contains(region) ? "Soliqua" : "Suliqua"
            XCTAssertEqual(MedNames.insulinCombined(region: region), first + ", Xultophy", region)
        }
    }

    /// K18: Unter 50 g fragt die App nach, bevor der Wert gilt.
    func testSmallPracticeValueNeedsAYes() {
        XCTAssertEqual(KetoPlan.practiceEntry("20"), .confirm(20))
        XCTAssertEqual(KetoPlan.practiceEntry("49"), .confirm(49))
        XCTAssertEqual(KetoPlan.practiceEntry("50"), .accepted(50))
        XCTAssertEqual(KetoPlan.practiceEntry("130"), .accepted(130))
        for text in ["", "19", "401", "abc"] { XCTAssertEqual(KetoPlan.practiceEntry(text), .invalid, text) }
    }

    /// K19: Metformin oder GLP-1-Spritze: ein Hinweis, sonst bleibt alles.
    func testOtherDiabetesMedicineOnlyShowsAHint() {
        let other = plan(["insulin": "other"]), none = plan([:])
        XCTAssertTrue(other.otherDiabetesCaution && other.hasCaution)
        XCTAssertFalse(other.insulinCaution || other.needsMedsAnswers || other.showsDoseWarning)
        XCTAssertEqual(other.limit, none.limit)
        XCTAssertTrue(other.allowsSwaps && other.showsRewards)
        XCTAssertFalse(none.otherDiabetesCaution)
    }

    /// K21: Die Seite unter „Ich“ beginnt mit den gespeicherten Antworten, und jede Änderung wirkt.
    func testMedicationCanBeChangedLater() {
        func values(_ sglt2: String, _ insulin: String, _ pressure: String) -> [String: String] { ["sglt2": sglt2, "insulin": insulin, "pressure": pressure] }
        for sglt2 in ["no", "yes", "unsure"] { for insulin in ["no", "other", "yes", "unsure"] { for pressure in ["no", "yes", "unsure"] {
            let meds = values(sglt2, insulin, pressure)
            let old = plan(meds)
            XCTAssertEqual(old.medsAnswers(stored: OnboardingAnswers(values: meds)), meds, "Vorbelegt")
            // Fragebogen nicht mehr da: „weiß nicht“ steht dann als „Ja“, nie als „Nein“.
            let rebuilt = old.medsAnswers(stored: OnboardingAnswers())
            XCTAssertEqual(plan(rebuilt).limit, old.limit)
            XCTAssertEqual(rebuilt["insulin"], insulin == "unsure" ? "yes" : insulin)
            for next in ["no", "other", "yes", "unsure"] {
                let new = old.answering(values(sglt2, next, pressure), stored: OnboardingAnswers(values: meds))
                XCTAssertEqual(new.insulinCaution, next == "yes" || next == "unsure")
                XCTAssertEqual(new.otherDiabetesCaution, next == "other")
                XCTAssertEqual(new.sglt2Caution, sglt2 != "no")
            }
        } } }
        XCTAssertTrue(plan(["sglt2": "yes"]).answering(values("no", "no", "no"), stored: OnboardingAnswers()).allowsSwaps)
        var unasked = plan([:])
        unasked.sglt2 = nil
        XCTAssertNil(unasked.medsAnswers(stored: OnboardingAnswers())["sglt2"], "Offene Frage bleibt offen")
    }

    /// K15: Schnaps und trockener Wein haben Kalorien aus Alkohol.
    func testRealZeroInAlcoholDoesNotAsk() {
        func asks(_ name: String, _ grams: Double, _ kcal: Double) -> Bool {
            let answer = dish([item(name, grams: grams, net: 0, label: "read", portion: "stated", carbs: 0, kcal: kcal)], fromLabel: true).checked()
            return KetoCheck(answer, limit: 20).openPoint != nil
        }
        for (name, grams, kcal) in [("Wodka", 40.0, 92.0), ("London Dry Gin", 40, 96), ("Whisky, 4 cl", 40, 95), ("Trockener Rotwein", 150, 110),
                                    ("Dry white wine", 150, 105), ("vin blanc sec", 150, 105), ("vino tinto seco", 150, 110)] {
            XCTAssertFalse(asks(name, grams, kcal), name)
        }
        for (name, grams, kcal) in [("Gin Tonic", 250.0, 180.0), ("Cola-Rum", 250, 200), ("Eierlikör", 40, 110), ("Lieblicher Weißwein", 150, 130),
                                    ("Halbtrockener Weißwein", 150, 120), ("vin demi-sec", 150, 120), ("Schokolade", 40, 220), ("Bier", 500, 210)] {
            XCTAssertTrue(asks(name, grams, kcal), name)
        }
    }

    /// K16: US-Werte sind auf ganze Gramm gerundet; und ohne Wert nennt das Blatt immer den Grund.
    func testRoundedLabelsAndReasons() {
        let bar = item("Bar", grams: 50, net: 0, label: "read", portion: "package", carbs: 22, erythritol: 9, fiber: 14)
        XCTAssertEqual(dish([bar], kind: "total").checked().items[0].label, "read", "1 g Rundung")
        XCTAssertFalse(LabelValues(kind: .total, carbs: 22, fiber: 16, erythritol: 9).isPlausible(), "3 g sind mehr als Rundung")
        XCTAssertFalse(LabelValues(kind: .available, carbs: 22, erythritol: 23).isPlausible(), "Europa: Zehntelgramm")
        XCTAssertFalse(LabelValues(kind: .total, carbs: 22, fiber: 23).isPlausible(perServing: false))
        var entry = LabelEntry(region: "US")
        XCTAssertEqual(entry.problem, .carbs)
        entry.carbs = "22"
        XCTAssertNil(entry.problem)
        entry.fiber = "23"
        XCTAssertNil(entry.problem)
        entry.fiber = "25"
        XCTAssertEqual(entry.problem, .conflict)
        entry.fiber = "x"
        XCTAssertEqual(entry.problem, .number)
        entry.fiber = ""
        entry.portions = "0"
        XCTAssertEqual(entry.problem, .portions)
        entry.basis = .per100
        XCTAssertEqual(entry.problem, .amount)
        entry.grams = "50"
        entry.carbs = "120"
        XCTAssertEqual(entry.problem, .over100)
        // Ein Grund genau dann, wenn es keinen Wert gibt.
        let texts = ["", "0", "3", "40", "101", "x"]
        for basis in LabelEntry.Basis.allCases { for carbs in texts { for fiber in texts { for polyols in texts { for amount in texts {
            var entry = LabelEntry(region: "US")
            entry.basis = basis
            entry.carbs = carbs
            entry.fiber = fiber
            entry.sugarAlcohols = polyols
            entry.grams = amount
            entry.portions = amount
            XCTAssertEqual(entry.problem == nil, entry.net != nil, "\(entry)")
        } } } } }
    }

    // MARK: N9 Selbst eintragen

    func testDecimalInput() {
        XCTAssertEqual(GramText.parse("4,5"), 4.5)
        XCTAssertEqual(GramText.parse("4.5"), 4.5)
        XCTAssertEqual(GramText.parse(" 0,4 g"), 0.4)
        XCTAssertEqual(GramText.parse("<0,5"), 0.5, "„weniger als 0,5“ ist nicht 0")
        for text in ["", "abc", "1,2,3", "-4", "."] { XCTAssertNil(GramText.parse(text), text) }
        XCTAssertEqual(GramText.text(4.5, locale: Locale(identifier: "de_DE")), "4,5")
    }

    func testLabelPer100GramsNeedsTheAmount() {
        var entry = LabelEntry(region: "DE")
        XCTAssertEqual(entry.basis, .per100)
        entry.carbs = "12,5"
        XCTAssertNil(entry.net, "Ohne Menge kein Wert")
        entry.grams = "30"
        XCTAssertEqual(entry.net, 3.8)
        entry.carbs = "120"
        XCTAssertNil(entry.net, "Mehr als 100 g je 100 g gibt es nicht")
        entry.carbs = "vier"
        XCTAssertNil(entry.net)
    }

    func testLabelByHandMatchesThePhoto() {
        var bar = LabelEntry(region: "DE")
        bar.basis = .perPortion
        bar.carbs = "22"
        bar.sugarAlcohols = "19"
        bar.sugarAlcohol = .erythritol
        XCTAssertEqual(bar.net, 3, "Von Hand derselbe Wert wie vom Foto")
        bar.sugarAlcohol = .other
        XCTAssertEqual(bar.net, 12.5)
        bar.sugarAlcohols = "30"
        XCTAssertNil(bar.net, "Mehr Zuckeralkohole als Kohlenhydrate: Tippfehler")
        var american = LabelEntry(region: "US")
        XCTAssertEqual(american.basis, .perPortion)
        american.carbs = "17"
        american.fiber = "8"
        XCTAssertEqual(american.net, 9)
        // K12: Zahl der Portionen.
        american.portions = "2"
        XCTAssertEqual(american.net, 18, "Zwei Portionen")
        XCTAssertEqual(american.factor, 2, "Gilt auch für Eiweiß und Fett")
        american.portions = "0,5"
        XCTAssertEqual(american.net, 4.5)
        for text in ["", "0", "zwei"] {
            american.portions = text
            XCTAssertNil(american.net, "Ohne Zahl kein Wert")
        }
        american.basis = .per100
        american.grams = "100"
        XCTAssertEqual(american.net, 9, "Je 100 g zählt nur die Menge")
    }

    // MARK: K1 bis K9

    func testOnlyOwnCarbsMakeAnEntryManual() {
        let estimate = meal(.now, 20, "medium")
        estimate.carbsSaved = 12
        estimate.change(net: 20, protein: 30, fat: 5)
        XCTAssertEqual(estimate.confidence, "medium", "Nur Eiweiß und Fett geändert: Die Schätzung bleibt eine")
        XCTAssertEqual(estimate.carbsSaved, 12)
        XCTAssertEqual(estimate.kcal, 165, accuracy: 0.001)
        estimate.change(net: 8)
        XCTAssertEqual(estimate.confidence, "manual")
        XCTAssertEqual(estimate.carbsSaved, 0, "Die Ersparnis galt dem alten Wert")
    }

    func testNewBudgetDoesNotRejudgeOldDays() throws {
        let calendar = try self.calendar("Europe/Vienna")
        let now = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 20, hour: 18)))
        let meals = (1...6).compactMap { calendar.date(byAdding: .day, value: -$0, to: now) }.map { meal($0, 45, "manual", calendar) }
        var limits = BudgetHistory()
        limits.set(20, from: "2026-12-01")
        limits.set(50, from: "2026-12-20")
        XCTAssertEqual(KetoStats.weekResult(meals, limits: limits, now: now, calendar: calendar).fitting, 0)
        limits.set(20, from: "2026-12-20")
        XCTAssertEqual(limits.entries.count, 1, "Am selben Tag zurückgestellt")
        limits.set(50, from: "2026-12-17")
        XCTAssertEqual(KetoStats.weekResult(meals, limits: limits, now: now, calendar: calendar).fitting, 3)
        XCTAssertEqual(limits.limit(on: "2026-11-01"), 20, "Vor dem ersten Eintrag gilt die erste Grenze")
    }

    func testMealsKeepTheirDayAfterAFlight() throws {
        let vienna = try calendar("Europe/Vienna")
        let newYork = try calendar("America/New_York")
        let breakfast = try XCTUnwrap(vienna.date(from: DateComponents(year: 2026, month: 12, day: 10, hour: 3)))
        let dinner = try XCTUnwrap(vienna.date(from: DateComponents(year: 2026, month: 12, day: 9, hour: 20)))
        let meals = [meal(breakfast, 15, "manual", vienna), meal(dinner, 15, "manual", vienna)]
        let ninth = try XCTUnwrap(newYork.date(from: DateComponents(year: 2026, month: 12, day: 9, hour: 12)))
        XCTAssertEqual(meals.on(ninth, calendar: newYork).count, 1)
        meals[0].move(to: breakfast, calendar: newYork)
        XCTAssertEqual(meals[0].day, "2026-12-10", "Unverändert gespeichert bleibt der Tag")
        meals[0].move(to: ninth, calendar: newYork)
        XCTAssertEqual(meals.on(ninth, calendar: newYork).count, 2)
    }

    func testRedoKeepsOwnValues() {
        let start = Date(timeIntervalSince1970: 1_790_000_000)
        var old = plan(now: start)
        old.netCarbBudget = 25
        old.ownBudget = true
        old.proteinTarget = 130
        old.ownProtein = true
        let again = plan(["weight": "78"], keeping: old)
        XCTAssertEqual(again.startDate, start, "Tag 1 beginnt nicht neu")
        XCTAssertEqual(again.netCarbBudget, 25)
        XCTAssertEqual(again.proteinTarget, 130)
        XCTAssertNotEqual(again.fatTarget, 0)
        XCTAssertEqual(plan(["style": "moderate"], keeping: old).netCarbBudget, 50, "Neue Stufe, neues Budget")
        XCTAssertTrue(plan(["pregnant": "yes", "sex": "male"]).pregnancyCaution, "Die Frage geht an alle: Ein „Ja“ gilt immer")
    }

    func testExportWithoutCalories() {
        let meals = [meal(.now, 0.4)]
        XCTAssertTrue(KetoExport.csv(meals: meals).contains("kcal"))
        let quiet = KetoExport.csv(meals: meals, showsCalories: false)
        XCTAssertFalse(quiet.contains("kcal"))
        let lines = quiet.split(separator: "\n").map { $0.split(separator: ";", omittingEmptySubsequences: false).count }
        XCTAssertEqual(lines, [11, 11])
        XCTAssertTrue(quiet.contains(";0.4;"), "0,4 g werden nicht zu 0")
    }

    func testSwapsRespectWhatIsNotEatenInEveryLanguage() {
        let blocked: [(String, String)] = [
            ("nuts", "Mandelmus"), ("nuts", "Walnuss-Brot"), ("nuts", "almond flour"), ("nuts", "purée aux noisettes"), ("nuts", "nueces"),
            ("nuts", "mandorle"), ("nuts", "amêndoas"), ("nuts", "walnoten"), ("nuts", "orzechy włoskie"),
            ("dairy", "Schafskäse"), ("dairy", "fromage frais"), ("dairy", "geitenkaas"), ("dairy", "ser feta"), ("dairy", "queijo"),
            ("eggs", "Rührei"), ("eggs", "omelette aux herbes"), ("eggs", "huevos"), ("eggs", "jajecznica"),
            ("fish", "Räucherlachs"), ("fish", "łosoś"), ("fish", "camarões"), ("pork", "Speckwürfel"), ("pork", "jamón"), ("pork", "boczek"),
            ("gluten", "Vollkornbrot"), ("gluten", "pane integrale"), ("gluten", "volkoren brood"), ("gluten", "makaron"),
            ("vegetarian", "Hähnchenbrust"), ("vegetarian", "kipfilet"), ("vegan", "Joghurt"), ("vegan", "tonno"),
            // K13
            ("dairy", "Tzatziki"), ("dairy", "Emmentaler"), ("dairy", "Brie"), ("dairy", "Raclette"), ("nuts", "Satay-Spieße"), ("nuts", "saté"),
            ("gluten", "Low-Carb-Toast"), ("gluten", "Baguette"), ("gluten", "Pizza"), ("pork", "Serrano"), ("pork", "Mortadella"),
            ("vegetarian", "Serrano"), ("vegetarian", "Gyros"), ("vegan", "Gyros-Teller"), ("pork", "Gyros"), ("vegetarian", "Döner"), ("vegetarian", "Mortadella"), ("fish", "Calamari"), ("fish", "Kalamary"), ("fish", "Sushi"),
            ("vegetarian", "Sushi"), ("vegan", "Tzatziki"), ("gluten", "Vollkorn-Spaghetti")
        ]
        for (avoid, name) in blocked { XCTAssertFalse(AvoidFilter.allows(name, avoid: [avoid]), "\(avoid): \(name)") }
        let allowed: [(String, String)] = [
            ("fish", "Austernpilze"), ("gluten", "Zucchini-Spaghetti"), ("nuts", "butternut squash"), ("nuts", "Kokosnuss"), ("eggs", "eggplant"), ("eggs", "Eisbergsalat"), ("dairy", "laitue"), ("dairy", "lattuga"),
            ("gluten", "Zucchininudeln"), ("gluten", "légumes"), ("gluten", "vegetable sticks"), ("fish", "Gurke"), ("vegan", "Blumenkohlreis"),
            ("vegetarian", "Halloumi"), ("none", "Speck"), ("pork", "Champignons")
        ]
        for (avoid, name) in allowed { XCTAssertTrue(AvoidFilter.allows(name, avoid: [avoid]), "\(avoid): \(name)") }
        let swap = KetoSwap(item: "Brot", swapTo: "Mandelbrot", newNetCarbs: 3, reason: "")
        XCTAssertTrue(dish([item("Brot", net: 30)], swaps: [swap]).checked(avoiding: ["nuts"]).swaps.isEmpty)
        XCTAssertEqual(AvoidFilter.request(["vegetarian", "nuts"]), "meat and fish, nuts")
        XCTAssertEqual(AvoidFilter.request(["none"]), "")
    }

    // MARK: FM1 Angaben zum Körper sind freiwillig

    private static let full = ["goal": "lose", "style": "strict", "sex": "female", "birthYear": "1985", "height": "168", "weight": "80",
                               "activity": "medium", "sglt2": "no", "insulin": "no", "pressure": "no", "kidney": "no", "pregnant": "no", "edHistory": "no"]

    /// Jede Lücke, jedes Ziel: kein Defizit, kein Richtwert. Ohne Größe oder Gewicht auch kein Rat zum Weglassen.
    func testMissingBodyDetailsNeverLeadToDeficitOrTargets() {
        let ids = ["height", "weight", "sex", "activity", "birthYear"]
        for goal in KetoPlan.Goal.offered { for mask in 1..<(1 << ids.count) {
            var values = Self.full
            values["goal"] = goal.rawValue
            let missing = ids.indices.filter { mask & (1 << $0) != 0 }.map { ids[$0] }
            for id in missing { values[id] = nil }
            let own = KetoPlan.make(from: OnboardingAnswers(values: values))
            let place = "\(goal) ohne \(missing)"
            XCTAssertFalse(own.knowsBody || own.hasDeficit || own.showsTargets, place)
            XCTAssertNil(own.shownProtein, place)
            XCTAssertNil(own.shownFat, place)
            XCTAssertEqual([own.kcalTarget, own.proteinTarget, own.fatTarget], [0, 0, 0], place)
            XCTAssertTrue(own.showsBodyHint, place)
            XCTAssertEqual(own.limit, 20, "Die Dose gilt trotzdem: \(place)")
            let knowsBMI = !missing.contains("height") && !missing.contains("weight")
            XCTAssertEqual(own.allowsLess, knowsBMI, place)
            let rice = dish([item("Reis", net: 24), item("Huhn", net: 1)]).checked()
            XCTAssertEqual(KetoCheck(rice, limit: 20, allowsLess: own.allowsLess).fix == nil, !knowsBMI, place)
        } }
        XCTAssertFalse(plan().showsBodyHint)
        XCTAssertTrue(plan().allowsLess && plan().hasDeficit)
    }

    /// Größe und Gewicht genügen für den Schutz bei Untergewicht, auch ohne Geschlecht und Aktivität.
    func testLowWeightIsFoundWithHeightAndWeightAlone() {
        var values = Self.full
        values["sex"] = nil
        values["activity"] = nil
        values["weight"] = "48"
        let low = KetoPlan.make(from: OnboardingAnswers(values: values))
        XCTAssertTrue(low.lowBMI && low.hasCaution)
        XCTAssertFalse(low.allowsLess || low.hasDeficit || low.showsTargets)
    }

    /// Wer vorsichtig behandelt werden muss, bekommt auch mit allen Angaben keinen Richtwert und kein Defizit; fehlen sie, erst recht nicht.
    func testProtectionStaysWithoutBodyDetails() {
        for caution in [["pregnant": "yes"], ["sglt2": "yes"], ["insulin": "unsure"], ["edHistory": "skip"], ["kidney": "yes"]] {
            var values = Self.full
            for id in KetoPlan.bodyQuestions { values[id] = nil }
            for (key, value) in caution { values[key] = value }
            let without = KetoPlan.make(from: OnboardingAnswers(values: values)), with = plan(caution)
            XCTAssertTrue(without.hasCaution, "\(caution)")
            XCTAssertEqual(without.limit, with.limit, "\(caution)")
            XCTAssertEqual(without.allowsSwaps, with.allowsSwaps, "\(caution)")
            XCTAssertEqual(without.showsRewards, with.showsRewards, "\(caution)")
            XCTAssertFalse(without.hasDeficit || without.allowsLess || without.showsTargets, "\(caution)")
        }
        var disorder = Self.full
        disorder["edHistory"] = "yes"
        disorder["weight"] = nil
        XCTAssertFalse(KetoPlan.make(from: OnboardingAnswers(values: disorder)).showsBodyHint, "Keine Einladung, das Gewicht einzutragen")
    }

    func testBodyDetailsCanBeAddedAndRemovedLater() throws {
        var values = Self.full
        for id in KetoPlan.bodyQuestions { values[id] = nil }
        let start = Date(timeIntervalSince1970: 1_790_000_000)
        let bare = KetoPlan.make(from: OnboardingAnswers(values: values), now: start)
        // Mit gespeicherten Antworten und ohne: dasselbe Ergebnis wie früher im Fragebogen.
        for stored in [OnboardingAnswers(values: values), OnboardingAnswers()] {
            var entry = BodyEntry(plan: bare, stored: stored)
            XCTAssertEqual(entry, BodyEntry(), "Nichts vorbelegt")
            entry.height = "168"
            entry.weight = "80"
            entry.sex = "female"
            entry.activity = "medium"
            let added = bare.settingBody(try XCTUnwrap(entry.answers), stored: stored)
            XCTAssertEqual(added.kcalTarget, plan().kcalTarget, accuracy: 20)
            XCTAssertEqual(added.shownProtein, plan().shownProtein)
            XCTAssertTrue(added.showsTargets && added.hasDeficit && added.allowsLess)
            XCTAssertEqual(added.startDate, start)
            // Neue Angaben zu Medikamenten lassen den Körper stehen.
            let meds = added.answering(["sglt2": "no", "insulin": "no", "pressure": "yes"], stored: stored)
            XCTAssertEqual(meds.weightKg, 80)
            XCTAssertTrue(meds.showsTargets)
            // Leeres Blatt: wieder keine Richtwerte.
            let removed = added.settingBody(try XCTUnwrap(BodyEntry().answers), stored: stored)
            XCTAssertFalse(removed.knowsBMI || removed.knowsBody || removed.hasDeficit || removed.allowsLess)
            XCTAssertNil(removed.shownProtein)
            // Zu niedriges Gewicht schaltet den Schutz ein.
            entry.weight = "48"
            XCTAssertTrue(bare.settingBody(try XCTUnwrap(entry.answers), stored: stored).lowBMI)
        }
        for (height, weight) in [("90", "80"), ("168", "20"), ("168", "viel"), ("216", "80")] {
            var entry = BodyEntry()
            entry.height = height
            entry.weight = weight
            XCTAssertNil(entry.answers, "\(height) \(weight)")
        }
    }

    /// Ein später ergänztes „Männlich“ hebt den Schutz in Schwangerschaft und Stillzeit nicht auf.
    func testSexNeverSwitchesOffPregnancyProtection() {
        var values = Self.full
        for id in KetoPlan.bodyQuestions { values[id] = nil }
        values["pregnant"] = "yes"
        let stored = OnboardingAnswers(values: values)
        let pregnant = KetoPlan.make(from: stored)
        XCTAssertTrue(pregnant.pregnancyCaution)
        let changed = pregnant.settingBody(["height": "168", "weight": "80", "sex": "male", "activity": "medium"], stored: stored)
        XCTAssertTrue(changed.pregnancyCaution)
        XCTAssertNil(changed.limit)
        XCTAssertFalse(changed.showsTargets || changed.hasDeficit)
        // Auch neu ausgefüllt, wenn „Männlich“ nur noch im alten Plan steht.
        XCTAssertTrue(KetoPlan.make(from: stored, keeping: plan(["sex": "male"])).pregnancyCaution)
        // Update mitten im alten Fragebogen: „Männlich“ ist schon gespeichert, das „Ja“ kommt danach.
        var resumed = stored
        resumed["sex"] = "male"
        for previous in [nil, plan(["sex": "male"])] as [KetoPlan?] {
            let own = KetoPlan.make(from: resumed, keeping: previous)
            XCTAssertTrue(own.pregnancyCaution)
            XCTAssertNil(own.limit)
        }
        // Ein fertiger alter Plan ohne diesen Schutz bleibt so, wenn nur ein Mittel dazukommt.
        XCTAssertFalse(plan(["sex": "male"]).answering(["sglt2": "no", "insulin": "no", "pressure": "yes"], stored: resumed).pregnancyCaution)
    }

    /// Jedes Ziel, jede Schutzantwort, mit und ohne Angaben zum Körper: Wer eine Grenze hat, liest, wann ärztliche Hilfe nötig ist.
    func testMedicalWarningIsShownToEveryoneWithALimit() {
        let cautions: [[String: String]] = [[:], ["pressure": "yes"], ["insulin": "other"], ["insulin": "yes"], ["sglt2": "yes"], ["kidney": "yes"],
                                            ["pregnant": "yes"], ["edHistory": "yes"], ["edHistory": "skip"]]
        for goal in KetoPlan.Goal.offered { for style in KetoPlan.Style.allCases { for caution in cautions { for weight in [nil, "48", "80"] as [String?] {
            var values = Self.full.merging(caution) { $1 }
            values["goal"] = goal.rawValue
            values["style"] = style.rawValue
            values["weight"] = weight
            var own = KetoPlan.make(from: OnboardingAnswers(values: values))
            for practice in [nil, 120] as [Double?] {
                own.practiceLimit = practice
                let place = "\(goal) \(style) \(caution) \(weight ?? "-") \(practice ?? 0)"
                let texts = FirstDays.plan(own).flatMap { $0 }
                XCTAssertEqual(texts.contains(FirstDays.warning), own.limit != nil, place)
                for day in 1...3 { XCTAssertEqual(FirstDays.tip(own, day: day).contains(FirstDays.warning), own.limit != nil, place) }
                // Beruhigen nur, wenn nichts dagegen spricht.
                XCTAssertEqual(texts.contains("plan.first.common"), own.allowsLess, place)
                XCTAssertEqual(FirstDays.tip(own, day: 1).contains("tip.start.common"), own.allowsLess, place)
                if caution["kidney"] != nil || caution["pressure"] != nil { XCTAssertFalse(texts.contains("plan.first.1"), place) }
                if caution.isEmpty, weight != "48" {
                    XCTAssertTrue(["plan.first.1", "plan.first.2", "plan.first.3"].allSatisfy { texts.contains($0) }, place)
                    XCTAssertEqual(FirstDays.tip(own, day: 40), ["tip.long.title", "tip.long"], "Blutwerte prüfen lassen: \(place)")
                }
            }
        } } } }
        XCTAssertTrue(FirstDays.tip(nil, day: 1).contains(FirstDays.warning))
    }

    /// Ohne Angaben zum Körper gilt jeder Schutz-Hinweis weiter; für Untergewicht steht der Rat statt der Karte da.
    func testEveryCautionStaysWithoutBodyDetails() {
        let ids = ["sglt2", "insulin", "pressure", "kidney", "pregnant", "edHistory"]
        for goal in KetoPlan.Goal.offered { for mask in 0..<(1 << ids.count) {
            var values = Self.full
            values["goal"] = goal.rawValue
            for index in ids.indices where mask & (1 << index) != 0 { values[ids[index]] = "yes" }
            let full = KetoPlan.make(from: OnboardingAnswers(values: values))
            for id in KetoPlan.bodyQuestions { values[id] = nil }
            let bare = KetoPlan.make(from: OnboardingAnswers(values: values))
            func cautions(_ plan: KetoPlan) -> [Bool] {
                [plan.sglt2Caution, plan.insulinCaution, plan.pressureCaution, plan.kidneyCaution, plan.pregnancyCaution, plan.edCaution,
                 plan.otherDiabetesCaution, plan.showsDoseWarning, plan.needsMedsAnswers, plan.hasCaution, plan.allowsSwaps, plan.showsRewards, plan.showsCalories]
            }
            XCTAssertEqual(cautions(bare), cautions(full), "\(goal) \(mask)")
            XCTAssertEqual(bare.limit, full.limit, "\(goal) \(mask)")
            XCTAssertEqual(bare.showsLowWeightNote, !bare.edCaution, "\(goal) \(mask)")
            XCTAssertFalse(full.showsLowWeightNote)
        } }
    }

    /// Ein Plan aus der alten Fassung kennt die neuen Felder nicht und bleibt, wie er war.
    func testStoredPlanKeepsItsTargets() throws {
        let before = plan()
        var json = try XCTUnwrap(try JSONSerialization.jsonObject(with: JSONEncoder().encode(before)) as? [String: Any])
        json["activity"] = nil
        json["bodyKnown"] = nil
        let old = try JSONDecoder().decode(KetoPlan.self, from: JSONSerialization.data(withJSONObject: json))
        XCTAssertEqual(old.weightKg, 80)
        XCTAssertTrue(old.knowsBody && old.hasDeficit && old.allowsLess)
        XCTAssertEqual(old.shownProtein, before.shownProtein)
        XCTAssertEqual(old.shownFat, before.shownFat)
    }

    // MARK: FM3 Doppelte Portion

    func testDoublePortionCountsTwice() {
        var check = KetoCheck(dish([item("Beeren", net: 11, protein: 3)]).checked(), limit: 20)
        XCTAssertFalse(check.isOver)
        check.portion = 2
        XCTAssertEqual(check.total.netCarbs, 22, accuracy: 0.01)
        XCTAssertEqual(check.verdict, .tight, "Das Urteil folgt")
        XCTAssertEqual(check.eatenItems.first?.netCarbs ?? 0, 22, accuracy: 0.01, "Gespeichert wird die doppelte Menge")
        XCTAssertEqual(check.eatenItems.first?.protein ?? 0, 6, accuracy: 0.01)
        XCTAssertTrue(KetoCheck.portions == [0.5, 1, 1.5, 2])
    }

    func testFailedSaveIsReportedAndUndone() {
        struct Full: Error {}
        var undone = false
        XCTAssertFalse(Storage.commit(save: { throw Full() }, undo: { undone = true }))
        XCTAssertTrue(undone)
        undone = false
        XCTAssertTrue(Storage.commit(save: {}, undo: { undone = true }))
        XCTAssertFalse(undone)
    }

    /// Kleines iPhone: Was über dem festen Knopf nicht mehr ganz passt, beginnt erst darunter.
    @MainActor
    func testNoBlockIsCutAboveTheFixedButton() {
        let cut = WholeBlocks.tops([400, 60, 60, 80], viewport: 500)
        XCTAssertEqual(cut.tops, [0, 400, 500, 560])
        XCTAssertEqual(cut.total, 640)
        XCTAssertEqual(WholeBlocks.tops([300, 200], viewport: 500).tops, [0, 300], "Passt genau")
        XCTAssertEqual(WholeBlocks.tops([300, 900], viewport: 500).tops, [0, 500], "Höher als der Ausschnitt")
        XCTAssertEqual(WholeBlocks.tops([300, 400], viewport: .infinity).tops, [0, 300])
    }

    /// Fest am Kaufknopf stehen Betrag, Zeitraum und Verlängerung; beide Abos nennen ihren Preis mit Zeitraum.
    @MainActor
    func testPriceNeverStandsWithoutItsPeriod() {
        let yearly = PlanLine(id: "y", isYearly: true, price: "29,99 €", perMonth: "2,50 €", trialDays: 7)
        let monthly = PlanLine(id: "m", isYearly: false, price: "5,99 €", perMonth: nil, trialDays: 0)
        for (plan, period) in [(yearly, "period.year"), (monthly, "period.month")] {
            XCTAssertTrue(plan.renewalLine.contains(plan.price))
            XCTAssertTrue(plan.renewalLine.contains(CoreText.current(period)))
            XCTAssertTrue(plan.priceText.contains(plan.price))
            XCTAssertGreaterThan(plan.priceText.count, plan.price.count)
        }
    }
}
