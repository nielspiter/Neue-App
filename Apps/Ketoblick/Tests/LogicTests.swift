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
                      "activity": "medium", "meds": "no", "sglt2": "no", "kidney": "no", "pregnant": "no", "edHistory": "no"]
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

    // MARK: N6 bis N8 Schutz

    func testMedicationQuestionsLeadToCautions() {
        XCTAssertFalse(plan().hasCaution)
        for answer in ["yes", "unsure"] {
            let sglt2 = plan(["sglt2": answer])
            XCTAssertTrue(sglt2.sglt2Caution && sglt2.hasCaution)
            XCTAssertFalse(sglt2.medsCaution, "Auch ohne Diabetes")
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
        for caution in [["edHistory": "yes"], ["meds": "yes"], ["sglt2": "yes"], ["weight": "48"], ["kidney": "yes"]] {
            let own = plan(caution)
            XCTAssertFalse(own.allowsLess, "\(caution)")
            // Ohne Schutz-Hinweis hieße der Rat „Reis weglassen“ oder „halbe Portion“.
            let rice = dish([item("Reis", net: 24), item("Huhn", net: 1)]).checked()
            XCTAssertNil(KetoCheck(rice, limit: 20, allowsLess: own.allowsLess).fix)
            XCTAssertNotNil(KetoCheck(rice, limit: 20).fix)
        }
        XCTAssertFalse(plan(["edHistory": "yes"]).showsRewards, "Keine Serien und Abzeichen")
    }

    /// K11: Mit Diabetes- oder Blutdruckmitteln und SGLT2-Hemmern kein Defizit, keine Serien, kein Ansporn. Die Warnung bleibt.
    func testRiskyMedicationSwitchesOffDeficitAndRewards() {
        let plain = plan()
        XCTAssertTrue(plain.hasDeficit && plain.showsRewards)
        for question in ["meds", "sglt2"] {
            for answer in ["yes", "unsure"] {
                let own = plan([question: answer])
                XCTAssertFalse(own.hasDeficit, "\(question) \(answer)")
                XCTAssertEqual(own.kcalTarget, plain.kcalTarget + 400, accuracy: 10.001, "\(question) \(answer): Bedarf ohne Abzug")
                XCTAssertFalse(own.showsRewards, "\(question) \(answer)")
                XCTAssertTrue(own.hasCaution, "Die Warnung bleibt")
                XCTAssertNotNil(own.limit)
            }
        }
        XCTAssertTrue(plan(["kidney": "yes"]).showsRewards, "Nieren: nur kein Eiweiß-Richtwert")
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
        XCTAssertFalse(plan(["pregnant": "yes", "sex": "male"]).pregnancyCaution, "Erst schwanger, dann männlich gewählt")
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
            ("vegetarian", "Serrano"), ("vegetarian", "Mortadella"), ("fish", "Calamari"), ("fish", "Kalamary"), ("fish", "Sushi"),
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

    func testFailedSaveIsReportedAndUndone() {
        struct Full: Error {}
        var undone = false
        XCTAssertFalse(Storage.commit(save: { throw Full() }, undo: { undone = true }))
        XCTAssertTrue(undone)
        undone = false
        XCTAssertTrue(Storage.commit(save: {}, undo: { undone = true }))
        XCTAssertFalse(undone)
    }
}
