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

    /// Prüfrunde 26.12., P2: Fehlalarme an Alltagszutaten, jeweils mit Gegenprobe (echte Allergene bleiben Treffer).
    func testEverydayFalseAlarms() {
        // Gluten: Grieß aus Mais, Reis, Hirse ist glutenfrei; Emmentaler ist Käse; Maltit ist ein Zuckeraustauschstoff.
        XCTAssertNil(Detector.find(.gluten, in: "Maisgrieß"))
        XCTAssertNil(Detector.find(.gluten, in: "Reisgrieß"))
        XCTAssertNil(Detector.find(.gluten, in: "Hirsegrieß"))
        XCTAssertNil(Detector.find(.gluten, in: "Maisgriess"))
        XCTAssertNil(Detector.find(.gluten, in: "Emmentaler (Milch)"))
        XCTAssertNil(Detector.find(.gluten, in: "Süßungsmittel: Maltit"))
        XCTAssertNil(Detector.find(.gluten, in: "sweetener: maltitol"))
        XCTAssertEqual(Detector.find(.gluten, in: "Hartweizengriess")?.sure, true)
        XCTAssertEqual(Detector.find(.gluten, in: "Maisgrieß, Weizengrieß")?.sure, true)
        XCTAssertEqual(Detector.find(.gluten, in: "Emmer-Vollkornmehl")?.sure, true)
        XCTAssertEqual(Detector.find(.gluten, in: "Gerstenmalzextrakt")?.sure, true)
        // Weichtiere: Austernpilze und Zimtschnecken sind keine Weichtiere; Austernsoße und Weinbergschnecken schon.
        XCTAssertNil(Detector.find(.molluscs, in: "Austernpilze (12 %)"))
        XCTAssertNil(Detector.find(.molluscs, in: "oyster mushrooms"))
        XCTAssertNil(Detector.find(.molluscs, in: "Zimtschnecke"))
        XCTAssertEqual(Detector.find(.molluscs, in: "Austernsoße")?.sure, true)
        XCTAssertEqual(Detector.find(.molluscs, in: "oyster sauce")?.sure, true)
        XCTAssertEqual(Detector.find(.molluscs, in: "Weinbergschnecken")?.sure, true)
        // Milch: pflanzliche Zutaten und Leberkäse; Gegenproben Butter, Buttermilch, Bergkäse, Magermilchpulver.
        XCTAssertNil(Detector.find(.milk, in: "Kokosnussmilch"))
        XCTAssertNil(Detector.find(.milk, in: "Butterbohnen"))
        XCTAssertNil(Detector.find(.milk, in: "butter beans"))
        XCTAssertNil(Detector.find(.milk, in: "Leberkäse"))
        XCTAssertNil(Detector.find(.milk, in: "Kokossahne"))
        XCTAssertNil(Detector.find(.milk, in: "Sojajoghurt"))
        XCTAssertEqual(Detector.find(.milk, in: "Butterbohnen, Butter")?.sure, true)
        XCTAssertEqual(Detector.find(.milk, in: "Buttermilch")?.sure, true)
        XCTAssertEqual(Detector.find(.milk, in: "Bergkäse")?.sure, true)
        XCTAssertEqual(Detector.find(.milk, in: "Magermilchpulver")?.sure, true)
        XCTAssertEqual(Detector.find(.milk, in: "Kokosmilch, Vollmilch")?.sure, true)
        XCTAssertEqual(Detector.find(.milk, in: "Milcheiweiss")?.sure, true)
        // Schalenfrüchte: Kokosnuss und Erdmandeln (Tigernüsse) sind keine; Mandeln schon.
        XCTAssertNil(Detector.find(.nuts, in: "Kokosnussmilch"))
        XCTAssertNil(Detector.find(.nuts, in: "Erdmandelflocken"))
        XCTAssertNil(Detector.find(.nuts, in: "tiger nuts"))
        XCTAssertEqual(Detector.find(.nuts, in: "Erdmandeln, Mandeln")?.sure, true)
        XCTAssertEqual(Detector.find(.nuts, in: "Nussschnecke")?.sure, true)
        // Eier: Schweizer Schreibung "Eiweiss" ist wie "Eiweiß" nur "möglich"; Milch- und Sojaeiweiss sind keine Eier.
        XCTAssertEqual(Detector.find(.eggs, in: "Eiweiss")?.sure, false)
        XCTAssertEqual(Detector.find(.eggs, in: "Eiweiß")?.sure, false)
        XCTAssertNil(Detector.find(.eggs, in: "Milcheiweiss"))
        XCTAssertNil(Detector.find(.eggs, in: "Sojaeiweiss"))
        XCTAssertEqual(Detector.find(.eggs, in: "Hühnereiweiss")?.sure, true)
        XCTAssertEqual(Detector.find(.eggs, in: "Volleipulver")?.sure, true)
        // Fisch: Lachsschinken ist Schweinefleisch; Räucherlachs ist Fisch.
        XCTAssertNil(Detector.find(.fish, in: "Lachsschinken"))
        XCTAssertEqual(Detector.find(.fish, in: "Räucherlachs")?.sure, true)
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

    /// Prüfrunde 26.12., P1: Berichtigen prüft neu, macht aus "teilweise gelesen" aber nur dann "ganz gelesen",
    /// wenn der Nutzer es bestätigt. Die Vermutungen der KI bleiben als "möglich" erhalten.
    func testCorrectionChecksAgainOffline() throws {
        var analysis = try demo()
        analysis.listReadable = .partial
        let corrected = analysis.corrected(text: "Zucker\n  Erdnüsse  \n\nKakao", traces: "", checkedWhole: false, appLanguage: "de")
        XCTAssertEqual(corrected.ingredients.map(\.text), ["Zucker", "Erdnüsse", "Kakao"])
        // Ohne Bestätigung bleibt die Liste teilweise gelesen: keine Entwarnung.
        XCTAssertEqual(corrected.listReadable, .partial)
        XCTAssertEqual(AllergenCheck.verdict(for: corrected, profile: AllergyProfile(allergens: [.fish])).level, .unclear)
        XCTAssertEqual(AllergenCheck.detect(.peanuts, in: corrected)?.status, .contains)
        // Haselnüsse sind aus dem Text verschwunden, die KI hatte sie gesehen: bleibt "möglich", nicht "nicht gefunden".
        XCTAssertEqual(AllergenCheck.detect(.nuts, in: corrected)?.status, .possible)
        XCTAssertEqual(AllergenCheck.detect(.nuts, in: corrected)?.fromText, false)
        XCTAssertEqual(corrected.findings, analysis.findings)
        // Mit Bestätigung "ganze Liste geprüft" gilt sie als ganz gelesen; nur dann ist "nichts gefunden" möglich.
        let confirmed = analysis.corrected(text: "Zucker\nErdnüsse\nKakao", traces: "", checkedWhole: true, appLanguage: "de")
        XCTAssertEqual(confirmed.listReadable, .full)
        XCTAssertEqual(AllergenCheck.verdict(for: confirmed, profile: AllergyProfile(allergens: [.fish])).level, .nothingFound)
        XCTAssertEqual(AllergenCheck.verdict(for: confirmed, profile: AllergyProfile(allergens: [.nuts])).level, .unclear)
    }

    /// P1 Abnahme: italienisches, nur teilweise gelesenes Etikett; eine Zeile wird auf "latte scremato in polvere"
    /// berichtigt. Mit Milch-Profil darf das Urteil nie "nichts gefunden" sein, auch nicht mit Bestätigung.
    func testItalianCorrectionNeverClearsMilk() {
        let analysis = AllergenAnalysis(
            isFood: true, kind: .label, product: ProductInfo(name: "Biscotti", brand: ""), listReadable: .partial,
            labelLanguage: "it",
            ingredients: [Ingredient(text: "Farina di riso", translation: "Reismehl"),
                          Ingredient(text: "Zucchero", translation: "Zucker"),
                          Ingredient(text: "latte scr…", translation: "")],
            findings: [], tracesOriginal: "", tracesStatement: "", dishes: [], note: "", tip: "")
        let milk = AllergyProfile(allergens: [.milk])
        let text = "Farina di riso\nZucchero\nlatte scremato in polvere"
        let partial = analysis.corrected(text: text, traces: "", checkedWhole: false, appLanguage: "de")
        XCTAssertNotEqual(AllergenCheck.verdict(for: partial, profile: milk).level, .nothingFound)
        let whole = analysis.corrected(text: text, traces: "", checkedWhole: true, appLanguage: "de")
        XCTAssertEqual(whole.untranslated, ["latte scremato in polvere"])
        let verdict = AllergenCheck.verdict(for: whole, profile: milk)
        XCTAssertEqual(verdict.level, .unclear)
        XCTAssertEqual(verdict.untranslated, ["latte scremato in polvere"])
        XCTAssertTrue(AllergenCheck.nextStep(verdict, personName: nil).contains("latte scremato"))
        // Unveränderte Zeilen behalten ihre Übersetzung.
        XCTAssertEqual(whole.ingredients[0].translation, "Reismehl")
        // Ein deutsches Etikett hat keine fehlenden Übersetzungen.
        var german = analysis
        german.labelLanguage = "de"
        XCTAssertNil(german.corrected(text: "Reismehl\nZucker", traces: "", checkedWhole: true, appLanguage: "de").untranslated)
    }

    /// P1: Ohne gewählte Allergene gibt es nie "keine deiner Allergene gefunden".
    func testEmptyProfileNeverNothingFound() throws {
        let verdict = AllergenCheck.verdict(for: try demo(), profile: AllergyProfile(allergens: []))
        XCTAssertEqual(verdict.level, .unclear)
        XCTAssertTrue(verdict.profileEmpty)
        XCTAssertEqual(AllergenCheck.nextStep(verdict, personName: nil), T("next.profile"))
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
        new = old.corrected(text: "Haferflocken\nHaselnüsse\nSojalecithin\nZucker", traces: old.tracesStatement, checkedWhole: true)
        let changes = ShelfInsights.changes(from: old, to: new, custom: ["Kiwi"])
        XCTAssertTrue(changes[0].isWorse)
        XCTAssertEqual(changes[0].key, "soy")
        // Milch steht nicht mehr im Text; die KI hatte sie gesehen, also nur noch "möglich" (nie still verschwunden).
        XCTAssertTrue(changes.contains { $0.key == "milk" && $0.before == .contains && $0.after == .possible })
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

    /// P6: Eine schon gemeldete Prüfung wird nicht erneut geplant; eine geplante behält ihren Zeitpunkt.
    @MainActor
    func testReminderAnnouncesOnlyOnce() throws {
        let analysis = try demo()
        let container = try ModelContainer(for: Check.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let now = Date.now
        var copy = analysis
        copy.product.name = "Sesam-Cracker"
        let old = Check(analysis: copy, photo: nil)
        container.mainContext.insert(old)
        old.date = now.addingTimeInterval(-100 * 86_400)
        let key = RecheckReminder.announceKey(for: old)
        // Erstes Öffnen: Mitteilung morgen, wird gemerkt.
        let first = RecheckReminder.plans(for: [old], now: now)
        XCTAssertEqual(first.count, 1)
        XCTAssertEqual(first[0].keys, [key])
        let stored = RecheckReminder.updatedAnnounced([:], plans: first, checks: [old])
        XCTAssertEqual(stored[key], first[0].date)
        // Noch am selben Tag erneut geöffnet: derselbe Zeitpunkt, nicht verschoben.
        let again = RecheckReminder.plans(for: [old], now: now.addingTimeInterval(3_600), announced: stored)
        XCTAssertEqual(again.map(\.date), first.map(\.date))
        // Nach der Mitteilung geöffnet: nichts mehr geplant (keine tägliche Wiederholung).
        let later = first[0].date.addingTimeInterval(3_600)
        XCTAssertTrue(RecheckReminder.plans(for: [old], now: later, announced: stored).isEmpty)
        // Neue Prüfung desselben Produkts: neue Kennung, wird wieder in 90 Tagen gemeldet.
        let fresh = Check(analysis: copy, photo: nil)
        container.mainContext.insert(fresh)
        fresh.date = later
        let next = RecheckReminder.plans(for: [old, fresh], now: later, announced: stored)
        XCTAssertEqual(next.count, 1)
        XCTAssertEqual(next[0].keys, [RecheckReminder.announceKey(for: fresh)])
        // Die alte Kennung fällt aus der Merkliste, sobald es eine neuere Prüfung gibt.
        XCTAssertNil(RecheckReminder.updatedAnnounced(stored, plans: next, checks: [old, fresh])[key])
    }

    /// P6: Der Schalter zeigt nie "an", wenn iOS Mitteilungen verbietet.
    func testReminderSwitchFollowsPermission() {
        XCTAssertEqual(RecheckReminder.displayedState(enabled: true, permission: .allowed).on, true)
        XCTAssertEqual(RecheckReminder.displayedState(enabled: true, permission: .denied).on, false)
        XCTAssertEqual(RecheckReminder.displayedState(enabled: true, permission: .denied).denied, true)
        XCTAssertEqual(RecheckReminder.displayedState(enabled: true, permission: .notAsked).on, false)
        XCTAssertEqual(RecheckReminder.displayedState(enabled: false, permission: .allowed).on, false)
    }

    /// P3: "Fehler melden" hat einen ausgefüllten Text (Produkt, Urteil, gelesener Text) und ohne Adresse keinen Mail-Link.
    func testMistakeReportText() throws {
        let analysis = try demo()
        let verdict = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.nuts]))
        let body = MistakeReport.body(analysis: analysis, verdict: verdict, verdictTitle: "X",
                                      productName: "Knusper-Müsli Beere", brand: "Hofgold")
        XCTAssertTrue(body.contains("Knusper-Müsli Beere"))
        XCTAssertTrue(body.contains("Hofgold"))
        XCTAssertTrue(body.contains(Allergen.nuts.title))
        XCTAssertTrue(body.contains("Süßmolkenpulver"))
        XCTAssertTrue(body.contains("Kann Spuren von Erdnüssen und Sesam enthalten."))
        XCTAssertTrue(body.contains(AllergenTable.stand))
        XCTAssertNil(MistakeReport.mailURL(address: nil, subject: "s", body: body))
        XCTAssertNil(MistakeReport.mailURL(address: "[Support-E-Mail eintragen]", subject: "s", body: body))
        let url = try XCTUnwrap(MistakeReport.mailURL(address: "hilfe@example.org", subject: "Betreff", body: body))
        XCTAssertEqual(url.scheme, "mailto")
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        XCTAssertEqual(items.first { $0.name == "body" }?.value, body)
    }

    /// P4/P5: Die gewählte Art geht mit, ein Freitextfeld gibt es nicht mehr.
    func testScanModeIsSent() {
        XCTAssertEqual(AppRecipe.scanContext(mode: .dish)["mode"], "dish")
        XCTAssertEqual(AppRecipe.scanContext(mode: .menu)["mode"], "menu")
        XCTAssertEqual(AppRecipe.scanContext(mode: .label)["mode"], "label")
        XCTAssertEqual(AppRecipe.scanConfig(mode: .dish).context()["mode"], "dish")
        XCTAssertEqual(AppRecipe.scanConfig(mode: .menu).context(), ["mode": "menu"])
        XCTAssertNil(AppRecipe.scanConfig(mode: .label).descriptionPrompt)
        XCTAssertTrue(AppRecipe.scanConfig(mode: .label).sendsFineDetail)
        XCTAssertNotEqual(AppRecipe.scanConfig(mode: .dish).title, AppRecipe.scanConfig(mode: .label).title)
    }

    /// D4: "Meiden" folgt dem Urteil: Spuren nur bei schwerer Allergie.
    func testShelfAvoidFilterFollowsVerdict() throws {
        let analysis = try demo()
        let mild = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.peanuts], severity: .allergy))
        let severe = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.peanuts], severity: .severe))
        let contains = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.nuts]))
        let none = AllergenCheck.verdict(for: analysis, profile: AllergyProfile(allergens: [.fish]))
        XCTAssertFalse(ShelfFilter.avoid.includes(mild))
        XCTAssertTrue(ShelfFilter.avoid.includes(severe))
        XCTAssertTrue(ShelfFilter.avoid.includes(contains))
        XCTAssertTrue(ShelfFilter.nothing.includes(none))
        XCTAssertFalse(ShelfFilter.nothing.includes(mild))
        XCTAssertEqual(ShelfFilter.allCases.count, 3)
    }

    /// D2: Das angestrichene Etikett markiert genau die Wörter der eigenen Treffer, Spuren gelb, Rest unmarkiert.
    func testLabelMarking() throws {
        let analysis = try demo()
        let profile = AllergyProfile(allergens: [.nuts, .peanuts, .soy], custom: ["Kiwi"])
        let marking = LabelMarking.make(analysis, profile: profile, translated: false)
        func word(_ term: String) -> MarkedWord? { marking.ingredients.first { $0.term == term } }
        XCTAssertEqual(word("Haselnüsse")?.status, FindingStatus.contains)
        XCTAssertEqual(word("Kiwi")?.status, FindingStatus.contains)
        XCTAssertNotNil(word("Erdbeere"))
        XCTAssertNil(word("Erdbeere")?.status)
        XCTAssertNotNil(word("Zucker"))
        XCTAssertNil(word("Zucker")?.status)
        XCTAssertEqual(word("Lecithine")?.status, FindingStatus.possible)
        XCTAssertEqual(marking.ingredients.filter { $0.status == .contains }.count, 2)
        XCTAssertEqual(marking.traces.first { $0.term == "Erdnüssen" }?.status, .traces)
        XCTAssertNil(marking.traces.first { $0.term == "Sesam" }?.status)
        // Fließtext: Komma nach jeder Zutat außer der letzten.
        XCTAssertTrue(marking.ingredients.first { $0.term == "Zucker" }?.text.hasSuffix(", ") ?? false)
        XCTAssertEqual(marking.ingredients.last?.text, "Speisesalz ")
        // "milk" in "coconut milk" ist kein Treffer, auch nicht als einzelnes Wort.
        var coconut = analysis
        coconut.ingredients = [Ingredient(text: "coconut milk", translation: ""), Ingredient(text: "whole milk powder", translation: "")]
        let milk = LabelMarking.make(coconut, profile: AllergyProfile(allergens: [.milk]), translated: false)
        // Wörter: coconut · milk · whole · milk · powder – markiert wird das „milk“ im Vollmilchpulver.
        XCTAssertEqual(milk.ingredients.map(\.status), [nil, nil, nil, .contains, nil])
        // Treffer nur über die Übersetzung: die ganze Zutat wird markiert.
        var italian = analysis
        italian.ingredients = [Ingredient(text: "Latte scremato", translation: "Magermilch")]
        italian.tracesOriginal = ""
        italian.tracesStatement = ""
        let it = LabelMarking.make(italian, profile: AllergyProfile(allergens: [.milk]), translated: false)
        XCTAssertEqual(it.ingredients.map(\.status), [.contains, .contains])
        XCTAssertTrue(it.traces.isEmpty)
    }

    /// D1: Der Start-Satz nennt Person und Allergene.
    func testStartSentence() {
        let me = Person(id: Person.meID, name: "Ich", profile: AllergyProfile(allergens: [.peanuts, .sesame], custom: ["Kiwi"]))
        let sentence = ShieldView.sentence(for: me)
        XCTAssertTrue(sentence.contains(Allergen.peanuts.title))
        XCTAssertTrue(sentence.contains("Kiwi"))
        let mia = Person(id: "mia", name: "Mia", profile: AllergyProfile(allergens: [.milk]))
        XCTAssertTrue(ShieldView.sentence(for: mia).contains("Mia"))
        let empty = Person(id: "x", name: "Leo", profile: AllergyProfile(allergens: []))
        XCTAssertEqual(ShieldView.sentence(for: empty), T("home.sentence.empty", "Leo"))
    }

    /// D5: Die Vollbild-Karte zeigt nur die Zielsprache, den Spuren-Satz nur bei schwerer Allergie.
    func testCardContentOnlyTargetLanguage() {
        let profile = AllergyProfile(allergens: [.peanuts, .milk], custom: ["Kiwi"], severity: .severe)
        let spanish = CardContent(profile: profile, language: .spanish)
        XCTAssertEqual(spanish.allergens, [CardLanguage.spanish.label(for: .peanuts), CardLanguage.spanish.label(for: .milk)])
        XCTAssertEqual(spanish.severe, CardLanguage.spanish.severe)
        XCTAssertEqual(spanish.customTitle, CardLanguage.spanish.custom)
        XCTAssertFalse(spanish.allergens.contains(CardLanguage.english.label(for: .peanuts)))
        let mild = CardContent(profile: AllergyProfile(allergens: [.peanuts], severity: .allergy), language: .french)
        XCTAssertNil(mild.severe)
        XCTAssertNil(mild.customTitle)
    }
}
