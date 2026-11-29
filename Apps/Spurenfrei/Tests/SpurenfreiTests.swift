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
        XCTAssertEqual(analysis.ingredients.count, 10)
        XCTAssertEqual(analysis.aiStatus(of: .nuts), .contains)
    }

    func testDetectionFromReadText() throws {
        let analysis = try demo()
        XCTAssertEqual(AllergenCheck.detect(.nuts, in: analysis)?.status, .contains)
        XCTAssertEqual(AllergenCheck.detect(.nuts, in: analysis)?.fromText, true)
        XCTAssertEqual(AllergenCheck.detect(.gluten, in: analysis)?.status, .contains)
        XCTAssertEqual(AllergenCheck.detect(.milk, in: analysis)?.status, .contains)
        XCTAssertEqual(AllergenCheck.detect(.peanuts, in: analysis)?.status, .traces)
        XCTAssertEqual(AllergenCheck.detect(.sesame, in: analysis)?.status, .traces)
        // Lecithin ohne Herkunft: nur "möglich".
        XCTAssertEqual(AllergenCheck.detect(.soy, in: analysis)?.status, .possible)
        XCTAssertNil(AllergenCheck.detect(.fish, in: analysis))
        XCTAssertNil(AllergenCheck.detect(.eggs, in: analysis))
    }

    func testHiddenNamesAndExclusions() {
        XCTAssertEqual(Detector.find(.milk, in: "Süßmolkenpulver")?.sure, true)
        XCTAssertEqual(Detector.find(.milk, in: "whey powder")?.sure, true)
        XCTAssertEqual(Detector.find(.eggs, in: "Vollei, flüssig")?.sure, true)
        XCTAssertEqual(Detector.find(.eggs, in: "Ei")?.sure, true)
        XCTAssertEqual(Detector.find(.sesame, in: "Tahini")?.sure, true)
        XCTAssertEqual(Detector.find(.nuts, in: "Marzipan")?.sure, true)
        XCTAssertEqual(Detector.find(.gluten, in: "Hartweizengrieß")?.sure, true)
        XCTAssertEqual(Detector.find(.soy, in: "Emulgator E 322")?.sure, false)
        XCTAssertNil(Detector.find(.milk, in: "Kokosmilch"))
        XCTAssertNil(Detector.find(.milk, in: "Kakaobutter"))
        XCTAssertNil(Detector.find(.nuts, in: "Erdnüsse"))
        XCTAssertNil(Detector.find(.nuts, in: "Kokosraspeln"))
        XCTAssertNil(Detector.find(.nuts, in: "Muskatnuss"))
        XCTAssertNil(Detector.find(.gluten, in: "Buchweizenmehl"))
        XCTAssertNil(Detector.find(.gluten, in: "chocolate coating"))
        XCTAssertNil(Detector.find(.eggs, in: "Milcheiweiß"))
        XCTAssertNil(Detector.find(.soy, in: "Sonnenblumenlecithin"))
        XCTAssertNil(Detector.find(.fish, in: "Tintenfisch"))
        XCTAssertEqual(Detector.find(.molluscs, in: "Tintenfisch")?.sure, true)
        // Der Fig-Fehler: Erdnussbutter ohne Allergen-Kasten muss trotzdem Erdnuss sein.
        XCTAssertEqual(Detector.find(.peanuts, in: "Erdnussbutter")?.sure, true)
        XCTAssertNil(Detector.find(.milk, in: "Erdnussbutter"))
        XCTAssertTrue(Detector.findCustom("Kiwi", in: "Fruchtmischung (Erdbeere, Kiwi)"))
        XCTAssertFalse(Detector.findCustom("Kiwi", in: "Erdbeere"))
    }

    func testAIGuessIsOnlyPossibleOnLabels() throws {
        var analysis = try demo()
        analysis.findings.append(Finding(allergen: .celery, status: .contains, evidence: "Gewürze"))
        let label = AllergenCheck.detect(.celery, in: analysis)
        XCTAssertEqual(label?.status, .possible)
        XCTAssertEqual(label?.fromText, false)
        analysis.kind = .dish
        analysis.ingredients = []
        analysis.tracesOriginal = ""
        analysis.tracesStatement = ""
        XCTAssertEqual(AllergenCheck.detect(.celery, in: analysis)?.status, .possible)
        let verdict = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.celery]))
        XCTAssertEqual(verdict.level, .unclear)
    }

    func testCorrectionChecksAgainOffline() throws {
        var analysis = try demo()
        analysis.listReadable = .partial
        let corrected = analysis.corrected(text: "Zucker\n  Erdnüsse  \n\nKakao", traces: "")
        XCTAssertEqual(corrected.ingredients.map(\.text), ["Zucker", "Erdnüsse", "Kakao"])
        XCTAssertEqual(corrected.listReadable, .full)
        XCTAssertTrue(corrected.findings.isEmpty)
        XCTAssertEqual(AllergenCheck.detect(.peanuts, in: corrected)?.status, .contains)
        XCTAssertNil(AllergenCheck.detect(.nuts, in: corrected))
        XCTAssertNil(AllergenCheck.detect(.sesame, in: corrected))
        let fish = AllergenCheck.verdict(for: corrected, profile: AllergyProfile(allergens: [.fish]))
        XCTAssertEqual(fish.level, .nothingFound)
    }

    func testVerdictContainsWithCustom() throws {
        let profile = AllergyProfile(allergens: [.nuts, .sesame], custom: ["KIWI"], severity: .allergy)
        let verdict = AllergenCheck.verdict(for: try demo(), profile: profile)
        XCTAssertEqual(verdict.level, .contains)
        XCTAssertEqual(verdict.contains.count, 2)
        XCTAssertTrue(verdict.contains.contains { $0.title == "KIWI" })
        XCTAssertEqual(verdict.traces.map(\.allergen), [.sesame])
        XCTAssertTrue(verdict.avoid)
        XCTAssertFalse(AllergenCheck.nextStep(verdict, personName: "Mia").isEmpty)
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
        // Eigene Einträge zählen am Wortanfang ("Kiwis"), nicht mitten im Wort.
        XCTAssertTrue(AllergenCheck.isPersonal(Ingredient(text: "Kiwis", translation: ""), profile: profile))
        XCTAssertFalse(AllergenCheck.isPersonal(Ingredient(text: "Himbeere", translation: ""), profile: profile))
    }

    func testMenuDishHits() {
        let dish = MenuDish(name: "Pesto-Pasta", allergens: [.nuts, .milk, .gluten], note: "Mit Basilikum")
        let profile = AllergyProfile(allergens: [.nuts], custom: ["basilikum"])
        XCTAssertEqual(AllergenCheck.personalHits(dish, profile: profile), [Allergen.nuts.title, "basilikum"])
        XCTAssertTrue(AllergenCheck.personalHits(dish, profile: AllergyProfile(allergens: [.fish])).isEmpty)
        let menu = AllergenAnalysis(isFood: true, kind: .menu, product: ProductInfo(name: "Trattoria", brand: ""),
                                    listReadable: .partial, labelLanguage: "it", ingredients: [], findings: [],
                                    tracesOriginal: "", tracesStatement: "", dishes: [dish], note: "", tip: "")
        let verdict = AllergenCheck.verdict(for: menu, profile: AllergyProfile(allergens: [.nuts]))
        XCTAssertEqual(verdict.level, .unclear)
        XCTAssertEqual(verdict.possible.map(\.allergen), [.nuts])
    }

    func testProfileRoundTripAndCleaning() {
        var answers = OnboardingAnswers()
        let profile = AllergyProfile(allergens: [.milk, .eggs], custom: [" Kiwi ", "kiwi", "", "Erdbeere, frisch"], severity: .severe)
        profile.apply(to: &answers)
        let loaded = AllergyProfile(answers: answers)
        XCTAssertEqual(loaded.allergens, [.eggs, .milk])
        XCTAssertEqual(loaded.custom, ["Kiwi", "Erdbeere, frisch"])
        XCTAssertEqual(loaded.severity, .severe)
        AllergyProfile(allergens: []).apply(to: &answers)
        XCTAssertEqual(answers["allergens"], "none")
        XCTAssertTrue(AllergyProfile(answers: answers).allergens.isEmpty)
    }

    func testRecipeChanges() throws {
        let old = try demo()
        var new = old
        XCTAssertTrue(ShelfInsights.changes(from: old, to: new, custom: ["Kiwi"]).isEmpty)
        new = old.corrected(text: "Haferflocken\nHaselnüsse\nSojalecithin\nZucker", traces: old.tracesStatement)
        let changes = ShelfInsights.changes(from: old, to: new, custom: ["Kiwi"])
        XCTAssertTrue(changes[0].isWorse)
        XCTAssertEqual(changes[0].key, "soy")
        XCTAssertTrue(changes.contains { $0.key == "milk" && $0.after == nil })
        XCTAssertTrue(changes.contains { $0.key.hasPrefix("custom:") && $0.before == .contains && $0.after == nil })
        XCTAssertFalse(changes.contains { $0.key == "nuts" })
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

    func testIntoleranceGroups() {
        XCTAssertEqual(IntoleranceGroup.group(for: "fructose")?.id, "fructose")
        XCTAssertTrue(Detector.findCustom("Fruktose", in: "Agavendicksaft"))
        XCTAssertTrue(Detector.findCustom("Laktose", in: "Süßmolkenpulver"))
        XCTAssertFalse(Detector.findCustom("Laktose", in: "Kokosmilch"))
        XCTAssertFalse(Detector.findCustom("Laktose", in: "laktosefrei"))
        XCTAssertTrue(Detector.findCustom("Glutamat", in: "Geschmacksverstärker E 621"))
        XCTAssertNil(IntoleranceGroup.group(for: "Kiwi"))
        XCTAssertEqual(IntoleranceGroup.group(for: "Histamin (Hinweis)")?.id, "histamine")
        XCTAssertTrue(Detector.findCustom("Histamin (Hinweis)", in: "Hefeextrakt"))
        XCTAssertFalse(Detector.findCustom("Histamin (Hinweis)", in: "Kakaobutter"))
        XCTAssertEqual(AliasLookupView.pretty(["molke", "Molke", "whey"]), ["Molke", "Whey"])
    }

    func testWrongSideDoesNotCount() throws {
        var analysis = try demo()
        analysis.ingredients = []
        analysis.tracesOriginal = ""
        analysis.tracesStatement = ""
        analysis.listReadable = .none
        XCTAssertTrue(analysis.isWrongSide)
        XCTAssertFalse(analysis.isUsable)
        analysis.listReadable = .partial
        XCTAssertFalse(analysis.isWrongSide)
    }

    @MainActor
    func testFavoritesPerPerson() throws {
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let check = Check(analysis: try demo(), photo: nil)
        container.mainContext.insert(check)
        check.toggleFavorite(for: "mia")
        XCTAssertTrue(check.isFavorite(for: "mia"))
        XCTAssertFalse(check.isFavorite(for: Person.meID))
        check.toggleFavorite(for: Person.meID)
        check.toggleFavorite(for: "mia")
        XCTAssertTrue(check.isFavorite(for: Person.meID))
        XCTAssertFalse(check.isFavorite(for: "mia"))
    }

    @MainActor
    func testRecheckReminderPlans() throws {
        let analysis = try demo()
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let now = Date.now
        func check(_ name: String, daysAgo: Int, kind: CheckKind = .label) -> Check {
            var copy = analysis
            copy.product.name = name
            copy.kind = kind
            let check = Check(analysis: copy, photo: nil)
            container.mainContext.insert(check)
            check.date = now.addingTimeInterval(Double(-daysAgo) * 86_400)
            return check
        }
        // Ein Produkt, noch nicht fällig: eine Mitteilung in 80 Tagen, um 10 Uhr.
        let fresh = check("Hafer-Kekse", daysAgo: 10)
        var plans = RecheckReminder.plans(for: [fresh], now: now)
        XCTAssertEqual(plans.count, 1)
        XCTAssertEqual(Calendar.current.component(.hour, from: plans[0].date), RecheckReminder.hour)
        XCTAssertEqual(ShelfInsights.daysSince(now, now: plans[0].date), 79, accuracy: 1)
        XCTAssertTrue(plans[0].body.contains("Hafer-Kekse"))
        // Zwei überfällige Produkte: eine Sammel-Mitteilung morgen, dazu die künftige einzeln.
        let old1 = check("Sesam-Cracker", daysAgo: 100), old2 = check("Pesto", daysAgo: 200)
        let dish = check("Pad Thai", daysAgo: 300, kind: .dish)
        plans = RecheckReminder.plans(for: [fresh, old1, old2, dish], now: now)
        XCTAssertEqual(plans.map(\.id), [RecheckReminder.idPrefix + "overdue", RecheckReminder.idPrefix + fresh.productKey])
        XCTAssertTrue(plans[0].date > now)
        // Neuere Prüfung desselben Produkts ersetzt die alte.
        let again = check("Sesam-Cracker", daysAgo: 0)
        plans = RecheckReminder.plans(for: [old1, again], now: now)
        XCTAssertEqual(plans.count, 1)
        XCTAssertEqual(ShelfInsights.daysSince(now, now: plans[0].date), 90, accuracy: 1)
        XCTAssertTrue(RecheckReminder.plans(for: [], now: now).isEmpty)
    }

    /// Fester Testfall Messlatte Nr. 37: eine unvollständig gelesene Liste erscheint in keiner Folgeansicht als sicher.
    func testUnsureNeverLooksSafeInAnyView() throws {
        let full = try demo()
        var partial = full
        partial.listReadable = .partial
        let profile = AllergyProfile(allergens: [.fish])
        let verdict = AllergenCheck.verdict(for: partial, profile: profile)
        // Bericht und Export (lesen dasselbe Urteil)
        XCTAssertEqual(verdict.level, .unclear)
        XCTAssertNotEqual(verdict.level, .nothingFound)
        // Liste: nicht unter „Ohne Treffer“
        XCTAssertFalse(ShelfView.Filter.nothing.matches(verdict))
        XCTAssertTrue(ShelfView.Filter.nothing.matches(AllergenCheck.verdict(for: full, profile: profile)))
        // Vergleich mit früherer Prüfung: kein „gleiche Allergene“, wenn eine Liste unvollständig war
        XCTAssertTrue(ShelfInsights.changes(from: full, to: partial).isEmpty)
        XCTAssertFalse(ShelfInsights.comparable(full, partial))
        XCTAssertFalse(ShelfInsights.comparable(partial, full))
        XCTAssertTrue(ShelfInsights.comparable(full, full))
        // Gericht: nie vollständig
        var dish = full
        dish.kind = .dish
        XCTAssertFalse(ShelfInsights.isComplete(dish))
    }
}
