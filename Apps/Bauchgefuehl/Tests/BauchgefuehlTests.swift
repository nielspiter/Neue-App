import XCTest
@testable import Bauchgefuehl

final class BauchgefuehlTests: XCTestCase {
    /// Das Beispiel der App unter einem Namen, der in der Tabelle nichts auslöst (die Prüfungen hier tauschen die Zutaten aus).
    private func demo() throws -> FoodCheckAnalysis {
        var analysis = try JSONDecoder().decode(FoodCheckAnalysis.self, from: JSONEncoder().encode(DemoCheck.toast()))
        analysis.dishName = "Teller"
        return analysis
    }

    private func item(_ name: String, _ status: String, risk: String = "none") -> FoodItem {
        FoodItem(name: name, status: status, risk: risk, reason: "", saferOption: "", question: "", ifYes: status, ifNo: status)
    }

    func testDemoDecodes() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(analysis.items.count, 5)
        XCTAssertEqual(SafetyRules.finalVerdict(analysis), .caution)
        // Die strengste Zutat steht oben.
        XCTAssertEqual(SafetyRules.sortedItems(analysis).first?.status, "caution")
    }

    func testVerdictIsNeverMilderThanWorstItem() throws {
        var analysis = try demo()
        analysis.verdict = "ok"
        analysis.items = [item("Nudeln", "ok"), item("Ei", "avoid")]
        XCTAssertEqual(SafetyRules.finalVerdict(analysis), .avoid)
    }

    func testTableSetsTheFloorButIsNotStricterThanTheGuidance() throws {
        var analysis = try demo()
        analysis.verdict = "ok"
        analysis.items = [item("Sashimi vom Lachs", "ok")]
        XCTAssertEqual(SafetyRules.finalVerdict(analysis), .avoid, "roher Fisch ist ein belegtes Risiko")
        analysis.items = [item("Räucherlachs", "ok")]
        XCTAssertEqual(SafetyRules.finalVerdict(analysis), .caution, "kommt auf das Erhitzen an: Gelb mit Frage")
        analysis.items = [item("Thunfisch aus der Dose", "ok")]
        XCTAssertEqual(SafetyRules.finalVerdict(analysis), .caution)
        analysis.items = [item("Weintrauben", "ok")]
        XCTAssertEqual(SafetyRules.finalVerdict(analysis), .ok, "Wein in Weintrauben darf nicht anschlagen")
        analysis.items = [item("Ingwer", "ok")]
        XCTAssertEqual(SafetyRules.finalVerdict(analysis), .ok, "Ingwer ist nicht zu meiden")
    }

    func testAnswerDecidesYellow() throws {
        let analysis = try demo()
        XCTAssertEqual(SafetyRules.finalVerdict(analysis), .caution)
        let egg = try XCTUnwrap(analysis.items.first { !$0.question.isEmpty })
        XCTAssertNotNil(SafetyRules.decidingQuestion(egg))
        XCTAssertEqual(SafetyRules.finalVerdict(analysis, answers: [egg.name: true]), .ok)
        XCTAssertEqual(SafetyRules.finalVerdict(analysis, answers: [egg.name: false]), .avoid)
    }

    func testTableQuestionWhenTheAIGaveNone() throws {
        var analysis = try demo()
        analysis.verdict = "caution"
        analysis.items = [item("Camembert", "caution")]
        let question = try XCTUnwrap(SafetyRules.decidingQuestion(analysis.items[0]))
        XCTAssertEqual(question.yes, .ok)
        XCTAssertEqual(question.no, .avoid)
        XCTAssertEqual(SafetyRules.finalVerdict(analysis, answers: ["Camembert": true]), .ok)
    }

    func testUnreadableLabelGivesNoVerdict() throws {
        var analysis = try demo()
        analysis.photoKind = "label"
        analysis.confidence = "low"
        XCTAssertFalse(analysis.isUsable)
        XCTAssertEqual(SafetyRules.finalVerdict(analysis), .unclear)
        analysis.photoKind = "dish"
        analysis.confidence = "high"
        XCTAssertEqual(analysis.shownConfidence, "medium", "Gericht-Foto ist nie hoch")
    }

    func testAlcoholAlwaysAvoid() throws {
        var analysis = try demo()
        analysis.verdict = "ok"
        analysis.items = [item("Soße", "ok")]
        analysis.containsAlcohol = true
        XCTAssertEqual(SafetyRules.finalVerdict(analysis), .avoid)
        analysis.containsAlcohol = false
        analysis.items = [item("Schuss Rotwein", "caution")]
        XCTAssertEqual(SafetyRules.finalVerdict(analysis), .avoid)
    }

    func testPoorPhotoOrNoFoodIsUnclear() throws {
        var analysis = try demo()
        analysis.photoQuality = "poor"
        XCTAssertEqual(SafetyRules.finalVerdict(analysis), .unclear)
        XCTAssertFalse(analysis.isUsable)
        analysis.photoQuality = "good"
        analysis.isFood = false
        XCTAssertEqual(SafetyRules.finalVerdict(analysis), .unclear)
    }

    func testCaffeineOverLimitNeedsCaution() throws {
        var analysis = try demo()
        analysis.verdict = "ok"
        analysis.items = [item("Kaffee", "ok")]
        analysis.caffeineMg = 90
        // "Kaffee" ist in der Wortliste "Vorsicht" (Koffein zählt mit).
        XCTAssertEqual(SafetyRules.finalVerdict(analysis, caffeineToday: 0), .caution)
        analysis.items = [item("Schokokuchen", "ok")]
        XCTAssertEqual(SafetyRules.finalVerdict(analysis, caffeineToday: 50), .ok)
        XCTAssertEqual(SafetyRules.finalVerdict(analysis, caffeineToday: 150), .caution)
    }

    func testLowConfidenceIsNeverGreen() throws {
        var analysis = try demo()
        analysis.verdict = "ok"
        analysis.items = [item("Müsliriegel", "ok")]
        analysis.confidence = "medium"
        XCTAssertEqual(SafetyRules.finalVerdict(analysis), .ok)
        analysis.confidence = "low"
        XCTAssertEqual(SafetyRules.finalVerdict(analysis), .caution)
    }

    func testUnknownStatusCountsAsCaution() {
        XCTAssertEqual(Verdict(raw: "maybe"), .caution)
        XCTAssertEqual(SafetyRules.itemVerdict(item("Etwas", "unclear")), .caution)
    }

    func testWeekFromDueDate() {
        let calendar = Calendar(identifier: .gregorian)
        let now = calendar.date(from: DateComponents(year: 2026, month: 6, day: 1, hour: 10))!
        let due = DueInput.week(12, 0).due(now: now, calendar: calendar)!
        XCTAssertEqual(Pregnancy.daysUntilDue(due, now: now, calendar: calendar), 196)
        let progress = Pregnancy.progress(due: due, now: now, calendar: calendar)
        XCTAssertEqual(progress.week, 12)
        XCTAssertEqual(progress.day, 0)
        let later = calendar.date(byAdding: .day, value: 11, to: now)!
        let next = Pregnancy.progress(due: due, now: later, calendar: calendar)
        XCTAssertEqual(next.week, 13)
        XCTAssertEqual(next.day, 4)
    }

    func testTrimesters() {
        XCTAssertEqual(Pregnancy.trimester(week: 5), 1)
        XCTAssertEqual(Pregnancy.trimester(week: 12), 1)
        XCTAssertEqual(Pregnancy.trimester(week: 13), 2)
        XCTAssertEqual(Pregnancy.trimester(week: 27), 2)
        XCTAssertEqual(Pregnancy.trimester(week: 28), 3)
    }

    func testCaffeineTotalsOnlyToday() {
        let yesterday = Date.now.addingTimeInterval(-86_400)
        let entries = [CaffeineEntry(mg: 80, kind: "espresso"), CaffeineEntry(mg: 45, kind: "blackTea"),
                       CaffeineEntry(date: yesterday, mg: 300, kind: "coffee")]
        XCTAssertEqual(Caffeine.total(entries), 125)
        XCTAssertEqual(Caffeine.calmDays(entries, days: 1), 0)
    }

    func testSupplementStreak() {
        let defaults = UserDefaults(suiteName: "bauch.tests")!
        defaults.removePersistentDomain(forName: "bauch.tests")
        let calendar = Calendar.current
        for offset in 0..<5 {
            SupplementLog.toggle(on: calendar.date(byAdding: .day, value: -offset, to: .now)!, defaults: defaults)
        }
        XCTAssertTrue(SupplementLog.isTaken(defaults: defaults))
        XCTAssertEqual(SupplementLog.streak(defaults: defaults).current, 5)
        SupplementLog.toggle(defaults: defaults)
        XCTAssertFalse(SupplementLog.isTaken(defaults: defaults))
    }

    func testLexiconSearchFindsEntries() {
        XCTAssertFalse(Lexicon.entries.isEmpty)
        XCTAssertTrue(Lexicon.entries.allSatisfy { ($0.ifYes == nil) == ($0.ifNo == nil) })
        XCTAssertTrue(Lexicon.entries.filter { $0.ifYes != nil }.allSatisfy { $0.verdict == .caution })
        XCTAssertEqual(Lexicon.search("camembert").first?.id, "softcheese")
        XCTAssertEqual(Set(Lexicon.entries.map(\.id)).count, Lexicon.entries.count)
        XCTAssertTrue(Lexicon.search("", in: .fish).allSatisfy { $0.category == .fish })
    }

    func testModerateWordOnlyForAmountRisks() {
        let coffee = item("Espresso", "caution", risk: "caffeine")
        XCTAssertTrue(SafetyRules.isModerate(coffee, level: SafetyRules.itemVerdict(coffee)))
        let cheese = item("Camembert", "caution", risk: "listeria")
        XCTAssertFalse(SafetyRules.isModerate(cheese, level: SafetyRules.itemVerdict(cheese)))
        let wine = item("Rotwein", "avoid", risk: "alcohol")
        XCTAssertFalse(SafetyRules.isModerate(wine, level: SafetyRules.itemVerdict(wine)))
    }
}
