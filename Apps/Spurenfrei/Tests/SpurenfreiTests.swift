import XCTest
import SwiftData
import PhotoCore
@testable import Spurenfrei

final class SpurenfreiTests: XCTestCase {
    private func demo() throws -> AllergenAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoCheck", withExtension: "json"))
        return try JSONDecoder().decode(AllergenAnalysis.self, from: Data(contentsOf: url)).cleaned
    }

    func testDemoDecodes() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(analysis.kind, .label)
        XCTAssertEqual(analysis.status(of: .nuts), .contains)
        XCTAssertEqual(analysis.status(of: .peanuts), .traces)
        XCTAssertNil(analysis.status(of: .fish))
        XCTAssertFalse(analysis.ingredients.isEmpty)
    }

    func testCleanedKeepsStrongestFinding() throws {
        var analysis = try demo()
        analysis.findings.append(Finding(allergen: .nuts, status: .possible, evidence: "x"))
        analysis.findings.append(Finding(allergen: .peanuts, status: .contains, evidence: "Erdnuss"))
        analysis.customFindings.append(CustomFinding(name: "kiwi ", status: .possible, evidence: ""))
        let cleaned = analysis.cleaned
        XCTAssertEqual(cleaned.findings.filter { $0.allergen == .nuts }.count, 1)
        XCTAssertEqual(cleaned.status(of: .nuts), .contains)
        XCTAssertEqual(cleaned.status(of: .peanuts), .contains)
        XCTAssertEqual(cleaned.customFindings.count, 1)
        XCTAssertEqual(cleaned.customFindings[0].status, .contains)
    }

    func testVerdictContainsWithCustom() throws {
        let profile = AllergyProfile(allergens: [.nuts, .sesame], custom: ["KIWI"], severity: .allergy)
        let verdict = AllergenCheck.verdict(for: try demo(), profile: profile)
        XCTAssertEqual(verdict.level, .contains)
        XCTAssertEqual(verdict.contains.count, 2)
        XCTAssertTrue(verdict.contains.contains { $0.title == "KIWI" })
        XCTAssertEqual(verdict.traces.map(\.allergen), [.sesame])
        XCTAssertTrue(verdict.avoid)
    }

    func testTracesOnlyAndSeverity() throws {
        let analysis = try demo()
        let mild = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.peanuts], severity: .allergy))
        XCTAssertEqual(mild.level, .traces)
        XCTAssertFalse(mild.avoid)
        let severe = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.peanuts], severity: .severe))
        XCTAssertEqual(severe.level, .traces)
        XCTAssertTrue(severe.avoid)
    }

    func testNothingFoundOnlyWithFullReadableLabel() throws {
        var analysis = try demo()
        let profile = AllergyProfile(allergens: [.fish])
        XCTAssertEqual(AllergenCheck.verdict(for: analysis, profile: profile).level, .nothingFound)
        analysis.listReadable = .partial
        XCTAssertEqual(AllergenCheck.verdict(for: analysis, profile: profile).level, .unclear)
        analysis.listReadable = .full
        analysis.kind = .dish
        XCTAssertEqual(AllergenCheck.verdict(for: analysis, profile: profile).level, .unclear)
    }

    func testOthersAndIngredientMarking() throws {
        let analysis = try demo()
        let profile = AllergyProfile(allergens: [.nuts], custom: ["Kiwi"])
        let others = AllergenCheck.others(in: analysis, profile: profile).map(\.allergen)
        XCTAssertTrue(others.contains(.gluten))
        XCTAssertFalse(others.contains(.nuts))
        let marked = analysis.ingredients.filter { AllergenCheck.isPersonal($0, profile: profile) }.map(\.text)
        XCTAssertTrue(marked.contains("Haselnüsse (8 %)"))
        XCTAssertTrue(marked.contains("Fruchtmischung (Erdbeere, Kiwi, Himbeere)"))
        XCTAssertEqual(marked.count, 2)
        // Teilwörter zählen nicht ("Kiwi" steckt nicht in "Kiwiano"-ähnlichen Wörtern).
        XCTAssertFalse(AllergenCheck.isPersonal(Ingredient(text: "Kiwiano", translation: "", allergens: []), profile: profile))
    }

    func testMenuDishHits() {
        let dish = MenuDish(name: "Pesto-Pasta", allergens: [.nuts, .milk, .gluten], custom: ["Basilikum"], note: "")
        let profile = AllergyProfile(allergens: [.nuts], custom: ["basilikum"])
        XCTAssertEqual(AllergenCheck.personalHits(dish, profile: profile), [Allergen.nuts.title, "Basilikum"])
        XCTAssertTrue(AllergenCheck.personalHits(dish, profile: AllergyProfile(allergens: [.fish])).isEmpty)
    }

    func testProfileRoundTripAndCleaning() {
        var answers = OnboardingAnswers()
        let profile = AllergyProfile(allergens: [.milk, .eggs], custom: [" Kiwi ", "kiwi", "", "Erdbeere, frisch"], severity: .severe)
        profile.apply(to: &answers)
        let loaded = AllergyProfile(answers: answers)
        XCTAssertEqual(loaded.allergens, [.eggs, .milk])
        XCTAssertEqual(loaded.custom, ["Kiwi", "Erdbeere, frisch"])
        XCTAssertEqual(loaded.severity, .severe)
        XCTAssertEqual(loaded.context["custom"], "Kiwi; Erdbeere, frisch")
        AllergyProfile(allergens: []).apply(to: &answers)
        XCTAssertEqual(answers["allergens"], "none")
        XCTAssertTrue(AllergyProfile(answers: answers).allergens.isEmpty)
        XCTAssertNil(AllergyProfile(answers: answers).context["allergens"])
    }

    func testRecipeChanges() throws {
        let old = try demo()
        var new = old
        XCTAssertTrue(ShelfInsights.changes(from: old, to: new).isEmpty)
        new.findings.removeAll { $0.allergen == .milk }
        new.findings.append(Finding(allergen: .soy, status: .contains, evidence: "Sojalecithin"))
        new.customFindings = []
        let changes = ShelfInsights.changes(from: old, to: new)
        XCTAssertEqual(changes.count, 3)
        XCTAssertTrue(changes[0].isWorse)
        XCTAssertEqual(changes[0].key, "soy")
        XCTAssertTrue(changes.contains { $0.key == "milk" && $0.after == nil })
        XCTAssertTrue(changes.contains { $0.key.hasPrefix("custom:") && $0.before == .contains })
    }

    @MainActor
    func testPreviousAndRecheck() throws {
        let analysis = try demo()
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        func check(_ name: String, daysAgo: Int, kind: CheckKind = .label) -> Check {
            var copy = analysis
            copy.product.name = name
            copy.kind = kind
            let check = Check(analysis: copy, photo: nil)
            container.mainContext.insert(check)
            check.date = Date.now.addingTimeInterval(Double(-daysAgo) * 86_400)
            return check
        }
        let old = check("Knusper-Müsli Beere", daysAgo: 120)
        let new = check("knusper müsli beere", daysAgo: 0)
        let crackers = check("Sesam-Cracker", daysAgo: 100)
        let dish = check("Pad Thai", daysAgo: 200, kind: .dish)
        let all = [old, new, crackers, dish]
        XCTAssertTrue(ShelfInsights.previous(of: new, in: all) === old)
        XCTAssertNil(ShelfInsights.previous(of: old, in: all))
        XCTAssertNil(ShelfInsights.previous(of: dish, in: all))
        XCTAssertEqual(ShelfInsights.dueForRecheck(all).map(\.productName), ["Sesam-Cracker"])
        XCTAssertEqual(ShelfInsights.recheckedProducts(all), 1)
    }

    @MainActor
    func testForeignLabel() throws {
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        var analysis = try demo()
        analysis.labelLanguage = "es"
        let check = Check(analysis: analysis, photo: nil)
        container.mainContext.insert(check)
        XCTAssertTrue(ShelfInsights.isForeign(check, deviceLanguage: "de"))
        XCTAssertFalse(ShelfInsights.isForeign(check, deviceLanguage: "es"))
    }

    func testCardLanguagesAreComplete() {
        XCTAssertEqual(CardLanguage.all.count, 9)
        XCTAssertEqual(Set(CardLanguage.all.map(\.code)).count, 9)
        for language in CardLanguage.all {
            XCTAssertEqual(language.names.count, Allergen.allCases.count, language.code)
            XCTAssertFalse(language.intro.isEmpty)
            XCTAssertFalse(language.severe.isEmpty)
            XCTAssertFalse(language.ask.isEmpty)
        }
        XCTAssertEqual(CardLanguage.find("es-ES")?.code, "es")
        XCTAssertNil(CardLanguage.find("ja"))
    }

    func testAllergenLettersAreUnique() {
        XCTAssertEqual(Set(Allergen.allCases.map(\.letter)).count, 14)
    }

    func testHouseholdCombinedAndActive() {
        var answers = OnboardingAnswers()
        AllergyProfile(allergens: [.nuts], custom: ["Kiwi"], severity: .allergy).apply(to: &answers)
        let answersData = try! JSONEncoder().encode(answers)
        let extras = [ExtraPerson(id: "mia", name: "Mia", profile: AllergyProfile(allergens: [.milk], custom: ["kiwi", "Erdbeere"], severity: .severe))]
        let people = Household.people(answersData: answersData, extrasData: Household.encode(extras))
        XCTAssertEqual(people.map(\.id), [Person.meID, "mia"])
        XCTAssertEqual(people[1].profile.allergens, [.milk])
        let combined = Household.combined(people)
        XCTAssertEqual(combined.allergens, [.milk, .nuts])
        XCTAssertEqual(combined.custom, ["Kiwi", "Erdbeere"])
        XCTAssertEqual(combined.severity, .severe)
        XCTAssertEqual(Household.active(people, id: "mia").name, "Mia")
        XCTAssertEqual(Household.active(people, id: "gone").id, Person.meID)
        XCTAssertTrue(Household.extras(from: Data()).isEmpty)
    }
}
